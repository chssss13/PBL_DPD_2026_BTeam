if {$argc < 2 || $argc > 3} {error "Pass the RTL directory, output directory, and optional FPGA part"}
set part xczu7ev-ffvc1156-2-e
if {$argc == 3} {set part [lindex $argv 2]}
set rtl [file normalize [lindex $argv 0]]
set out [file normalize [lindex $argv 1]]
if {[file exists $out]} {error "Choose a fresh output directory"}
file mkdir $out
cd $rtl
set_param general.maxThreads 4
read_verilog [glob *.v]
read_xdc ResGRU.xdc
synth_design -top ResGRU -part $part -mode out_of_context -directive AreaOptimized_high -max_dsp 220
report_utilization -file [file join $out utilization_synth.rpt]
write_checkpoint [file join $out synthesized.dcp]
opt_design
place_design
phys_opt_design
route_design
report_utilization -file [file join $out utilization.rpt]
report_utilization -hierarchical -file [file join $out utilization_hierarchical.rpt]
report_timing_summary -file [file join $out timing_summary.rpt]
report_route_status -file [file join $out route_status.rpt]
write_checkpoint [file join $out routed.dcp]
