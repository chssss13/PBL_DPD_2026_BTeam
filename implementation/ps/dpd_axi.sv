module dpd_axi (
    (* X_INTERFACE_PARAMETER = "ASSOCIATED_BUSIF s_axi, ASSOCIATED_RESET aresetn" *)
    input wire aclk,
    (* X_INTERFACE_PARAMETER = "POLARITY ACTIVE_LOW" *) input wire aresetn,
    input wire [11:0] s_axi_awaddr, input wire [2:0] s_axi_awprot, input wire s_axi_awvalid, output wire s_axi_awready,
    input wire [31:0] s_axi_wdata, input wire [3:0] s_axi_wstrb, input wire s_axi_wvalid, output wire s_axi_wready,
    output reg [1:0] s_axi_bresp, output reg s_axi_bvalid, input wire s_axi_bready,
    input wire [11:0] s_axi_araddr, input wire [2:0] s_axi_arprot, input wire s_axi_arvalid, output wire s_axi_arready,
    output reg [31:0] s_axi_rdata, output reg [1:0] s_axi_rresp, output reg s_axi_rvalid, input wire s_axi_rready
);
    wire clk=aclk, rst=!aresetn;
    reg [11:0] write_addr;
    reg [31:0] write_data;
    reg [3:0] write_strb;
    reg have_addr, have_data;
    assign s_axi_awready=aresetn && !have_addr && !s_axi_bvalid;
    assign s_axi_wready=aresetn && !have_data && !s_axi_bvalid;
    assign s_axi_arready=aresetn && !s_axi_rvalid;

    (* rom_style="block" *) reg [14:0] coefficients [0:511];
    initial $readmemh("coeff.hex",coefficients);
    reg [14:0] coeff [0:440];
    reg [14:0] coeff_word;
    reg [8:0] issued, loaded;
    reg coeff_valid;
    wire initialized=loaded==441;

    reg [14:0] input_words [0:127];
    reg [14:0] output0 [0:127], output1 [0:127];
    reg [127:0] lane1;
    reg start,seg,busy,done,error;
    reg [15:0] timeout_count;
    reg [8:0] writes;
    wire ap_ready,ap_done;
    wire IQ_seq_ce0,IQ_seq_ce1;
    wire [6:0] IQ_seq_address0,IQ_seq_address1;
    reg [14:0] IQ_seq_q0=0,IQ_seq_q1=0;
    wire OUT_seq_ce0,OUT_seq_ce1,OUT_seq_we0,OUT_seq_we1;
    wire [6:0] OUT_seq_address0,OUT_seq_address1;
    wire [14:0] OUT_seq_d0,OUT_seq_d1;
    wire wr0=OUT_seq_ce0 && OUT_seq_we0;
    wire wr1=OUT_seq_ce1 && OUT_seq_we1;
    wire [6:0] wr_index=write_addr[8:2], rd_index=s_axi_araddr[8:2];

    always @(posedge clk) begin
        if (IQ_seq_ce0) IQ_seq_q0<=input_words[IQ_seq_address0];
        if (IQ_seq_ce1) IQ_seq_q1<=input_words[IQ_seq_address1];
        if (!rst && issued<441) coeff_word<=coefficients[issued];
        if (!rst && coeff_valid) coeff[loaded]<=coeff_word;
        if (!rst && busy && wr0) output0[OUT_seq_address0]<=OUT_seq_d0;
        if (!rst && busy && wr1) output1[OUT_seq_address1]<=OUT_seq_d1;
        if (rst) begin
            have_addr<=0; have_data<=0; s_axi_bvalid<=0; s_axi_rvalid<=0;
            s_axi_bresp<=0; s_axi_rresp<=0; s_axi_rdata<=0;
            issued<=0; loaded<=0; coeff_valid<=0;
            start<=0; seg<=0; busy<=0; done<=0; error<=0;
            writes<=0; timeout_count<=0; lane1<=0;
        end else begin
            coeff_valid<=issued<441;
            if (issued<441) issued<=issued+1'b1;
            if (coeff_valid) loaded<=loaded+1'b1;
            if (s_axi_awready && s_axi_awvalid) begin write_addr<=s_axi_awaddr; have_addr<=1; end
            if (s_axi_wready && s_axi_wvalid) begin write_data<=s_axi_wdata; write_strb<=s_axi_wstrb; have_data<=1; end
            if (s_axi_bvalid && s_axi_bready) s_axi_bvalid<=0;
            if (s_axi_rvalid && s_axi_rready) s_axi_rvalid<=0;
            if (have_addr && have_data && !s_axi_bvalid) begin
                have_addr<=0; have_data<=0; s_axi_bvalid<=1;
                s_axi_bresp<=2'b10;
                if (write_addr==12'h004 && write_strb[0] && initialized && !busy && write_data[0]) begin
                    s_axi_bresp<=0;
                    start<=1; seg<=write_data[1]; busy<=1; done<=0; error<=0;
                    writes<=0; timeout_count<=0;
                end else if (write_addr[11:9]==3'd1 && write_addr[1:0]==0 && !busy) begin
                    s_axi_bresp<=0;
                    if (write_strb[0]) input_words[wr_index][7:0]<=write_data[7:0];
                    if (write_strb[1]) input_words[wr_index][14:8]<=write_data[14:8];
                end
            end
            if (s_axi_arready && s_axi_arvalid) begin
                s_axi_rvalid<=1;
                s_axi_rresp<=0;
                if (s_axi_araddr==12'h000) s_axi_rdata<={28'b0,error,done,busy,initialized};
                else if (s_axi_araddr[11:9]==3'd2 && s_axi_araddr[1:0]==0 && done)
                    s_axi_rdata<={17'b0,lane1[rd_index] ? output1[rd_index] : output0[rd_index]};
                else begin s_axi_rdata<=0; s_axi_rresp<=2'b10; end
            end
            if (start && ap_ready) start<=0;
            if (busy) begin
                timeout_count<=timeout_count+1'b1;
                writes<=writes+wr0+wr1;
                if (wr0) lane1[OUT_seq_address0]<=0;
                if (wr1) lane1[OUT_seq_address1]<=1;
                if (ap_done || timeout_count==16'hffff) begin
                    busy<=0; done<=1; start<=0;
                    error<=!ap_done || (writes+wr0+wr1 != 128);
                end
            end
        end
    end
    `include "core_ports.svh"
endmodule
