// 16 copies of each multiplier between preserved registers. d = plain a*b in logic, s = generated SliceForge-style netlist.
module mul_def #(parameter W=8)(input [W-1:0] a,b, output [2*W-1:0] p);
  (* multstyle="logic" *) wire [2*W-1:0] t = a*b; assign p=t;
endmodule
module cell1 #(parameter W=8, F=0)(input clk, si, output so);
  (* preserve *) reg [2*W-1:0] x; (* preserve *) reg [2*W-1:0] q; reg [2*W-1:0] s; wire [2*W-1:0] p;
  generate if (F==0) begin: g mul_def #(W) m(x[W-1:0],x[2*W-1:W],p); end
  else if (W==12) begin: g sf_mul12 m(x[W-1:0],x[2*W-1:W],p); end
  else begin: g sf_mul16 m(x[W-1:0],x[2*W-1:W],p); end endgenerate
  always @(posedge clk) begin x<={x[2*W-2:0],si}; q<=p; s<={s[2*W-2:0],x[2*W-1]}^q; end
  assign so=s[2*W-1];
endmodule
module bank #(parameter W=8, F=0, N=16)(input clk, si, output so);
  wire [N:0] c; assign c[0]=si; assign so=c[N]; genvar i;
  generate for(i=0;i<N;i=i+1) begin: u cell1 #(W,F) k(clk,c[i],c[i+1]); end endgenerate
endmodule
module compare(input CLK_25M_C, output reg LED1);
  reg [31:0] l=1; wire [3:0] o;
  always @(posedge CLK_25M_C) begin l<={l[30:0],~(l[31]^l[21]^l[1]^l[0])}; LED1<=^o; end
  bank #(12,0) d12(CLK_25M_C,l[3],o[0]); bank #(12,1) s12(CLK_25M_C,l[5],o[1]);
  bank #(16,0) d16(CLK_25M_C,l[7],o[2]); bank #(16,1) s16(CLK_25M_C,l[9],o[3]);
endmodule
