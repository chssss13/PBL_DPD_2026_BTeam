set build [file normalize [file join [file dirname [info script]] .. lan_build]]
set hardware [file normalize [file join $build .. lan_build_v82]]
set fsbl $build/fsbl.elf
set app dpd_lan.elf
if {[lindex $argv 0] eq "linklocal"} {
    set app dpd_lan_linklocal.elf
    set argv [lrange $argv 1 end]
}
if {$argv eq "fast"} {
    set hardware [file normalize [file join $build .. lan_build_v82_fast]]
    set fsbl $hardware/fsbl.elf
} elseif {[llength $argv] != 0} {
    error "Usage: xsct launch_lan.tcl ?linklocal? ?fast?"
}
set bitstream $hardware/zcu106_lan_dpd.bit
foreach file [list $bitstream $fsbl $build/$app] {
    if {![file isfile $file]} {error "Missing deployment artifact: $file"}
}

connect
targets -set -filter {name == "PL"}
fpga -file $bitstream
targets -set -filter {name == "Cortex-A53 #0"}
rst -processor -clear-registers
dow $fsbl
set bp [bpadd -addr &XFsbl_Exit -type hw]
con -block -timeout 20
puts "FSBL stopped at [rrd pc]"
bpremove $bp
dow $build/$app
con
disconnect
