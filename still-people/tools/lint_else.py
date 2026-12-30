#!/usr/bin/env python3
"""GDScript binds else/elif to the innermost one-line `if` above it. Flag every place where that could surprise.
Usage: tools/lint_else.py [--fix] files..."""
import re,sys
fix='--fix' in sys.argv; bad=0
import glob
files=[a for a in sys.argv[1:] if a!="--fix"] or glob.glob("scripts/**/*.gd",recursive=True)+glob.glob("tests/*.gd")
for f in files:
    L=open(f).read().split('\n'); out=[]; ch=False
    for i,p in enumerate(L):
        n=L[i+1] if i+1<len(L) else ''
        t=re.match(r'^\t*',p)[0]; m=re.match(r'^(\t*)(elif|else)\b',n)
        q=re.sub(r'"[^"]*"',lambda s:'"'+'_'*(len(s[0])-2)+'"',p)
        hit=False
        if m and m[1]==t:
            heads=[x for x in re.finditer(r'(?:(?<=^)|(?<=: )|(?<=; ))(?:if|elif) ',q[len(t):])]
            hit=len(heads)>1
        if not hit: out.append(p); continue
        bad+=1; print(f'{f}:{i+1}: {n.strip()[:50]!r} binds to the inner if')
        if fix:
            h=heads[0].start()+len(t); pre=p[len(t):h].rstrip('; ').strip()
            # colon that ends the outer condition
            d=0; j=h
            while not(q[j]==':' and d==0): d+= (q[j] in '([{')-(q[j] in ')]}'); j+=1
            if pre: out.append(t+pre)
            out+= [t+p[h:j+1], t+'\t'+p[j+1:].strip()]; ch=True
    if ch: open(f,'w').write('\n'.join(out))
sys.exit(1 if bad and not fix else 0)
