`timescale 1ns/1ps
// A stream beat contains two scalar words: [14:0], [30:16].
// Every 64 beats forms one GRU block; TLAST marks the complete DMA batch.
module dpd_stream(
 input wire aclk, input wire aresetn,
 input wire [31:0] s_axis_tdata, input wire [3:0] s_axis_tkeep,
 input wire s_axis_tvalid, output wire s_axis_tready, input wire s_axis_tlast,
 output wire [31:0] m_axis_tdata, output wire [3:0] m_axis_tkeep,
 output wire m_axis_tvalid, input wire m_axis_tready, output wire m_axis_tlast);
 reg [1:0] in_full,out_full,in_flight,last_block,out_last;
 reg rx_bank,tx_bank,launch_bank,complete_bank;
 reg [5:0] rx_pos,tx_pos,segment_pos;
 wire command_ready,done;
 // Input commands and output completions advance independently, in order.
 wire start = aresetn && command_ready && in_full[launch_bank] &&
              !in_flight[launch_bank] && !out_full[launch_bank];
 wire [29:0] rd;
 wire rx = s_axis_tvalid && s_axis_tready;
 wire tx = m_axis_tvalid && m_axis_tready;
 assign s_axis_tready = aresetn && !in_full[rx_bank] &&
                         !in_flight[rx_bank];
 assign m_axis_tvalid = aresetn && out_full[tx_bank];
 assign m_axis_tdata = {1'b0,rd[29:15],1'b0,rd[14:0]};
 assign m_axis_tkeep = 4'hf;
 assign m_axis_tlast = out_last[tx_bank] && tx_pos==63;
 dpd_dma_core core(.clk(aclk),.rst(!aresetn),
  .host_we(rx),.host_bank(rx_bank),.host_addr(rx_pos),
  .host_wdata({s_axis_tdata[30:16],s_axis_tdata[14:0]}),
  .read_bank(tx_bank),.read_addr(tx_pos),.host_rdata(rd),
  .start(start),.segment_start(segment_pos==0),.start_bank(launch_bank),
  .command_ready(command_ready),.done(done));
 always @(posedge aclk) begin
  if(!aresetn) begin
   in_full<=0; out_full<=0; in_flight<=0; last_block<=0; out_last<=0;
   rx_bank<=0; tx_bank<=0; launch_bank<=0; complete_bank<=0;
   rx_pos<=0; tx_pos<=0; segment_pos<=0;
  end else begin
   if(rx) begin
    if(rx_pos==63) begin
     in_full[rx_bank]<=1; last_block[rx_bank]<=s_axis_tlast;
     rx_bank<=!rx_bank; rx_pos<=0;
    end else rx_pos<=rx_pos+1'b1;
   end
   if(tx) begin
    if(tx_pos==63) begin out_full[tx_bank]<=0; tx_bank<=!tx_bank; tx_pos<=0; end
    else tx_pos<=tx_pos+1'b1;
   end
   if(done) begin
    in_flight[complete_bank]<=0;
    out_full[complete_bank]<=1;
    out_last[complete_bank]<=last_block[complete_bank];
    complete_bank<=!complete_bank;
   end
   if(start) begin
    in_flight[launch_bank]<=1;
    in_full[launch_bank]<=0;
    launch_bank<=!launch_bank;
    if(segment_pos==39) segment_pos<=0; else segment_pos<=segment_pos+1'b1;
   end
  end
 end
endmodule
