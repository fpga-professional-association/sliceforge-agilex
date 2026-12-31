// Self-checking: exhaustive over a and b, product compared with the simulator's own a*b.
module tb; parameter W=8; reg [W-1:0] a,b; wire [2*W-1:0] p; integer i,j,bad=0;
 generate if(W==4) sf_mul4 u(a,b,p); else sf_mul8 u(a,b,p); endgenerate
 wire [2*W-1:0] ref_p={{W{1'b0}},a}*b;
 initial begin for(i=0;i<(1<<W);i=i+1) for(j=0;j<(1<<W);j=j+1) begin a=i;b=j;#1; if(p!==ref_p) begin bad=bad+1; if(bad<4) $display("BAD %0d*%0d=%0d",a,b,p); end end
 $display("W=%0d vectors=%0d errors=%0d",W,1<<(2*W),bad); $finish; end
endmodule
