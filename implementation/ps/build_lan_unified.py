"""Build the ZCU106 LAN application with the Vitis 2024.1 Unified CLI."""
import os
import shutil
from pathlib import Path

import vitis

root = Path(__file__).resolve().parents[1]
fast_fsbl = os.environ.get("DPD_LAN_FAST_FSBL") == "1"
workspace = root / ("prj_vitis_lan_fast" if fast_fsbl else "prj_vitis_lan_unified")
xsa = root / ("lan_build_v82_fast" if fast_fsbl else "lan_build") / "zcu106_lan_dpd.xsa"
if not xsa.is_file():
    raise SystemExit(f"Missing Vivado hardware platform: {xsa}")
if workspace.exists():
    raise SystemExit(f"Move the existing workspace before rebuilding: {workspace}")

client = vitis.create_client()
try:
    client.set_workspace(str(workspace))
    platform = client.create_platform_component(
        name="dpd_platform", hw_design=str(xsa), cpu="psu_cortexa53_0",
        os="standalone", domain_name="standalone_a53_0",
    )
    if not fast_fsbl:
        platform.get_domain(name="standalone_a53_0").set_lib("lwip220")
    platform.build()
    platform_file = next((workspace / "dpd_platform" / "export").rglob("*.xpfm"))
    if not fast_fsbl:
        app = client.create_app_component(
            name="dpd_lan", platform=str(platform_file),
            domain="standalone_a53_0", template="lwip_echo_server",
        )
        shutil.copyfile(root / "ps" / "dpd_lan_echo.c", workspace / "dpd_lan/src/echo.c")
        app.build()
        shutil.copyfile(workspace / "dpd_lan/build/dpd_lan.elf", xsa.parent / "dpd_lan.elf")
    shutil.copyfile(next(platform_file.parent.rglob("fsbl.elf")), xsa.parent / "fsbl.elf")
finally:
    vitis.dispose()
