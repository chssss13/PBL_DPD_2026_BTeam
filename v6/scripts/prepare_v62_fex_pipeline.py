"""Generate a lookahead FEx pipeline from the archived fixed-point HLS model."""
import argparse
from pathlib import Path
import shutil


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    source = root / "v4/result/v4.2/fullrom_fc21/src"
    shutil.copytree(source, args.output / "src")
    path = args.output / "src/multi_gru.cpp"
    code = path.read_text()
    old = "        FEx : FExLayer<data_t>(IQ_seq[t][0],IQ_seq[t][1],x_w_fex);"
    loop = "    LOOP_T: for (int t = 0; t < TIME_STEP; t++) {"
    if code.count(old) != 1 or code.count(loop) != 1:
        raise ValueError("Unexpected FEx loop")
    code = code.replace(old, "").replace(loop, """+    // Prime sample zero. Each loop iteration consumes the previous FEx result.
    #pragma HLS ARRAY_PARTITION variable=x_w_fex complete
    FEX_PRIME: FExLayer<data_t>(IQ_seq[0][0], IQ_seq[0][1], x_w_fex);

""" + loop)
    tail = "            OUT_seq[t][o] = acc + b_out[o];\n        }"
    if code.count(tail) != 1:
        raise ValueError("Unexpected loop output")
    path.write_text(code.replace(tail, tail + """

        if (t + 1 < TIME_STEP) {
            FEX_NEXT: FExLayer<data_t>(IQ_seq[t + 1][0], IQ_seq[t + 1][1], x_w_fex);
        }"""))


if __name__ == "__main__":
    main()
