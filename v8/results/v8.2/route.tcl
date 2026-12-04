if {$argc != 2} {error "Pass the prepared RTL directory and output directory"}
set rtl [file normalize [lindex $argv 0]]
set out [file normalize [lindex $argv 1]]
set here [file dirname [file normalize [info script]]]
file mkdir $out
cd $rtl
set_param general.maxThreads 6
read_verilog [glob *.v]
read_xdc $here/core12.xdc
synth_design -top ResGRU -part xczu7ev-ffvc1156-2-e -mode out_of_context -directive PerformanceOptimized
opt_design
place_design -directive Explore
phys_opt_design -directive AggressiveExplore
route_design -directive Explore
phys_opt_design -directive AggressiveExplore
report_clocks -file $out/clocks.rpt
report_timing_summary -file $out/timing_summary.rpt
report_timing -max_paths 50 -file $out/setup_paths.rpt
report_utilization -file $out/utilization.rpt
report_route_status -file $out/route_status.rpt
write_checkpoint -force $out/routed.dcp
