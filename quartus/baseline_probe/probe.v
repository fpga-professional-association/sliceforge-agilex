module mul_def #(parameter W=8)(input [W-1:0] a,b, output [2*W-1:0] p);
  (* multstyle="logic" *) wire [2*W-1:0] t = a*b; assign p=t;
endmodule
(* altera_attribute="-name FRACTAL_SYNTHESIS ON" *)
module mul_fra #(parameter W=8)(input [W-1:0] a,b, output [2*W-1:0] p);
  (* multstyle="logic" *) wire [2*W-1:0] t = a*b; assign p=t;
endmodule
module cell1 #(parameter W=8, F=0)(input clk, si, output so);
  (* preserve *) reg [2*W-1:0] x; (* preserve *) reg [2*W-1:0] q; reg [2*W-1:0] s; wire [2*W-1:0] p;
  generate if (F) begin: g mul_fra #(W) m(x[W-1:0],x[2*W-1:W],p); end
  else begin: g mul_def #(W) m(x[W-1:0],x[2*W-1:W],p); end endgenerate
  always @(posedge clk) begin x<={x[2*W-2:0],si}; q<=p; s<={s[2*W-2:0],x[2*W-1]}^q; end
  assign so=s[2*W-1];
endmodule
module bank #(parameter W=8, F=0, N=16)(input clk, si, output so);
  wire [N:0] c; assign c[0]=si; assign so=c[N]; genvar i;
  generate for(i=0;i<N;i=i+1) begin: u cell1 #(W,F) k(clk,c[i],c[i+1]); end endgenerate
endmodule
module probe(input CLK_25M_C, output reg LED1);
  reg [31:0] l=1; wire [7:0] o;
  always @(posedge CLK_25M_C) begin l<={l[30:0],~(l[31]^l[21]^l[1]^l[0])}; LED1<=^o; end
  bank #(4,0) d4(CLK_25M_C,l[3],o[0]);   bank #(4,1) f4(CLK_25M_C,l[5],o[1]);
  bank #(8,0) d8(CLK_25M_C,l[7],o[2]);   bank #(8,1) f8(CLK_25M_C,l[9],o[3]);
  bank #(12,0) d12(CLK_25M_C,l[11],o[4]); bank #(12,1) f12(CLK_25M_C,l[13],o[5]);
  bank #(16,0) d16(CLK_25M_C,l[15],o[6]); bank #(16,1) f16(CLK_25M_C,l[17],o[7]);
endmodule
