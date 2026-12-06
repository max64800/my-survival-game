import sys
p="events_ep01.py"; s=open(p,encoding="utf-8").read()
key, before = sys.argv[1], sys.argv[2]
lines=s.split("\n"); i=[k for k,l in enumerate(lines) if l.startswith(f'ev("{key}"')][0]; L=lines.pop(i)
j=[k for k,l in enumerate(lines) if l.startswith(before)][0]; lines.insert(j,L)
open(p,"w",encoding="utf-8").write("\n".join(lines))
