"""The rooms. Kitchen and hall of 9 Linden Court, and Studio A."""
from puppet import *
ART='/tmp/lk'
def wall(a,b,z0,z1,m,thick=.1): # upright wall from a to b (x,y); texture runs in metres
    a,b=V((*a,0)),V((*b,0)); d=(b-a).normalized(); n=V((-d.y,d.x,0))*thick; L=(b-a).length; q=[a+V((0,0,z0)),b+V((0,0,z0)),b+V((0,0,z1)),a+V((0,0,z1))]; return obj('wall',q+[p-n for p in q],[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],m,0,uv=lambda c:((V((c.x,c.y,0))-a).dot(d)/.95,c.z/.95))
def door(c,yaw,m,hinge=1,w=.84,h=2.03): # closed slab with four raised panels; faces local -Y
    e=empty('door'); box((0,0,h/2),(w,.045,h),m,.006,par=e)
    for x in(-.195,.195):
        for z,hh in((.52,.62),(1.42,.86)):
            for q in(-1,1): box((x,q*.022,z),(.29,.012,hh),m,.010,par=e); box((x,q*.030,z),(.215,.014,hh-.075),m,.010,par=e)
    e.location=c; e.rotation_euler=(0,0,D(yaw)); return e
def kitchen():
    P=image_mat(ART+'/paper.png'); L=image_mat(ART+'/lino.png',.45); W=mat('#e5dcc6'); dk=mat('#7a4a2e','wood'); G=mat('#c08a2e','gloss'); ch=mat('#cfc9bc','metal'); S=mat('#e6ddc8')
    obj('floor',[V((-3,-4,0)),V((3,-4,0)),V((3,6,0)),V((-3,6,0))],[(0,1,2,3)],L,uv=lambda c:(c.x/1.2,c.y/1.2)); box((0,1,2.55),(6,10,.1),W)
    wall((-3,1.5),(-1.28,1.5),0,2.5,P); wall((-.38,1.5),(3,1.5),0,2.5,P); wall((-1.28,1.5),(-.38,1.5),2.08,2.5,P) # back wall with the way to the hall
    for x in(-1.31,-.35): box((x,1.49,1.04),(.09,.15,2.08),dk,.006)
    box((-.83,1.49,2.12),(1.08,.15,.10),dk,.006); wall((1.75,1.5),(1.75,-4),0,2.5,P); box((0,1.475,.07),(.6,.02,.14),dk); box((2,1.475,.07),(3.9,.02,.14),dk)
    # hall beyond, unlit
    wall((-2.0,6),(-2.0,1.6),0,2.5,P); wall((.2,1.6),(.2,6),0,2.5,P); wall((-2.0,5.2),(.2,5.2),0,2.5,P); d=door((-.85,5.12,0),0,mat('#6b3a24','wood')); box((-.85,5.13,2.10),(1.06,.10,.10),dk); [box((x,5.13,1.05),(.10,.10,2.1),dk) for x in(-1.33,-.37)]
    box((-.30,4.3,.38),(.42,.5,.76),dk,.01)
    # refrigerator, harvest gold, door on its own hinge
    F=empty('fridge'); F.location=(1.07,.80,0); F.rotation_euler=(0,0,D(-90)); F.scale=(1,1,1); box((0,.06,.565),(.76,.66,1.10),G,.03,par=F); wh=mat('#dfe4e2','gloss'); [box(c,z,G,.012,par=F) for c,z in(((0,.06,1.725),(.76,.66,.045)),((-.365,.06,1.42),(.03,.66,.62)),((.365,.06,1.42),(.03,.66,.62)),((0,.375,1.42),(.74,.03,.62)))]; [box(c,z,wh,.004,par=F) for c,z in(((0,.35,1.42),(.70,.02,.58)),((-.345,.06,1.42),(.012,.62,.58)),((.345,.06,1.42),(.012,.62,.58)),((0,.06,1.695),(.70,.62,.015)),((0,.06,1.122),(.70,.62,.015)))]; box((-.13,-.02,1.17),(.26,.14,.05),mat('#a9b4b8','metal'),.006,par=F); box((.17,.05,1.20),(.22,.20,.12),mat('#b5502c'),.004,par=F); box((.15,.05,1.31),(.20,.18,.09),mat('#3f6f58'),.004,par=F); box((0,-.02,.05),(.70,.5,.10),mat('#2a211a'),.01,par=F); dt=empty('dt',F); dt.location=(.38,-.285,0); box((-.38,-.035,1.43),(.755,.065,.60),G,.022,par=dt); db=empty('db',F); db.location=(.38,-.285,0); box((-.38,-.035,.62),(.755,.065,.98),G,.022,par=db)
    for par,z,h in((dt,1.36,.34),(db,.90,.34)): loft([oval((-.705,-.110,z+q*h/2),.013,.011,8) for q in(-1,1)],ch,.003,par); [box((-.705,-.088,z+q*h*.44),(.024,.05,.026),ch,.004,par=par) for q in(-1,1)]
    box((-.17,-.071,1.60),(.13,.008,.024),ch,.002,par=dt); ball((-.36,-.075,1.52),(.016,.008,.016),mat('#a53a28','gloss'),dt,12); ball((-.33,-.075,1.50),(.016,.008,.016),mat('#a53a28','gloss'),dt,12); box((-.52,-.0705,1.45),(.10,.003,.13),mat('#efe6cf'),.0008,par=dt,rot=(0,4,0))
    # counter on the right, shelf, calendar; table in front with a clock in pieces
    box((1.50,-.95,.44),(.5,2.4,.88),mat('#8a5a38','wood'),.008); box((1.49,-.95,.90),(.56,2.44,.045),mat('#d8cba8','gloss'),.008)
    box((-.02,1.49-.06,1.62),(.50,.13,.025),dk,.004)
    for i,(c,h) in enumerate([('#b5562f',.15),('#c9973c',.13),('#3f6f70',.11),('#e0d5bc',.09)]): box((-.20+i*.115,1.425,1.633+h/2),(.088,.085,h),mat(c,'gloss'),.008)
    return dict(fridge=F,top=dt,low=db)
