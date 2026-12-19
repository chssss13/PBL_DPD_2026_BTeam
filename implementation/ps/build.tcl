set root [file normalize [file dirname [info script]]/..]
if {$argc < 1 || $argc > 2 || ($argc == 2 && [lindex $argv 1] ne "fast")} {
    error "Pass the prepared v8.2 RTL directory and optionally fast"
}
set rtl [file normalize [lindex $argv 0]]
set fast [expr {$argc == 2}]
set out [file join $root [expr {$fast ? "lan_build_v82_fast" : "lan_build_v82"}]]
set frequency [expr {$fast ? 68.182 : 50.000}]
file mkdir $out
cd $out
set_param general.maxThreads 4
create_project -force zcu106_lan $out/project -part xczu7ev-ffvc1156-2-e
set boards [get_board_parts -quiet xilinx.com:zcu106:part0:*]
if {[llength $boards] == 0} {error "ZCU106 board files missing"}
set_property board_part [lindex [lsort -dictionary $boards] end] [current_project]
foreach f [concat [glob $rtl/*.dat] [glob $root/generated/*]] {file copy -force $f .}
add_files [concat [glob $rtl/*.v] [glob $out/*.dat] [glob $out/*.hex] [glob $out/*.svh]]
set custom $out/dpd_axi.v
set fp [open $root/ps/dpd_axi.sv r]; set body [read $fp]; close $fp
set fp [open $out/core_ports.svh r]; set ports [read $fp]; close $fp
# Module Reference uses a Verilog top. Inline the generated connections,
# replacing its SystemVerilog-only cast with a zero-extended address.
set ports [regsub -all {int'\((\w+)\)} $ports {{29'b0,\1}}]
set fp [open $custom w]; puts $fp [string map [list {`include "core_ports.svh"} $ports] $body]; close $fp
add_files $custom
update_compile_order -fileset sources_1
create_bd_design design_1
create_bd_cell -type ip -vlnv xilinx.com:ip:zynq_ultra_ps_e:* ps
apply_bd_automation -rule xilinx.com:bd_rule:zynq_ultra_ps_e -config {apply_board_preset "1"} [get_bd_cells ps]
set_property -dict [list CONFIG.PSU__USE__M_AXI_GP0 {1} CONFIG.PSU__USE__M_AXI_GP1 {0} CONFIG.PSU__CRL_APB__PL0_REF_CTRL__FREQMHZ $frequency] [get_bd_cells ps]
create_bd_cell -type module -reference dpd_axi dpd
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_HPM0_FPD" Clk_master "/ps/pl_clk0" Clk_slave "/ps/pl_clk0" Clk_xbar "/ps/pl_clk0"} [get_bd_intf_pins dpd/s_axi]
assign_bd_address
set segments [get_bd_addr_segs -of_objects [get_bd_addr_spaces ps/Data] -filter {NAME =~ "*dpd*"}]
if {[llength $segments]!=1} {error "Expected one DPD AXI address segment: $segments"}
set_property offset 0xA0000000 $segments
validate_bd_design
save_bd_design
set bd [get_files design_1.bd]
set wrapper [make_wrapper -files $bd -top]
add_files -norecurse $wrapper
set_property top design_1_wrapper [current_fileset]
generate_target all $bd
if {$fast} {
    set_property STEPS.SYNTH_DESIGN.ARGS.DIRECTIVE PerformanceOptimized [get_runs synth_1]
    set_property STRATEGY "Performance_ExplorePostRoutePhysOpt" [get_runs impl_1]
}
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {error "Implementation failed: [get_property STATUS [get_runs impl_1]]"}
open_run impl_1
report_timing_summary -file $out/timing_summary.rpt
report_clocks -file $out/clocks.rpt
report_utilization -file $out/utilization.rpt
foreach type {max min} {
 set path [get_timing_paths -delay_type $type -max_paths 1]
 if {[llength $path]!=1 || [get_property SLACK $path]<0} {error "Timing failed ($type)"}
}
file copy -force [get_property DIRECTORY [get_runs impl_1]]/design_1_wrapper.bit $out/zcu106_lan_dpd.bit
write_hw_platform -fixed -include_bit -force -file $out/zcu106_lan_dpd.xsa
