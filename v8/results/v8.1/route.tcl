if {$argc < 1 || $argc > 2 || ($argc == 2 && [lindex $argv 1] ne "area")} {
    error "Usage: vivado -mode batch -source route.tcl -tclargs output_directory ?area?"
}
set area [expr {$argc == 2}]
set here [file dirname [file normalize [info script]]]
set rtl [file normalize $here/../../../implementation/v5.1/rtl]
set out [file normalize [lindex $argv 0]]
file mkdir $out
cd $rtl
set_param general.maxThreads 4
read_verilog [glob *.v]
if {$area} {
    synth_design -top ResGRU -part xczu7ev-ffvc1156-2-e -mode out_of_context -directive AreaOptimized_high
    source $here/core14.xdc
    opt_design
    place_design
    phys_opt_design
    route_design
} else {
    read_xdc $here/core14.xdc
    synth_design -top ResGRU -part xczu7ev-ffvc1156-2-e -mode out_of_context -directive PerformanceOptimized
    opt_design
    place_design -directive Explore
    phys_opt_design -directive AggressiveExplore
    route_design -directive Explore
    phys_opt_design -directive AggressiveExplore
}
report_clocks -file $out/clocks.rpt
report_timing_summary -file $out/timing_summary.rpt
report_timing -max_paths 20 -file $out/setup_paths.rpt
report_utilization -file $out/utilization.rpt
report_route_status -file $out/route_status.rpt
write_checkpoint -force $out/routed.dcp
