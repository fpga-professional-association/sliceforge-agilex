// Self-checking: every pair of corner operands plus 200,000 random vectors, against the simulator's a*b.
module tb; parameter W=12; reg [W-1:0] a,b; wire [2*W-1:0] p; integer i,j,bad=0,n=0,seed=1;
 generate if(W==12) sf_mul12 u(a,b,p); else sf_mul16 u(a,b,p); endgenerate
 wire [2*W-1:0] ref_p={{W{1'b0}},a}*b;
 function [W-1:0] corner(input integer k); // 0, all ones, walking one, walking zero, low masks, alternating
  if(k==0) corner=0; else if(k==1) corner=~0; else if(k<2+W) corner=1<<(k-2); else if(k<2+2*W) corner=~(1<<(k-2-W));
  else if(k<2+3*W) corner=(1<<(k-2-2*W))-1; else if(k==2+3*W) corner={W/2{2'b01}}; else corner={W/2{2'b10}}; endfunction
 task check; begin #1; n=n+1; if(p!==ref_p) begin bad=bad+1; if(bad<4) $display("BAD %0d*%0d=%0d",a,b,p); end end endtask
 initial begin for(i=0;i<4+3*W;i=i+1) for(j=0;j<4+3*W;j=j+1) begin a=corner(i);b=corner(j);check; end
 for(i=0;i<200000;i=i+1) begin a=$random(seed);b=$random(seed);check; end
 $display("W=%0d vectors=%0d errors=%0d",W,n,bad); $finish; end
endmodule
