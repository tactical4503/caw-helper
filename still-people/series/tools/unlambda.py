#!/usr/bin/env python3
"""A one-line lambda in GDScript swallows every statement after it. This puts each on its own line. series/tools/unlambda.py file.gd ..."""
import re,sys
def split(l):
    ind=re.match(r'\t*',l)[0]; m=re.search(r'var \w+ := func\(',l)
    if not m or l.rstrip().endswith(':'): return [l]
    out=[]; pre=l[len(ind):m.start()].rstrip()
    if pre.endswith(';'): out.append(ind+pre[:-1].rstrip())
    elif pre: return [l]
    rest=l[m.start():]; r=rest.find('return ')
    if r<0: return [l]
    d=0; q=None
    for i in range(r,len(rest)):
        c=rest[i]
        if q: q=None if c==q else q
        elif c in '"\'': q=c
        elif c in '([{': d+=1
        elif c in ')]}': d-=1
        elif c==';' and d==0: return out+[ind+rest[:i]]+split(ind+rest[i+1:].lstrip())
    return out+[ind+rest]
for f in sys.argv[1:]:
    s=open(f).read(); n='\n'.join(x for l in s.split('\n') for x in split(l))
    if n!=s: open(f,'w').write(n)