def pendant(x,y,z,watt=32):
    rod((x,y,2.5),(x,y,z+.12),.006,mat('#2a2018')); loft([oval((x,y,z),.17,.17,14,0),oval((x,y,z+.07),.13,.13,14,0),oval((x,y,z+.12),.04,.04,14,0)],mat('#a9522c','gloss'),.004); ball((x,y,z-.005),(.055,.055,.055),mat('#ffd9a0','glow',e=9.)); return point((x,y,z-.10),watt,'#ffdcb2',.07)
def window(cx,y,z,w,h,yaw=0,sky='#8fb0d0',e=1.6):
    E=empty('win'); W=mat('#e9e0cb'); box((0,.03,0),(w,.01,h),mat(sky,'glow',e=e),0,par=E)
    for c,s in(((0,0,h/2),(w+.14,.09,.08)),((0,0,-h/2),(w+.20,.14,.06)),((-w/2,0,0),(.08,.09,h)),((w/2,0,0),(.08,.09,h)),((0,0,0),(.03,.05,h)),((0,0,0),(w,.05,.03))): box(c,s,W,.005,par=E)
    E.location=(cx,y,z); E.rotation_euler=(0,0,D(yaw)); return E
def hall(): # the front door end, seen side on. Door stands in the plane x=.62 and opens onto a bright evening
    P=image_mat(ART+'/paper.png'); dk=mat('#7a4a2e','wood'); dm=mat('#6e3b25','wood'); br=mat('#b88a3e','metal')
    wall((-4,.78),(.62,.78),0,2.5,P); wall((.62,.9),(.62,.47),0,2.5,P); wall((.62,-.47),(.62,-2.5),0,2.5,P); wall((.62,.47),(.62,-.47),2.1,2.5,P); box((-1.7,-.9,2.55),(6,4,.1),mat('#d8cdb4')); box((-1.7,-.9,-.05),(6,4,.1),mat('#8a6a4c','cloth')); wall((-4,-2.5),(-4,.9),0,2.5,P)
    box((-1.7,.765,.075),(4.6,.025,.15),dk,.005); box((-1.7,.76,1.0),(4.6,.03,.05),dk,.005)
    for y in(-.48,.48): box((.60,y,1.05),(.13,.10,2.1),dk,.006)
    box((.60,0,2.14),(.13,1.08,.11),dk,.006); box((.66,0,2.075),(.06,1.0,.10),dk); d=door((.64,0,.012),-90,dm); K=empty('knob'); K.location=(.612,-.335,.98); ball((-.046,0,0),(.022,.040,.026),br,K,20); rod((0,0,0),(-.04,0,0),.011,br,K,n=48); box((-.066,0,0),(.004,.034,.006),mat('#6a4a1c'),.001,par=K); box((.612,-.335,.98),(.012,.062,.18),br,.003); box((.606,-.335,.925),(.006,.008,.018),mat('#1a120c'),.001)
    box((.609,-.285,1.33),(.012,.150,.036),br,.003); box((.601,-.285,1.33),(.006,.125,.010),mat('#2a1c10'),.001); box((.545,-.475,1.33),(.035,.045,.055),br,.003); SL=empty('slide'); SL.location=(.594,-.235,1.33); ball((-.006,0,0),(.011,.011,.011),br,SL,14); rod((0,0,0),(-.014,0,0),.006,br,SL); CH=[ball((0,0,0),(.0045,.0105,.0045) if i%2 else (.0075,.0085,.0075),br,None,8) for i in range(11)]
    rod((.60,0,1.62),(.655,0,1.62),.017,br,n=16); return dict(door=d,knob=K,slide=SL,chain=CH)
