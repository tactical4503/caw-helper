"""Look test 1. python3 test1.py <out> <first> <last> <step> [w h spp]   Frames are 24 a second, drawn on twos."""
import sys,os,json,time
from sets import *
out,a,b,st=sys.argv[1],*map(int,sys.argv[2:5]); w,h,spp=(map(int,sys.argv[5:8]) if len(sys.argv)>7 else (540,960,16)); LIP=json.load(open('/tmp/lk/lips.json')) if os.path.exists('/tmp/lk/lips.json') else {}
CUT=[0,3.6,7.0,9.0,13.2,17.0]; L=lambda f:LIP.get(str(f),0.)
def driver(par): # screwdriver in the fist, along the thumb
    o=empty('sd',par); loft([oval((0,0,-.055),.013,.013,8),oval((0,0,.0),.016,.016,8),oval((0,0,.045),.011,.011,8)],mat('#b5432a','gloss'),.003,o); rod((0,0,.045),(0,0,.15),.0038,mat('#b9b4aa','metal'),o); return o
def setup(n):
    s=start(w,h,spp); s.render.threads_mode='FIXED'; s.render.threads=int(os.environ.get('TH','4'))
    if n<2:
        X=dict(K=kitchen()); world('#50607c',.14); X['lamp']=pendant(-.15,-.45,2.10,26); window(-2.0,-.6,1.5,1.2,1.1,90); area((-2.0,-1.3,1.7),(.2,.3,1.3),1.1,60,'#a9c4ea'); area((1.2,-2.0,1.7),(.1,.4,1.35),.9,11,'#ffdcb4'); area((-.9,3.6,2.2),(-.8,2,.8),.5,3.,'#8fa8d8')
        A=X['A']=Puppet(HOLLIS); d=driver(A.b['ha_r']); d.location=(0,-.022,-.078); d.rotation_euler=(0,D(-90),0); return X
    if n in(2,3):
        X=dict(D=hall()); world('#5a6884',.20); X['peep']=spot((.598,.0,1.62),EYE if n==3 else (.05,0,1.655),8 if n==3 else 12,20,'#ffe6bc',.003,.25); X['gap']=area((.585,0,.03),(-1,0,.0),.06,5,'#ffe2b0',.8)
        if n==2: area((-1.3,-1.7,2.25),(.2,0,1.2),.6,26,'#ffdcb4'); area((-3.4,-.6,1.9),(.4,0,1.2),.9,14,'#9ab4e4')
        else:
            for o in bpy.data.objects:
                if o.type=='MESH' and (o.parent==X['D'] or min(v[0] for v in o.bound_box)>.5): o.visible_camera=False; o.visible_shadow=False; o.visible_diffuse=False
            area((1.1,-.9,1.75),(0,0,1.5),.45,7.5,'#ffd6a6'); area((.9,1.0,1.9),(0,0,1.5),.5,2.0,'#a8bce6'); area((-3.5,-.6,1.9),(-.2,0,1.4),.8,20,'#8fb0ea'); area((-2.4,-.8,2.3),(-2.6,.6,1.0),.5,6,'#ffd0a0')
        X['beam']=loft([oval((0,0,0),.004,.004,12),oval((0,0,-.46),.038 if n==3 else .06,.038 if n==3 else .06,12)],beam(),0); X['beam'].location=(.595,0,1.62); X['beam'].rotation_euler=(V((.598,0,1.62))-V(EYE)).to_track_quat('Z','Y').to_euler(); X['beam'].visible_shadow=False; X['A']=Puppet(HOLLIS); return X
    X=dict(slip=studio()); world('#8899aa',.20); X['A']=Puppet(HAL); area((-1.5,-2.5,2.6),(0,0,1.3),.8,84,'#fff0dc'); area((1.9,-2.0,2.0),(0,0,1.2),.9,17,'#cfe0ff'); area((0,-.2,3.3),(0,1.2,2.0),.8,13,'#fff2e0',spread=100); return X
def beam():
    m=bpy.data.materials.new('beam'); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; n.clear(); o=n.new('ShaderNodeOutputMaterial'); mx=n.new('ShaderNodeMixShader'); t=n.new('ShaderNodeBsdfTransparent'); e=n.new('ShaderNodeEmission'); e.inputs[0].default_value=hexc('#ffe0b0'); e.inputs[1].default_value=.55; lw=n.new('ShaderNodeLayerWeight'); lw.inputs[0].default_value=.35; iv=n.new('ShaderNodeMath'); iv.operation='MULTIPLY_ADD'; iv.inputs[1].default_value=-.07; iv.inputs[2].default_value=.07; l.new(lw.outputs['Facing'],iv.inputs[0]); l.new(iv.outputs[0],mx.inputs[0]); l.new(t.outputs[0],mx.inputs[1]); l.new(e.outputs[0],mx.inputs[2]); l.new(mx.outputs[0],o.inputs[0]); return m
