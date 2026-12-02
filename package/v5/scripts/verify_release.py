"""Verify published bytes and archived evidence; does not run FPGA tools."""
from pathlib import Path
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]


def read_json(relative):
    return json.loads((ROOT / relative).read_text(encoding="utf-8"))


def main():
    manifest = read_json("SHA256SUMS.json")
    for relative, expected in manifest.items():
        path = ROOT / relative
        if not path.resolve().is_relative_to(ROOT):
            raise ValueError("Manifest path escapes the release: " + relative)
        actual = hashlib.sha256(path.read_bytes()).hexdigest()
        if actual != expected:
            raise ValueError("SHA256 mismatch: " + relative)

    release = read_json("release.json")
    evidence = read_json("reference/E55_selection.json")
    hardware = release["hardware"]
    if hardware != evidence["PnR"]:
        raise ValueError("Release hardware does not match selected P&R evidence")
    checkpoint = ROOT / "checkpoints/zu7ev_routed.dcp"
    if hashlib.sha256(checkpoint.read_bytes()).hexdigest() != evidence["checkpoint_sha256"]:
        raise ValueError("Selected routed checkpoint changed")

    report = (ROOT / "reports/zu7ev/utilization.rpt").read_text(encoding="utf-8")
    for key, label in [("LUT", "CLB LUTs"), ("FF", "CLB Registers"),
                       ("DSP", "DSPs"), ("BRAM_tiles", "Block RAM Tile")]:
        match = re.search(r"^\|\s*" + re.escape(label) + r"\s*\|\s*([\d,.]+)\s*\|", report, re.M)
        if match is None or float(match[1].replace(",", "")) != hardware["resources"][key]:
            raise ValueError("Resource report mismatch: " + key)

    metrics = read_json("reports/zu7ev/metrics.json")
    if metrics["DSP_primitive_count"] != 198 or metrics["WNS_ns"] != 0.042:
        raise ValueError("Wrong physical candidate")
    if read_json("training/selection.json")["selected_epoch"] != 95:
        raise ValueError("Wrong training checkpoint selection")
    for split in ["test", "stress"]:
        result = release["numerical_validation"][split]
        if result["comparison"]["Q12_mismatches"] != 0 or result["II"] != 2:
            raise ValueError("Recorded numerical validation failed: " + split)
    print("PASS: " + str(len(manifest)) + " SHA256 entries; selected checkpoint and archived P&R/numerical evidence agree.")
    print("Scope: archive verification only; no new C-sim, RTL simulation or P&R.")


if __name__ == "__main__":
    main()
