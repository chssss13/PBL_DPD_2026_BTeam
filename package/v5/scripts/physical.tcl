set root [file normalize [file join [file dirname [info script]] ..]]
set part $::env(V5_TARGET_PART)
set action $::env(V5_ACTION)
set out [file normalize $::env(V5_RUN_DIR)]
if {$part ni {xc7z020clg400-1 xczu7ev-ffvc1156-2-e}} {error "Unsupported target"}
file mkdir $out
set_param general.maxThreads 1
if {$action eq "probe"} {
    set matches [get_parts -quiet $part]
    set fh [open [file join $out device_support.json] w]
    puts $fh [format {{"part":"%s","matching_parts":%d,"device_support_installed":%s,"ZU7EV_available":%d}} $part [llength $matches] [expr {[llength $matches] == 1 ? "true" : "false"}] [llength [get_parts -quiet xczu7ev-ffvc1156-2-e]]]
    close $fh
    exit
}
if {[llength [get_parts -quiet $part]] != 1} {error "Device support is not installed: $part"}
set checkpoint [file join $out synthesized.dcp]
if {$action eq "synthesis"} {
    set project [file join $out project]
    if {[file exists $project]} {error "Refusing existing synthesis project"}
    create_project v5_target $project -part $part
    set rtl [file join $root rtl]
    # Generated ROMs use relative $readmemh filenames.
    cd $rtl
    set_property include_dirs [list $rtl] [current_fileset]
    read_verilog [glob -directory $rtl *.v]
    set fh [open [file join $out clock.xdc] w]
    puts $fh {create_clock -name ap_clk -period 15.000 [get_ports ap_clk]}
    close $fh
    read_xdc [file join $out clock.xdc]
    synth_design -top ResGRU -part $part -mode out_of_context -directive AreaOptimized_high
    write_checkpoint $checkpoint
} elseif {$action eq "implementation"} {
    open_checkpoint $checkpoint
    opt_design -directive Explore
    place_design -directive Explore
    write_checkpoint [file join $out placed.dcp]
    phys_opt_design -directive AggressiveExplore
    route_design -directive Explore
    write_checkpoint [file join $out initial_route.dcp]
    # Keep the successful E55 recovery flow: aggressive routing, without the
    # post-route AggressiveExplore physical-opt pass that crashed on ZU7EV.
    route_design -directive AggressiveExplore
    write_checkpoint [file join $out routed.dcp]
} elseif {$action eq "recover_route"} {
    if {[file exists [file join $out initial_route.dcp]]} {
        open_checkpoint [file join $out initial_route.dcp]
    } elseif {[file exists [file join $out placed.dcp]]} {
        open_checkpoint [file join $out placed.dcp]
        route_design -directive Explore
        write_checkpoint [file join $out recovery_initial_route.dcp]
    } else {error "No placed/routed checkpoint for recovery"}
    route_design -directive AggressiveExplore
    write_checkpoint [file join $out recovery_routed.dcp]
} else {error "Unknown action $action"}
if {[llength [get_cells -quiet -hierarchical -filter {IS_BLACKBOX == 1}]]} {error "Unresolved blackboxes"}
set report [file join $out reports $action]
if {[file exists $report]} {error "Refusing report overwrite"}
file mkdir $report
report_utilization -file [file join $report utilization.rpt]
report_utilization -hierarchical -file [file join $report utilization_hierarchical.rpt]
report_timing_summary -report_unconstrained -file [file join $report timing_summary.rpt]
report_clocks -file [file join $report clocks.rpt]
set dsps [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]
set fh [open [file join $report DSP_cells.txt] w]
foreach cell $dsps {puts $fh $cell}
close $fh
set paths [get_timing_paths -delay_type max -max_paths 1]
if {[llength $paths] != 1} {error "Missing timing path"}
set fh [open [file join $report metrics.json] w]
puts $fh [format {{"DSP_primitive_count":%d,"WNS_ns":%.9f,"part":"%s","clock_ns":15.0}} [llength $dsps] [get_property SLACK $paths] $part]
close $fh
if {$action ne "synthesis"} {
    report_route_status -file [file join $report route_status.rpt]
    report_drc -file [file join $report drc.rpt]
    check_timing -verbose -file [file join $report check_timing.rpt]
    report_timing -delay_type max -max_paths 100 -path_type full_clock_expanded -file [file join $report setup_paths100.rpt]
}
close_design
exit
