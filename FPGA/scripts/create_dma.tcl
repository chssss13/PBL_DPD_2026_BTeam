set root [file normalize [file join [file dirname [info script]] ../..]]
set build [file join $root implementation amp3_double vivado_dma_overlap]
if {[file exists [file join $build dpd_dma.xpr]]} {error "DMA overlap project already exists"}
create_project dpd_dma $build -part xczu7ev-ffvc1156-2-e
set_property board_part [lindex [get_board_parts *zcu106*] end] [current_project]
add_files [glob [file join $root v5.1_amp3_opt rtl *.v]]
add_files [glob [file join $root v5.1_amp3_opt rtl *.dat]]
add_files [list [file join $root implementation amp3_double dpd_dma_core.v] [file join $root implementation amp3_double dpd_stream.v]]
update_compile_order -fileset sources_1
create_bd_design dma_system
create_bd_cell -type ip -vlnv xilinx.com:ip:zynq_ultra_ps_e:* ps
apply_bd_automation -rule xilinx.com:bd_rule:zynq_ultra_ps_e -config {apply_board_preset "1"} [get_bd_cells ps]
set_property -dict [list CONFIG.PSU__USE__M_AXI_GP0 {1} CONFIG.PSU__USE__M_AXI_GP1 {0} CONFIG.PSU__USE__S_AXI_GP2 {1} CONFIG.PSU__FPGA_PL0_ENABLE {1} CONFIG.PSU__CRL_APB__PL0_REF_CTRL__FREQMHZ {68} CONFIG.PSU__DDRC__DRAM_WIDTH {16 Bits} CONFIG.PSU__DDRC__DEVICE_CAPACITY {8192 MBits} CONFIG.PSU__DDRC__BG_ADDR_COUNT {1} CONFIG.PSU__DDRC__ROW_ADDR_COUNT {16}] [get_bd_cells ps]
set_property CONFIG.PSU__OVERRIDE__BASIC_CLOCK {1} [get_bd_cells ps]
set_property -dict [list CONFIG.PSU__CRL_APB__PL0_REF_CTRL__SRCSEL {IOPLL} CONFIG.PSU__CRL_APB__PL0_REF_CTRL__DIVISOR0 {22} CONFIG.PSU__CRL_APB__PL0_REF_CTRL__DIVISOR1 {1}] [get_bd_cells ps]
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_dma:* axi_dma
set_property -dict [list CONFIG.c_include_sg {0} CONFIG.c_addr_width {64} CONFIG.c_sg_length_width {26} CONFIG.c_m_axis_mm2s_tdata_width {32} CONFIG.c_s_axis_s2mm_tdata_width {32} CONFIG.c_m_axi_mm2s_data_width {64} CONFIG.c_m_axi_s2mm_data_width {64} CONFIG.c_mm2s_burst_size {64} CONFIG.c_s2mm_burst_size {64}] [get_bd_cells axi_dma]
create_bd_cell -type module -reference dpd_stream dpd_gru
foreach name {input_fifo output_fifo} {
 create_bd_cell -type ip -vlnv xilinx.com:ip:axis_data_fifo:* $name
 set_property -dict [list CONFIG.TDATA_NUM_BYTES {4} CONFIG.FIFO_DEPTH {512} CONFIG.HAS_TKEEP {1} CONFIG.HAS_TLAST {1}] [get_bd_cells $name]
}
connect_bd_intf_net [get_bd_intf_pins axi_dma/M_AXIS_MM2S] [get_bd_intf_pins input_fifo/S_AXIS]
connect_bd_intf_net [get_bd_intf_pins input_fifo/M_AXIS] [get_bd_intf_pins dpd_gru/s_axis]
connect_bd_intf_net [get_bd_intf_pins dpd_gru/m_axis] [get_bd_intf_pins output_fifo/S_AXIS]
connect_bd_intf_net [get_bd_intf_pins output_fifo/M_AXIS] [get_bd_intf_pins axi_dma/S_AXIS_S2MM]
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_HPM0_FPD" Clk_master "/ps/pl_clk0" Clk_slave "/ps/pl_clk0" Clk_xbar "/ps/pl_clk0"} [get_bd_intf_pins axi_dma/S_AXI_LITE]
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/axi_dma/M_AXI_MM2S" Slave "/ps/S_AXI_HP0_FPD" Clk_master "/ps/pl_clk0" Clk_slave "/ps/pl_clk0" Clk_xbar "/ps/pl_clk0"} [get_bd_intf_pins ps/S_AXI_HP0_FPD]
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/axi_dma/M_AXI_S2MM" Slave "/ps/S_AXI_HP0_FPD" Clk_master "/ps/pl_clk0" Clk_slave "/ps/pl_clk0" Clk_xbar "/ps/pl_clk0"} [get_bd_intf_pins axi_dma/M_AXI_S2MM]
foreach p {dpd_gru/aclk input_fifo/s_axis_aclk output_fifo/s_axis_aclk} {
 connect_bd_net [get_bd_pins ps/pl_clk0] [get_bd_pins $p]
}
set reset_cell [lindex [get_bd_cells -hier -filter {VLNV =~ *:proc_sys_reset:*}] 0]
set rst [get_bd_pins $reset_cell/peripheral_aresetn]
foreach p {dpd_gru/aresetn input_fifo/s_axis_aresetn output_fifo/s_axis_aresetn} {
 connect_bd_net [lindex $rst 0] [get_bd_pins $p]
}
assign_bd_address
# Use functional labels in the saved diagram; these are instance names only.
foreach {old new} {
 ps_axi_periph ps_control_interconnect
 axi_mem_intercon ddr_dma_interconnect
 rst_ps_68M pl_reset
} {
 set_property name $new [get_bd_cells $old]
}
validate_bd_design
save_bd_design
set bd [get_files */dma_system.bd]
make_wrapper -files $bd -top
add_files -norecurse [file join $build dpd_dma.gen sources_1 bd dma_system hdl dma_system_wrapper.v]
set_property top dma_system_wrapper [current_fileset]
update_compile_order -fileset sources_1
generate_target all $bd
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {error "DMA implementation failed"}
open_run impl_1
report_timing_summary -file [file join $build timing_summary.rpt]
report_utilization -file [file join $build utilization.rpt]
write_hw_platform -fixed -include_bit -force -file [file join $build dpd_dma.xsa]
puts "DMA_BUILD_COMPLETE"
close_project
exit
