"""Replace gate-input-only multipliers with runtime-loaded APoT operators."""
import argparse
import json
import re
import shutil
from itertools import product
from pathlib import Path

SHIFTS = (3, 5, 7, 9, 10, 11, 12)
GATE = re.compile(r"W_i[rz]_[012]_\d_\d$")
LOOP = "ResGRU_Loop_LOOP_T_proc.v"
MODULE = "ResGRU_mul_gate_apot"


def find_slots(loop, top, producer):
    assignments = {}
    for dst, src in re.findall(r"\b(\w+) (?:<=|=) (\w+);", loop):
        assignments.setdefault(dst, set()).add(src)
    returns = dict(re.findall(r"\b(ap_return_\d+)\s*=\s*(\w+);", producer))
    weights = dict(re.findall(r"\b(\w+)\s*=\s*\$signed\((W_\w+)\);", producer))
    fifo_inputs = {output: source for source, output in re.findall(
        r"\.din\(Block_entry_split_proc_U0_(\w+)\),\s*\.dout\((\w+)\)", top)}
    ports = dict(re.findall(r"\.(p_read\w*)\((\w+)\)", top))

    def sources(net, visited=frozenset()):
        if net in visited:
            raise ValueError(f"Cycle while tracing {net}")
        if net in ports:
            return {weights.get(returns.get(fifo_inputs.get(ports[net])), net)}
        if net not in assignments:
            return {net}
        return set().union(*(sources(src, visited | {net}) for src in assignments[net]))

    pure, mixed = {}, {}
    for instance, operand in re.findall(
        r"(mul_15s_29s_29_1_1_U\d+)\(\s*\.din0\(\w+\),\s*\.din1\((\w+)\)", loop
    ):
        operands = sources(operand)
        selected = {name for name in operands if GATE.fullmatch(name)}
        if selected:
            (pure if selected == operands else mixed)[instance] = sorted(selected)
    packed = {name for names in pure.values() for name in names}
    numeric = {name for names in mixed.values() for name in names}
    if (len(pure), len(mixed), len(packed | numeric)) != (48, 62, 150) or packed & numeric:
        raise ValueError("Unexpected gate input mapping or incompatible shared port")
    return pure, mixed


def operator():
    minimum = min(SHIFTS)
    cases = "\n".join(f"      3'd{i}: shifted = value <<< {shift - minimum};"
                      for i, shift in enumerate(SHIFTS, 1))
    return f"""module {MODULE} #(parameter ID=1, NUM_STAGE=1,
    din0_WIDTH=15, din1_WIDTH=29, dout_WIDTH=29)
   (input [din0_WIDTH-1:0] din0, input [din1_WIDTH-1:0] din1,
    output [dout_WIDTH-1:0] dout);
localparam SUM_WIDTH = dout_WIDTH - {minimum};
wire signed [SUM_WIDTH-1:0] extended = $signed(din0);

function signed [SUM_WIDTH-1:0] select_term;
  input [3:0] code;
  input signed [SUM_WIDTH-1:0] value;
  reg signed [SUM_WIDTH-1:0] shifted;
  begin
    case (code[2:0])
{cases}
      default: shifted = 0;
    endcase
    select_term = code[3] ? -shifted : shifted;
  end
endfunction

(* use_dsp = "no" *) wire signed [SUM_WIDTH-1:0] sum =
    select_term(din1[3:0], extended) + select_term(din1[7:4], extended);
assign dout = {{sum, {{{minimum}{{1'b0}}}}}};
endmodule
"""


def codebook():
    terms = [0, *(sign * (1 << bit) for bit in SHIFTS for sign in (1, -1))]
    choices = {}
    for a, b in product(terms, repeat=2):
        value = a + b
        if -8192 <= value <= 8191:
            pair = (a, b)
            if value not in choices or pair.count(0) > choices[value].count(0):
                choices[value] = pair
    return choices


def packed_code(pair):
    def encode(term):
        return 0 if term == 0 else SHIFTS.index(abs(term).bit_length() - 1) + 1 + 8 * (term < 0)
    return encode(pair[0]) | (encode(pair[1]) << 4)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    loop = (args.source / LOOP).read_text(encoding="ascii")
    pure, mixed = find_slots(loop, (args.source / "ResGRU.v").read_text(),
                             (args.source / "ResGRU_Block_entry_split_proc.v").read_text())
    for instance in pure:
        pattern = rf"\bResGRU_mul_15s_29s_29_1_1(\s*#\([^;]*?\)\s*{instance}\s*\()"
        loop, count = re.subn(pattern, MODULE + r"\1", loop)
        if count != 1:
            raise ValueError(f"Unexpected RTL instance {instance}")
    rtl = args.output / "rtl"
    rtl.mkdir(parents=True)
    for path in args.source.iterdir():
        if path.suffix in (".v", ".dat", ".xdc"):
            shutil.copy2(path, rtl)
    (rtl / LOOP).write_bytes(loop.encode("ascii"))
    (rtl / f"{MODULE}.v").write_bytes(operator().encode("ascii"))
    (args.output / "mapping.json").write_text(json.dumps(
        {"shift_codes": SHIFTS, "packed_slots": pure, "numeric_slots": mixed}, indent=2))
    print(f"APoT RTL: {len(pure)} shift/add instances, {len(mixed)} shared multiply instances")


if __name__ == "__main__":
    main()
