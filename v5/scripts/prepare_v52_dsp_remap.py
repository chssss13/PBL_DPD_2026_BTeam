"""Prefer DSP inference for the largest LUT-only simple multipliers in v5.2."""
import argparse
from pathlib import Path
import re
import shutil


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    families = {
        "mul_15s_15ns_30_1_1": (785,),
        "mul_15s_29s_29_1_1": (761, 769, 727, 752, 768, 764, 766, 763, 737, 747),
    }
    consumer = "ResGRU_Loop_LOOP_T_proc.v"
    rtl = (args.source / consumer).read_text(encoding="ascii")
    generated = {}
    for family, instances in families.items():
        module = f"ResGRU_{family}"
        preferred = module + "_preferred_dsp"
        source = (args.source / f"{module}.v").read_text(encoding="ascii")
        declaration = f"module {module}("
        if source.count(declaration) != 1 or "use_dsp" in source:
            raise ValueError(f"Unexpected multiplier declaration: {module}")
        generated[f"{preferred}.v"] = source.replace(
            declaration, f'(* use_dsp = "yes" *) module {preferred}('
        )
        for number in instances:
            instance = f"{family}_U{number}"
            pattern = rf"\b{module}(\s*#\([^;]*?\)\s*{instance}\s*\()"
            rtl, count = re.subn(pattern, preferred + r"\1", rtl)
            if count != 1:
                raise ValueError(f"Expected one instance of {instance}")
    generated[consumer] = rtl
    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for path in args.source.glob(pattern):
            shutil.copy2(path, args.output)
    for name, source in generated.items():
        (args.output / name).write_bytes(source.encode("ascii"))


if __name__ == "__main__":
    main()
