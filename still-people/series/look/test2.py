"""Look test 2: contact and pauses. python3 test2.py <out> <first> <last> <step> [w h spp]   24 a second, drawn on twos. A drawing nobody has moved in is used again."""
import sys,os,json,time,shutil
from sets import *
out,a,b,st=sys.argv[1],*map(int,sys.argv[2:5]); w,h,spp=(map(int,sys.argv[5:8]) if len(sys.argv)>7 else (540,960,10)); LIP=json.load(open('/tmp/lk/lips2.json')) if os.path.exists('/tmp/lk/lips2.json') else {}
CUT=[0,1.2,3.0,7.0,13.4,18.2,25.6,29.4,33.4]; SET=[0,0,0,0,1,2,3,4]; L=lambda f:LIP.get(str(f),0.); mix=lambda a,b,u:Puppet.mix(None,a,b,u)
def hand(C,f,n,q): # put the point q of the hand (its own space) exactly at C
    z=-V(f).normalized(); y=-(V(n)-z*V(n).dot(z)).normalized(); x=y.cross(z); return V(C)-(x*q[0]+y*q[1]+z*q[2])
BAR=(0,-.034,-.088); PALM=(0,-.019,-.055); TIPS=(0,-.040,-.118)
def setup(k):
    s=start(w,h,spp); s.cycles.adaptive_threshold=.05; s.render.threads_mode='FIXED'; s.render.threads=int(os.environ.get('TH','4'))
    if k==0:
        X=dict(K=kitchen()); world('#50607c',.16); pendant(-.15,-.45,2.10,28); window(-2.0,-.6,1.5,1.2,1.1,90); area((-2.0,-1.3,1.7),(.2,.3,1.3),1.1,64,'#a9c4ea'); area((1.2,-2.0,1.7),(.1,.4,1.35),.9,13,'#ffdcb4'); area((-.9,3.6,2.2),(-.8,2,.8),.5,3.,'#8fa8d8'); X['ice']=point((.98,.80,1.62),3.2,'#e4f0ff',.05); X['A']=Puppet(HOLLIS); return X
    if k in(1,2,3):
        X=dict(D=hall()); world('#5a6884',.22); X['peep']=spot((.598,.0,1.62),EYE if k==2 else (.05,0,1.655),8 if k==2 else 12,20,'#ffe6bc',.003,.25); X['gap']=area((.585,0,.03),(-1,0,.0),.06,5,'#ffe2b0',.8)
        if k==1: area((-1.3,-1.7,2.25),(.2,0,1.2),.6,30,'#ffdcb4'); area((-3.4,-.6,1.9),(.4,0,1.2),.9,16,'#9ab4e4')
        elif k==3: area((-.5,-1.5,2.0),(.6,-.3,1.2),.35,30,'#ffd6a6'); area((-1.2,.5,1.5),(.6,-.3,1.1),.6,11,'#9ab4e4')
        else:
            for o in bpy.data.objects:
                if o.type=='MESH' and (o.parent in(X['D']['door'],X['D']['knob'],X['D']['slide']) or o in X['D']['chain'] or min(v[0] for v in o.bound_box)>.5): o.visible_camera=False; o.visible_shadow=False; o.visible_diffuse=False
            area((1.1,-.9,1.75),(0,0,1.5),.45,8.5,'#ffd6a6'); area((.9,1.0,1.9),(0,0,1.5),.5,2.4,'#a8bce6'); area((-3.5,-.6,1.9),(-.2,0,1.4),.8,20,'#8fb0ea'); area((-2.4,-.8,2.3),(-2.6,.6,1.0),.5,6,'#ffd0a0')
        R=.046 if k==2 else .06; X['beam']=obj('beam',[p for q in(oval((0,0,0),.004,.004,16),oval((0,0,-.46),R,R,16)) for p in q],[(i,(i+1)%16,16+(i+1)%16,16+i) for i in range(16)],beam()); X['beam'].location=(.595,0,1.62); X['beam'].rotation_euler=(V((.598,0,1.62))-V(EYE)).to_track_quat('Z','Y').to_euler(); X['beam'].visible_shadow=False; X['beam'].hide_render=k==3; X['A']=Puppet(HOLLIS); return X
    X=dict(slip=studio()); world('#8899aa',.22); X['A']=Puppet(HAL); area((-1.5,-2.5,2.6),(0,0,1.3),.8,84,'#fff0dc'); area((1.9,-2.0,2.0),(0,0,1.2),.9,20,'#cfe0ff'); area((0,-.2,3.3),(0,1.2,2.0),.8,13,'#fff2e0',spread=100); return X
