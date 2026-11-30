"""Generate a packed FEx ROM HLS candidate with a one-cycle tanh."""
import argparse
import shutil
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("table", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    words = [int(word, 16) for word in args.table.read_text().split()]
    if len(words) != 16384 or any(not 0 <= word < 2**45 for word in words):
        raise ValueError("Expected 16,384 packed 45-bit FEx entries")
    root = Path(__file__).resolve().parents[2]
    destination = args.output / "src"
    shutil.copytree(root / "v4/result/v4.2/fullrom_fc21/src", destination)

    rom = destination / "fex_packed_table.h"
    rom.write_text(
        "static const unsigned long long fex_packed_table[16384] = {\n"
        + "".join(f"    0x{word:012x}ULL,\n" for word in words)
        + "};\n", encoding="ascii"
    )
    path = destination / "linear_layer.h"
    code = path.read_text()
    first = code.index("#pragma HLS BIND_STORAGE variable=fex_inverse_rom")
    last = code.index("    sin_theta =", first)
    code = '#include "fex_packed_table.h"\n' + code[:first] + """
#pragma HLS BIND_STORAGE variable=fex_packed_table type=rom_1p impl=bram latency=1
    ap_uint<14> raw = amp2.range(13,0);
    ap_uint<45> packed = fex_packed_table[raw];
    inverse_t inv_sqrt;
    inv_sqrt.range(15,0) = packed.range(14,0);
    amp.range(14,0) = packed.range(29,15);
    amp3.range(14,0) = packed.range(44,30);
""" + code[last:]
    path.write_text(code)

    path = destination / "activations.h"
    code = path.read_text(encoding="utf-8")
    start = code.index("void tanh_comb(")
    latency = "#pragma HLS LATENCY min=0 max=0"
    index = code.index(latency, start)
    path.write_text(code[:index] + code[index:].replace(
        latency, "#pragma HLS LATENCY min=1 max=1", 1
    ), encoding="utf-8")


if __name__ == "__main__":
    main()
