`timescale 1ns/1ps
module tb_stream;
 reg clk=0,rstn=0,iv=0,il=0,ordy=0,accepted=0;
 reg [31:0] id=0;
 wire ir,ov,ol; wire [31:0] od; wire [3:0] keep;
 reg [14:0] iq[0:15359],expected[0:15359];
 integer sent=0,received=0,ticks=0;
 integer blocks=0, first_start=0, last_start=0;
 integer input_wait=0, output_wait=0, both_wait=0;
 integer input_backpressure=0, output_backpressure=0;
 reg stress;
 integer completed=0, overlap_reads=0, overlap_commands=0;
 integer first_read=0, last_read=0, block_reads=0, max_boundary_gap=0;
 always #5 clk=~clk;
 dpd_stream dut(.aclk(clk),.aresetn(rstn),.s_axis_tdata(id),.s_axis_tkeep(4'hf),
 .s_axis_tvalid(iv),.s_axis_tready(ir),.s_axis_tlast(il),
 .m_axis_tdata(od),.m_axis_tkeep(keep),.m_axis_tvalid(ov),.m_axis_tready(ordy),.m_axis_tlast(ol));
 initial begin
  stress=$test$plusargs("stream_stress");
  $readmemh("C:/pbl_project/PBL_DPD_2026_BTeam/v5.1_amp3_opt/test/iq.hex",iq);
  $readmemh("C:/pbl_project/PBL_DPD_2026_BTeam/v5.1_amp3_opt/test/expected.hex",expected);
  if((^iq[0] === 1'bx) || (^expected[15359] === 1'bx)) $fatal(1,"Vectors not loaded");
  repeat(5) @(negedge clk); rstn=1;
 end
 always @(negedge clk) if(rstn) begin
  ticks=ticks+1;
  // Include long output stalls, beyond one whole block, to exercise bank ownership.
  ordy=!stress || ((ticks%900)>300 && (ticks%7)!=0);
  if(!iv || accepted) begin
   iv=sent<7680 && (!stress || ticks%5!=0);
   if(iv) begin id={1'b0,iq[2*sent+1],1'b0,iq[2*sent]}; il=(sent==7679); end
  end
 end
 always @(posedge clk) if(rstn) begin
  if(dut.core.ap_done) completed=completed+1;
  if(dut.start) begin
   if(blocks==0) first_start=ticks;
   if(blocks>completed) overlap_commands=overlap_commands+1;
   last_start=ticks;
   blocks=blocks+1;
  end
  if(dut.core.IQ_seq_ce0 || dut.core.IQ_seq_ce1) begin
   if(block_reads==0) first_read=ticks;
   else if(block_reads%64==0 && ticks-last_read>max_boundary_gap)
    max_boundary_gap=ticks-last_read;
   if(block_reads/64>completed) overlap_reads=overlap_reads+1;
   last_read=ticks;
   block_reads=block_reads+1;
  end
  if(blocks>0 && blocks<120 && dut.command_ready && !dut.start) begin
   if(!dut.in_full[dut.launch_bank] && dut.out_full[dut.launch_bank]) both_wait=both_wait+1;
   else if(!dut.in_full[dut.launch_bank]) input_wait=input_wait+1;
   else if(dut.out_full[dut.launch_bank]) output_wait=output_wait+1;
  end
  if(iv && !ir) input_backpressure=input_backpressure+1;
  if(ov && !ordy) output_backpressure=output_backpressure+1;
  accepted=iv && ir;
  if(accepted) sent=sent+1;
  if(ov && ordy) begin
   if(od !== {1'b0,expected[2*received+1],1'b0,expected[2*received]})
    $fatal(1,"Mismatch beat %0d got=%h",received,od);
   if(ol !== (received==7679)) $fatal(1,"TLAST mismatch %0d",received);
   received=received+1;
   if(received==7680) begin
    $display("STREAM_METRICS stress=%0d clocks=%0d blocks=%0d first_start=%0d last_start=%0d",stress,ticks,blocks,first_start,last_start);
    $display("STREAM_WAITS input_only=%0d output_only=%0d both=%0d input_backpressure=%0d output_backpressure=%0d",input_wait,output_wait,both_wait,input_backpressure,output_backpressure);
    $display("OVERLAP_METRICS overlap_commands=%0d overlap_reads=%0d first_read=%0d last_read=%0d max_boundary_gap=%0d",overlap_commands,overlap_reads,first_read,last_read,max_boundary_gap);
    if(blocks!=120 || completed!=120 || block_reads!=7680 || overlap_reads==0)
     $fatal(1,"Incorrect block counts or no actual input/output overlap");
    $display("PASS: 120 blocks, TLAST, all outputs");
    $finish;
   end
  end
 end
 initial begin #10000000; $fatal(1,"Timeout sent=%0d received=%0d",sent,received); end
endmodule
