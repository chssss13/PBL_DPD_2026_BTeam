set_param general.maxThreads 8
open_checkpoint ../project.runs/impl_1/bd_0_wrapper_physopt.dcp
proc check_clock {expected} {
  set clocks [get_clocks -of_objects [get_ports ap_clk]]
  if {[llength $clocks] != 1 || abs([get_property PERIOD $clocks] - $expected) > 0.001} {error "unexpected ap_clk period"}
}
proc report_period {tag} {
  report_timing_summary -file timing_$tag.rpt
  foreach delay {max min} {
    set path [get_timing_paths -delay_type $delay -max_paths 1]
    puts "$tag $delay slack: [get_property SLACK $path]"
  }
}
check_clock 15.0
create_clock -name ap_clk -period 14.600 -waveform {0.000 7.300} [get_ports ap_clk]
check_clock 14.6
route_design -directive NoTimingRelaxation
write_checkpoint routed_14p6.dcp
report_route_status -file route_status.rpt
report_utilization -file utilization.rpt
report_period 14p6
create_clock -name ap_clk -period 15.000 -waveform {0.000 7.500} [get_ports ap_clk]
check_clock 15.0
report_period 15
