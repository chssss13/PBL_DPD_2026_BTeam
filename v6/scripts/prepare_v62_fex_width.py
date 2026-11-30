"""Narrow the nonnegative squared amplitude operand of U785."""
import argparse
from pathlib import Path
import shutil


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    source = Path(__file__).resolve().parents[2] / "v4/result/v4.7/final_rtl"
    filename = "ResGRU_mul_15s_15ns_30_1_1.v"
    module = filename.removesuffix(".v")
    consumer = (source / "ResGRU_Loop_LOOP_T_proc.v").read_bytes()
    if consumer.count(module.encode() + b" #(") != 1 or b".din0(mul_ln69_fu_17599_p0)" not in consumer:
        raise ValueError("Expected the dedicated U785 amplitude multiplier")
    original = (source / filename).read_bytes()
    expression = b"$signed(din0) * $signed({1'b0, din1})"
    if original.count(expression) != 1:
        raise ValueError("Unexpected original multiplication")
    replacement = b"$unsigned(din0[13:0]) * $unsigned(din1)"
    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for path in source.glob(pattern):
            shutil.copy2(path, args.output)
    (args.output / filename).write_bytes(original.replace(expression, replacement))


if __name__ == "__main__":
    main()
