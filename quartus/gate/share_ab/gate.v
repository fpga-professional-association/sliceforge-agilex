module bit1(input a,b,c,d,y,ci, output s,co,m);
 tennm_lcell_comb #(.extended_lut("off"),.shared_arith("off"),.lut_mask(64'h0000000096006996))
  u(.dataa(a),.datab(b),.datac(c),.datad(d),.cin(ci),.sumout(s),.cout(co),.combout());
 assign m=y;
endmodule
module gate(input CLK_25M_C, output reg LED1);
 (* preserve *) reg [79:0] x=1; (* preserve *) reg [31:0] q; wire [16:0] c; wire [15:0] s,m; assign c[0]=1'b0; genvar i;
 generate for(i=0;i<16;i=i+1) begin: g
  bit1 b(x[5*(i-i%2)],x[5*(i-i%2)+1],x[5*i+2],x[5*i+3],x[5*i+4],c[i],s[i],c[i+1],m[i]); end endgenerate
 always @(posedge CLK_25M_C) begin x<={x[78:0],~(x[79]^x[78]^x[42]^x[41])}; q<={m,s}; LED1<=^q; end
endmodule
