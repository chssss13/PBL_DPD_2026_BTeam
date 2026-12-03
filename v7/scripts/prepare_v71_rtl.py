"""Apply the v4.7 forwarding and FIFO changes to a two-layer HLS export."""
import argparse
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOOP = "ResGRU_Loop_LOOP_T_proc.v"
ENTRY = "ResGRU_Block_entry_split_proc.v"


def forward_weights(rtl):
    top = (rtl / "ResGRU.v").read_text()
    entry = (rtl / ENTRY).read_text()
    path = rtl / LOOP
    loop = path.read_text()
    aliases = dict(re.findall(r"\b(\w+)\s*=\s*\$signed\((W_\w+)\);", entry))
    returns = {
        port: aliases.get(value, value)
        for port, value in re.findall(r"\b(ap_return_\d+)\s*=\s*(\w+);", entry)
        if not value.endswith("_preg")
    }
    sources = {
        output: returns.get(source)
        for source, output in re.findall(
            r"\.if_din\(Block_entry_split_proc_U0_(\w+)\),[^;]*?\.if_dout\((\w+)\)", top
        )
    }
    wanted = re.compile(r"W_(?:i[rzn]_0|[ih][rzn]_1)_\d_\d$")
    ports = {
        sources[output]: port
        for port, output in re.findall(r"\.(p_read\w*)\((\w+)\)", top)
        if sources.get(output) and wanted.fullmatch(sources[output])
    }
    if len(ports) != 225:
        raise ValueError(f"Expected 225 weight ports, found {len(ports)}")

    history = {}
    for weight, port in ports.items():
        captures = re.findall(rf"\b(\w+_reg_\d+) <= {port};", loop)
        if len(captures) > 1:
            raise ValueError(f"Multiple captures for {weight}")
        if not captures:
            history[weight] = {"port": port, "changes": 0}
            continue
        capture = captures[0]
        layer = weight.split("_")[2]
        operand = capture + r"(?:_pp0_iter\d+_reg)" + ("?" if layer == "0" else "")
        replacement = port if layer == "0" else capture
        pattern = rf"(?m)^(\s*(?:\.\w+\(|grp_\w+ = )){operand}(?=[;)])"
        loop, count = re.subn(pattern, lambda m: m[1] + replacement, loop)
        history[weight] = {"port": port, "first_capture": capture, "changes": count}
    path.write_text(loop)
    return history


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    rtl = args.output / "rtl"
    rtl.mkdir(parents=True)
    for file in args.source.iterdir():
        if file.suffix in (".v", ".dat", ".xdc"):
            shutil.copy2(file, rtl)
    shutil.copy2(ROOT / "v4/result/v4.7/final_rtl/ResGRU.xdc", rtl)
    top = (rtl / "ResGRU.v").read_text()
    entry = (rtl / ENTRY).read_text()
    count = len(re.findall(r"(?m)^ResGRU_fifo_w\d+_d2_S\b", top))
    entry_count = len(re.findall(r"(?m)^reg\s+(?:\[[^\]]+\]\s+)?ap_return_\d+_preg;", entry))
    if not count or not entry_count:
        raise ValueError("Expected scalar dataflow channels and entry output holding registers")
    base = ROOT / "v4/result/v4.2/fifo_rtl"
    for file, name, old, new in (
        (base / "fifo_control_base.py", "fifo_control_base.py", 566, count),
        (base / "rtl_transform.py", "depth_one_base.py", 566, count),
        (ROOT / "v3/scripts/fifo_entry_fusion.py", "fifo_entry_fusion.py", 598, entry_count),
    ):
        (args.output / name).write_text(file.read_text().replace(str(old), str(new)))
    sys.path.insert(0, str(args.output.resolve()))
    from fifo_entry_fusion import transform

    forwarding = forward_weights(rtl)
    transform(rtl, args.output / "fifo_audit.json")
    (args.output / "forwarding_audit.json").write_text(json.dumps(forwarding, indent=2))
    print(f"Changed operands on {sum(info['changes'] > 0 for info in forwarding.values())} of 225 targeted weight paths")


if __name__ == "__main__":
    main()
