"""Parallelize rounding and saturation at the five reset gate inputs."""
import argparse
import re
import shutil
from pathlib import Path


LANES = (
    ("73591", "73390", "73419"),
    ("74083", "73882", "73911"),
    ("74575", "74374", "74403"),
    ("75067", "74866", "74895"),
    ("75559", "75358", "75387"),
)
FUNCTION = """
function [14:0] v62_round_sat;
    input [19:0] value;
    input increment;
    reg carry;
    reg above;
    reg below;
    reg [14:0] rounded;
    begin
        carry = increment & (&value[16:3]);
        above = !value[19] & ((|value[18:17]) | carry);
        below = value[19] & (!value[18] | (!value[17] & !carry));
        rounded = value[17:3] + increment;
        v62_round_sat = above ? 15'h3fff : below ? 15'h4000 : rounded;
    end
endfunction
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    source = Path(__file__).resolve().parents[2] / "v4/result/v4.7/final_rtl"
    filename = "ResGRU_Loop_LOOP_T_proc.v"
    original = (source / filename).read_text(encoding="ascii")
    assignments = dict(re.findall(r"^assign (\w+) = (.*);$", original, re.M))
    declarations = dict(
        (name, width) for width, name in re.findall(
            r"^wire\s+(?:signed\s+)?(\[\d+:\d+\])?\s*(\w+)\s*;", original, re.M
        )
    )
    modified = original
    tests = []
    for lane, (result_id, sum_id, round_id) in enumerate(LANES):
        result = f"select_ln280_{23 + 4 * lane}_fu_{result_id}_p3"
        value = f"add_ln280_{22 + 4 * lane}_fu_{sum_id}_p2"
        increment = f"zext_ln280_{5 + lane}_fu_{round_id}_p1"
        assert declarations[value] == "[19:0]"
        old = f"assign {result} = {assignments[result]};"
        new = f"assign {result} = v62_round_sat({value}, {increment}[0]);"
        assert modified.count(old) == 1
        modified = modified.replace(old, new)

        cone = {value: "value", increment: "increment"}
        lines = []

        def emit(name):
            if name not in cone:
                expression = re.sub(
                    r"\b[a-zA-Z_]\w*\b",
                    lambda match: emit(match[0]) if match[0] in assignments else match[0],
                    assignments[name],
                )
                cone[name] = name
                lines.append(f"wire {declarations[name]} {name} = {expression};")
            return cone[name]

        emit(result)
        tests.extend((f"if (1) begin : lane_{lane}", *lines, f"assign expected[{lane}] = {result};", "end"))

    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for path in source.glob(pattern):
            shutil.copy2(path, args.output)
    assert modified.count("endmodule") == 1
    (args.output / filename).write_bytes(modified.replace("endmodule", FUNCTION + "\nendmodule").encode("ascii"))
    bench = "\n".join((
        "module round_sat_tb;",
        "reg [19:0] value;",
        "reg increment;",
        "wire [14:0] expected [0:4];",
        FUNCTION,
        *tests,
        "initial begin",
        "  for (integer i = 0; i < 2097152; i = i + 1) begin",
        "    {value, increment} = i[20:0];",
        "    #1;",
        "    for (integer lane = 0; lane < 5; lane = lane + 1)",
        "      if (expected[lane] !== v62_round_sat(value, increment))",
        '        $fatal(1, "Mismatch lane=%0d value=%h increment=%b", lane, value, increment);',
        "  end",
        '  $display("PASS: all 2097152 input combinations across five lanes");',
        "  $finish;",
        "end",
        "endmodule",
    ))
    (args.output.parent / "round_sat_tb.sv").write_text(bench, encoding="ascii")


if __name__ == "__main__":
    main()
