"""Split 'a; for x in y: b' one-liners whose block continues on the next, deeper-indented line."""
import re,sys
for f in sys.argv[1:]:
    L=open(f).read().split('\n');out=[]
    for i,l in enumerate(L):
        ind=len(l)-len(l.lstrip('\t'));n=next((x for x in L[i+1:] if x.strip()),'');ni=len(n)-len(n.lstrip('\t'))
        body=l.strip()
        if body and not body.startswith('#') and ni>ind and not re.search(r'[:\(\[\{,\\]\s*(#.*)?$',body):
            m=re.search(r'(^|; )(for \w+(?:: \w+)? in |if |while )',body)
            if m:
                s=m.start()+(2 if m.group(1) else 0);d=0;e=None
                h=re.match(r'for \w+(?:: \w+)? in |if |while ',body[s:]).end()+s
                for k in range(h,len(body)):
                    c=body[k]
                    if c in '([{':d+=1
                    elif c in ')]}':d-=1
                    elif c==':' and d==0 and body[k+1:k+2]==' ':e=k;break
                if e:
                    if body[:s].strip('; '):out.append('\t'*ind+body[:s].rstrip('; '))
                    out.append('\t'*ind+body[s:e+1]);out.append('\t'*(ind+1)+body[e+2:]);print(f,i+1);continue
        out.append(l)
    open(f,'w').write('\n'.join(out))
# one-line `func f(): body` followed by an indented line: move the body down
import re as _re
for f in sys.argv[1:]:
    L=open(f).read().split('\n');out=[];ch=False
    for i,p in enumerate(L):
        m=_re.match(r'^(\t*)((?:static )?func \w+\(.*?\) -> [\w\[\], .]+:) (\S.*)$',p)
        n=L[i+1] if i+1<len(L) else ''
        if m and _re.match('^'+m[1]+'\t+\\S',n): out+= [m[1]+m[2],m[1]+'\t'+m[3]];ch=True
        else: out.append(p)
    if ch: open(f,'w').write('\n'.join(out))
