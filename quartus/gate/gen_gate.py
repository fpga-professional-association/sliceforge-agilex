"""Go/no-go: can one Agilex 3 adder bit see a fifth signal, or export a second function?
P occupies lut_mask[15:0] and G lut_mask[31:16], indexed by {d,c,b,a} (seen in exported netlists).
Variants, all with legal masks (P = F0^F1, G = F0&F1), F0 = a^b^c:
  ctl  F1 = d                        four inputs, control, must compile
  five_e / five_f  F1 = d & y        y on datae / dataf, mask repeated per y value
  dual sum as ctl, combout = maj(a,b,c), i.e. the paper's dense tile in one cell
"""
import os
def tables(f0,f1):
    P=G=0
    for i in range(16):
        a,b,c,d=[(i>>k)&1 for k in range(4)]
        x,y=f0(a,b,c,d),f1(a,b,c,d); P|=(x^y)<<i; G|=(x&y)<<i
    return P|G<<16
x3=lambda a,b,c,d:a^b^c
ctl=tables(x3,lambda a,b,c,d:d); y0=tables(x3,lambda a,b,c,d:0)
maj=sum(((1 if bin(i&7).count('1')>=2 else 0)<<i) for i in range(16)); maj32=maj|maj<<16
V={'ctl':(ctl,'',''),'five_e':(ctl<<32|y0,'.datae(y),',''),'five_f':(ctl<<32|y0,'.dataf(y),',''),
   'dual':(maj32<<32|ctl,'.dataf(1\'b0),','m')}
base=open('gate.qsf.in').read()
for n,(m,p5,cb) in V.items():
    os.makedirs(n,exist_ok=True)
    open(n+'/gate.v','w').write(f"""module bit1(input a,b,c,d,y,ci, output s,co,m);
 tennm_lcell_comb #(.extended_lut("off"),.shared_arith("off"),.lut_mask(64'h{m:016X}))
  u(.dataa(a),.datab(b),.datac(c),.datad(d),{p5}.cin(ci),.sumout(s),.cout(co),.combout({cb}));
 {"" if cb else "assign m=y;"}
endmodule
module gate(input CLK_25M_C, output reg LED1);
 (* preserve *) reg [79:0] x=1; (* preserve *) reg [31:0] q; wire [16:0] c; wire [15:0] s,m; assign c[0]=1'b0; genvar i;
 generate for(i=0;i<16;i=i+1) begin: g
  bit1 b(x[5*i],x[5*i+1],x[5*i+2],x[5*i+3],x[5*i+4],c[i],s[i],c[i+1],m[i]); end endgenerate
 always @(posedge CLK_25M_C) begin x<={{x[78:0],~(x[79]^x[78]^x[42]^x[41])}}; q<={{m,s}}; LED1<=^q; end
endmodule
""")
    open(n+'/gate.qsf','w').write(base); open(n+'/gate.qpf','w').write('PROJECT_REVISION = "gate"\n')
    open(n+'/gate.sdc','w').write('create_clock -name clk -period 40.000 [get_ports CLK_25M_C]\nderive_clock_uncertainty\n')
