set root [file normalize [file join [file dirname [info script]] ../..]]
if {![info exists ::env(V62_FEX_RUN)]} {error "Set V62_FEX_RUN to the prepared run directory"}
set run [file normalize $::env(V62_FEX_RUN)]
set fixture [file join $root v4 result v4.1]
cd $run
if {[file exists hls]} {error "Choose a fresh run directory"}
open_project hls
set_top ResGRU
set cflags "-I[file join $run src] -I[file join $fixture src] -DRESET_ARG"
add_files [file join $run src multi_gru.cpp] -cflags $cflags
add_files -tb [file join $fixture tb tb_resgru.cpp] -cflags $cflags
open_solution sol1
set_part xczu7ev-ffvc1156-2-e
create_clock -period 15 -name default
set_clock_uncertainty 1.0
config_schedule -enable_dsp_full_reg=false
set_directive_pipeline -II 2 "ResGRU/LOOP_T"
csim_design -argv [list [file join $run golden] 7680 [file join $run candidate_out.txt] 2560]
csynth_design
close_project
exit
