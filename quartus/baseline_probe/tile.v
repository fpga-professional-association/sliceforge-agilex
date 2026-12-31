module t_dense33(input [47:0] x, output [17:0] p);
 wire [16:0] f={1'b0,(x[45]^x[46]^x[47]),(x[42]^x[43]^x[44]),(x[39]^x[40]^x[41]),(x[36]^x[37]^x[38]),(x[33]^x[34]^x[35]),(x[30]^x[31]^x[32]),(x[27]^x[28]^x[29]),(x[24]^x[25]^x[26]),(x[21]^x[22]^x[23]),(x[18]^x[19]^x[20]),(x[15]^x[16]^x[17]),(x[12]^x[13]^x[14]),(x[9]^x[10]^x[11]),(x[6]^x[7]^x[8]),(x[3]^x[4]^x[5]),(x[0]^x[1]^x[2])};
 wire [16:0] g={((x[45]&x[46])|(x[45]&x[47])|(x[46]&x[47])),((x[42]&x[43])|(x[42]&x[44])|(x[43]&x[44])),((x[39]&x[40])|(x[39]&x[41])|(x[40]&x[41])),((x[36]&x[37])|(x[36]&x[38])|(x[37]&x[38])),((x[33]&x[34])|(x[33]&x[35])|(x[34]&x[35])),((x[30]&x[31])|(x[30]&x[32])|(x[31]&x[32])),((x[27]&x[28])|(x[27]&x[29])|(x[28]&x[29])),((x[24]&x[25])|(x[24]&x[26])|(x[25]&x[26])),((x[21]&x[22])|(x[21]&x[23])|(x[22]&x[23])),((x[18]&x[19])|(x[18]&x[20])|(x[19]&x[20])),((x[15]&x[16])|(x[15]&x[17])|(x[16]&x[17])),((x[12]&x[13])|(x[12]&x[14])|(x[13]&x[14])),((x[9]&x[10])|(x[9]&x[11])|(x[10]&x[11])),((x[6]&x[7])|(x[6]&x[8])|(x[7]&x[8])),((x[3]&x[4])|(x[3]&x[5])|(x[4]&x[5])),((x[0]&x[1])|(x[0]&x[2])|(x[1]&x[2])),1'b0};
 assign p=f+g;
endmodule
module c_t_dense33(input clk,si,output so); (* preserve *) reg [47:0] x; (* preserve *) reg [17:0] q; reg [17:0] s; wire [17:0] p;
 t_dense33 t(x,p); always @(posedge clk) begin x<={x[46:0],si}; q<=p; s<={s[16:0],x[47]}^q; end assign so=s[17]; endmodule
module t_fast32(input [39:0] x, output [17:0] p);
 wire [16:0] f={1'b0,(x[38]^x[39]),(x[35]^x[36]^x[37]),(x[33]^x[34]),(x[30]^x[31]^x[32]),(x[28]^x[29]),(x[25]^x[26]^x[27]),(x[23]^x[24]),(x[20]^x[21]^x[22]),(x[18]^x[19]),(x[15]^x[16]^x[17]),(x[13]^x[14]),(x[10]^x[11]^x[12]),(x[8]^x[9]),(x[5]^x[6]^x[7]),(x[3]^x[4]),(x[0]^x[1]^x[2])};
 wire [16:0] g={((x[38]&x[39])),((x[35]&x[36])|(x[35]&x[37])|(x[36]&x[37])),((x[33]&x[34])),((x[30]&x[31])|(x[30]&x[32])|(x[31]&x[32])),((x[28]&x[29])),((x[25]&x[26])|(x[25]&x[27])|(x[26]&x[27])),((x[23]&x[24])),((x[20]&x[21])|(x[20]&x[22])|(x[21]&x[22])),((x[18]&x[19])),((x[15]&x[16])|(x[15]&x[17])|(x[16]&x[17])),((x[13]&x[14])),((x[10]&x[11])|(x[10]&x[12])|(x[11]&x[12])),((x[8]&x[9])),((x[5]&x[6])|(x[5]&x[7])|(x[6]&x[7])),((x[3]&x[4])),((x[0]&x[1])|(x[0]&x[2])|(x[1]&x[2])),1'b0};
 assign p=f+g;
endmodule
module c_t_fast32(input clk,si,output so); (* preserve *) reg [39:0] x; (* preserve *) reg [17:0] q; reg [17:0] s; wire [17:0] p;
 t_fast32 t(x,p); always @(posedge clk) begin x<={x[38:0],si}; q<=p; s<={s[16:0],x[39]}^q; end assign so=s[17]; endmodule
module t_two22(input [31:0] x, output [17:0] p);
 wire [16:0] f={1'b0,(x[30]^x[31]),(x[28]^x[29]),(x[26]^x[27]),(x[24]^x[25]),(x[22]^x[23]),(x[20]^x[21]),(x[18]^x[19]),(x[16]^x[17]),(x[14]^x[15]),(x[12]^x[13]),(x[10]^x[11]),(x[8]^x[9]),(x[6]^x[7]),(x[4]^x[5]),(x[2]^x[3]),(x[0]^x[1])};
 wire [16:0] g={((x[30]&x[31])),((x[28]&x[29])),((x[26]&x[27])),((x[24]&x[25])),((x[22]&x[23])),((x[20]&x[21])),((x[18]&x[19])),((x[16]&x[17])),((x[14]&x[15])),((x[12]&x[13])),((x[10]&x[11])),((x[8]&x[9])),((x[6]&x[7])),((x[4]&x[5])),((x[2]&x[3])),((x[0]&x[1])),1'b0};
 assign p=f+g;
endmodule
module c_t_two22(input clk,si,output so); (* preserve *) reg [31:0] x; (* preserve *) reg [17:0] q; reg [17:0] s; wire [17:0] p;
 t_two22 t(x,p); always @(posedge clk) begin x<={x[30:0],si}; q<=p; s<={s[16:0],x[31]}^q; end assign so=s[17]; endmodule
module t_raw2(input [63:0] x, output [17:0] p);
 wire [16:0] f={1'b0,(x[60]&x[61]),(x[56]&x[57]),(x[52]&x[53]),(x[48]&x[49]),(x[44]&x[45]),(x[40]&x[41]),(x[36]&x[37]),(x[32]&x[33]),(x[28]&x[29]),(x[24]&x[25]),(x[20]&x[21]),(x[16]&x[17]),(x[12]&x[13]),(x[8]&x[9]),(x[4]&x[5]),(x[0]&x[1])};
 wire [16:0] g={1'b0,(x[62]&x[63]),(x[58]&x[59]),(x[54]&x[55]),(x[50]&x[51]),(x[46]&x[47]),(x[42]&x[43]),(x[38]&x[39]),(x[34]&x[35]),(x[30]&x[31]),(x[26]&x[27]),(x[22]&x[23]),(x[18]&x[19]),(x[14]&x[15]),(x[10]&x[11]),(x[6]&x[7]),(x[2]&x[3])};
 assign p=f+g;
endmodule
module c_t_raw2(input clk,si,output so); (* preserve *) reg [63:0] x; (* preserve *) reg [17:0] q; reg [17:0] s; wire [17:0] p;
 t_raw2 t(x,p); always @(posedge clk) begin x<={x[62:0],si}; q<=p; s<={s[16:0],x[63]}^q; end assign so=s[17]; endmodule
module tile(input CLK_25M_C, output reg LED1); reg [31:0] l=1;
 wire [8:0] w0; assign w0[0]=l[3]; genvar g0; generate for(g0=0;g0<8;g0=g0+1) begin: b_t_dense33 c_t_dense33 c(CLK_25M_C,w0[g0],w0[g0+1]); end endgenerate
 wire [8:0] w1; assign w1[0]=l[5]; genvar g1; generate for(g1=0;g1<8;g1=g1+1) begin: b_t_fast32 c_t_fast32 c(CLK_25M_C,w1[g1],w1[g1+1]); end endgenerate
 wire [8:0] w2; assign w2[0]=l[7]; genvar g2; generate for(g2=0;g2<8;g2=g2+1) begin: b_t_two22 c_t_two22 c(CLK_25M_C,w2[g2],w2[g2+1]); end endgenerate
 wire [8:0] w3; assign w3[0]=l[9]; genvar g3; generate for(g3=0;g3<8;g3=g3+1) begin: b_t_raw2 c_t_raw2 c(CLK_25M_C,w3[g3],w3[g3+1]); end endgenerate
 always @(posedge CLK_25M_C) begin l<={l[30:0],~(l[31]^l[21]^l[1]^l[0])}; LED1<=w0[8]^w1[8]^w2[8]^w3[8]; end
endmodule
