"""Ashland Avenue at noon. The street runs along Y, we look north (+Y). Road 7.2 m wide, pavements to x=6.4 each side."""
from sets import *
def sky(top='#4f86b8',e=1.):
    w=bpy.context.scene.world; n=w.node_tree.nodes; l=w.node_tree.links; b=n['Background']; co=n.new('ShaderNodeTexCoord'); sp=n.new('ShaderNodeSeparateXYZ'); r=n.new('ShaderNodeValToRGB'); l.new(co.outputs['Generated'],sp.inputs[0]); l.new(sp.outputs['Z'],r.inputs[0]); l.new(r.outputs[0],b.inputs[0]); b.inputs[1].default_value=e
    for p,c in zip((r.color_ramp.elements[0],r.color_ramp.elements[1]),('#d9d8c6',top)): p.color=hexc(c)
    r.color_ramp.elements[0].position=.0; r.color_ramp.elements[1].position=.45
def sun(rot,e=3.4,col='#fff0d2',ang=.9): d=bpy.data.lights.new('sun','SUN'); d.energy=e; d.color=hexc(col)[:3]; d.angle=D(ang); o=bpy.data.objects.new('sun',d); bpy.context.scene.collection.objects.link(o); o.rotation_euler=[D(a) for a in rot]; return o
def words(t,size,loc,rot,c,par=None,sp=1.1,ex=.006): cu=bpy.data.curves.new('t','FONT'); cu.body=t; cu.size=size; cu.align_x='CENTER'; cu.align_y='CENTER'; cu.extrude=ex; cu.space_character=sp; o=bpy.data.objects.new('t',cu); bpy.context.scene.collection.objects.link(o); o.rotation_euler=[D(a) for a in rot]; o.location=loc; o.data.materials.append(mat(c)); o.parent=par; return o
def shop(sd,y0,y1,H,wall_,trim,sign=None,awn=None,door_y=None): # one front; sd=1 east, -1 west. Its face is the plane x=sd*6.4
    X=sd*6.4; L=y1-y0; c=(y0+y1)/2; W=mat(wall_); T=mat(trim,'wood'); G=mat('#26343a','gloss'); dy=door_y if door_y is not None else y0+.9
    a,b=dy-.62,dy+.62; B=lambda y,z,w,h,m,d=.3,o=0,bv=.01: box((X+sd*(d/2+o),y,z),(d,w,h),m,bv)
    for p,q in((y0,a),(b,y1)):
        if q-p>.3:
            B((p+q)/2,.30,q-p,.60,T); B((p+q)/2,2.72,q-p,.30,W)
            if q-p>1.2: B((p+q)/2,1.58,q-p-.24,1.96,G,.1,.10); [B(y,1.58,.14,1.96,T) for y in(p+.07,q-.07)]; B((p+q)/2,1.58,.05,1.96,T,.2,.04)
            else: B((p+q)/2,1.58,q-p,1.96,W)
    B(dy,2.72,1.24,.30,W); B(c,2.87+(H-2.87)/2,L,H-2.87,W); B(c,H+.06,L+.06,.16,T,.45,-.1); B(c,3.02,L,.10,T,.40,-.08)
    for q in(-1,1): box((X+sd*.55,dy+q*.60,1.28),(1.1,.06,2.56),T,.004) # the deep doorway
    box((X+sd*1.1,dy,1.28),(.06,1.2,2.56),mat(trim,'wood',grain='z'),.006); box((X+sd*1.05,dy,1.55),(.04,.72,1.3),mat('#39494c','gloss'),.004); box((X+sd*.5,dy,.06),(1.0,1.2,.12),mat('#a79f90'),.006); ball((X+sd*1.0,dy+.42,1.05),(.03,.03,.03),mat('#b88a3e','metal'),None,12)
    n=max(2,int(L//1.7))
    for i in range(n):
        y=y0+(i+.5)*L/n
        if H>5: B(y,4.35,.86,1.45,mat('#e6dcc4'),.1,-.04); B(y,4.35,.70,1.28,G,.1,-.07); B(y,4.35,.72,.05,mat('#e6dcc4'),.1,-.09); B(y,3.58,1.0,.09,T,.25,-.13)
    if sign: box((X-sd*.05,c,3.33),(.08,min(L-.5,len(sign)*.30+.5),.42),mat(trim),.01); words(sign,.27,(X-sd*.10,c,3.33),(90,0,-90*sd),'#f0e4c6')
    if awn:
        k=max(4,int(L/.42))
        for i in range(k): u,v=y0+.15+(L-.3)*i/k,y0+.15+(L-.3)*(i+1)/k; m=mat(awn if i%2 else '#e9dfc6','cloth'); P=[V((X-sd*.02,u,2.92)),V((X-sd*.02,v,2.92)),V((X-sd*1.35,v,2.38)),V((X-sd*1.35,u,2.38)),V((X-sd*1.35,v,2.20)),V((X-sd*1.35,u,2.20))]; obj('awn',P,[(0,1,2,3),(3,2,4,5)],m)
def tree(x,y,h=5.,s=1): 
    rod((x,y,0),(x,y,h*.5),.13,mat('#5a4030','wood'),n=8); rd=random.Random(s)
    for i in range(9): lump((x+rd.uniform(-.9,.9),y+rd.uniform(-.9,.9),h*.62+rd.uniform(-.4,1.1)),[rd.uniform(.7,1.05)]*3,mat(['#5d7340','#6c7f45','#52683c'][i%3],'cloth'),(0,0,0),2,None,.16,s*10+i)
def street(far=True):
    A=mat('#6b6862'); P=mat('#b9b0a0'); K=mat('#a59d8f'); WT=mat('#d6cfbd')
    obj('road',[V((-3.6,-14,0)),V((3.6,-14,0)),V((3.6,90,0)),V((-3.6,90,0))],[(0,1,2,3)],A)
    for q in(-1,1):
        box((q*(3.6+.10),38,.06),(.20,104,.15),K,.02); box((q*(3.8+1.4),38,.055),(2.8,104,.14),P,.005)
        for i in range(-9,40): box((q*5.2,i*1.5,.1262),(2.8,.018,.002),mat('#8f8779'),0)
    for i in range(8): box((-3.08+i*.88,0,.003),(.46,2.5,.006),WT,.002)
    for i in range(14): box((0,5+i*4.4,.003),(.11,2.0,.006),mat('#c9a24a'),.002)
    for y in(-1.9,1.9): box((0,y,.003),(7.0,.20,.006),WT,.002)
    rd=random.Random(2)
    for i in range(7): x,y=rd.uniform(-3,3),rd.uniform(-6,16); a=rd.uniform(0,6); pts=[(x+j*.35*math.cos(a)+rd.uniform(-.08,.08),y+j*.35*math.sin(a)+rd.uniform(-.08,.08)) for j in range(7)]; [rod((*p,.001),(*q,.001),.008,mat('#4d4b48'),n=4) for p,q in zip(pts,pts[1:])]
    shop(1,-13,-5.2,6.0,'#b9785a','#4c5d55','HARDWARE',None); shop(1,-5.2,1.9,5.6,'#cdbb93','#5f3c26','SHOES','#9c4a2a',door_y=-2.6)
    shop(1,5.3,12,6.3,'#9f6a50','#3f4f4a','BAKERY','#4d6f60'); shop(1,12,20,5.4,'#c9ab7c','#6a4630','DRUGS','#b0793a'); shop(1,20,31,6.6,'#8d6a55','#4a5a50')
    box((7.4,3.6,-.01),(8.2,3.4,.26),mat('#8d877b'),.01); box((11,3.6,2.6),(.2,3.4,5.4),mat('#8f6a52'),.01) # the alley the milk van waits in
    shop(-1,-13,-4,5.5,'#c2a274','#5d4030','CAFE','#a55a30'); shop(-1,-4,4,6.2,'#a8745a','#41524c','SAVINGS & LOAN'); shop(-1,4,11.5,5.5,'#d0c3a0','#7a4a2e','RADIO  TV','#57756a'); shop(-1,11.5,20,6.4,'#96705a','#4a3a2c'); shop(-1,20,31,5.6,'#bfa77f','#5b6a58')
    for i,(x,y) in enumerate([(-4.4,8.5),(4.5,16),(-4.5,21),(4.6,27),(-5,36),(5,38),(-7,44),(7,46),(-3.5,62),(3.5,64),(-9,58),(9,57),(0,70)]): tree(x,y,5+.4*(i%3),i+1)
    for i in range(7): box((math.copysign(8.5,(-1)**i)+rd.uniform(-1,1),37+i*4.5,2.4),(6,6,4.8),mat(['#d9cfb4','#a9b5a2','#c79a72'][i%3]),.02)
    wd=mat('#5b4636','wood')
    for y in(7,24,41): rod((4.15,y,0),(4.15,y,7.4),.11,wd,n=8); box((4.15,y,7.0),(1.8,.10,.12),wd)
    for x in(3.4,4.9):
        for a,b in((7,24),(24,41),(-12,7)): q=[(x,a+(b-a)*i/10,7.1-.5*4*(i/10)*(1-i/10)) for i in range(11)]; [rod(u,v,.012,mat('#201d1a'),n=4) for u,v in zip(q,q[1:])]
    # flag: still moving when nobody is
    rod((-4.3,2.9,0),(-4.3,2.9,5.6),.035,mat('#cfcabd','metal')); F=[]; n=9
    for j in range(7): F.append(obj('flag',[V((0,0,0))]*(2*n),[(i,i+1,n+i+1,n+i) for i in range(n-1)],mat(['#9c3f26','#e6dcc4'][j%2],'cloth')))
    box((4.15,-5.6,.55),(.34,.34,.86),mat('#a33f26'),.02); ball((4.15,-5.6,1.0),(.17,.17,.10),mat('#a33f26'),None,14); rod((4.15,-5.6,.1),(4.15,-5.6,.95),.11,mat('#a33f26'),n=10) # hydrant
    sky(); world_e(.95); sun((38,-26,0),5.6); return dict(flag=F)
def world_e(e): bpy.context.scene.world.node_tree.nodes['Background'].inputs[1].default_value=e
def wave(F,t):
    n=9
    for j,o in enumerate(F):
        for i in range(n):
            x=i/(n-1)*1.25; 
            for k in(0,1): z=5.45-(j+k)*.115-.10*x; o.data.vertices[k*n+i].co=V((-4.27+x*.93,2.9+.13*x*math.sin(x*5.2-t*5.+z*.8),z+.03*x*math.sin(x*4-t*5)))
        o.data.update()
def wheel(c,r,w,par,tyre='#1d1a18',hub='#cfcabd'): a=empty('wheel',par); a.location=c; loft([[V((x,math.sin(i*math.tau/18)*q,math.cos(i*math.tau/18)*q)) for i in range(18)] for x,q in((-w/2,r*.93),(-w/2+.02,r),(w/2-.02,r),(w/2,r*.93))],mat(tyre),0,a); loft([[V((x,math.sin(i*math.tau/10)*r*.52,math.cos(i*math.tau/10)*r*.52)) for i in range(10)] for x in(-w/2-.012,w/2+.012)],mat(hub,'metal'),.004,a); return a
def sedan(c='#7d6a4a'): # nose toward -Y. A heavy old saloon; sun on the glass, so nobody can be seen driving
    E=empty('car'); m=mat(c,'gloss'); ch=mat('#cfcabd','metal'); g=mat('#a9bcc4','gloss'); R=lambda y,w,z0,z1:[V((-w,y,z0)),V((w,y,z0)),V((w,y,z1-.06)),V((w*.90,y,z1)),V((-w*.90,y,z1)),V((-w,y,z1-.06))]
    loft([R(-2.55,.86,.36,.78),R(-2.45,.93,.30,.86),R(-.9,.96,.28,.96),R(1.2,.96,.28,.96),R(2.4,.92,.32,.90),R(2.55,.86,.40,.82)],m,.03,E)
    loft([[V((-.84,-.95,.95)),V((.84,-.95,.95)),V((.86,1.35,.95)),V((-.86,1.35,.95))],[V((-.66,-.25,1.42)),V((.66,-.25,1.42)),V((.68,.85,1.42)),V((-.68,.85,1.42))]],m,.02,E)
    f=lambda u,v:V((-.84+.18*v+u*(1.68-.36*v),-.95+.70*v-.012,.95+.47*v)); obj('screen',[f(.06,.10),f(.94,.10),f(.92,.90),f(.08,.90)],[(0,1,2,3)],g,par=E)
    for q in(-1,1): obj('side',[V((q*(.855-.19*v)+q*.006,y0+(y1-y0)*v,.95+.47*v)) for v,y0,y1 in((.12,-.72,-.1),(.12,1.15,.75),(.88,1.15,.75),(.88,-.72,-.1))],[(0,1,2,3)],g,par=E)
    box((0,-2.59,.60),(1.10,.05,.20),ch,.008,par=E); [box((-.5+i*.125,-2.62,.60),(.02,.02,.18),mat('#2a2622'),0,par=E) for i in range(9)]; box((0,-2.66,.36),(1.86,.16,.15),ch,.03,par=E); box((0,2.62,.42),(1.84,.14,.15),ch,.03,par=E); box((0,-2.755,.36),(.34,.012,.11),mat('#d9b25a'),.002,par=E)
    for q in(-1,1): [ball((q*(.70-.0*i),-2.57,.64),(.10,.05,.10),mat('#f3ead0','gloss'),E,16) for i in(0,)]; loft([[V((q*.70+math.sin(a)*.125,y,.64+math.cos(a)*.125)) for a in [i*math.tau/18 for i in range(18)]] for y in(-2.585,-2.54)],ch,.004,E)
    W=[wheel((q*.84,y,.33),.33,.20,E) for q in(-1,1) for y in(-1.62,1.55)]; return dict(root=E,wheels=W)
def van(): # milk van, nose toward -Y, doorway open on both sides
    E=empty('van'); m=mat('#e0d8c2','gloss'); b=mat('#3f6a78','gloss'); g=mat('#a9bcc4','gloss'); dk=mat('#2a2622'); ch=mat('#cfcabd','metal')
    box((0,.95,1.30),(1.80,2.7,1.75),m,.05,par=E); box((0,-.95,.62),(1.78,1.5,.45),b,.05,par=E); box((0,-.95,2.12),(1.78,1.5,.12),m,.04,par=E); box((0,.95,.62),(1.84,2.7,.14),b,.02,par=E); box((0,-1.66,1.05),(1.76,.10,.46),m,.02,par=E); box((0,-1.66,1.66),(1.60,.04,.78),g,.01,par=E)
    for q in(-1,1): box((q*.84,-1.64,1.60),(.09,.10,1.05),m,.01,par=E); box((q*.84,-.42,1.50),(.06,.10,1.3),m,.01,par=E); loft([[V((q*.62+math.sin(a)*.13,y,.82+math.cos(a)*.13)) for a in [i*math.tau/16 for i in range(16)]] for y in(-1.76,-1.70)],mat('#f3ead0','gloss'),.01,E)
    box((0,-1.78,.45),(1.80,.10,.14),ch,.02,par=E); box((.30,-.55,.98),(.50,.50,.12),mat('#5a3524','cloth'),.03,par=E)
    for q in(-1,1): words('WELLER DAIRY',.30,(q*.915,.95,1.55),(90,0,90*q),'#3f6a78',E); words('FRESH AT YOUR DOOR',.13,(q*.915,.95,1.22),(90,0,90*q),'#9c4a2a',E)
    L=empty('brake',E); L.location=(.62,-.95,.86); rod((0,0,0),(0,0,.42),.016,ch,L,12); ball((0,0,.45),(.034,.034,.042),mat('#16120f','gloss'),L,16); box((.62,-.95,.86),(.07,.22,.05),dk,.006,par=E); rod((.30,-1.30,.90),(.30,-1.12,1.20),.018,dk,E); loft([[V((.30+math.sin(a)*r,-1.10+math.cos(a)*r*.45,1.21+math.cos(a)*r*.85+e)) for a in [i*math.tau/20 for i in range(20)]] for r,e in((.20,0),(.18,.0))],dk,.004,E)
    W=[wheel((q*.80,y,.36),.36,.18,E) for q in(-1,1) for y in(-1.15,1.55)]; return dict(root=E,wheels=W,brake=L)
def bridge(): # balsa, two blocks. Ruth's
    E=empty('bridge'); b=mat('#dcc797','wood',grain='x'); g=mat('#e8dcae')
    for y in(-.045,.045):
        for a,c in(((-.20,0),(.20,0)),((-.13,.10),(.13,.10)),((-.20,0),(-.13,.10)),((.20,0),(.13,.10)),((-.13,.10),(-.065,0)),((-.065,0),(0,.10)),((0,.10),(.065,0)),((.065,0),(.13,.10))): rod((a[0],y,a[1]),(c[0],y,c[1]),.0065,b,E,4)
        for x in(-.13,0,.13): box((x,y,.10),(.028,.015,.022),g,.002,par=E)
        for x in(-.065,.065): box((x,y,0),(.028,.015,.022),g,.002,par=E)
    for x in(-.2,-.1,0,.1,.2): rod((x,-.045,0),(x,.045,0),.006,b,E,4)
    for x in(-.13,0,.13): rod((x,-.045,.1),(x,.045,.1),.006,b,E,4)
    return E
