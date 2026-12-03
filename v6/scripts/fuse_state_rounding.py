"""Fuse the state update and rounding into the DSP inference expression."""
import argparse
import re
import shutil
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--state-count", type=int, choices=(10, 15), default=15)
    args = parser.parse_args()
    consumer = "ResGRU_Loop_LOOP_T_proc.v"
    operator = "ResGRU_am_submul_15s_15s_12ns_28_1_1.v"
    rtl = (args.source / consumer).read_text(encoding="ascii")
    dsp = (args.source / operator).read_text(encoding="ascii")
    rtl, sums = re.subn(
        r"^(assign add_ln296(?:_\d+)?_fu_\d+_p2 = )\((trunc_ln296_\w+) \+ shl_ln(?:296|1)_\w+\);$",
        r"\1\2;", rtl, flags=re.M,
    )
    rtl, rounds = re.subn(
        r"^(assign h_rounded(?:_\d+)?_fu_\d+_p2 = )\((trunc_ln296_\w+) \+ zext_ln296_\w+\);$",
        r"\1\2;", rtl, flags=re.M,
    )
    if (sums, rounds) != (args.state_count, args.state_count) or dsp.count("assign dout = m;") != 1:
        raise ValueError("Unexpected state update wiring")
    dsp = dsp.replace("assign dout = m;", """// Scale n to the product's fractional precision and add half an output LSB.
wire signed [47:0] aligned_n = $signed({in1, 1'b1, 11'b0});
(* use_dsp = "yes" *) wire signed [47:0] updated = m + aligned_n;
assign dout = updated[27:0];""")
    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for path in args.source.glob(pattern):
            shutil.copy2(path, args.output)
    for filename, content in ((consumer, rtl), (operator, dsp)):
        (args.output / filename).write_bytes(content.encode("ascii"))


if __name__ == "__main__":
    main()
