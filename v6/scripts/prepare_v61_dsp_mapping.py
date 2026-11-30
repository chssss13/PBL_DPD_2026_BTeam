"""Apply a DSP inference hint to the FEx multiplier on the routed critical path."""
import argparse
import shutil
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    source = Path(__file__).resolve().parents[2] / "v4/result/v4.7/final_rtl"
    multiplier = "ResGRU_mul_15s_15ns_30_1_1"
    filename = multiplier + ".v"
    original = (source / filename).read_bytes()
    declaration = f"module {multiplier}(".encode("ascii")
    if original.count(declaration) != 1:
        raise ValueError("Unexpected FEx multiplier declaration")
    consumer = (source / "ResGRU_Loop_LOOP_T_proc.v").read_bytes()
    if consumer.count(multiplier.encode("ascii") + b" #(") != 1:
        raise ValueError("Expected one FEx multiplier instance")

    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for path in source.glob(pattern):
            shutil.copy2(path, args.output)
    (args.output / filename).write_bytes(
        original.replace(declaration, b'(* use_dsp = "yes" *) ' + declaration)
    )


if __name__ == "__main__":
    main()
