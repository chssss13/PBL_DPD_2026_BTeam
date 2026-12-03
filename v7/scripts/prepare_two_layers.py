"""Prepare the fixed-point v7 two-layer ResGRU experiment."""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RUN = ROOT / "v7/prj_two_layers"


def main():
    subprocess.run(
        [sys.executable, ROOT / "v6/scripts/prepare_v62_fex_pipeline.py", RUN],
        check=True,
    )
    config = RUN / "src/config.h"
    source = config.read_bytes()
    if source.count(b"#define NUM_LAYERS 3") != 1:
        raise ValueError("Expected a three-layer baseline")
    config.write_bytes(source.replace(b"#define NUM_LAYERS 3", b"#define NUM_LAYERS 2"))
    subprocess.run(
        [sys.executable, ROOT / "v5/scripts/export_shared_weights.py",
         ROOT / "v5/results/v5.1/weights/dpd.pt", RUN / "golden"],
        check=True,
    )


if __name__ == "__main__":
    main()