def studio():
    t=mat('#0f5266','paint'); wd=mat('#a4592c','wood'); wall((-2.2,1.2),(2.2,1.2),0,3.4,t)
    for i in range(9): box((-1.02-.17*i,1.12,1.7),(.158,.10,3.4),wd,.01)
    for i,c in enumerate(['#ece2cb','#d9b473','#cc6a34','#98381c']): box((.6,1.13,1.13-i*.075),(3.1,.05,.068),mat(c),.006)
    box((0,-.52,.36),(3.6,.72,.72),mat('#6a3520','wood',grain='x'),.012); box((0,-.50,.745),(3.7,.84,.05),mat('#7d4026','wood',grain='x'),.010); box((0,-.885,.40),(3.5,.02,.50),mat('#8c4a2a','wood',grain='x'),.01); [box((x,-.897,.40),(.02,.02,.5),mat('#50281a','wood'),.004) for x in(-1.2,-.6,0,.6,1.2)]
    S=empty('sign'); S.location=(.02,1.10,2.34); S.scale=(.92,)*3
    for i,(r,c) in enumerate([(.36,'#dfb176'),(.325,'#b2502a'),(.298,'#ece2cb'),(.268,'#136478')]): o=loft([[V((math.cos(a*math.tau/56)*r,y,math.sin(a*math.tau/56)*r)) for a in range(56)] for y in(-.035-.014*i,.02)],mat(c),.003,S)
    f=bpy.data.fonts.load('/home/user/caw-helper/still-people/assets/fonts/barlow-semi-condensed-latin-600-normal.woff2') if 0 else None
    def words(t,size,loc,sp=1.,par=None): cu=bpy.data.curves.new('t','FONT'); cu.body=t; cu.size=size; cu.align_x='CENTER'; cu.align_y='CENTER'; cu.extrude=.008; cu.space_character=sp; o=bpy.data.objects.new('t',cu); bpy.context.scene.collection.objects.link(o); o.rotation_euler=(D(90),0,0); o.location=loc; o.data.materials.append(mat('#f2ead8')); o.parent=par; return o
    words('WTS',.25,(0,-.095,0),1.04,S); words('THE  WELLER  REPORT',.098,(.02,1.09,1.865),1.18)
    k=mat('#17131a','gloss'); m=empty('mic'); loft([oval((0,0,0),.07,.07,16),oval((0,0,.028),.062,.062,16)],k,.004,m); rod((0,0,.02),(-.045,.0,.27),.0085,mat('#a9a39a','metal'),m); rod((-.040,0,.255),(-.066,0,.345),.030,k,m,n=14,bevel=.006); m.location=(.40,-.62,.77)
    pp=mat('#eee5d0'); box((-.02,-.60,.7725),(.235,.31,.004),pp,.0008,rot=(0,0,4)); [box((-.02+.0*i,-.70+i*.032,.7752),(.15-.02*(i%2),.004,.0008),mat('#6a6258'),0,rot=(0,0,4)) for i in range(6)]
    sl=empty('slip'); box((0,0,0),(.15,.10,.003),mat('#e3c56c'),.0006,par=sl); box((0,.035,.002),(.15,.012,.001),mat('#a8452a'),0,par=sl); sl.location=(-.27,-.62,.774); return sl

def chain(H,y): # the slide at y; the links hang between it and the frame
    H['slide'].location.y=y; a=V((.580,y,1.325)); b=V((.545,-.455,1.325)); sag=.03+.11*(1-min(1,abs(y+.455)/.24))
    for i,o in enumerate(H['chain']): u=(i+.5)/11; o.location=a.lerp(b,u)-V((0,0,sag*math.sin(u*math.pi))); o.rotation_euler=(math.cos(u*math.pi)*sag*9,0,0)
