"""Loop: compile, and turn 'var x :=' into an untyped 'var x =' wherever the compiler says it cannot infer. Then print what is left."""
import re,subprocess
subprocess.run(['timeout','90','godot','--headless','--audio-driver','Dummy','--import'],capture_output=True)
for it in range(12):
    o=subprocess.run(['timeout','60','godot','--headless','--audio-driver','Dummy','res://tests/compile.tscn'],capture_output=True,text=True);t=o.stdout+o.stderr
    hits=set(re.findall(r'Cannot infer the type of "(\w+)" variable.*?\n\s+at: GDScript::reload \(res://(\S+?):(\d+)\)',t));n=0
    for v,f,l in hits:
        L=open(f).read().split('\n');i=int(l)-1;s=re.sub(r'\bvar %s\s*:='%v,'var %s ='%v,L[i])
        if s!=L[i]:L[i]=s;open(f,'w').write('\n'.join(L));n+=1
    if not n:break
e=re.findall(r'((?:SCRIPT ERROR: )?(?:Parse|Compile) Error: .*)\n\s+at: \S+ \((\S+)\)',t);seen=[]
for a,b in e:
    if 'Could not resolve' in a or 'Could not parse global' in a or 'depended' in a:continue
    s=b.replace('res://','')+'  '+a.split('Error: ')[-1]
    if s not in seen:seen.append(s)
print('\n'.join(seen[:30]));print([l for l in t.split('\n') if l.startswith('OK') or l.startswith('ERROR failed')])
