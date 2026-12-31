import sys,re,collections
f,leaf=sys.argv[1],sys.argv[2]
top=None;d=collections.defaultdict(list);on=False
for l in open(f,errors='ignore'):
    if l.startswith('; Fitter Resource Utilization by Entity'): on=True
    if not on or not l.startswith(';'): continue
    c=[x for x in l.split(';')]
    n=c[1]
    if len(c)<8: continue
    ind=len(n)-len(n.lstrip()); nm=n.strip()
    if ind==4: top=nm
    if re.fullmatch(leaf,nm):
        d[top].append((float(c[2].split('(')[0]),float(c[3].split('(')[0]),int(c[7].split('(')[0])))
for k,v in sorted(d.items()):
    m=[sum(x)/len(v) for x in zip(*v)]
    print(k,'n=%d needed=%.1f placed=%.1f aluts=%.1f'%(len(v),*m))
