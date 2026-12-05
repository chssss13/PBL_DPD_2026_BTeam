# Run from repository root. The existing DMA benchmark ELF uses the same
# PS timer, DDR placement and 0xA0000000 DMA control map as this design.
set build implementation/amp3_double/vivado_dma_overlap
set bit $build/dpd_dma.runs/impl_1/dma_system_wrapper.bit
set init $build/dpd_dma.gen/sources_1/bd/dma_system/ip/dma_system_ps_0/psu_init.tcl
set elf implementation/vw_dma/dma_verify/build/dma_verify.elf
foreach f [list $bit $init $elf] {if {![file isfile $f]} {error "Missing $f"}}
set nm C:/Xilinx/Vitis/2024.1/gnu/aarch64/nt/aarch64-none/bin/aarch64-none-elf-nm.exe
foreach line [split [exec $nm -n $elf] \n] {
 if {[regexp {^([[:xdigit:]]+) [a-zA-Z] (dma_metrics|expected_words|rx|exit)$} $line -> addr name]} {
  set symbol($name) 0x$addr
 }
}
connect -url tcp:127.0.0.1:3121
targets -set -filter {name =~ "PS TAP"}
rst -por
after 2000
targets -set -filter {name =~ "PL"}
fpga $bit
targets -set -filter {name =~ "PSU"}
source $init
proc poll {addr mask data} {
 set deadline [expr {[clock milliseconds]+10000}]
 while {1} {
  set value [mrd -force -value $addr]
  if {($value & $mask) == $data} {return}
  if {[clock milliseconds]>$deadline} {error "PS init timeout at $addr value=$value"}
  after 10
 }
}
psu_init
psu_ps_pl_isolation_removal
psu_ps_pl_reset_config
puts "DDR_PGSR0=[mrd -force 0xFD080030]"
puts "PL0_REF_CTRL=[mrd -force 0xFF5E00C0]"
targets -set -filter {name =~ "Cortex-A53 #0"}
for {set run 1} {$run <= 3} {incr run} {
 catch {bpremove -all}
 rst -processor
 dow $elf
 bpadd -addr $symbol(exit)
 con
 after 6500
 puts "RUN=$run PC=[rrd pc]"
 set metrics [mrd -force -size d -value $symbol(dma_metrics) 12]
 puts "DMA_METRICS=$metrics"
 if {[lindex $metrics 0] != 0x444D4131} {error "Incomplete DMA run $run"}
 set expected [mrd -force -size h -value $symbol(expected_words) 15360]
 set actual [mrd -force -size h -value $symbol(rx) 15360]
 set mismatches 0
 foreach got $actual want $expected {if {$got != $want} {incr mismatches}}
 if {$mismatches || [lindex $metrics 1] || [llength $actual] != 15360} {error "Incorrect output in run $run"}
 lassign $metrics tag errors total hz samples transfer packing
 puts [format "RESULT run=%d words=%d mismatches=%d total_us=%.6f total_msps=%.6f dma_us=%.6f prep_us=%.6f prep_inclusive_msps=%.6f" \
       $run [llength $actual] $mismatches [expr {$total*1e6/$hz}] \
       [expr {$samples*double($hz)/$total/1e6}] [expr {$transfer*1e6/$hz}] \
       [expr {$packing*1e6/$hz}] [expr {$samples*double($hz)/($total+$packing)/1e6}]]
}
puts "DMA_OVERLAP_BOARD_PASS"
exit
