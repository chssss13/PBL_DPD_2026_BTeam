"""Generate synthesizable core wiring from main v5.1's fixed-point fixture."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent
source = (ROOT / "v5.1/test/probe.v").read_text()
output = ROOT / "generated"
output.mkdir(exist_ok=True)
connection_body = re.search(r"ResGRU dut\((.*?)\);", source, re.S)[1]
connections = dict(re.findall(r"\.(\w+)\(([^()]+)\)", connection_body))
codes = []
body = []
pins = {}
for port, value in connections.items():
    match = re.fullmatch(r"(14|15)'d(\d+)", value)
    if match and not port.startswith("OUT_seq_") and not port.endswith("_q0"):
        width, number = map(int, match.groups())
        pins[port] = f"coeff[{len(codes)}][{width - 1}:0]"
        codes.append(number)
    else:
        pins[port] = value

for stem, width, address_width, count in [
    *[(f"b_{kind}_{layer}", 15, 3, 5)
      for kind in ("ir", "hr", "iz", "hz", "in", "hn") for layer in range(3)],
    ("gating_params", 14, 2, 3),
]:
    base = len(codes)
    if stem == "gating_params":
        values = [int(x, 16) for x in (ROOT / "v5.1/test/gate.hex").read_text().split()]
    else:
        pattern = rf"mem_{stem}\[(\d+)\]=15'd(\d+)"
        entries = sorted((int(i), int(v)) for i, v in re.findall(pattern, source))
        assert [i for i, _ in entries] == list(range(count)), stem
        values = [v for _, v in entries]
    assert len(values) == count, stem
    codes.extend(values)
    for channel in (0, 1):
        q, ce, address = (f"{stem}_{kind}{channel}" for kind in ("q", "ce", "address"))
        assert pins[q] == q
        body += [f"reg [{width-1}:0] {q} = 0;", f"wire {ce};",
                 f"wire [{address_width-1}:0] {address};",
                 f"always @(posedge clk) if ({ce})",
                 f"    {q} <= ({address} < {count}) ? coeff[{base} + int'({address})][{width-1}:0] : {width}'d0;"]
        pins[ce], pins[address] = ce, address

assert len(codes) == 441, len(codes)
(output / "coeff.hex").write_text("".join(f"{code:04x}\n" for code in codes))
for signal in ("ap_ready", "ap_done", *(
    f"{stem}_{kind}{channel}"
    for stem, kinds in (("IQ_seq", ("ce", "address")), ("OUT_seq", ("ce", "we", "address", "d")))
    for kind in kinds for channel in (0, 1)
)):
    pins[signal] = signal
body.append("ResGRU dut (\n    " + ",\n    ".join(f".{k}({v})" for k, v in pins.items()) + "\n);")
(output / "core_ports.svh").write_text("\n".join(body) + "\n")

