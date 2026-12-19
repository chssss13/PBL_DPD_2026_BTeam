set rtl [file normalize [lindex $argv 0]]
set out [file normalize [lindex $argv 1]]
cd $rtl
set_param general.maxThreads 4
read_verilog [glob *.v]
read_xdc ResGRU.xdc
synth_design -top ResGRU -part xczu7ev-ffvc1156-2-e -mode out_of_context -directive AreaOptimized_high
opt_design
place_design
route_design
report_utilization -hierarchical -file $out/utilization_hierarchical.rpt
report_utilization -file $out/utilization.rpt
report_timing_summary -file $out/timing_summary.rpt
report_route_status -file $out/route_status.rpt
set consumer [get_cells -hier -filter {NAME =~ "*/Loop_LOOP_T_proc_U0" || NAME == "Loop_LOOP_T_proc_U0"}]
if {[llength $consumer] != 1} {error "Expected one consumer hierarchy: $consumer"}
set prefix [get_property NAME $consumer]
set f [open $out/consumer_ff.tsv w]
puts $f "primitive\tcount"
foreach ref {FDRE FDSE FDCE FDPE} {
    set cells [get_cells -hier -filter "NAME =~ \"$prefix/*\" && REF_NAME == $ref"]
    puts $f "$ref\t[llength $cells]"
}
close $f
write_checkpoint -force $out/routed.dcp
