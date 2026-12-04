"""Build a packed FEx ROM candidate and emit its reference table generator."""
import argparse
from pathlib import Path
import re
import shutil


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    source = Path(__file__).resolve().parents[3] / "implementation/v5.1/rtl"
    consumer = "ResGRU_Loop_LOOP_T_proc.v"
    rom = "ResGRU_Loop_LOOP_T_proc_fex_inverse_rom_ROM_1P_BRAM_1R"
    rtl = (source / consumer).read_text(encoding="ascii")
    amp = "amp_fu_13489_p3"
    cube = "select_ln70_3_fu_13719_p3"
    inverse = "fex_inverse_rom_q0"
    power = "amp2_reg_84729"
    # The ROM address is the low 14 bits of the nonnegative, saturated I² + Q².
    expressions = dict(re.findall(r"^assign (\w+) = (.*);$", rtl, re.M))
    expressions["mul_ln69_fu_13271_p2"] = f"$signed({power}) * $signed({{1'b0, {inverse}}})"
    expressions["mul_ln70_fu_13501_p2"] = f"$signed({amp}) * $signed({power})"
    declarations = {
        name: decl for decl, name in re.findall(
            r"^(wire\s+(?:signed\s+)?(?:\[\d+:\d+\])?)\s+(\w+)\s*;", rtl, re.M
        )
        if name in expressions
    }
    emitted = {power, inverse}
    reference = []

    def emit(name):
        if name in emitted:
            return
        expression = expressions[name]
        for dependency in re.findall(r"\b[a-zA-Z_]\w*\b", expression):
            if dependency in expressions:
                emit(dependency)
        reference.append(f"{declarations[name]} {name} = {expression};")
        emitted.add(name)

    emit(amp)
    emit(cube)
    args.output.mkdir(parents=True)
    for pattern in ("*.v", "*.dat", "*.xdc"):
        for path in source.glob(pattern):
            shutil.copy2(path, args.output)
    for name, field in ((amp, "[29:15]"), (cube, "[44:30]")):
        pattern = rf"^assign {name} = .*;$"
        rtl, count = re.subn(pattern, f"assign {name} = fex_features{field};", rtl, flags=re.M)
        if count != 1:
            raise ValueError(f"Unexpected assignment for {name}")
    old_connection = f".q0({inverse})"
    if rtl.count(old_connection) != 1 or rtl.count(".DataWidth( 15 )") != 1:
        raise ValueError("Unexpected FEx ROM wiring")
    rtl = rtl.replace(".DataWidth( 15 )", ".DataWidth( 45 )").replace(old_connection, ".q0(fex_features)")
    rtl = rtl.replace(f"wire   [14:0] {inverse};",
                      f"wire [44:0] fex_features;\nwire [14:0] {inverse} = fex_features[14:0];")
    (args.output / consumer).write_bytes(rtl.encode("ascii"))
    bench = "\n".join((
        "module fex_table;",
        f"reg [14:0] {power}, {inverse};",
        "reg [14:0] original_rom [0:16383];",
        "integer output_file;",
        *reference,
        "initial begin",
        f'  $readmemh("rtl/{rom}.dat", original_rom);',
        '  output_file = $fopen("fex_packed.dat", "w");',
        '  if (!output_file) $fatal(1, "Cannot write ROM table");',
        "  for (integer p = 0; p < 16384; p = p + 1) begin",
        f"    {power} = p[14:0];",
        f"    {inverse} = original_rom[p];",
        "    #1;",
        f'    if (^{amp} === 1\'bx || ^{cube} === 1\'bx) $fatal(1, "Undefined output");',
        f'    $fdisplay(output_file, "%012h", {{{cube}, {amp}, {inverse}}});',
        "  end",
        "  $fclose(output_file);",
        '  $display("Generated 16384 packed entries from original RTL");',
        "  $finish;",
        "end",
        "endmodule",
    ))
    (args.output.parent / "fex_table.sv").write_text(bench, encoding="ascii")


if __name__ == "__main__":
    main()
