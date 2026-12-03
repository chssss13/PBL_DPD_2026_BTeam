`timescale 1ns/1ps
module lan_axi_tb;
    reg clk=0, resetn=0;
    always #10 clk=~clk;
    reg [11:0] awaddr=0, araddr=0;
    reg [31:0] wdata=0;
    reg awvalid=0,wvalid=0,arvalid=0;
    wire awready,wready,arready,bvalid,rvalid;
    wire [1:0] bresp,rresp;
    wire [31:0] rdata;
    reg [14:0] iq[0:15359], expected[0:15359];

    dpd_axi dut(.aclk(clk),.aresetn(resetn),
        .s_axi_awaddr(awaddr),.s_axi_awprot(3'b0),.s_axi_awvalid(awvalid),.s_axi_awready(awready),
        .s_axi_wdata(wdata),.s_axi_wstrb(4'hf),.s_axi_wvalid(wvalid),.s_axi_wready(wready),
        .s_axi_bresp(bresp),.s_axi_bvalid(bvalid),.s_axi_bready(1'b1),
        .s_axi_araddr(araddr),.s_axi_arprot(3'b0),.s_axi_arvalid(arvalid),.s_axi_arready(arready),
        .s_axi_rdata(rdata),.s_axi_rresp(rresp),.s_axi_rvalid(rvalid),.s_axi_rready(1'b1));

    task write_word(input [11:0] address,input [31:0] value);
        @(negedge clk); awaddr=address; wdata=value; awvalid=1; wvalid=1;
        @(posedge clk); while (!(awready && wready)) @(posedge clk);
        @(negedge clk); awvalid=0; wvalid=0;
        @(posedge clk); while (!bvalid) @(posedge clk);
        if (bresp!==0) $fatal(1,"AXI write error %h", address);
    endtask
    task read_word(input [11:0] address,output reg [31:0] value);
        @(negedge clk); araddr=address; arvalid=1;
        @(posedge clk); while (!arready) @(posedge clk);
        @(negedge clk); arvalid=0;
        @(posedge clk); while (!rvalid) @(posedge clk);
        if (rresp!==0) $fatal(1,"AXI read error %h",address);
        value=rdata;
    endtask
    integer block,i;
    reg [31:0] status,value;
    initial begin
        $readmemh("iq.hex",iq);
        $readmemh("expected.hex",expected);
        repeat(8) @(negedge clk); resetn=1;
        status=0;
        while (!status[0]) read_word(0,status);
        for(block=0;block<120;block=block+1) begin
            for(i=0;i<128;i=i+1) write_word(12'h200+4*i,iq[block*128+i]);
            write_word(12'h004,block%40==0 ? 3 : 1);
            status=0;
            while (!status[2]) read_word(0,status);
            if (status[3]) $fatal(1,"Core error block=%0d",block);
            for(i=0;i<128;i=i+1) begin
                read_word(12'h400+4*i,value);
                if(value!=={17'b0,expected[block*128+i]})
                    $fatal(1,"I/Q mismatch block=%0d word=%0d actual=%h expected=%h",
                           block,i,value,expected[block*128+i]);
            end
        end
        $display("PASS: 120 AXI-controlled blocks, 7680 I/Q samples, 15360 exact words");
        $finish;
    end
    initial begin #5000000; $fatal(1,"Test timeout"); end
endmodule
