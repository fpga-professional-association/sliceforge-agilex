# distinct inputs per ALM for ALMs holding two arithmetic cells, from the exported netlist (locations: _N/6 = ALM)
import re,sys,collections
t=open(sys.argv[1]).read(); A=collections.defaultdict(list)
for m in re.finditer(r'// Location: (\S+)_N(\d+)\ntennm_lcell_comb #\((?P<p>.*?)\)\n(?P<n>\\\S+) \((?P<b>.*?)\);\n',t,re.S):
    P=dict(re.findall(r'^\s*\.(\w+)\((.*?)\)[,\s]*$',m['b'],re.M))
    if P.get('sumout') or P.get('cout'):
        A[m[1],int(m[2])//6].append({k[-1]:P[k].strip('~! ') for k in ('dataa','datab','datac','datad') if P.get(k,'gnd').strip('~! ') not in('gnd','vcc','VCC','GND')})
H=collections.Counter(); sh=collections.Counter()
for v in A.values():
    if len(v)==2:
        s=[set(x.values()) for x in v]; H[(len(s[0]),len(s[1]),len(s[0]|s[1]))]+=1
        sh[tuple(k for k in 'abcd' if k in v[0] and k in v[1] and v[0][k]!=v[1][k])]+=1
print('(inputs bit0, bit1, distinct in ALM): count',dict(H)); print('ports that differ between the two bits:',dict(sh))
