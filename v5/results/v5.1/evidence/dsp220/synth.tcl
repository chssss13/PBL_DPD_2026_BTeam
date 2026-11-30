set rtl [file normalize v4/result/v4.7/final_rtl]
set out [file normalize v5/prj_v51_dsp220]
cd $rtl
set_param general.maxThreads 4
read_verilog [glob *.v]
read_xdc ResGRU.xdc
synth_design -top ResGRU -part xczu7ev-ffvc1156-2-e -mode out_of_context -directive AreaOptimized_high -max_dsp 220
report_utilization -file [file join $out utilization_synth.rpt]
report_timing_summary -file [file join $out timing_synth.rpt]