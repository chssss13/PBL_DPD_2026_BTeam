reg [14:0] b_ir_0_q0 = 0;
wire b_ir_0_ce0;
wire [2:0] b_ir_0_address0;
always @(posedge clk) if (b_ir_0_ce0)
    b_ir_0_q0 <= (b_ir_0_address0 < 5) ? coeff[348 + int'(b_ir_0_address0)][14:0] : 15'd0;
reg [14:0] b_ir_0_q1 = 0;
wire b_ir_0_ce1;
wire [2:0] b_ir_0_address1;
always @(posedge clk) if (b_ir_0_ce1)
    b_ir_0_q1 <= (b_ir_0_address1 < 5) ? coeff[348 + int'(b_ir_0_address1)][14:0] : 15'd0;
reg [14:0] b_ir_1_q0 = 0;
wire b_ir_1_ce0;
wire [2:0] b_ir_1_address0;
always @(posedge clk) if (b_ir_1_ce0)
    b_ir_1_q0 <= (b_ir_1_address0 < 5) ? coeff[353 + int'(b_ir_1_address0)][14:0] : 15'd0;
reg [14:0] b_ir_1_q1 = 0;
wire b_ir_1_ce1;
wire [2:0] b_ir_1_address1;
always @(posedge clk) if (b_ir_1_ce1)
    b_ir_1_q1 <= (b_ir_1_address1 < 5) ? coeff[353 + int'(b_ir_1_address1)][14:0] : 15'd0;
reg [14:0] b_ir_2_q0 = 0;
wire b_ir_2_ce0;
wire [2:0] b_ir_2_address0;
always @(posedge clk) if (b_ir_2_ce0)
    b_ir_2_q0 <= (b_ir_2_address0 < 5) ? coeff[358 + int'(b_ir_2_address0)][14:0] : 15'd0;
reg [14:0] b_ir_2_q1 = 0;
wire b_ir_2_ce1;
wire [2:0] b_ir_2_address1;
always @(posedge clk) if (b_ir_2_ce1)
    b_ir_2_q1 <= (b_ir_2_address1 < 5) ? coeff[358 + int'(b_ir_2_address1)][14:0] : 15'd0;
reg [14:0] b_hr_0_q0 = 0;
wire b_hr_0_ce0;
wire [2:0] b_hr_0_address0;
always @(posedge clk) if (b_hr_0_ce0)
    b_hr_0_q0 <= (b_hr_0_address0 < 5) ? coeff[363 + int'(b_hr_0_address0)][14:0] : 15'd0;
reg [14:0] b_hr_0_q1 = 0;
wire b_hr_0_ce1;
wire [2:0] b_hr_0_address1;
always @(posedge clk) if (b_hr_0_ce1)
    b_hr_0_q1 <= (b_hr_0_address1 < 5) ? coeff[363 + int'(b_hr_0_address1)][14:0] : 15'd0;
reg [14:0] b_hr_1_q0 = 0;
wire b_hr_1_ce0;
wire [2:0] b_hr_1_address0;
always @(posedge clk) if (b_hr_1_ce0)
    b_hr_1_q0 <= (b_hr_1_address0 < 5) ? coeff[368 + int'(b_hr_1_address0)][14:0] : 15'd0;
reg [14:0] b_hr_1_q1 = 0;
wire b_hr_1_ce1;
wire [2:0] b_hr_1_address1;
always @(posedge clk) if (b_hr_1_ce1)
    b_hr_1_q1 <= (b_hr_1_address1 < 5) ? coeff[368 + int'(b_hr_1_address1)][14:0] : 15'd0;
reg [14:0] b_hr_2_q0 = 0;
wire b_hr_2_ce0;
wire [2:0] b_hr_2_address0;
always @(posedge clk) if (b_hr_2_ce0)
    b_hr_2_q0 <= (b_hr_2_address0 < 5) ? coeff[373 + int'(b_hr_2_address0)][14:0] : 15'd0;
reg [14:0] b_hr_2_q1 = 0;
wire b_hr_2_ce1;
wire [2:0] b_hr_2_address1;
always @(posedge clk) if (b_hr_2_ce1)
    b_hr_2_q1 <= (b_hr_2_address1 < 5) ? coeff[373 + int'(b_hr_2_address1)][14:0] : 15'd0;
reg [14:0] b_iz_0_q0 = 0;
wire b_iz_0_ce0;
wire [2:0] b_iz_0_address0;
always @(posedge clk) if (b_iz_0_ce0)
    b_iz_0_q0 <= (b_iz_0_address0 < 5) ? coeff[378 + int'(b_iz_0_address0)][14:0] : 15'd0;
reg [14:0] b_iz_0_q1 = 0;
wire b_iz_0_ce1;
wire [2:0] b_iz_0_address1;
always @(posedge clk) if (b_iz_0_ce1)
    b_iz_0_q1 <= (b_iz_0_address1 < 5) ? coeff[378 + int'(b_iz_0_address1)][14:0] : 15'd0;
reg [14:0] b_iz_1_q0 = 0;
wire b_iz_1_ce0;
wire [2:0] b_iz_1_address0;
always @(posedge clk) if (b_iz_1_ce0)
    b_iz_1_q0 <= (b_iz_1_address0 < 5) ? coeff[383 + int'(b_iz_1_address0)][14:0] : 15'd0;
reg [14:0] b_iz_1_q1 = 0;
wire b_iz_1_ce1;
wire [2:0] b_iz_1_address1;
always @(posedge clk) if (b_iz_1_ce1)
    b_iz_1_q1 <= (b_iz_1_address1 < 5) ? coeff[383 + int'(b_iz_1_address1)][14:0] : 15'd0;
reg [14:0] b_iz_2_q0 = 0;
wire b_iz_2_ce0;
wire [2:0] b_iz_2_address0;
always @(posedge clk) if (b_iz_2_ce0)
    b_iz_2_q0 <= (b_iz_2_address0 < 5) ? coeff[388 + int'(b_iz_2_address0)][14:0] : 15'd0;
reg [14:0] b_iz_2_q1 = 0;
wire b_iz_2_ce1;
wire [2:0] b_iz_2_address1;
always @(posedge clk) if (b_iz_2_ce1)
    b_iz_2_q1 <= (b_iz_2_address1 < 5) ? coeff[388 + int'(b_iz_2_address1)][14:0] : 15'd0;
reg [14:0] b_hz_0_q0 = 0;
wire b_hz_0_ce0;
wire [2:0] b_hz_0_address0;
always @(posedge clk) if (b_hz_0_ce0)
    b_hz_0_q0 <= (b_hz_0_address0 < 5) ? coeff[393 + int'(b_hz_0_address0)][14:0] : 15'd0;
reg [14:0] b_hz_0_q1 = 0;
wire b_hz_0_ce1;
wire [2:0] b_hz_0_address1;
always @(posedge clk) if (b_hz_0_ce1)
    b_hz_0_q1 <= (b_hz_0_address1 < 5) ? coeff[393 + int'(b_hz_0_address1)][14:0] : 15'd0;
reg [14:0] b_hz_1_q0 = 0;
wire b_hz_1_ce0;
wire [2:0] b_hz_1_address0;
always @(posedge clk) if (b_hz_1_ce0)
    b_hz_1_q0 <= (b_hz_1_address0 < 5) ? coeff[398 + int'(b_hz_1_address0)][14:0] : 15'd0;
reg [14:0] b_hz_1_q1 = 0;
wire b_hz_1_ce1;
wire [2:0] b_hz_1_address1;
always @(posedge clk) if (b_hz_1_ce1)
    b_hz_1_q1 <= (b_hz_1_address1 < 5) ? coeff[398 + int'(b_hz_1_address1)][14:0] : 15'd0;
reg [14:0] b_hz_2_q0 = 0;
wire b_hz_2_ce0;
wire [2:0] b_hz_2_address0;
always @(posedge clk) if (b_hz_2_ce0)
    b_hz_2_q0 <= (b_hz_2_address0 < 5) ? coeff[403 + int'(b_hz_2_address0)][14:0] : 15'd0;
reg [14:0] b_hz_2_q1 = 0;
wire b_hz_2_ce1;
wire [2:0] b_hz_2_address1;
always @(posedge clk) if (b_hz_2_ce1)
    b_hz_2_q1 <= (b_hz_2_address1 < 5) ? coeff[403 + int'(b_hz_2_address1)][14:0] : 15'd0;
reg [14:0] b_in_0_q0 = 0;
wire b_in_0_ce0;
wire [2:0] b_in_0_address0;
always @(posedge clk) if (b_in_0_ce0)
    b_in_0_q0 <= (b_in_0_address0 < 5) ? coeff[408 + int'(b_in_0_address0)][14:0] : 15'd0;
reg [14:0] b_in_0_q1 = 0;
wire b_in_0_ce1;
wire [2:0] b_in_0_address1;
always @(posedge clk) if (b_in_0_ce1)
    b_in_0_q1 <= (b_in_0_address1 < 5) ? coeff[408 + int'(b_in_0_address1)][14:0] : 15'd0;
reg [14:0] b_in_1_q0 = 0;
wire b_in_1_ce0;
wire [2:0] b_in_1_address0;
always @(posedge clk) if (b_in_1_ce0)
    b_in_1_q0 <= (b_in_1_address0 < 5) ? coeff[413 + int'(b_in_1_address0)][14:0] : 15'd0;
reg [14:0] b_in_1_q1 = 0;
wire b_in_1_ce1;
wire [2:0] b_in_1_address1;
always @(posedge clk) if (b_in_1_ce1)
    b_in_1_q1 <= (b_in_1_address1 < 5) ? coeff[413 + int'(b_in_1_address1)][14:0] : 15'd0;
reg [14:0] b_in_2_q0 = 0;
wire b_in_2_ce0;
wire [2:0] b_in_2_address0;
always @(posedge clk) if (b_in_2_ce0)
    b_in_2_q0 <= (b_in_2_address0 < 5) ? coeff[418 + int'(b_in_2_address0)][14:0] : 15'd0;
reg [14:0] b_in_2_q1 = 0;
wire b_in_2_ce1;
wire [2:0] b_in_2_address1;
always @(posedge clk) if (b_in_2_ce1)
    b_in_2_q1 <= (b_in_2_address1 < 5) ? coeff[418 + int'(b_in_2_address1)][14:0] : 15'd0;
reg [14:0] b_hn_0_q0 = 0;
wire b_hn_0_ce0;
wire [2:0] b_hn_0_address0;
always @(posedge clk) if (b_hn_0_ce0)
    b_hn_0_q0 <= (b_hn_0_address0 < 5) ? coeff[423 + int'(b_hn_0_address0)][14:0] : 15'd0;
reg [14:0] b_hn_0_q1 = 0;
wire b_hn_0_ce1;
wire [2:0] b_hn_0_address1;
always @(posedge clk) if (b_hn_0_ce1)
    b_hn_0_q1 <= (b_hn_0_address1 < 5) ? coeff[423 + int'(b_hn_0_address1)][14:0] : 15'd0;
reg [14:0] b_hn_1_q0 = 0;
wire b_hn_1_ce0;
wire [2:0] b_hn_1_address0;
always @(posedge clk) if (b_hn_1_ce0)
    b_hn_1_q0 <= (b_hn_1_address0 < 5) ? coeff[428 + int'(b_hn_1_address0)][14:0] : 15'd0;
reg [14:0] b_hn_1_q1 = 0;
wire b_hn_1_ce1;
wire [2:0] b_hn_1_address1;
always @(posedge clk) if (b_hn_1_ce1)
    b_hn_1_q1 <= (b_hn_1_address1 < 5) ? coeff[428 + int'(b_hn_1_address1)][14:0] : 15'd0;
reg [14:0] b_hn_2_q0 = 0;
wire b_hn_2_ce0;
wire [2:0] b_hn_2_address0;
always @(posedge clk) if (b_hn_2_ce0)
    b_hn_2_q0 <= (b_hn_2_address0 < 5) ? coeff[433 + int'(b_hn_2_address0)][14:0] : 15'd0;
reg [14:0] b_hn_2_q1 = 0;
wire b_hn_2_ce1;
wire [2:0] b_hn_2_address1;
always @(posedge clk) if (b_hn_2_ce1)
    b_hn_2_q1 <= (b_hn_2_address1 < 5) ? coeff[433 + int'(b_hn_2_address1)][14:0] : 15'd0;
reg [13:0] gating_params_q0 = 0;
wire gating_params_ce0;
wire [1:0] gating_params_address0;
always @(posedge clk) if (gating_params_ce0)
    gating_params_q0 <= (gating_params_address0 < 3) ? coeff[438 + int'(gating_params_address0)][13:0] : 14'd0;
reg [13:0] gating_params_q1 = 0;
wire gating_params_ce1;
wire [1:0] gating_params_address1;
always @(posedge clk) if (gating_params_ce1)
    gating_params_q1 <= (gating_params_address1 < 3) ? coeff[438 + int'(gating_params_address1)][13:0] : 14'd0;
ResGRU dut (
    .IQ_seq_q0(IQ_seq_q0),
    .IQ_seq_q1(IQ_seq_q1),
    .OUT_seq_q0(15'd0),
    .OUT_seq_q1(15'd0),
    .W_inj_0_0(coeff[0][13:0]),
    .W_inj_0_1(coeff[1][13:0]),
    .W_inj_0_2(coeff[2][13:0]),
    .W_inj_0_3(coeff[3][13:0]),
    .W_inj_0_4(coeff[4][13:0]),
    .W_inj_0_5(coeff[5][13:0]),
    .W_inj_1_0(coeff[6][13:0]),
    .W_inj_1_1(coeff[7][13:0]),
    .W_inj_1_2(coeff[8][13:0]),
    .W_inj_1_3(coeff[9][13:0]),
    .W_inj_1_4(coeff[10][13:0]),
    .W_inj_1_5(coeff[11][13:0]),
    .W_inj_2_0(coeff[12][13:0]),
    .W_inj_2_1(coeff[13][13:0]),
    .W_inj_2_2(coeff[14][13:0]),
    .W_inj_2_3(coeff[15][13:0]),
    .W_inj_2_4(coeff[16][13:0]),
    .W_inj_2_5(coeff[17][13:0]),
    .W_inj_3_0(coeff[18][13:0]),
    .W_inj_3_1(coeff[19][13:0]),
    .W_inj_3_2(coeff[20][13:0]),
    .W_inj_3_3(coeff[21][13:0]),
    .W_inj_3_4(coeff[22][13:0]),
    .W_inj_3_5(coeff[23][13:0]),
    .W_inj_4_0(coeff[24][13:0]),
    .W_inj_4_1(coeff[25][13:0]),
    .W_inj_4_2(coeff[26][13:0]),
    .W_inj_4_3(coeff[27][13:0]),
    .W_inj_4_4(coeff[28][13:0]),
    .W_inj_4_5(coeff[29][13:0]),
    .b_inj_0(coeff[30][14:0]),
    .b_inj_1(coeff[31][14:0]),
    .b_inj_2(coeff[32][14:0]),
    .b_inj_3(coeff[33][14:0]),
    .b_inj_4(coeff[34][14:0]),
    .prelu_param(coeff[35][13:0]),
    .gating_params_q0(gating_params_q0),
    .gating_params_q1(gating_params_q1),
    .W_ir_0_0_0(coeff[36][13:0]),
    .W_ir_0_0_1(coeff[37][13:0]),
    .W_ir_0_0_2(coeff[38][13:0]),
    .W_ir_0_0_3(coeff[39][13:0]),
    .W_ir_0_0_4(coeff[40][13:0]),
    .W_ir_0_1_0(coeff[41][13:0]),
    .W_ir_0_1_1(coeff[42][13:0]),
    .W_ir_0_1_2(coeff[43][13:0]),
    .W_ir_0_1_3(coeff[44][13:0]),
    .W_ir_0_1_4(coeff[45][13:0]),
    .W_ir_0_2_0(coeff[46][13:0]),
    .W_ir_0_2_1(coeff[47][13:0]),
    .W_ir_0_2_2(coeff[48][13:0]),
    .W_ir_0_2_3(coeff[49][13:0]),
    .W_ir_0_2_4(coeff[50][13:0]),
    .W_ir_0_3_0(coeff[51][13:0]),
    .W_ir_0_3_1(coeff[52][13:0]),
    .W_ir_0_3_2(coeff[53][13:0]),
    .W_ir_0_3_3(coeff[54][13:0]),
    .W_ir_0_3_4(coeff[55][13:0]),
    .W_ir_0_4_0(coeff[56][13:0]),
    .W_ir_0_4_1(coeff[57][13:0]),
    .W_ir_0_4_2(coeff[58][13:0]),
    .W_ir_0_4_3(coeff[59][13:0]),
    .W_ir_0_4_4(coeff[60][13:0]),
    .W_ir_1_0_0(coeff[61][13:0]),
    .W_ir_1_0_1(coeff[62][13:0]),
    .W_ir_1_0_2(coeff[63][13:0]),
    .W_ir_1_0_3(coeff[64][13:0]),
    .W_ir_1_0_4(coeff[65][13:0]),
    .W_ir_1_1_0(coeff[66][13:0]),
    .W_ir_1_1_1(coeff[67][13:0]),
    .W_ir_1_1_2(coeff[68][13:0]),
    .W_ir_1_1_3(coeff[69][13:0]),
    .W_ir_1_1_4(coeff[70][13:0]),
    .W_ir_1_2_0(coeff[71][13:0]),
    .W_ir_1_2_1(coeff[72][13:0]),
    .W_ir_1_2_2(coeff[73][13:0]),
    .W_ir_1_2_3(coeff[74][13:0]),
    .W_ir_1_2_4(coeff[75][13:0]),
    .W_ir_1_3_0(coeff[76][13:0]),
    .W_ir_1_3_1(coeff[77][13:0]),
    .W_ir_1_3_2(coeff[78][13:0]),
    .W_ir_1_3_3(coeff[79][13:0]),
    .W_ir_1_3_4(coeff[80][13:0]),
    .W_ir_1_4_0(coeff[81][13:0]),
    .W_ir_1_4_1(coeff[82][13:0]),
    .W_ir_1_4_2(coeff[83][13:0]),
    .W_ir_1_4_3(coeff[84][13:0]),
    .W_ir_1_4_4(coeff[85][13:0]),
    .W_ir_2_0_0(coeff[86][13:0]),
    .W_ir_2_0_1(coeff[87][13:0]),
    .W_ir_2_0_2(coeff[88][13:0]),
    .W_ir_2_0_3(coeff[89][13:0]),
    .W_ir_2_0_4(coeff[90][13:0]),
    .W_ir_2_1_0(coeff[91][13:0]),
    .W_ir_2_1_1(coeff[92][13:0]),
    .W_ir_2_1_2(coeff[93][13:0]),
    .W_ir_2_1_3(coeff[94][13:0]),
    .W_ir_2_1_4(coeff[95][13:0]),
    .W_ir_2_2_0(coeff[96][13:0]),
    .W_ir_2_2_1(coeff[97][13:0]),
    .W_ir_2_2_2(coeff[98][13:0]),
    .W_ir_2_2_3(coeff[99][13:0]),
    .W_ir_2_2_4(coeff[100][13:0]),
    .W_ir_2_3_0(coeff[101][13:0]),
    .W_ir_2_3_1(coeff[102][13:0]),
    .W_ir_2_3_2(coeff[103][13:0]),
    .W_ir_2_3_3(coeff[104][13:0]),
    .W_ir_2_3_4(coeff[105][13:0]),
    .W_ir_2_4_0(coeff[106][13:0]),
    .W_ir_2_4_1(coeff[107][13:0]),
    .W_ir_2_4_2(coeff[108][13:0]),
    .W_ir_2_4_3(coeff[109][13:0]),
    .W_ir_2_4_4(coeff[110][13:0]),
    .W_iz_0_0_0(coeff[111][13:0]),
    .W_iz_0_0_1(coeff[112][13:0]),
    .W_iz_0_0_2(coeff[113][13:0]),
    .W_iz_0_0_3(coeff[114][13:0]),
    .W_iz_0_0_4(coeff[115][13:0]),
    .W_iz_0_1_0(coeff[116][13:0]),
    .W_iz_0_1_1(coeff[117][13:0]),
    .W_iz_0_1_2(coeff[118][13:0]),
    .W_iz_0_1_3(coeff[119][13:0]),
    .W_iz_0_1_4(coeff[120][13:0]),
    .W_iz_0_2_0(coeff[121][13:0]),
    .W_iz_0_2_1(coeff[122][13:0]),
    .W_iz_0_2_2(coeff[123][13:0]),
    .W_iz_0_2_3(coeff[124][13:0]),
    .W_iz_0_2_4(coeff[125][13:0]),
    .W_iz_0_3_0(coeff[126][13:0]),
    .W_iz_0_3_1(coeff[127][13:0]),
    .W_iz_0_3_2(coeff[128][13:0]),
    .W_iz_0_3_3(coeff[129][13:0]),
    .W_iz_0_3_4(coeff[130][13:0]),
    .W_iz_0_4_0(coeff[131][13:0]),
    .W_iz_0_4_1(coeff[132][13:0]),
    .W_iz_0_4_2(coeff[133][13:0]),
    .W_iz_0_4_3(coeff[134][13:0]),
    .W_iz_0_4_4(coeff[135][13:0]),
    .W_iz_1_0_0(coeff[136][13:0]),
    .W_iz_1_0_1(coeff[137][13:0]),
    .W_iz_1_0_2(coeff[138][13:0]),
    .W_iz_1_0_3(coeff[139][13:0]),
    .W_iz_1_0_4(coeff[140][13:0]),
    .W_iz_1_1_0(coeff[141][13:0]),
    .W_iz_1_1_1(coeff[142][13:0]),
    .W_iz_1_1_2(coeff[143][13:0]),
    .W_iz_1_1_3(coeff[144][13:0]),
    .W_iz_1_1_4(coeff[145][13:0]),
    .W_iz_1_2_0(coeff[146][13:0]),
    .W_iz_1_2_1(coeff[147][13:0]),
    .W_iz_1_2_2(coeff[148][13:0]),
    .W_iz_1_2_3(coeff[149][13:0]),
    .W_iz_1_2_4(coeff[150][13:0]),
    .W_iz_1_3_0(coeff[151][13:0]),
    .W_iz_1_3_1(coeff[152][13:0]),
    .W_iz_1_3_2(coeff[153][13:0]),
    .W_iz_1_3_3(coeff[154][13:0]),
    .W_iz_1_3_4(coeff[155][13:0]),
    .W_iz_1_4_0(coeff[156][13:0]),
    .W_iz_1_4_1(coeff[157][13:0]),
    .W_iz_1_4_2(coeff[158][13:0]),
    .W_iz_1_4_3(coeff[159][13:0]),
    .W_iz_1_4_4(coeff[160][13:0]),
    .W_iz_2_0_0(coeff[161][13:0]),
    .W_iz_2_0_1(coeff[162][13:0]),
    .W_iz_2_0_2(coeff[163][13:0]),
    .W_iz_2_0_3(coeff[164][13:0]),
    .W_iz_2_0_4(coeff[165][13:0]),
    .W_iz_2_1_0(coeff[166][13:0]),
    .W_iz_2_1_1(coeff[167][13:0]),
    .W_iz_2_1_2(coeff[168][13:0]),
    .W_iz_2_1_3(coeff[169][13:0]),
    .W_iz_2_1_4(coeff[170][13:0]),
    .W_iz_2_2_0(coeff[171][13:0]),
    .W_iz_2_2_1(coeff[172][13:0]),
    .W_iz_2_2_2(coeff[173][13:0]),
    .W_iz_2_2_3(coeff[174][13:0]),
    .W_iz_2_2_4(coeff[175][13:0]),
    .W_iz_2_3_0(coeff[176][13:0]),
    .W_iz_2_3_1(coeff[177][13:0]),
    .W_iz_2_3_2(coeff[178][13:0]),
    .W_iz_2_3_3(coeff[179][13:0]),
    .W_iz_2_3_4(coeff[180][13:0]),
    .W_iz_2_4_0(coeff[181][13:0]),
    .W_iz_2_4_1(coeff[182][13:0]),
    .W_iz_2_4_2(coeff[183][13:0]),
    .W_iz_2_4_3(coeff[184][13:0]),
    .W_iz_2_4_4(coeff[185][13:0]),
    .W_in_0_0_0(coeff[186][13:0]),
    .W_in_0_0_1(coeff[187][13:0]),
    .W_in_0_0_2(coeff[188][13:0]),
    .W_in_0_0_3(coeff[189][13:0]),
    .W_in_0_0_4(coeff[190][13:0]),
    .W_in_0_1_0(coeff[191][13:0]),
    .W_in_0_1_1(coeff[192][13:0]),
    .W_in_0_1_2(coeff[193][13:0]),
    .W_in_0_1_3(coeff[194][13:0]),
    .W_in_0_1_4(coeff[195][13:0]),
    .W_in_0_2_0(coeff[196][13:0]),
    .W_in_0_2_1(coeff[197][13:0]),
    .W_in_0_2_2(coeff[198][13:0]),
    .W_in_0_2_3(coeff[199][13:0]),
    .W_in_0_2_4(coeff[200][13:0]),
    .W_in_0_3_0(coeff[201][13:0]),
    .W_in_0_3_1(coeff[202][13:0]),
    .W_in_0_3_2(coeff[203][13:0]),
    .W_in_0_3_3(coeff[204][13:0]),
    .W_in_0_3_4(coeff[205][13:0]),
    .W_in_0_4_0(coeff[206][13:0]),
    .W_in_0_4_1(coeff[207][13:0]),
    .W_in_0_4_2(coeff[208][13:0]),
    .W_in_0_4_3(coeff[209][13:0]),
    .W_in_0_4_4(coeff[210][13:0]),
    .W_in_1_0_0(coeff[211][13:0]),
    .W_in_1_0_1(coeff[212][13:0]),
    .W_in_1_0_2(coeff[213][13:0]),
    .W_in_1_0_3(coeff[214][13:0]),
    .W_in_1_0_4(coeff[215][13:0]),
    .W_in_1_1_0(coeff[216][13:0]),
    .W_in_1_1_1(coeff[217][13:0]),
    .W_in_1_1_2(coeff[218][13:0]),
    .W_in_1_1_3(coeff[219][13:0]),
    .W_in_1_1_4(coeff[220][13:0]),
    .W_in_1_2_0(coeff[221][13:0]),
    .W_in_1_2_1(coeff[222][13:0]),
    .W_in_1_2_2(coeff[223][13:0]),
    .W_in_1_2_3(coeff[224][13:0]),
    .W_in_1_2_4(coeff[225][13:0]),
    .W_in_1_3_0(coeff[226][13:0]),
    .W_in_1_3_1(coeff[227][13:0]),
    .W_in_1_3_2(coeff[228][13:0]),
    .W_in_1_3_3(coeff[229][13:0]),
    .W_in_1_3_4(coeff[230][13:0]),
    .W_in_1_4_0(coeff[231][13:0]),
    .W_in_1_4_1(coeff[232][13:0]),
    .W_in_1_4_2(coeff[233][13:0]),
    .W_in_1_4_3(coeff[234][13:0]),
    .W_in_1_4_4(coeff[235][13:0]),
    .W_in_2_0_0(coeff[236][13:0]),
    .W_in_2_0_1(coeff[237][13:0]),
    .W_in_2_0_2(coeff[238][13:0]),
    .W_in_2_0_3(coeff[239][13:0]),
    .W_in_2_0_4(coeff[240][13:0]),
    .W_in_2_1_0(coeff[241][13:0]),
    .W_in_2_1_1(coeff[242][13:0]),
    .W_in_2_1_2(coeff[243][13:0]),
    .W_in_2_1_3(coeff[244][13:0]),
    .W_in_2_1_4(coeff[245][13:0]),
    .W_in_2_2_0(coeff[246][13:0]),
    .W_in_2_2_1(coeff[247][13:0]),
    .W_in_2_2_2(coeff[248][13:0]),
    .W_in_2_2_3(coeff[249][13:0]),
    .W_in_2_2_4(coeff[250][13:0]),
    .W_in_2_3_0(coeff[251][13:0]),
    .W_in_2_3_1(coeff[252][13:0]),
    .W_in_2_3_2(coeff[253][13:0]),
    .W_in_2_3_3(coeff[254][13:0]),
    .W_in_2_3_4(coeff[255][13:0]),
    .W_in_2_4_0(coeff[256][13:0]),
    .W_in_2_4_1(coeff[257][13:0]),
    .W_in_2_4_2(coeff[258][13:0]),
    .W_in_2_4_3(coeff[259][13:0]),
    .W_in_2_4_4(coeff[260][13:0]),
    .W_hn_0_0_0(coeff[261][13:0]),
    .W_hn_0_0_1(coeff[262][13:0]),
    .W_hn_0_0_2(coeff[263][13:0]),
    .W_hn_0_0_3(coeff[264][13:0]),
    .W_hn_0_0_4(coeff[265][13:0]),
    .W_hn_0_1_0(coeff[266][13:0]),
    .W_hn_0_1_1(coeff[267][13:0]),
    .W_hn_0_1_2(coeff[268][13:0]),
    .W_hn_0_1_3(coeff[269][13:0]),
    .W_hn_0_1_4(coeff[270][13:0]),
    .W_hn_0_2_0(coeff[271][13:0]),
    .W_hn_0_2_1(coeff[272][13:0]),
    .W_hn_0_2_2(coeff[273][13:0]),
    .W_hn_0_2_3(coeff[274][13:0]),
    .W_hn_0_2_4(coeff[275][13:0]),
    .W_hn_0_3_0(coeff[276][13:0]),
    .W_hn_0_3_1(coeff[277][13:0]),
    .W_hn_0_3_2(coeff[278][13:0]),
    .W_hn_0_3_3(coeff[279][13:0]),
    .W_hn_0_3_4(coeff[280][13:0]),
    .W_hn_0_4_0(coeff[281][13:0]),
    .W_hn_0_4_1(coeff[282][13:0]),
    .W_hn_0_4_2(coeff[283][13:0]),
    .W_hn_0_4_3(coeff[284][13:0]),
    .W_hn_0_4_4(coeff[285][13:0]),
    .W_hn_1_0_0(coeff[286][13:0]),
    .W_hn_1_0_1(coeff[287][13:0]),
    .W_hn_1_0_2(coeff[288][13:0]),
    .W_hn_1_0_3(coeff[289][13:0]),
    .W_hn_1_0_4(coeff[290][13:0]),
    .W_hn_1_1_0(coeff[291][13:0]),
    .W_hn_1_1_1(coeff[292][13:0]),
    .W_hn_1_1_2(coeff[293][13:0]),
    .W_hn_1_1_3(coeff[294][13:0]),
    .W_hn_1_1_4(coeff[295][13:0]),
    .W_hn_1_2_0(coeff[296][13:0]),
    .W_hn_1_2_1(coeff[297][13:0]),
    .W_hn_1_2_2(coeff[298][13:0]),
    .W_hn_1_2_3(coeff[299][13:0]),
    .W_hn_1_2_4(coeff[300][13:0]),
    .W_hn_1_3_0(coeff[301][13:0]),
    .W_hn_1_3_1(coeff[302][13:0]),
    .W_hn_1_3_2(coeff[303][13:0]),
    .W_hn_1_3_3(coeff[304][13:0]),
    .W_hn_1_3_4(coeff[305][13:0]),
    .W_hn_1_4_0(coeff[306][13:0]),
    .W_hn_1_4_1(coeff[307][13:0]),
    .W_hn_1_4_2(coeff[308][13:0]),
    .W_hn_1_4_3(coeff[309][13:0]),
    .W_hn_1_4_4(coeff[310][13:0]),
    .W_hn_2_0_0(coeff[311][13:0]),
    .W_hn_2_0_1(coeff[312][13:0]),
    .W_hn_2_0_2(coeff[313][13:0]),
    .W_hn_2_0_3(coeff[314][13:0]),
    .W_hn_2_0_4(coeff[315][13:0]),
    .W_hn_2_1_0(coeff[316][13:0]),
    .W_hn_2_1_1(coeff[317][13:0]),
    .W_hn_2_1_2(coeff[318][13:0]),
    .W_hn_2_1_3(coeff[319][13:0]),
    .W_hn_2_1_4(coeff[320][13:0]),
    .W_hn_2_2_0(coeff[321][13:0]),
    .W_hn_2_2_1(coeff[322][13:0]),
    .W_hn_2_2_2(coeff[323][13:0]),
    .W_hn_2_2_3(coeff[324][13:0]),
    .W_hn_2_2_4(coeff[325][13:0]),
    .W_hn_2_3_0(coeff[326][13:0]),
    .W_hn_2_3_1(coeff[327][13:0]),
    .W_hn_2_3_2(coeff[328][13:0]),
    .W_hn_2_3_3(coeff[329][13:0]),
    .W_hn_2_3_4(coeff[330][13:0]),
    .W_hn_2_4_0(coeff[331][13:0]),
    .W_hn_2_4_1(coeff[332][13:0]),
    .W_hn_2_4_2(coeff[333][13:0]),
    .W_hn_2_4_3(coeff[334][13:0]),
    .W_hn_2_4_4(coeff[335][13:0]),
    .b_ir_0_q0(b_ir_0_q0),
    .b_ir_0_q1(b_ir_0_q1),
    .b_ir_1_q0(b_ir_1_q0),
    .b_ir_1_q1(b_ir_1_q1),
    .b_ir_2_q0(b_ir_2_q0),
    .b_ir_2_q1(b_ir_2_q1),
    .b_hr_0_q0(b_hr_0_q0),
    .b_hr_0_q1(b_hr_0_q1),
    .b_hr_1_q0(b_hr_1_q0),
    .b_hr_1_q1(b_hr_1_q1),
    .b_hr_2_q0(b_hr_2_q0),
    .b_hr_2_q1(b_hr_2_q1),
    .b_iz_0_q0(b_iz_0_q0),
    .b_iz_0_q1(b_iz_0_q1),
    .b_iz_1_q0(b_iz_1_q0),
    .b_iz_1_q1(b_iz_1_q1),
    .b_iz_2_q0(b_iz_2_q0),
    .b_iz_2_q1(b_iz_2_q1),
    .b_hz_0_q0(b_hz_0_q0),
    .b_hz_0_q1(b_hz_0_q1),
    .b_hz_1_q0(b_hz_1_q0),
    .b_hz_1_q1(b_hz_1_q1),
    .b_hz_2_q0(b_hz_2_q0),
    .b_hz_2_q1(b_hz_2_q1),
    .b_in_0_q0(b_in_0_q0),
    .b_in_0_q1(b_in_0_q1),
    .b_in_1_q0(b_in_1_q0),
    .b_in_1_q1(b_in_1_q1),
    .b_in_2_q0(b_in_2_q0),
    .b_in_2_q1(b_in_2_q1),
    .b_hn_0_q0(b_hn_0_q0),
    .b_hn_0_q1(b_hn_0_q1),
    .b_hn_1_q0(b_hn_1_q0),
    .b_hn_1_q1(b_hn_1_q1),
    .b_hn_2_q0(b_hn_2_q0),
    .b_hn_2_q1(b_hn_2_q1),
    .W_out_0_0(coeff[336][13:0]),
    .W_out_0_1(coeff[337][13:0]),
    .W_out_0_2(coeff[338][13:0]),
    .W_out_0_3(coeff[339][13:0]),
    .W_out_0_4(coeff[340][13:0]),
    .W_out_1_0(coeff[341][13:0]),
    .W_out_1_1(coeff[342][13:0]),
    .W_out_1_2(coeff[343][13:0]),
    .W_out_1_3(coeff[344][13:0]),
    .W_out_1_4(coeff[345][13:0]),
    .b_out_0(coeff[346][14:0]),
    .b_out_1(coeff[347][14:0]),
    .segment_start(seg),
    .ap_clk(clk),
    .ap_rst(rst),
    .ap_start(start),
    .W_hr_0_q0(14'd0),
    .W_hr_1_q0(14'd0),
    .W_hr_2_q0(14'd0),
    .W_hz_0_q0(14'd0),
    .W_hz_1_q0(14'd0),
    .W_hz_2_q0(14'd0),
    .b_ir_0_ce0(b_ir_0_ce0),
    .b_ir_0_address0(b_ir_0_address0),
    .b_ir_0_ce1(b_ir_0_ce1),
    .b_ir_0_address1(b_ir_0_address1),
    .b_ir_1_ce0(b_ir_1_ce0),
    .b_ir_1_address0(b_ir_1_address0),
    .b_ir_1_ce1(b_ir_1_ce1),
    .b_ir_1_address1(b_ir_1_address1),
    .b_ir_2_ce0(b_ir_2_ce0),
    .b_ir_2_address0(b_ir_2_address0),
    .b_ir_2_ce1(b_ir_2_ce1),
    .b_ir_2_address1(b_ir_2_address1),
    .b_hr_0_ce0(b_hr_0_ce0),
    .b_hr_0_address0(b_hr_0_address0),
    .b_hr_0_ce1(b_hr_0_ce1),
    .b_hr_0_address1(b_hr_0_address1),
    .b_hr_1_ce0(b_hr_1_ce0),
    .b_hr_1_address0(b_hr_1_address0),
    .b_hr_1_ce1(b_hr_1_ce1),
    .b_hr_1_address1(b_hr_1_address1),
    .b_hr_2_ce0(b_hr_2_ce0),
    .b_hr_2_address0(b_hr_2_address0),
    .b_hr_2_ce1(b_hr_2_ce1),
    .b_hr_2_address1(b_hr_2_address1),
    .b_iz_0_ce0(b_iz_0_ce0),
    .b_iz_0_address0(b_iz_0_address0),
    .b_iz_0_ce1(b_iz_0_ce1),
    .b_iz_0_address1(b_iz_0_address1),
    .b_iz_1_ce0(b_iz_1_ce0),
    .b_iz_1_address0(b_iz_1_address0),
    .b_iz_1_ce1(b_iz_1_ce1),
    .b_iz_1_address1(b_iz_1_address1),
    .b_iz_2_ce0(b_iz_2_ce0),
    .b_iz_2_address0(b_iz_2_address0),
    .b_iz_2_ce1(b_iz_2_ce1),
    .b_iz_2_address1(b_iz_2_address1),
    .b_hz_0_ce0(b_hz_0_ce0),
    .b_hz_0_address0(b_hz_0_address0),
    .b_hz_0_ce1(b_hz_0_ce1),
    .b_hz_0_address1(b_hz_0_address1),
    .b_hz_1_ce0(b_hz_1_ce0),
    .b_hz_1_address0(b_hz_1_address0),
    .b_hz_1_ce1(b_hz_1_ce1),
    .b_hz_1_address1(b_hz_1_address1),
    .b_hz_2_ce0(b_hz_2_ce0),
    .b_hz_2_address0(b_hz_2_address0),
    .b_hz_2_ce1(b_hz_2_ce1),
    .b_hz_2_address1(b_hz_2_address1),
    .b_in_0_ce0(b_in_0_ce0),
    .b_in_0_address0(b_in_0_address0),
    .b_in_0_ce1(b_in_0_ce1),
    .b_in_0_address1(b_in_0_address1),
    .b_in_1_ce0(b_in_1_ce0),
    .b_in_1_address0(b_in_1_address0),
    .b_in_1_ce1(b_in_1_ce1),
    .b_in_1_address1(b_in_1_address1),
    .b_in_2_ce0(b_in_2_ce0),
    .b_in_2_address0(b_in_2_address0),
    .b_in_2_ce1(b_in_2_ce1),
    .b_in_2_address1(b_in_2_address1),
    .b_hn_0_ce0(b_hn_0_ce0),
    .b_hn_0_address0(b_hn_0_address0),
    .b_hn_0_ce1(b_hn_0_ce1),
    .b_hn_0_address1(b_hn_0_address1),
    .b_hn_1_ce0(b_hn_1_ce0),
    .b_hn_1_address0(b_hn_1_address0),
    .b_hn_1_ce1(b_hn_1_ce1),
    .b_hn_1_address1(b_hn_1_address1),
    .b_hn_2_ce0(b_hn_2_ce0),
    .b_hn_2_address0(b_hn_2_address0),
    .b_hn_2_ce1(b_hn_2_ce1),
    .b_hn_2_address1(b_hn_2_address1),
    .gating_params_ce0(gating_params_ce0),
    .gating_params_address0(gating_params_address0),
    .gating_params_ce1(gating_params_ce1),
    .gating_params_address1(gating_params_address1),
    .ap_ready(ap_ready),
    .ap_done(ap_done),
    .IQ_seq_ce0(IQ_seq_ce0),
    .IQ_seq_ce1(IQ_seq_ce1),
    .IQ_seq_address0(IQ_seq_address0),
    .IQ_seq_address1(IQ_seq_address1),
    .OUT_seq_ce0(OUT_seq_ce0),
    .OUT_seq_ce1(OUT_seq_ce1),
    .OUT_seq_we0(OUT_seq_we0),
    .OUT_seq_we1(OUT_seq_we1),
    .OUT_seq_address0(OUT_seq_address0),
    .OUT_seq_address1(OUT_seq_address1),
    .OUT_seq_d0(OUT_seq_d0),
    .OUT_seq_d1(OUT_seq_d1)
);
