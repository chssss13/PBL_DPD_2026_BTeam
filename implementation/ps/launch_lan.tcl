set build [file normalize [file join [file dirname [info script]] .. lan_build]]
set app dpd_lan.elf
if {$argc == 1 && [lindex $argv 0] eq "linklocal"} {
    set app dpd_lan_linklocal.elf
} elseif {$argc != 0} {
    error "Usage: xsct launch_lan.tcl ?linklocal?"
}

connect
targets -set -filter {name == "PL"}
fpga -file $build/zcu106_lan_dpd.bit
targets -set -filter {name == "Cortex-A53 #0"}
rst -processor -clear-registers
dow $build/fsbl.elf
set bp [bpadd -addr &XFsbl_Exit -type hw]
con -block -timeout 20
puts "FSBL stopped at [rrd pc]"
bpremove $bp
dow $build/$app
con
disconnect
