"""Convert the archived 15-bit I/Q hex fixture into little-endian LAN test files."""
from pathlib import Path
import struct

root = Path(__file__).resolve().parents[1]
destination = root / "vectors"
destination.mkdir(exist_ok=True)
for stem in ("iq", "expected"):
    words = [int(value, 16) for value in (root / f"v5.1/test/{stem}.hex").read_text().split()]
    if len(words) != 15360 or any(not 0 <= value <= 0x7fff for value in words):
        raise ValueError(f"Invalid Q12 fixture {stem}")
    (destination / {"iq": "IQ.BIN", "expected": "EXPECT.BIN"}[stem]).write_bytes(struct.pack(f"<{len(words)}H", *words))