EYE=(.20,-.008,1.662)
def bl(t,Q): return max([0]+[1-abs(t-q)/.085 for q in Q])
def frame(n,X,f):
    t=f/24; A=X['A']; br=math.sin(t*1.9)
    if n<2:
        tw=18*math.sin(ss(.2,.55,t)*math.pi)+18*math.sin(ss(.8,1.15,t)*math.pi); sh=ss(1.55,1.95,t); X['K']['top'].rotation_euler=(0,0,D(-9*(1-sh)))
        hear=4.55; turn=ss(5.55,6.5,t); away=ss(1.35,1.6,t); nod=.0
        h=(key(t,[[1.2,11],[1.7,7],[2.0,7],[2.35,3],[5.5,3],[6.5,-1]]),0,key(t,[[0,-4],[1.2,-4],[2.0,-22],[3.4,-30],[5.5,-30],[6.5,-62]]))
        pr=key(t,[[1.45,0.],[1.95,1.],[2.9,1.],[3.5,0.]]); hl=V((.33,-.115,1.335)).lerp(V((.315,-.020,1.365)),sh); hl=hl.lerp(V((.30,-.10,1.12)),ss(4.9,5.5,t)) if t>4.9 else hl
        hr=V((.13,-.26,1.395)).lerp(V((-.155,-.27,1.10)),ss(1.2,1.75,t))
        hd=V((.655,.50,1.37)).lerp(V((.690,.56,1.36)),sh).lerp(V((.60,.36,1.16)),ss(2.9,3.4,t)); hs=V((.560,.31,1.47)).lerp(V((.33,.03,1.13)),ss(1.2,1.75,t))
        A.pose(dict(at=(.17,.50,0),yaw=key(t,[[0,58],[1.4,54],[1.9,62],[2.6,44],[5.7,42],[6.6,14]]),chest=(3+4*ss(1.4,1.8,t)*(1-ss(2.0,2.5,t))+br*.35,0,key(t,[[0,0],[5.6,-4],[6.6,-14]])),neck=(3,0,h[2]*.25),head=(h[0],0,h[2]*.75),shrug=.008*ss(4.55,4.8,t),hl=dict(world=1,p=hd,f=(.25,.25,1),n=(1,.12,0),fist='press',pole=(.1,.3,-1)),
            hr=dict(world=1,p=hs,f=V((.55,.75,.35)).lerp(V((.75,-.5,.2)),ss(1.2,1.75,t)),n=V((.5,-.2,-.9)).lerp(V((.3,.6,-.55)),ss(1.2,1.75,t))+V((0,tw*.012,0)),fist='grip',pole=(-.7,-.4,-.9))))
        ex=key(t,[[0,10],[1.9,10],[2.05,4],[2.7,2],[4.62,2],[4.74,-24],[5.6,-26],[6.3,-12],[6.6,-20]]); ey=key(t,[[0,-6],[1.9,-8],[2.1,2],[4.6,-3],[4.74,2],[6.6,1]]); al=ss(4.6,4.8,t)
        A.face(look=(ex,ey),blink=bl(t,[1.95,3.95,5.62]),lid=.20-.16*al,low=.12-.08*al+.10*pr,brow=(1.2*pr+3.0*al,1.2*pr+3.6*al),brow_in=4*al,mouth=max(L(f)*.9,.16*al),wide=.8*pr-.4*al,smile=1.0*pr-.35*al)
        if n==0: cam((-.10,-1.62,1.45),(.30,.5,1.33),47,2.12,2.8)
        else: cam((.14,-.95,1.60),(.155,.5,1.575),33,1.33,2.0)
    elif n==2:
        st=ss(7.0,7.9,t); A.pose(dict(at=(-.30+.34*st,.02,0),yaw=90,chest=(4+5*st,0,0),neck=(4,0,0),head=(-8*st,0,0),hr=dict(p=V((-.26,-.20,1.0)).lerp(V((-.24,-.44,1.18)),ss(7.5,8.3,t)),f=(.15,-1,.35),n=(.3,-.3,-1),fist='hold',pole=(-.7,.6,-.7)),hl=dict(p=V((.24,-.12,.95)).lerp(V((.20,-.50,1.22)),ss(7.2,8.0,t)),f=(-.1,-.3,1),n=(0,-1,-.1),fist='press',pole=(.9,.4,-.7)),fl=dict(p=(.10,.18*(1-st)-.02,.083+.05*math.sin(st*math.pi))),fr=dict(p=(-.10,.10-.24*(1-st)*0,.083))))
        A.face(brow=(1,1),mouth=L(f)*.85); cam((-1.18,-1.42,1.50),(.22,.02,1.22),50,2.0,4.0)
    elif n==3:
        t0=10.9; dark=t>=t0; X['peep'].data.energy=0 if dark else 20; X['beam'].hide_render=dark; rec=ss(t0+.16,t0+.44,t); ch=ss(12.3,12.8,t)
        A.pose(dict(at=(.0-.04*rec,.03,0),yaw=90,chest=(8-4*rec+br*.3,0,0),neck=(5-2*rec,0,0),head=(-9+2*rec,0,3-5*ss(12.2,12.6,t)),shrug=.012*rec,hl=dict(p=V((.17,-.475,1.24)),f=(-.15,-.25,1),n=(0,-1,-.1),fist='press',pole=(.9,.4,-.7)),hr=dict(p=V((-.20,-.34,1.10)).lerp(V((-.16,-.36,1.34)),ch),f=(.25,-.6,.9),n=(.25,-.8,-.4),fist=Puppet.mix(None,'hold','press',ch),pole=(-.7,.6,-.7))))
        A.face(look=(key(t,[[9,0],[12.0,0],[12.1,10],[13,10]]),key(t,[[9,0],[12.0,0],[12.12,-7]])),blink=bl(t,[9.25,10.15]),lid=.20-.17*rec,low=.14-.10*rec,brow=(1+3.0*rec,1+3.8*rec),brow_in=3+6*rec,mouth=max(L(f)*.85,.20*rec),wide=-.3,smile=-.25-.3*rec)
        if os.environ.get('P'): bpy.context.view_layer.update(); print('EYE',[tuple(round(c,3) for c in A.eye[q].matrix_world.translation) for q in(-1,1)])
        cam((.98,-.52,1.58),(.04,.085,1.565),37,1.00,2.4)
    else:
        u=t-CUT[4]; em=2.6*math.exp(-((u-.45)*5)**2)+2.0*math.exp(-((u-1.15)*5)**2); tap=ss(.05,.35,u)*(1-ss(1.5,1.9,u)); hold=ss(2.3,2.7,u)
        A.pose(dict(at=(-.02,.10,-.20),hips=(0,0,.90),chest=(6+2*hold+br*.3,0,2*tap),neck=(2,0,0),head=(1+em+1.5*hold,2.5*tap+3.0*hold,-4*tap),hr=dict(p=V((-.245,-.50,1.005+.012*tap)),f=(.35,-1,-.10),n=(.12,0,-1),fist=Puppet.mix(None,'relax','flat',tap),pole=(-1,.3,-.5)),hl=dict(p=V((.215,-.47,.998)).lerp(V((.16,-.52,1.045)),tap),f=V((-.5,-1,-.10)).lerp(V((-.35,-1,.25)),tap),n=V((-.1,0,-1)).lerp(V((-.75,0,-.6)),tap),fist=Puppet.mix(None,'flat','relax',tap),pole=(1,.3,-.5))))
        A.face(look=(0,0),blink=bl(u,[.02,2.05]),lid=.17,low=.10+.05*hold,brow=(1+2.0*tap,1+2.6*tap),brow_in=1+2*hold,mouth=L(f)*.9,smile=.35*(1-hold))
        cam((.01,-2.12,1.50),(.01,0,1.475),49,2.15,5.6)
if __name__=='__main__':
    os.makedirs(out,exist_ok=True); cur=None
    for f in range(a,b+1,st):
        p=f'{out}/{f:04d}.png'
        if os.path.exists(p): continue
        n=max(i for i in range(5) if f>=round(CUT[i]*24)); k=min(n,1) if n<2 else n
        if cur is None or k!=cur[0]: cur=(k,setup(n)); bpy.context.view_layer.update()
        frame(n,cur[1],f); bpy.context.scene.render.filepath=p; q=time.time(); bpy.ops.render.render(write_still=True); print('f',f,round(time.time()-q,1),flush=True)
