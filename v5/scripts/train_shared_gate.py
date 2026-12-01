"""Fine-tune a GRU with r=z in selected layers using the frozen PA model."""
import argparse
import copy
import json
import os
from pathlib import Path
import subprocess
import sys

import numpy as np
import torch
from torch import nn
from torch.nn import functional as F


ROOT = Path(__file__).resolve().parents[2]
TOOLS = ROOT / 'v1/tools'
DATA = ROOT / 'v1/opendpd_min'


class SharedGateGRU(nn.Module):
    def __init__(self, source):
        super().__init__()
        for name in ('weight_ih_l0', 'weight_hh_l0', 'bias_ih_l0', 'bias_hh_l0'):
            _, update, candidate = getattr(source, name).detach().chunk(3)
            setattr(self, name, nn.Parameter(torch.cat((update, candidate))))

    def forward(self, x):
        w_z, w_n = self.weight_hh_l0.chunk(2)
        b_z, b_n = self.bias_hh_l0.chunk(2)
        hidden = x.new_zeros(x.shape[0], w_z.shape[0])
        result = []
        projected = F.linear(x, self.weight_ih_l0, self.bias_ih_l0)
        for step in projected.unbind(dim=1):
            x_z, x_n = step.chunk(2, dim=-1)
            z = torch.sigmoid(x_z + F.linear(hidden, w_z, b_z))
            n = torch.tanh(x_n + z * F.linear(hidden, w_n, b_n))
            hidden = n + z * (hidden - n)
            result.append(hidden)
        return torch.stack(result, dim=1), hidden.unsqueeze(0)


class InputOnlyGatesGRU(nn.Module):
    def __init__(self, source):
        super().__init__()
        self.weight_ih = nn.Parameter(source.weight_ih_l0.detach().clone())
        self.bias_ih = nn.Parameter(source.bias_ih_l0.detach().clone())
        self.bias_hh = nn.Parameter(source.bias_hh_l0.detach().clone())
        self.weight_hn = nn.Parameter(source.weight_hh_l0.detach().chunk(3)[2].clone())

    def forward(self, x):
        b_r, b_z, b_n = self.bias_hh.chunk(3)
        x_r, x_z, x_n = F.linear(x, self.weight_ih, self.bias_ih).chunk(3, dim=-1)
        reset = torch.sigmoid(x_r + b_r)
        update = torch.sigmoid(x_z + b_z)
        hidden = x.new_zeros(x.shape[0], self.weight_hn.shape[0])
        result = []
        for r, z, n_input in zip(reset.unbind(1), update.unbind(1), x_n.unbind(1)):
            n = torch.tanh(n_input + r * F.linear(hidden, self.weight_hn, b_n))
            hidden = n + z * (hidden - n)
            result.append(hidden)
        return torch.stack(result, dim=1), hidden.unsqueeze(0)


def protect_zero(iq):
    offset = (iq == 0).all(dim=-1) * 1e-9
    return iq + torch.stack((offset, torch.zeros_like(offset)), dim=-1)


