#!/usr/bin/env python3
"""series/tools/join.py <out dir> <frames dir>:<count> ...   Lines the shots up as one run of frames. Links, not copies. Stops if a frame is missing."""
import os,sys
out=sys.argv[1]; os.makedirs(out,exist_ok=True); n=0
for a in sys.argv[2:]:
    d,c=a.rsplit(':',1)
    for i in range(int(c)):
        s=os.path.abspath(f'{d}/{i:04d}.png'); t=f'{out}/{n:04d}.png'; n+=1
        if not os.path.exists(s): sys.exit(f'missing {s}')
        if os.path.lexists(t): os.remove(t)
        os.symlink(s,t)
print(n,'frames')
