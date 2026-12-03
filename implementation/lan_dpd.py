"""Send Q12 I/Q to ZCU106 and evaluate its returned DPD I/Q on the PC."""
import argparse
import os
from pathlib import Path
import socket
import struct
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = ROOT / "implementation/vectors/IQ.BIN"
REFERENCE = ROOT / "implementation/vectors/EXPECT.BIN"
DATA = ROOT / "v1/opendpd_min"
PA = DATA / "save/DPA_200MHz/train_pa/PA_S_4574_M_DGRU_H_8_F_50_P_486_D_0.pt"
BLOCK = struct.Struct("<128H")
ERRORS = {1: "invalid request flag", 2: "DPD unavailable",
          3: "DPD timeout", 4: "DPD core error"}


def recv_exact(connection, size):
    result = bytearray()
    while len(result) < size:
        chunk = connection.recv(size - len(result))
        if not chunk:
            raise ConnectionError("Board closed the connection before returning a full block")
        result.extend(chunk)
    return result


def infer(connection, samples):
    output = bytearray()
    for index, offset in enumerate(range(0, len(samples), BLOCK.size)):
        connection.sendall(bytes([index % 40 == 0]) + samples[offset:offset + BLOCK.size])
        frame = recv_exact(connection, 1 + BLOCK.size)
        if frame[0]:
            raise RuntimeError(f"Block {index}: {ERRORS.get(frame[0], 'unknown status')}")
        if any(code > 0x7fff for code in BLOCK.unpack_from(frame, 1)):
            raise ValueError(f"Block {index}: output contains invalid Q12 codes")
        output.extend(frame[1:])
    return output


def write_iq(path, data):
    def real(code):
        return (code - 32768 if code & 0x4000 else code) / 4096
    with path.open("w", encoding="ascii") as stream:
        for i, q in struct.iter_unpack("<HH", data):
            stream.write(f"{real(i):.12f} {real(q):.12f}\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default="192.168.1.10")
    parser.add_argument("--port", type=int, default=6001)
    parser.add_argument("--input", type=Path, default=FIXTURE)
    parser.add_argument("--output-dir", type=Path, default=ROOT / "implementation/prj_lan_output")
    parser.add_argument("--timeout", type=float, default=5)
    parser.add_argument("--no-pa", action="store_true", help="Transfer only, for arbitrary I/Q files.")
    args = parser.parse_args()
    data = args.input.read_bytes()
    if not data or len(data) % BLOCK.size or any(w[0] > 0x7fff for w in struct.iter_unpack("<H", data)):
        parser.error("Input must contain complete 64-pair blocks of unsigned containers for signed 15-bit codes.")
    is_fixture = FIXTURE.is_file() and data == FIXTURE.read_bytes()
    if not args.no_pa and not is_fixture:
        parser.error("eval_pa.py uses the fixed DPA test target. Use --no-pa for other inputs.")
    if not args.no_pa and not PA.is_file():
        parser.error(f"PA checkpoint missing: {PA}")

    with socket.create_connection((args.host, args.port), timeout=args.timeout) as connection:
        output = infer(connection, data)

    out = args.output_dir.resolve()
    out.mkdir(parents=True, exist_ok=True)
    (out / "OUTPUT.BIN").write_bytes(output)
    text = out / "output_iq.txt"
    write_iq(text, output)
    print(f"Received {len(output)//4} I/Q pairs from {args.host}:{args.port}", flush=True)
    if is_fixture and REFERENCE.is_file():
        expected = REFERENCE.read_bytes()
        if len(expected) != len(output):
            raise ValueError("Reference and received output sizes differ.")
        differences = sum(a != b for a, b in zip(struct.iter_unpack("<H", output),
                                                   struct.iter_unpack("<H", expected)))
        print(f"C-sim comparison: {differences} differing words", flush=True)
    else:
        differences = 0
    if not args.no_pa:
        result = subprocess.run(
            [sys.executable, ROOT / "v1/tools/eval_pa.py", "--pa", PA, text],
            cwd=DATA, capture_output=True, encoding="utf-8", check=False,
            env={**os.environ, "PYTHONIOENCODING": "utf-8"},
        )
        (out / "pa_metrics.txt").write_text(result.stdout, encoding="utf-8")
        if result.returncode:
            raise RuntimeError(result.stderr)
        print(result.stdout, end="")
    return int(bool(differences))


if __name__ == "__main__":
    raise SystemExit(main())