def beam():
    m=bpy.data.materials.new('beam'); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; n.clear(); o=n.new('ShaderNodeOutputMaterial'); mx=n.new('ShaderNodeMixShader'); t=n.new('ShaderNodeBsdfTransparent'); e=n.new('ShaderNodeEmission'); e.inputs[0].default_value=hexc('#ffe0b0'); e.inputs[1].default_value=.55; lw=n.new('ShaderNodeLayerWeight'); lw.inputs[0].default_value=.35; iv=n.new('ShaderNodeMath'); iv.operation='MULTIPLY_ADD'; iv.inputs[1].default_value=-.07; iv.inputs[2].default_value=.07; l.new(lw.outputs['Facing'],iv.inputs[0]); l.new(iv.outputs[0],mx.inputs[0]); l.new(t.outputs[0],mx.inputs[1]); l.new(e.outputs[0],mx.inputs[2]); l.new(mx.outputs[0],o.inputs[0]); return m
EYE=(.282,-.008,1.659)
def bl(t,Q): return max([0]+[1-abs(t-q)/.085 for q in Q])
def frame(n,X,f):
    t=f/24; A=X['A']; br=math.sin((f//6)*6/24*1.9) # breath moves four times a second, so a held pose is really held
    if n<=3:
        K=X['K']; shut=ss(2.0,2.72,t); op=27*(1-shut)+.9*math.sin(ss(1.50,1.62,t)*math.pi); jolt=.004*math.exp(-max(0,t-2.72)*14)*math.sin(max(0,t-2.72)*70) if t>2.72 else 0
        K['top'].rotation_euler=(0,0,D(op)); K['fridge'].location.x=1.07+jolt; X['ice'].data.energy=3.2 if t<2.70 else 0; bpy.context.view_layer.update(); W=K['top'].matrix_world; bar=W@V((-.705,-.110,1.335)); out_=(W.to_3x3()@V((0,-1,0))).normalized(); edge=(W.to_3x3()@V((-1,0,0))).normalized()
        SX=key(t,[[0,-.02],[1.9,-.02],[2.7,.13],[3.1,.13],[3.6,.222]]); YW=key(t,[[0,64],[2.0,66],[2.8,60],[5.0,56],[12.0,56],[12.9,22]]); Ry=Euler((0,0,D(YW))).to_matrix(); low=lambda q:V((SX+.01,.72,0))+Ry@V((q*.262,-.045,1.02))
        # left hand: reach, close on the bar, swing the door round, let go
        f1=-out_+edge*-.12; n1=-edge; gp=hand(bar,f1,n1,BAR); rest=low(1); far=gp-f1.normalized()*.09+edge*.03; go=ss(.25,1.0,t); on=ss(1.0,1.30,t); cl=ss(1.25,1.50,t); off=ss(2.95,3.2,t); down=ss(3.15,3.9,t)
        p=rest.lerp(far,go).lerp(gp,on).lerp(far,off).lerp(rest,down); hl=dict(world=1,p=p,f=V((.25,.1,-1)).lerp(f1,go*(1-down)),n=V((.2,-1,0)).lerp(n1,go*(1-down)),fist=mix('hold','grip',cl*(1-off)),pole=(-.5,.6,-.9))
        # right hand: laid flat on the door, and it stays there while he listens
        pad=W@V((-.24,-.069,1.385)); nl=-out_; fl=V((0,-.10,1)); pat=.030*(math.sin(ss(6.15,6.35,t)*math.pi)+math.sin(ss(6.40,6.60,t)*math.pi)); lp=hand(pad+out_*pat,fl,nl,PALM); lay=ss(3.25,3.75,t); lift=ss(11.55,11.9,t); dn=ss(11.8,12.5,t); r3=hand(pad+out_*.11-V((0,0,.06)),fl,nl,PALM); r2=low(-1); q=r2.lerp(r3,ss(3.05,3.5,t)).lerp(lp,ss(3.45,3.75,t)).lerp(r3,lift).lerp(r2,dn)
        hr=dict(world=1,p=q,f=V((.2,0,-1)).lerp(fl,lay*(1-dn)),n=V((.1,1,0)).lerp(nl,lay*(1-dn)),fist=mix('relax','press',lay*(1-dn)),pole=(-.3,-.7,-.9))
        al=ss(8.18,8.34,t); fear=al*(1-.25*ss(11.5,12.2,t)); turn=ss(11.95,12.75,t); ear=ss(9.95,10.45,t)*(1-ss(11.1,11.5,t)); smile=ss(5.0,5.5,t)*(1-ss(8.22,8.55,t)); lean=.05*ss(1.0,1.5,t)*(1-ss(2.1,2.8,t))+.03*ss(3.3,3.8,t)
        hy=key(t,[[0,0],[1.2,0],[2.1,0],[2.8,-4],[3.9,-6],[4.9,-10],[5.3,-22],[7.0,-28],[9.95,-28],[10.4,-12],[11.2,-12],[11.5,-22],[11.95,-22],[12.75,-70]]); hx=key(t,[[0,8],[1.3,10],[2.8,9],[4.0,7],[4.9,8],[5.4,3],[9.9,3],[10.4,6],[11.2,5],[11.8,0]])
        A.pose(dict(at=(SX+lean,.72,0),yaw=YW,chest=(5+8*lean/.05*.5+(br*.35 if al<.5 else br*.10),0,key(t,[[0,0],[5,-3],[11.9,-4],[12.8,-16]])),neck=(3,0,hy*.25),head=(hx,9*ear,hy*.75),shrug=.010*fear,hl=hl,hr=hr))
        ex=key(t,[[0,6],[4.9,4],[5.1,0],[8.28,0],[8.38,-22],[9.75,-22],[9.85,20],[11.2,20],[11.3,-4],[11.6,-4],[11.7,-26],[12.7,-14]]); ey=key(t,[[0,-6],[1.0,-9],[3.0,-6],[5.0,-4],[5.15,1],[8.3,0],[8.4,3],[9.8,-4],[11.3,-2],[11.7,1]])
        A.face(look=(ex,ey),blink=bl(t,[1.9,4.9,7.45,9.8,11.4]),lid=.20-.15*fear+.10*ss(4.1,4.5,t)*(1-ss(4.9,5.1,t)),low=.12-.08*fear+.08*smile,brow=(1.2*smile+3*fear,1.2*smile+3.6*fear),brow_in=4*fear,mouth=max(L(f)*.9,.16*fear*(1-ear)),wide=.8*smile-.4*fear,smile=smile-.35*fear)
        if n in(0,2): cam((-.20,-1.35,1.45),(.30,.75,1.34),47,2.12,3.2)
        elif n==1: b0=V((.365,1.0,1.33)).lerp(V((.675,1.125,1.33)),ss(1.9,2.8,t)); cam((.24,-.08,1.49),b0+V((.03,0,-.045)),26,(b0-V((.24,-.08,1.49))).length,3.2)
        else: cam((.12,-.66,1.60),(key(t,[[7,.285],[11.9,.285],[12.9,.225]]),.75,1.565),34,1.33,2.2)
    elif n==4: # two steps, a stop short of the door, then the last one
        x=key(t,[[13.4,-.66],[14.5,-.26],[15.55,-.26],[16.2,.05]]); S=[(13.0,-.95,-.70),(13.45,-.70,-.28),(13.95,-.62,-.22),(15.55,-.28,.04),(15.95,-.22,.02)]; foot={-1:[(13.55,14.05,-.72,-.30),(15.55,15.95,-.30,.06)],1:[(14.05,14.5,-.60,-.20),(15.95,16.3,-.20,.00)]}; ft={}
        for q in(-1,1):
            wx=foot[q][0][2]; z=.083
            for a0,b0,x0,x1 in foot[q]:
                u=ss(a0,b0,t); wx=x1 if u>=1 else (x0+(x1-x0)*u if u>0 else wx); z+=.055*math.sin(u*math.pi)
            ft[q]=dict(p=(q*.095,-(wx-x),z))
        X['beam'].hide_render=True; lay=ss(16.05,16.45,t); doubt=ss(14.55,14.85,t)*(1-ss(15.6,15.9,t)); pad=V((.612,-.16,1.30)); fl=V((0,-.10,1)); nl=V((1,0,0)); hang=V((x+.05,-.235,.99)); half=V((x+.30,-.20,1.20)); tg=hand(pad,fl,nl,PALM); near=tg-V((.07,0,0)); p=hang.lerp(half,ss(14.4,14.85,t)).lerp(near,ss(15.7,16.15,t)).lerp(tg,ss(16.15,16.4,t)); k2=ss(14.4,14.85,t); ln=ss(16.5,17.3,t)
        A.pose(dict(at=(x,.02,0),yaw=90,chest=(3+7*ln+br*.3,0,0),neck=(3+2*ln,0,0),head=(-7*ln+2*doubt,0,-8*doubt),shrug=.008*doubt,hr=dict(world=1,p=p,f=V((.1,0,-1)).lerp(fl,k2),n=V((0,1,0)).lerp(nl,k2),fist=mix('relax','press',max(.5*k2,lay)),pole=(-.5,-.8,-.7)),hl=dict(world=1,p=(x+.05,.265,1.02),f=(.1,0,-1),n=(0,-1,0),fist='hold',pole=(-.9,.3,-.3)),fl=ft[1],fr=ft[-1]))
        A.face(brow=(1,1)); chain(X['D'],-.235); cam((-1.42,-1.42,1.50),(.18,.02,1.20),50,2.1,4.0)
    elif n==5:
        t0=22.3; dark=t>=t0; X['peep'].data.energy=0 if dark else 20; X['beam'].hide_render=dark; rec=ss(t0+.25,t0+.55,t); dn=ss(24.75,25.05,t)
        A.pose(dict(at=(.082-.030*rec,.03,0),yaw=90,chest=(8-2*rec+br*(.3 if not dark else .1),0,0),neck=(5-2*rec,0,0),head=(-9+2*rec+5*dn,0,3-5*dn),shrug=.012*rec,hr=dict(world=1,p=hand((.612,-.16,1.30),(0,-.10,1),(1,0,0),PALM),f=(0,-.10,1),n=(1,0,0),fist='press',pole=(-.5,-.8,-.7)),hl=dict(p=(.245,-.05,1.02),f=(0,-.1,-1),n=(-1,0,0),fist='hold')))
        A.face(look=(key(t,[[18.2,0],[24.6,0],[24.7,-8],[26,-8]]),key(t,[[18.2,0],[24.6,0],[24.72,-16]])),blink=bl(t,[18.75,20.9,24.66]),lid=.20-.18*rec,low=.14-.10*rec,brow=(1+3.0*rec,1+3.8*rec),brow_in=3+6*rec,mouth=max(L(f)*.85,.20*rec),wide=-.3,smile=-.25-.3*rec)
        if os.environ.get('P'): bpy.context.view_layer.update(); print('EYE',A.eye[-1].matrix_world.translation)
        chain(X['D'],-.235); cam((.98,-.52,1.58),(.04,.085,1.565),37,1.00,2.4)
    elif n==6: # the chain, and then the knob
        slide=ss(26.75,27.25,t); y=-.235-.105*slide; f1=V((.80,-.42,-.10)); n1=V((.35,.55,-.75)); tip=V((.582,y,1.333)); g=hand(tip,f1,n1,(.012,-.046,-.108)); come=ss(25.5,26.15,t); on=ss(26.15,26.45,t); p=hand((.612,-.16,1.30),(0,-.10,1),(1,0,0),PALM).lerp(g-f1.normalized()*.06,come).lerp(g,on); let=ss(28.75,29.1,t)
        kn=34*ss(27.95,28.55,t); X['D']['knob'].rotation_euler=(D(kn),0,0); chain(X['D'],y); X['gap'].data.energy=1.5
        A.pose(dict(at=(.04,.0,0),yaw=90,chest=(8,0,0),hr=dict(world=1,p=p,f=V((0,-.10,1)).lerp(f1,come),n=V((1,0,0)).lerp(n1,come),fist=mix('press',([44,46,60,66],[52,54,70,74],(30,34,26),0),on),pole=(-.3,-.8,-.9)),hl=dict(p=(.245,-.05,1.02),f=(0,-.1,-1),n=(-1,0,0),fist='hold'))); A.face()
        cam((-.16,-.80,1.36),(.60,-.285,1.165),36,.92,3.2)
    else:
        u=t-CUT[7]; em=2.6*math.exp(-((u-.60)*5)**2)+2.0*math.exp(-((u-1.30)*5)**2); tap=ss(.15,.45,u)*(1-ss(1.7,2.1,u)); hold=ss(2.4,2.8,u); top=.772 # the desk
        pr=V((-.235,-.50,0)); dr=hand((-.235,-.45,top),(.30,-1,-.06),(.0,0,-1),(0,-.026,-.07)); dl=hand((.205,-.43,top),(-.35,-1,-.06),(0,0,-1),(0,-.026,-.07)); ul=dl+V((-.05,-.03,.055))
        A.pose(dict(at=(-.02,.0,-.25),hips=(0,0,.90),chest=(6+2*hold+br*.3,0,2*tap),neck=(2,0,0),head=(1+em+1.5*hold,2.5*tap+3.0*hold,-4*tap),hr=dict(world=1,p=dr,f=(.30,-1,-.06),n=(0,0,-1),fist='flat',pole=(-1,.3,-.5)),hl=dict(world=1,p=dl.lerp(ul,tap),f=V((-.35,-1,-.06)).lerp(V((-.35,-1,.25)),tap),n=V((0,0,-1)).lerp(V((-.75,0,-.6)),tap),fist=mix('flat','relax',tap),pole=(1,.3,-.5))))
        A.face(look=(0,0),blink=bl(u,[.04,2.25]),lid=.17,low=.10+.05*hold,brow=(1+2.0*tap,1+2.6*tap),brow_in=1+2*hold,mouth=L(f)*.9,smile=.35*(1-hold)); cam((.01,-2.12,1.50),(.01,0,1.455),49,2.08,5.6)
def sig(): # everything that can change the picture
    bpy.context.view_layer.update(); q=[round(v,4) for o in bpy.data.objects for r in o.matrix_world for v in r]+[round(o.data.energy,2) for o in bpy.data.objects if o.type=='LIGHT']+[o.hide_render for o in bpy.data.objects]+[round(c,5) for m in bpy.data.meshes if m.name.startswith('ball') and len(m.vertices)<220 for v in m.vertices[:3] for c in v.co]; return hash(tuple(q))
if __name__=='__main__' and out=='check': # does every hand arrive where it is meant to, in every drawing?
    cur=None; bad=[]
    for f in range(a,b+1,st):
        n=max(i for i in range(8) if f>=round(CUT[i]*24)); k=SET[n]
        if cur is None or k!=cur[0]: cur=(k,setup(k))
        frame(n,cur[1],f); m=cur[1]['A'].miss
        if max(m.values())>.004: bad.append((f,{q:round(v*1000) for q,v in m.items()}))
    print('CHECK misses (mm):',bad or 'none'); sys.exit()
if __name__=='__main__':
    os.makedirs(out,exist_ok=True); cur=None; last=(None,None)
    for f in range(a,b+1,st):
        p=f'{out}/{f:04d}.png'
        if os.path.exists(p): last=(None,None); continue
        n=max(i for i in range(8) if f>=round(CUT[i]*24)); k=SET[n]
        if cur is None or k!=cur[0]: cur=(k,setup(k)); bpy.context.view_layer.update()
        frame(n,cur[1],f); g=(n,sig())
        if g==last[0]: shutil.copy(last[1],p); print('f',f,'held',flush=True); last=(g,p); continue
        bpy.context.scene.render.filepath=p; q=time.time(); bpy.ops.render.render(write_still=True); print('f',f,round(time.time()-q,1),flush=True); last=(g,p)