def qat_forward(model, data):
    """Apply parameter quantization with a straight-through gradient."""
    parameters = {}
    for name, value in model.named_parameters():
        bias = name.rsplit('.', 1)[-1].startswith('bias')
        width, fractional = (15, 12) if bias else (14, 10)
        residual_gate = '.gates.' in name
        quant_input = value.sigmoid() if residual_gate else value
        scale = 2 ** fractional
        code = torch.floor(quant_input * scale + 0.5).clamp(-2 ** (width - 1), 2 ** (width - 1) - 1)
        quantized = code / scale
        if residual_gate:
            quantized = torch.logit(quantized, eps=1e-7)
        parameters[name] = value + (quantized - value).detach()
    return torch.func.functional_call(model, parameters, (data,))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--scope', choices=['layer2', 'all', 'input23', 'original'], required=True)
    parser.add_argument('--epochs', type=int, default=100)
    parser.add_argument('--qat', action='store_true', help='Quantize DPD parameters in the forward pass.')
    parser.add_argument('--save-epochs', action='store_true', help='Save checkpoints for fixed-point validation.')
    parser.add_argument('--validation-limits', nargs=3, type=float, metavar=('NMSE', 'ACLR_L', 'ACLR_R'),
                        help='Rank trained epochs by threshold shortfall, then validation NMSE.')
    initialization = parser.add_mutually_exclusive_group()
    initialization.add_argument('--scratch', action='store_true', help='Start with freshly initialized DPD parameters.')
    initialization.add_argument('--init-dpd', type=Path, help='Load a checkpoint with this candidate architecture.')
    stopping = parser.add_mutually_exclusive_group()
    stopping.add_argument('--early-stop', action='store_true', help='Stop after five epochs without validation improvement.')
    stopping.add_argument('--no-early-stop', dest='early_stop', action='store_false')
    parser.set_defaults(early_stop=False)
    parser.add_argument('--out', type=Path, required=True)
    args = parser.parse_args()
    out = args.out.resolve()
    init_dpd = args.init_dpd.resolve() if args.init_dpd else None
    if args.epochs < 0 or out.exists():
        parser.error('Choose a new output directory and a nonnegative epoch count.')
    os.chdir(DATA)
    sys.path.insert(0, str(TOOLS))
    from eval_pa import load_dataset, metrics, models, set_target_gain

    torch.set_num_threads(2)
    torch.manual_seed(4574)
    dpd = models.CoreModel(2, 5, 3, 'rgruwfex', residual_type=2)
    pa = models.CoreModel(2, 8, 1, 'dgru')
    checkpoints = {}
    for model, stage in [(dpd, 'train_dpd'), (pa, 'train_pa')]:
        checkpoint, = (Path('save/DPA_200MHz') / stage).glob('*.pt')
        if stage == 'train_pa' or not (args.scratch or init_dpd):
            model.load_state_dict(torch.load(checkpoint, map_location='cpu', weights_only=True))
        model.eval()
        checkpoints[stage] = checkpoint
    pa.requires_grad_(False)
    baseline = copy.deepcopy(dpd).requires_grad_(False) if not (args.scratch or init_dpd) else None
    layers = {'layer2': [1], 'all': [0, 1, 2], 'input23': [1, 2], 'original': []}[args.scope]
    cell_type = InputOnlyGatesGRU if args.scope == 'input23' else SharedGateGRU
    state = torch.load(init_dpd, map_location='cpu', weights_only=True) if init_dpd else None
    if state is not None and state.keys() == dpd.state_dict().keys() and all(
        value.shape == state[name].shape for name, value in dpd.state_dict().items()
    ):
        dpd.load_state_dict(state)
        state = None
    for index in layers:
        gru = dpd.backbone.rnn.rnn_layers[index]
        dpd.backbone.rnn.rnn_layers[index] = cell_type(gru)

    if state is not None:
        dpd.load_state_dict(state)
    if baseline is None:
        baseline = copy.deepcopy(dpd).requires_grad_(False)

    train_x, train_y, val_x, _, test_x, _ = load_dataset('DPA_200MHz')
    gain = float(set_target_gain(train_x, train_y))
    spec = json.loads(Path('datasets/DPA_200MHz/spec.json').read_text())
    segment = spec['nperseg']
    train, val, test = [torch.tensor(x, dtype=torch.float32).reshape(-1, segment, 2)
                        for x in (train_x, val_x, test_x)]
    optimizer = torch.optim.Adam(dpd.parameters(), lr=0.00025, foreach=False)

    def predict(model, data):
        data = protect_zero(data)
        return qat_forward(model, data) if args.qat else model(data)

    def loss(model, data):
        target = data * gain
        prediction = pa(protect_zero(predict(model, data)))
        return (prediction - target).square().mean() / target.square().mean()

    limits = args.validation_limits
    best, best_epoch, history = (float('inf'),), 0, []
    validation = []
    if args.save_epochs:
        (out / 'epochs').mkdir(parents=True)
    for epoch in range(args.epochs + 1):
        if epoch:
            for index in torch.randperm(len(train)).tolist():
                optimizer.zero_grad()
                loss(dpd, train[index:index + 1]).backward()
                optimizer.step()
        with torch.no_grad():
            val_prediction = pa(protect_zero(predict(dpd, val)))
            target = val * gain
            score = float(10 * torch.log10((val_prediction - target).square().mean() / target.square().mean()))
        if not np.isfinite(score):
            raise ValueError('Nonfinite validation NMSE')
        history.append(score)
        rank = (score,)
        if limits:
            left, right = metrics.ACLR(val_prediction.numpy(), fs=spec['input_signal_fs'],
                                       nperseg=segment, bw_main_ch=spec['bw_main_ch'],
                                       n_sub_ch=spec['n_sub_ch'])
            values = (score, float(left), float(right))
            if not np.isfinite(values).all():
                raise ValueError('Nonfinite validation metric')
            gaps = [max(0.0, value - limit) for value, limit in zip(values, limits)]
            rank = (max(gaps), sum(gaps), score)
            row = dict(epoch=epoch, nmse=score, aclr_l=values[1], aclr_r=values[2], passed=not any(gaps))
            validation.append(row)
            print(json.dumps(row), flush=True)
        if (epoch or not limits or not args.epochs) and rank < best:
            best, best_epoch = rank, epoch
            best_state = copy.deepcopy(dpd.state_dict())
        if args.save_epochs:
            torch.save(dpd.state_dict(), out / 'epochs' / f'{epoch:03d}.pt')
        print(f'epoch={epoch} val_nmse_db={score:.5f}', flush=True)
        if args.early_stop and epoch - best_epoch >= 5:
            break

    out.mkdir(parents=True, exist_ok=args.save_epochs)
    dpd.load_state_dict(best_state)
    torch.save(best_state, out / 'dpd.pt')
    for name, model in [('baseline', baseline), ('candidate', dpd)]:
        with torch.no_grad():
            values = predict(model, test).reshape(-1, 2).numpy()
        np.savetxt(out / f'{name}.txt', values)
    report = subprocess.run([sys.executable, str(TOOLS / 'eval_pa.py'), '--pa',
                             str(checkpoints['train_pa']), str(out / 'baseline.txt'),
                             str(out / 'candidate.txt')], capture_output=True,
                            text=True, encoding='utf-8', check=True,
                            env={**os.environ, 'PYTHONIOENCODING': 'utf-8'})
    (out / 'evaluation.txt').write_text(report.stdout, encoding='utf-8')
    summary = dict(scope=args.scope, modified_layers=[i + 1 for i in layers],
                   best_epoch=best_epoch, validation_nmse_db=history, seed=4574,
                   parameter_qat=args.qat,
                   initialization='scratch' if args.scratch else str(init_dpd or 'pretrained'))
    if limits:
        summary.update(validation_limits=dict(zip(('nmse', 'aclr_l', 'aclr_r'), limits)),
                       validation=validation)
    (out / 'validation.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
    print(report.stdout)


if __name__ == '__main__':
    main()
