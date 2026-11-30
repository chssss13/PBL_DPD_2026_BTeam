"""Narrow only the shared U651 coefficient operand in the packed-ROM RTL."""
import argparse
import re
import shutil
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    filename = "ResGRU_Loop_LOOP_T_proc.v"
    rtl = (args.source / filename).read_text(encoding="ascii")
    if ".DataWidth( 45 )" not in rtl or not any(args.source.glob("*inverse*.dat")):
        raise ValueError("Expected the packed FEx ROM candidate")
    wait_for_instance = (
        r"(ResGRU_mul_15s_29s_29_1_1 #\([^;]*?\.din1_WIDTH\( )29"
        r"( \),\s*\.dout_WIDTH\( 29 \)\)\s*mul_15s_29s_29_1_1_U651\("
        r"\s*\.din0\(grp_fu_5988_p0\),\s*\.din1\(grp_fu_5988_p1)\)"
    )
    rtl, count = re.subn(wait_for_instance, r"\g<1>14\g<2>[13:0])", rtl)
    if count != 1:
        raise ValueError("Unexpected U651 port wiring")
    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for file in args.source.glob(pattern):
            shutil.copy2(file, args.output)
    (args.output / filename).write_bytes(rtl.encode("ascii"))


if __name__ == "__main__":
    main()
