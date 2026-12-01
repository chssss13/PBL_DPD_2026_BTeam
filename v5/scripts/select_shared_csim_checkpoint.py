"""Select a shared-gate checkpoint on fixed-point validation, then test it once."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

import numpy as np
import torch

from export_shared_weights import write_weights


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("epochs", type=Path)
    parser.add_argument("csim", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    epochs, csim, output = (path.resolve() for path in (args.epochs, args.csim, args.output))
    root = Path(__file__).resolve().parents[2]
    torch.set_num_threads(2)
    os.chdir(root / "v1/opendpd_min")
    sys.path.insert(0, str(root / "v1/tools"))
    from eval_pa import load_dataset, metrics, models, set_target_gain

    spec = json.loads(Path("datasets/DPA_200MHz/spec.json").read_text())
    segment = spec["nperseg"]
    train_x, train_y, val_x, _, test_x, _ = load_dataset("DPA_200MHz")
    gain = float(set_target_gain(train_x, train_y))
    pa = models.CoreModel(2, 8, 1, "dgru")
    checkpoint, = Path("save/DPA_200MHz/train_pa").glob("*.pt")
    pa.load_state_dict(torch.load(checkpoint, map_location="cpu", weights_only=True))
    pa.eval()
    fixture = output / "fixture"
    (fixture / "vectors").mkdir(parents=True)
    input_file = fixture / "vectors/dpd_in.txt"
    np.savetxt(input_file, val_x.reshape(-1, 2), fmt="%.17g")
    limits = {"nmse": -43.48, "acpr_l": -50.39, "acpr_r": -47.83}
    sim_env = os.environ.copy()
    tool_paths = json.loads((csim.parent / "env.json").read_text())["PATH"]
    sim_env["PATH"] = os.pathsep.join([*tool_paths, sim_env.get("PATH", "")])

    def evaluate(path, inputs):
        write_weights(torch.load(path, map_location="cpu", weights_only=True), fixture / "weights")
        samples = inputs.reshape(-1, 2)
        destination = output / "csim_out.txt"
        result = subprocess.run(
            [str(csim), str(fixture), str(len(samples)), str(destination), str(segment)],
            cwd=csim.parent, env=sim_env, capture_output=True, text=True,
        )
        if result.returncode:
            raise RuntimeError(f"C-sim exited with {result.returncode}: {result.stdout}{result.stderr}")
        values = np.loadtxt(destination)
        if values.shape != samples.shape:
            raise ValueError(f"Unexpected C-sim output shape: {values.shape}")
        values[np.all(values == 0, axis=1), 0] = 1e-9
        with torch.no_grad():
            y = pa(torch.as_tensor(values.reshape(-1, segment, 2), dtype=torch.float32)).numpy()
        target = (samples * gain).reshape(-1, segment, 2)
        left, right = metrics.ACLR(y, fs=spec["input_signal_fs"], nperseg=segment,
                                   bw_main_ch=spec["bw_main_ch"], n_sub_ch=spec["n_sub_ch"])
        result = dict(nmse=float(metrics.NMSE(y, target)), acpr_l=float(left), acpr_r=float(right))
        if not np.isfinite(list(result.values())).all():
            raise ValueError("Nonfinite PA metrics")
        return result

    records = []
    for path in sorted(epochs.glob("*.pt")):
        row = evaluate(path, val_x)
        row["epoch"] = int(path.stem)
        row["passed"] = all(row[key] <= limit for key, limit in limits.items())
        records.append(row)
        print(json.dumps(row), flush=True)
        (output / "validation.json").write_text(json.dumps(records, indent=2))
    if not records:
        raise ValueError("No epoch checkpoints")

    def rank(row):
        gaps = [row[key] - limit for key, limit in limits.items()]
        return max(gaps), sum(max(0, gap) for gap in gaps), row["nmse"]

    chosen = min(records, key=rank)
    path = epochs / f"{chosen['epoch']:03d}.pt"
    shutil.copy2(path, output / "dpd.pt")
    shutil.copyfile(root / "v4/result/v4.1/golden/vectors/dpd_in.txt", input_file)
    test = evaluate(path, test_x)
    summary = dict(limits=limits, validation=chosen, passing_epochs=[r["epoch"] for r in records if r["passed"]],
                   test=test, test_passed=all(test[k] <= limit for k, limit in limits.items()))
    (output / "summary.json").write_text(json.dumps(summary, indent=2))
    print(json.dumps(summary), flush=True)


if __name__ == "__main__":
    main()
