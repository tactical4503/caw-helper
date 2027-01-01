"""The maintenance man as a puppet, built to the reference sheet. Posed like the others; size and big hands come from his dict."""
from puppet import *
WIREMAN=dict(skin='#a06248',dark='#7c4230',hair='#16120f',shirt='#a06248',pants='#2b2627',shoe='#171313',size=1.27,w=1.78,big=1.75)
GR=['#2c7a3c','#1d4a30','#3f9a44','#173a2a']
def tube(P,r,m,par=None,n=3):
    c=bpy.data.curves.new('tube','CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=n; c.use_fill_caps=True; s=c.splines.new('POLY'); s.points.add(len(P)-1)
    for p,q in zip(s.points,P): p.co=(*q,1)
    c.materials.append(m); o=bpy.data.objects.new('tube',c); bpy.context.scene.collection.objects.link(o); o.parent=par; return o
def settube(o,P):
    s=o.data.splines[0]
    if len(s.points)!=len(P): o.data.splines.clear(); s=o.data.splines.new('POLY'); s.points.add(len(P)-1)
    for p,q in zip(s.points,P): p.co=(*q,1)
    o.data.update_tag()
def curve(K,n=14): # smooth line through a few points
    K=[V(k) for k in K]; K=[K[0]*2-K[1]]+K+[K[-1]*2-K[-2]]; R=[]
    for i in range(1,len(K)-2):
        a,b,c,d=K[i-1:i+3]
        for j in range(n): t=j/n; R.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return R+[K[-2]]
class Wire(Puppet):
    def __init__(s): super().__init__(WIREMAN)
    def _body(s):
        B=s.b; O=lambda c,a,b:oval(c,a*1.30,b*1.28); P_=lambda c,a,b:oval(c,a*1.22,b*1.2); sk=mat(s.o['skin'],'skin'); pa=mat(s.o['pants'],'cloth'); bt=mat(s.o['shoe'],'paint'); rd=random.Random(5)
        def ring(z,w,f,b): return [V((x*w*1.24,(y*f if y<0 else y*b)*1.22,z)) for x,y in [(-.40,-1),(.40,-1),(.86,-.66),(1,0),(.84,.66),(.42,1),(-.42,1),(-.84,.66),(-1,0),(-.86,-.66)]]
        loft([ring(-.12,.205,.145,.15),ring(.02,.215,.155,.155)],pa,.008,B['pelvis']); loft([ring(-.02,.218,.160,.160),ring(.030,.218,.160,.160)],mat('#1b1514','paint'),.004,B['pelvis']); box((.262,-.05,-.07),(.07,.13,.17),mat('#3a2a20','cloth'),.008,par=B['pelvis']); loft([ring(.01,.205,.145,.145),ring(.12,.215,.145,.14)],sk,.01,B['pelvis'])
        loft([ring(-.02,.212,.142,.138),ring(.10,.235,.155,.150),ring(.24,.295,.175,.175),ring(.35,.315,.170,.185),ring(.43,.255,.125,.160),ring(.50,.125,.085,.110)],sk,.012,B['chest']); C=B['chest']
        for q in(-1,1):
            lump((q*.155,-.165,.30),(.168,.080,.105),sk,(0,q*8,0),2,C,.06,4,bevel=.003); lump((q*.20,.10,.43),(.19,.12,.10),sk,(0,q*20,0),2,C,.06,8,bevel=.003)
            for i in range(3): box((q*.062,-.184+.004*i,.165-i*.072),(.108,.030,.060),sk,.014,par=C)
        for sd in(-1,1):
            k='r' if sd<0 else 'l'; ua,fa=s.UA,s.FA
            lump((sd*.012,0,-.005),(.138,.142,.140),sk,(10,20*sd,0),2,B['ua_'+k],.07,6,bevel=.003); loft([O((0,0,-.04),.078,.086),O((0,-.008,-.13),.088,.098),O((0,0,-.22),.072,.078),O((0,0,-ua-.01),.060,.064)],sk,.008,B['ua_'+k]); loft([O((0,0,.03),.058,.062),O((0,0,-.05),.080,.086),O((0,0,-.13),.074,.078),O((0,0,-fa+.01),.046,.050)],sk,.008,B['fa_'+k])
            loft([P_((0,0,.02),.115,.120),P_((0,0,-.10),.126,.135),P_((0,0,-.30),.108,.116),P_((0,0,-s.TH-.01),.088,.094)],pa,.010,B['th_'+k]); loft([P_((0,0,.03),.084,.090),P_((0,.012,-.10),.098,.108),P_((0,0,-.28),.082,.088),P_((0,0,-.33),.088,.094)],pa,.010,B['sh_'+k]); loft([P_((0,0,-.29),.086,.094),P_((0,0,-.40),.084,.094)],bt,.008,B['sh_'+k])
            box((0,-.07,-.022),(.165,.33,.095),bt,.030,par=B['ft_'+k]); box((0,-.07,-.070),(.175,.345,.024),mat('#0e0b0b','paint'),.006,par=B['ft_'+k])
            for j in range(3): a=rd.random()*6; tube(curve([(math.sin(a+t*1.1)*(.122-.006*t),-math.cos(a+t*1.1)*(.132-.006*t),-.02-.075*t) for t in range(4)],6),.0075,mat(GR[j],'gloss'),B['ua_'+k]); a+=2; tube(curve([(math.sin(a+t)*.108*(1-.07*t),-math.cos(a+t)*.112*(1-.07*t),-.02-.06*t) for t in range(4)],6),.0065,mat(GR[(j+1)%4],'gloss'),B['fa_'+k])
        for j,(z,c) in enumerate([(.215,0),(.235,1),(.195,2)]): # across the chest to the terminal block
            for q in(-1,1): tube(curve([(q*.03,-.248,.225),(q*.17,-.250,z),(q*.33,-.155,z+.02),(q*.385,0,z+.05)],8),.0085,mat(GR[c],'gloss'),C)
        box((0,-.256,.225),(.070,.030,.090),mat('#d8a24a','gloss'),.006,par=C); [ball((x,-.273,.225+z),(.009,.006,.009),mat('#1a1310','gloss'),C,10) for x in(-.017,.017) for z in(-.024,.024)]
        for q in(-1,1):
            tube(curve([(q*.17,-.15,.47),(q*.30,-.06,.50),(q*.33,.12,.42),(q*.28,.235,.24),(q*.24,.20,.0)],8),.012,mat(GR[0],'gloss'),C); tube(curve([(q*.10,.10,.53),(q*.20,.245,.38),(q*.20,.255,.15),(q*.22,.20,-.02)],8),.011,mat(GR[2],'gloss'),C)
            tube(curve([(q*.13,-.20,.16),(q*.17,-.205,.08),(q*.13,-.19,.0)],8),.007,mat(GR[1],'gloss'),C)
        loft([oval((0,0,-.06),.085,.09),oval((0,-.02,.07),.072,.078)],sk,.006,B['neck'])
    def _head(s):
        H=s.b['head']; s.fc=F=empty('fc',H); F.location=(0,-.085,.075); F.scale=(1.06,)*3; hd=mat('#15110f','cloth'); mk=mat('#d8c28a','paint'); dk=mat('#14100d','paint'); gr=mat('#245a42','paint')
        lump((0,.02,.02),(.092,.100,.118),hd,(0,0,0),2,F,.05,2)
        R=[(-.135,.030,.060),(-.110,.055,.080),(-.060,.074,.096),(.0,.086,.104),(.060,.085,.101),(.105,.066,.085),(.132,.036,.062)] # a shallow shell
        S=[i/10*2-1 for i in range(11)]; fy=lambda x,z:-key(z,[[a,c] for a,b,c in R])*math.sqrt(max(.0,1-(x*.80/key(z,[[a,b] for a,b,c in R]))**2)); pt=lambda u,j,d=0:V((u*R[j][1],fy(u*R[j][1],R[j][0])+d,R[j][0])); n=11; m=len(R)
        obj('mask',[pt(u,j) for j in range(m) for u in S]+[pt(u,j,.012) for j in range(m) for u in S],[(j*n+i,j*n+i+1,(j+1)*n+i+1,(j+1)*n+i) for j in range(m-1) for i in range(n-1)]+[(m*n+j*n+i+1,m*n+j*n+i,m*n+(j+1)*n+i,m*n+(j+1)*n+i+1) for j in range(m-1) for i in range(n-1)]+[(i+1,i,m*n+i,m*n+i+1) for i in range(n-1)]+[((m-1)*n+i,(m-1)*n+i+1,m*n+(m-1)*n+i+1,m*n+(m-1)*n+i) for i in range(n-1)]+[(j*n,(j+1)*n,m*n+(j+1)*n,m*n+j*n) for j in range(m-1)]+[((j+1)*n+n-1,j*n+n-1,m*n+j*n+n-1,m*n+(j+1)*n+n-1) for j in range(m-1)],mk,.002,par=F)
        on=lambda x,z,e=.002:V((x,fy(x,z)-e,z))
        for q in(-1,1): a=on(q*.036,.018); box(a,(.036,.010,.012),dk,.002,rot=(0,q*7,q*22),par=F)
        tube([on(x,-.056+.018*(x/.036)**2) for x in [i/10*.036 for i in range(-10,11)]],.0026,dk,F); [ball(on(x,-.022,.001),(.003,.003,.004),dk,F,8) for x in(-.008,.008)]
        for x in(-.030,-.018,0,.018,.030): rod(on(x-.001,-.078),on(x+.001,-.096),.0025,dk,F,6)
        tube([on(.0+.022*math.sin(a),.074+.022*math.cos(a)) for a in [.22+i*(math.tau-.44)/22 for i in range(23)]],.0026,gr,F); [rod(on(x,.064),on(x,.084),.0026,gr,F,6) for x in(-.006,.006)]
        for z,x in((.095,.050),(.045,.070),(-.02,.072),(-.075,.056)): [ball(on(q*x,z,.001),(.0055,.004,.0055),mat('#4a4038','metal'),F,10) for q in(-1,1)]
        rd=random.Random(8); s.hair=[]
        for i in range(26): # cable hair, copper at the ends
            q=-1 if i%2 else 1; a=rd.uniform(.5,2.9)*q; r=.098; L=rd.uniform(.20,.42)+(.16 if q<0 else 0); x,y=math.sin(a)*r,-math.cos(a)*r+.02; P=curve([(x*.35,y*.35+.01,.135),(x*.85,y*.8,.115),(x*1.25,y*1.15,.03),(x*1.35+.02*q,y*1.3+rd.uniform(-.03,.02),-.10),(x*1.35+.05*q*rd.random(),y*1.25-.03,-L)],6); tube(P,rd.uniform(.0065,.0105),mat(GR[i%4],'gloss'),F); d=(P[-1]-P[-2]).normalized(); rod(P[-1],P[-1]+d*.022,.0032,mat('#c07038','metal'),F,6)
