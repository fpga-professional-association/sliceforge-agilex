"""Site-granular ILP for unsigned multipliers on Agilex 3 ALMs, after SliceForge (arXiv 2612.44618).

Original code; the heap-state formulation follows the paper. Cost unit: one ALUT = half an ALM.
Fabric rules (from exported Quartus 26.1 cells):
  A1 an adder bit uses one ALUT and computes F0+F1+cin, F0 and F1 functions of the SAME four inputs
  A2 that ALUT has no second usable output, so a majority bit costs its own ALUT
  A3 a <=5-input function costs one ALUT, a 6-input function two (optimistic: ignores the 8-pin ALM limit)
Known gap: the two adder bits of one ALM always share ports A and B and see at most six distinct inputs
(quartus/alm_inputs.py, about 7,000 placed ALMs). The model does not enforce that, so its counts are optimistic.
A chain column absorbs two entries (raw product = 2 pins, heap bit = 1 pin, 4 pins total), or three heap bits
if the next column spends three of its pins recomputing their majority (the paper's "fast" idea).
The triple option pools pins over all chains in a column, so extra=True is a lower bound, not always buildable.
"""
import sys, json, time, math
import numpy as np
from scipy.optimize import milp, LinearConstraint, Bounds
from scipy.sparse import coo_matrix

def rect(r, s):
    n = ((2**r-1)*(2**s-1)).bit_length(); w = r+s; sites = 0
    for k in range(n):
        dep = sum(any((((m&(2**r-1))*(m>>r))>>k ^ (((m^(1<<v))&(2**r-1))*((m^(1<<v))>>r))>>k)&1
                      for m in range(2**w)) for v in range(w))
        sites += 1 if dep <= 5 else 2
    return n, sites

def solve(W, S, tl, extra=True):
    N = 2*W; lo=[]; hi=[]; cost=[]; rows=[]; rl=[]; ru=[]
    def var(u, c=0.0):
        lo.append(0); hi.append(u); cost.append(c); return len(lo)-1
    def con(t, a, b): rows.append(t); rl.append(a); ru.append(b)
    inf = np.inf
    shapes = [(r,s) for r in range(1,6) for s in range(1,6) if r+s <= 6]
    cover = {(i,j):[] for i in range(W) for j in range(W)}; g0=[[] for _ in range(N)]
    for r,s in shapes:
        n, c = rect(r,s)
        for i in range(W-r+1):
            for j in range(W-s+1):
                x = var(1,c)
                for a in range(r):
                    for b in range(s): cover[i+a,j+b].append((x,1))
                for k in range(n): g0[i+j+k].append((x,1))
    o0=[[] for _ in range(N)]
    for (i,j),t in cover.items():
        x = var(1); o0[i+j].append((x,1)); con(t+[(x,1)],1,1)
    O=[[var(inf) for _ in range(N)] for _ in range(S+1)]; G=[[var(inf) for _ in range(N)] for _ in range(S+1)]
    for j in range(N):
        con([(O[0][j],1)]+[(x,-1) for x,_ in o0[j]],0,0); con([(G[0][j],1)]+[(x,-1) for x,_ in g0[j]],0,0)
        con([(O[S][j],1)],0,0); con([(G[S][j],1)],0,1)
    comps=[(m,g) for m in range(4) for g in range(7) if 2*m+g<=6 and m+g>=3]
    for s in range(S):
        use_o=[[] for _ in range(N)]; use_g=[[] for _ in range(N)]; gen=[[] for _ in range(N)]
        for m,g in comps:
            n=(m+g).bit_length(); c=n*(1 if 2*m+g<=5 else 2)
            for j in range(N-n+1):
                x=var(inf,c); use_o[j].append((x,m)); use_g[j].append((x,g))
                for b in range(n): gen[j+b].append((x,1))
        Z=[[] for _ in range(N)]
        for c0 in range(N):
            for L in range(1,N-c0+1):
                end=c0+L                       # carry-out lands in column `end`; dropped at the top
                x=var(inf, L+(1 if end<N else 0))
                for j in range(c0,end): Z[j].append((x,1)); gen[j].append((x,1))
                if end<N: gen[end].append((x,1)); Z[end]=Z[end]   # closing bit has no addends
        T=[var(inf if extra else 0) for _ in range(N)]
        for j in range(N):
            tg,to=var(inf),var(inf); use_g[j].append((tg,1)); use_o[j].append((to,1))
            neg=lambda k:[(x,-k*a) for x,a in Z[j]]
            prev=[(T[j-1],3)] if j else []
            con([(tg,1),(to,2)]+prev+neg(4),-inf,0)
            con([(tg,1),(to,1),(T[j],-1)]+([(T[j-1],1)] if j else [])+neg(2),-inf,0)
            con([(T[j],1)]+([(T[j-1],1)] if j else [])+neg(1),-inf,0)
            if j+1<N:      # a triple needs its chain to continue into the next column
                con([(T[j],1)]+[(x,-1) for x,_ in Z[j+1]],-inf,0)
            con(use_o[j]+[(O[s][j],-1)],-inf,0); con(use_g[j]+[(G[s][j],-1)],-inf,0)
        for j in range(N):
            con([(O[s+1][j],1),(O[s][j],-1)]+use_o[j],0,0)
            con([(G[s+1][j],1),(G[s][j],-1)]+use_g[j]+[(x,-a) for x,a in gen[j]],0,0)
    I=[];J=[];V=[]
    for r,t in enumerate(rows):
        for x,a in t: I.append(r);J.append(x);V.append(a)
    A=coo_matrix((V,(I,J)),shape=(len(rows),len(lo))).tocsr()
    t0=time.time()
    r=milp(np.array(cost),constraints=LinearConstraint(A,rl,ru),bounds=Bounds(lo,hi),integrality=np.ones(len(lo)),
           options=dict(time_limit=tl,mip_rel_gap=1e-4))
    return dict(W=W,S=S,extra=extra,sites=None if r.x is None else int(round(r.fun)),
                bound=None if r.mip_dual_bound is None else math.ceil(r.mip_dual_bound-1e-6),
                seconds=round(time.time()-t0,1),status=r.message[:60],vars=len(lo),cons=len(rows))
if __name__=='__main__':
    W,S,tl=map(int,sys.argv[1:4]); print(json.dumps(solve(W,S,tl)),flush=True)
