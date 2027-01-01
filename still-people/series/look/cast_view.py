"""Character sheet in the new look. python3 cast_view.py <out.png> jo,ruth  (front, three-quarter, face)"""
import sys; from puppet import *; import puppet
STOOP=dict(chest=(17,0,2),neck=(10,0,0),head=(-20,0,5),hr=dict(p=(-.30,-.16,.90),f=(0,-.1,-1),n=(1,.0,0),fist='hold'),hl=dict(p=(.30,-.16,.92),f=(0,-.1,-1),n=(-1,0,0),fist='hold'))
out,who=sys.argv[1:3]; W=who.split(','); start(300*len(W)*2,760,16); world('#8d8a84',.35)
m=mat('#b9b1a2','paint'); box((0,0,-.05),(40,40,.1),m,0); box((0,3,3),(40,.1,8),m,0)
for i,w in enumerate(W):
    for j,y in enumerate((0,42)): x=(i*2+j)*.78; P=Puppet(getattr(puppet,w.upper())); P.pose(dict(at=(x,0,0),yaw=y,**(STOOP if w=='guard' else {}))); P.face()
n=len(W)*2; c=(n-1)*.39; area((c-2.5,-3.5,3.6),(c,0,1),1.6,190,'#fff0dc'); area((c+3,-2,2.5),(c,0,1),1.5,60,'#cfe0ff'); cam((c,-7.2,1.25),(c,0,.93),16.2); bpy.context.scene.render.filepath=out; bpy.ops.render.render(write_still=True)
