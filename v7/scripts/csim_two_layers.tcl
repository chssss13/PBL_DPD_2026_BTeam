set root [file normalize [file join [file dirname [info script]] ../..]]
set run [file join $root v7 prj_two_layers]
set fixture [file join $root v4 result v4.1]
set src [file join $run src]
set golden [file join $run golden]
set output [file join $run csim.txt]
if {[info exists ::env(V7_TRAINED_FIXTURE)]} {
    set golden [file normalize $::env(V7_TRAINED_FIXTURE)]
    set output [file join [file dirname $golden] csim.txt]
}
cd $run
open_project hls
set_top ResGRU
set cflags "-I$src -I[file join $fixture src] -DRESET_ARG"
add_files [file join $src multi_gru.cpp] -cflags $cflags
add_files -tb [file join $fixture tb tb_resgru.cpp] -cflags $cflags
open_solution sol1
set_part xczu7ev-ffvc1156-2-e
create_clock -period 15
csim_design -argv [list $golden 7680 $output 2560]
close_project
exit
