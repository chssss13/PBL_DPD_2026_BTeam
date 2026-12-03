"""Export v6.4 coefficients for C-sim and the packed RTL weight ports."""
import argparse
import json
import shutil
import sys
from pathlib import Path

import torch

from prepare_v64_gate_apot import codebook, packed_code

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "v5/scripts"))
from export_shared_weights import write_weights


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkpoint", type=Path)
    parser.add_argument("mapping", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    state = torch.load(args.checkpoint, map_location="cpu", weights_only=True)
    original = torch.load(ROOT / "v5/results/v5.1/weights/dpd.pt", map_location="cpu", weights_only=True)
    parameters = {key: state["p." + key.replace(".", "_")] for key in original}

    choices = codebook()
    levels = sorted(choices)
    for layer in range(3):
        gates = parameters[f"backbone.rnn.rnn_layers.{layer}.weight_ih_l0"]
        original_codes = torch.floor(gates[:10] * 1024 + 0.5).clamp(-8192, 8191)
        codes = [min(levels, key=lambda v: (abs(v - code), v)) for code in original_codes.flatten().tolist()]
        gates[:10] = torch.tensor(codes).reshape_as(gates[:10]) / 1024
    args.output.mkdir(parents=True)
    weights = args.output / "weights"
    write_weights(parameters, weights)
    shutil.copytree(ROOT / "v4/result/v4.1/golden/vectors", args.output / "vectors")

    mapping = json.loads(args.mapping.read_text())
    ports = {}
    for names in mapping["packed_slots"].values():
        for name in names:
            _, gate, layer, row, col = name.split("_")
            values = (weights / f"L{layer}_W_{gate}.txt").read_text().split()
            code = round(float(values[5 * int(row) + int(col)]) * 1024)
            ports[name] = packed_code(choices[code])
    (args.output / "packed_port_codes.json").write_text(json.dumps(ports, indent=2))
    print(f"Exported {len(ports)} packed weight ports and numeric APoT weights")


if __name__ == "__main__":
    main()
