import re,sys,collections
t=open(sys.argv[1]).read()
pat=re.compile(r'tennm_lcell_comb #\((.*?)\)\s*\n?\s*(\\\S+)\s*\((.*?)\);',re.S)
pat=re.compile(r'(\\\S+) \(\n// Equation.*?\n\n(.*?)\);\n(.*?)(?=// Location|\Z)',re.S)
C=collections.Counter();ex={}
# parse generically: instance name, ports, then params that precede the instance
for m in re.finditer(r'tennm_lcell_comb #\((?P<p>.*?)\)\n(?P<n>\\\S+) \((?P<b>.*?)\);\n',t,re.S):
    b=m['b'];ports=dict(re.findall(r'^\s*\.(\w+)\((.*?)\)[,\s]*$',b,re.M))
    last=re.search(r'\.shareout\((.*)',b)
    ar= (ports.get('sumout','')!='' or ports.get('cout','')!='')
    used=[k for k in 'abcdefgh' if ports.get('data'+k,'gnd') not in('gnd','vcc','!gnd','!vcc','')]
    bank=re.match(r'\\(\w+)',m['n'])[1]
    mask=re.search(r"64'h(\w+)",m['p'])[1]
    k=(bank,'arith' if ar else 'comb',''.join(used),'combout_used' if ports.get('combout','') else '')
    C[k]+=1; ex.setdefault(k,(m['n'],mask,ports))
for k,v in sorted(C.items()): print(v,k,ex[k][1])
for want in sys.argv[2:]:
    n=0
    for m in re.finditer(r'tennm_lcell_comb #\((?P<p>.*?)\)\n(?P<n>\\\S+) \((?P<b>.*?)\);\n',t,re.S):
        if want in m['n'] and n<5:
            n+=1; print(m['n'],re.search(r"64'h(\w+)",m['p'])[1]); print('   ',[l.strip() for l in m['b'].split('\n') if re.search(r'data[a-f]\((?!gnd)|cin|sumout|cout|combout',l) and l.strip().startswith('.')])
