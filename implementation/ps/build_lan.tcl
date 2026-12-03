set here [file normalize [file dirname [info script]]]
set root [file dirname $here]
set xsa $root/lan_build/zcu106_lan_dpd.xsa
if {![file exists $xsa]} {error "Vivado XSA was not found: $xsa"}
set ws $root/prj_vitis_lan
if {[file exists $ws]} {error "Choose a fresh Vitis workspace by moving $ws"}
setws $ws
app create -name dpd_lan -hw $xsa -proc psu_cortexa53_0 -os standalone -lang C -template {lwIP Echo Server}
set echo $ws/dpd_lan/src/echo.c
if {![file exists $echo]} {error "Vitis template source missing: $echo"}
file copy -force $here/dpd_lan_echo.c $echo
app build -name dpd_lan
