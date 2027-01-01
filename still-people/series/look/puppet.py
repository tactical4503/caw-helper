"""The cast as jointed puppets, built to the reference sheets. Rigid parts on joints, like a stop-motion figure."""
from wh import *
HOLLIS=dict(skin='#bb7650',dark='#8a3a22',hair='#1d120c',shirt='#2f668f',pants='#47606e',shoe='#4a2413',belt='#1d2f38',stache=True,curl=True)
HAL=dict(skin='#d8a582',dark='#a5482f',hair='#5b4037',temple='#cfcabb',shirt='#f2ecdd',jacket='#9c4a26',pants='#2a2026',shoe='#171214',glasses=True,tie='#dfa94e')
R_,N_='#9a4526','#39415f'
JO=dict(skin='#cf9268',dark='#9c5038',hair='#4f2f20',shirt='#9c3f1f',cuff='#9c3f1f',pants='#3b466f',shoe='#6e3c20',belt='#2a1c16',plain=True,turtle=True,woman=True,ear=True,cloud=1.06,size=.965,w=.90,waist=.07,face=(.97,.95,.96))
RUTH=dict(skin='#d09a72',dark='#a8553c',hair='#4a2c1e',shirt='#d3c6ae',cuff='#d3c6ae',rib='#c0ab90',pants='#8c3a1c',shoe='#3f2a20',turnup='#a9542a',plain=True,bib=True,woman=True,clip=True,freckles=18,cloud=.98,seed=9,size=.78,head=1.20,w=.92,face=(1.04,.94,.88),stripes=[(.36,R_),(.31,N_),(.15,R_)],arm=[(.07,R_),(.15,N_),(.23,R_)],fore=[(.06,N_),(.14,R_)])
GUARD=dict(skin='#bd9079',dark='#93594a',hair='#cfcabd',shirt='#8fa392',cuff='#5f7365',pants='#57534e',shoe='#241b16',plain=True,rib='#66786a',guard=True,size=.93,w=.93,face=(.98,1,1.02),glove='#c3b593')
MAVIS=dict(HOLLIS,skin='#b98054',hair='#a9a69c',shirt='#b98528',cuff='#4a5f72',collar='#b98528',skirt='#b98528',stache=False,size=.92,pants='#a8714a')
DORIS=dict(HOLLIS,skin='#8a5535',hair='#22160f',shirt='#3c7050',cuff='#33475a',collar='#3c7050',skirt='#3c7050',stache=False,size=.95,pants='#7a4a2e')
ELBERT=dict(HOLLIS,skin='#cda27c',hair='#9c8a63',shirt='#3d4f33',cuff='#3d4f33')
JULES=dict(HOLLIS,skin='#9a5a34',hair='#5a2f1c',shirt='#a03722',cuff='#a03722',size=.98)
MILKMAN=dict(HOLLIS,skin='#c99a74',hair='#5b4037',shirt='#dcd8cb',cuff='#dcd8cb',pants='#dcd8cb',belt='#2b2b2e',stache=False,size=1.01,milk=True,curl=False)
SHOPPER=dict(JO,hair='#7a3520',shirt='#b0603a',cuff='#b0603a',pants='#c99474',skirt='#b0603a',turtle=False,rib='#e0cfae',belt=None,ear=False,seed=12,cloud=.92,size=.94)
CARDIGAN=dict(JO,hair='#3a261c',shirt='#b98a2e',cuff='#b98a2e',pants='#c08a68',skirt='#5e3a26',turtle=False,rib='#e0cfae',belt=None,seed=21,cloud=.88,size=.95)
DALE=dict(HOLLIS,skin='#b9754a',shirt='#cdbd98',cuff='#2b3d63',pants='#3a5263',hat=True)
def straw(): # a separate object
    H=empty('hat'); m=mat('#cba860','cloth'); loft([oval((0,0,0),.155,.165,18,0),oval((0,0,.010),.157,.167,18,0)],m,.003,H); loft([oval((0,0,.008),.098,.108,14,0),oval((0,0,.060),.090,.100,14,0),oval((0,0,.078),.070,.080,14,0)],m,.005,H); loft([oval((0,0,.010),.1005,.1105,14,0),oval((0,0,.034),.097,.107,14,0)],mat('#4a2a1a','cloth'),.001,H); return H
def milkcap():
    H=empty('milkcap'); m=mat('#dcd8cb','cloth'); loft([oval((0,0,-.02),.098,.108,14,0),oval((0,0,.03),.100,.110,14,0),oval((0,0,.045),.080,.090,14,0)],m,.004,H); box((0,-.118,-.016),(.12,.07,.008),mat('#2b2b2e','gloss'),.003,rot=(10,0,0),par=H); return H
def worn(h,dirt='#4a3d2c',z=(-.20,-.54),amt=.55,fade=.0): # thirty years of weather: blotches, grime that climbs from one end, soft creases
    key=('worn'+h,dirt,z,amt); 
    if key in MATS: return MATS[key]
    m=mat(h,'cloth').copy(); MATS[key]=m; n=m.node_tree.nodes; l=m.node_tree.links; b=n['Principled BSDF']; src=b.inputs['Base Color'].links[0].from_socket; co=n.new('ShaderNodeTexCoord')
    def noise(sc,lo,hi,sq=(1,1,1)):
        mp=n.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=sq; l.new(co.outputs['Object'],mp.inputs['Vector']); x=n.new('ShaderNodeTexNoise'); x.inputs['Scale'].default_value=sc; x.inputs['Detail'].default_value=6; l.new(mp.outputs['Vector'],x.inputs['Vector']); r=n.new('ShaderNodeMapRange'); r.inputs['From Min'].default_value=lo; r.inputs['From Max'].default_value=hi; l.new(x.outputs['Fac'],r.inputs['Value']); return r.outputs['Result'],x.outputs['Fac']
    def ma(op,a,c): q=n.new('ShaderNodeMath'); q.operation=op; q.use_clamp=True; [l.new(v,q.inputs[i]) if not isinstance(v,(int,float)) else setattr(q.inputs[i],'default_value',v) for i,v in enumerate((a,c))]; return q.outputs[0]
    bl,_=noise(6.5,.50,.72); st,_=noise(17,.56,.70); cr,cf=noise(5,.3,.7,(3.2,3.2,.9)); sp=n.new('ShaderNodeSeparateXYZ'); l.new(co.outputs['Object'],sp.inputs[0]); g=n.new('ShaderNodeMapRange'); g.interpolation_type='SMOOTHSTEP'; g.inputs['From Min'].default_value=z[0]; g.inputs['From Max'].default_value=z[1]; l.new(sp.outputs['Z'],g.inputs['Value'])
    rag,_=noise(11,.30,.62); f=ma('MULTIPLY',ma('ADD',ma('ADD',ma('MULTIPLY',bl,.62),ma('MULTIPLY',st,.45)),ma('MULTIPLY',ma('ADD',g.outputs['Result'],ma('MULTIPLY',ma('MULTIPLY',g.outputs['Result'],rag),.9)),.85)),amt*1.35)
    x=n.new('ShaderNodeMix'); x.data_type='RGBA'; l.new(f,x.inputs[0]); l.new(src,x.inputs[6]); x.inputs[7].default_value=hexc(dirt); l.new(x.outputs[2],b.inputs['Base Color'])
    bp=n.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=.55; bp.inputs['Distance'].default_value=.03; l.new(cf,bp.inputs['Height']); old=b.inputs['Normal'].links[0].from_node; l.new(bp.outputs['Normal'],old.inputs['Normal']); return m
class Puppet:
    UA,FA,TH,SH=.285,.262,.44,.41; HIP,SHO=.93,.52 # shoulder height above the hips
    def __init__(s,o):
        s.o=o; s.root=empty('root'); s.b={n:empty(n) for n in('pelvis','chest','neck','head','ua_r','fa_r','ha_r','ua_l','fa_l','ha_l','th_r','sh_r','ft_r','th_l','sh_l','ft_l')}; s.fing={}
        s._body(); s._head()
        for sd in(-1,1): s._hand(sd)
        if o.get('skirt'): s._skirt(o['skirt'],.52)
        if o.get('guard'): s._guard()
        if o.get('hat'): s.hat=straw(); s.hat.parent=s.fc; s.hat.location=(0,.006,.098); s.hat.rotation_euler=(D(-5),0,0)
        if o.get('milk'): s.cap=milkcap(); s.cap.parent=s.fc; s.cap.location=(0,.0,.112)
    def _body(s):
        o=s.o; top=mat(o.get('jacket',o['shirt']),'cloth') if not o.get('worn') else worn(o['shirt'],z=(-.14,-.27)); pa=mat(o['pants'],'cloth'); B=s.b
        def ring(z,w,f,b,n=10): # a soft-cornered chest section
            P=[(-.45,-1),(.45,-1),(.88,-.62),(1,0),(.84,.66),(.42,1),(-.42,1),(-.84,.66),(-1,0),(-.88,-.62)]; w*=o.get('w',1.)*(1-o.get('waist',0)*max(0,1-abs(z-.08)/.16)); return [V((x*w,(y*f if y<0 else y*b),z)) for x,y in P]
        if 'jacket' in o: loft([ring(-.20,.196,.152,.150),ring(-.06,.180,.140,.134),ring(.10,.162,.120,.110)],top,.006,B['pelvis'])
        else: loft([ring(-.10,.170,.122,.120),ring(-.055,.168,.124,.114)],pa,.006,B['pelvis']); loft([ring(-.070,.172,.128,.118),ring(.10,.162,.120,.110)],top,.006,B['pelvis'])
        loft([ring(-.02,.157,.114,.104),ring(.12,.168,.126,.112),ring(.26,.186,.134,.118),ring(.37,.192,.122,.112),ring(.430,.178,.094,.100),ring(.478,.090,.066,.072)],top,.008,B['chest'])
        for sd in(-1,1):
            k='r' if sd<0 else 'l'
            ua=s.UA; fa=s.FA; cu=worn(o['cuff'],z=(-.1,-.26),amt=.8) if o.get('worn') else mat(o.get('cuff','#27567a' if 'jacket' not in o else '#f2ecdd'),'cloth')
            loft([oval((0,0,.048),.034,.040),oval((0,0,.024),.056,.062),oval((0,.0,-.03),.062,.068),oval((0,0,-.14),.056,.062),oval((0,0,-ua-.015),.050,.054)],top,.005,B['ua_'+k])
            loft([oval((0,0,.035),.040,.044),oval((0,0,-.02),.053,.057),oval((0,0,-.11),.049,.053),oval((0,0,-fa+.045),.039,.043)],top,.005,B['fa_'+k]); loft([oval((0,0,-fa+.055),.042,.046),oval((0,0,-fa+.008),.040,.044)],cu,.003,B['fa_'+k])
            g=.66 if o.get('skirt') else .74 if o.get('guard') else 1.; ak=-.425 if o.get('skirt') else -.36; loft([oval((0,0,.0),.070*g,.072*g),oval((0,0,-.07),.088*g,.094*g),oval((0,0,-.25),.080*g,.086*g),oval((0,0,-s.TH-.01),.066*g,.070*g)],pa,.006,B['th_'+k]); loft([oval((0,0,.03),.060*g,.064*g),oval((0,0,-.05),.067*g,.071*g),oval((0,0,ak),.078*(g*g if g<.7 else 1),.086*(g*g if g<.7 else 1))],pa,.006,B['sh_'+k])
            box((0,-.055,-.030),(.10,.27,.085),mat(o['shoe'],'paint'),.018,par=B['ft_'+k]); box((0,-.055,-.074),(.106,.28,.018),mat('#120b0c','paint'),.004,par=B['ft_'+k])
        sk=mat(o['skin'],'skin'); loft([oval((0,0,-.04),.056,.060),oval((0,-.004,.10),.052,.056)],sk,.004,B['neck'])
        C=B['chest']; fy=lambda z:-key(z,[[-.02,.114],[.12,.126],[.26,.134],[.37,.122],[.435,.092],[.475,.066]])
        if o.get('plain'): s._plain(ring,fy,top,pa)
        elif 'jacket' not in o:
            li=mat('#3b769f' if o['shirt']=='#2f668f' else o.get('collar',o['cuff']),'cloth')
            for q in(-1,1): obj('collar',[V((q*.012,fy(.455)-.016,.462)),V((q*.082,fy(.47)+.03,.487)),V((q*.098,-.088,.425)),V((q*.055,fy(.36)-.014,.365)),V((q*.012,fy(.455)-.006,.455)),V((q*.082,fy(.47)+.045,.480)),V((q*.098,-.078,.418)),V((q*.055,fy(.36)-.004,.362))],[(0,1,2,3),(4,7,6,5),(0,3,7,4),(1,0,4,5),(2,1,5,6),(3,2,6,7)],li,.002,par=C)
            loft([oval((0,0,.45),.072,.074,10),oval((0,-.002,.492),.064,.066,10)],li,.003,C); w=mat('#efe8d8','gloss')
            for z in(.37,.29,.21,.13,.05): ball((0,fy(z)-.004,z),(.0065,.004,.0065),w,C,10)
            Z=[-.015,.05,.12,.19,.26,.32,.37,.41,.44]; n=len(Z); obj('pk',[V((x,fy(z)-e,z)) for x,e in((-.015,.0005),(-.013,.0032),(.013,.0032),(.015,.0005)) for z in Z],[(a*n+i,a*n+i+1,a*n+n+i+1,a*n+n+i) for a in range(3) for i in range(n-1)],top,0,par=C)
            b=B['pelvis']; loft([ring(-.075,.176,.131,.121),ring(-.035,.176,.131,.121)],mat(o['belt'],'paint'),.003,b); box((0,-.136,-.055),(.056,.012,.036),mat('#c99a4a','metal'),.004,par=b)
        else:
            w=mat(o['shirt'],'cloth'); J=mat('#a9542d','cloth'); T=mat(o['tie'],'cloth')
            f=lambda x,z,e:V((x,fy(z)*(1-.30*max(0,(abs(x)-.085)/.10)**1.3)-e-.004,z))
            def plate(P,m,e0,e1,bv=.0015): # a stiff piece of cloth lying on the chest
                a=[f(x,z,e1) for x,z in P]; b=[f(x,z,e0) for x,z in P]; n=len(P); obj('pl',a+b,[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)],m,bv,par=C)
            plate([(-.078,.455),(.078,.455),(.07,.36),(.05,.22),(.004,.09),(-.004,.09),(-.05,.22),(-.07,.36)],w,-.01,.006)
            plate([(-.017,.425),(.017,.425),(.021,.37),(.025,.28),(.028,.22),(.030,.17),(0,.125),(-.030,.17),(-.028,.22),(-.025,.28),(-.021,.37)],T,.0,.014); plate([(-.021,.450),(.021,.450),(.015,.412),(-.015,.412)],T,.0,.021)
            for i in range(5): z=.395-i*.048; plate([(-.022-i*.0016,z-.012),(.022+i*.0016,z+.010),(.022+i*.0016,z-.001),(-.022-i*.0016,z-.023)],mat('#a8481c','cloth'),.011,.0150,.0003)
            for q in(-1,1):
                plate([(q*.062,.468),(q*.118,.405),(q*.140,.345),(q*.098,.335),(q*.108,.305),(q*.040,.155),(q*.008,.075),(q*.004,.095),(q*.052,.25),(q*.070,.38)][::q],J,-.006,.019,.002)
                plate([(q*.006,.452),(q*.060,.480),(q*.068,.425),(q*.034,.395)][::q],w,.0,.018)
            loft([oval((0,0,.45),.070,.072,10),oval((0,-.002,.496),.062,.064,10)],w,.003,C); plate([(-.125,.262),(-.075,.262),(-.075,.276),(-.125,.276)],w,.0,.012)
            plate([(-.005,.085),(.005,.085),(.012,-.01),(-.002,-.01)],J,-.004,.006); ball((0,fy(.045)-.010,.045),(.010,.005,.010),mat('#3a1c10','gloss'),C,12)
    def _plain(s,ring,fy,top,pa): # a pullover: turtleneck, or a round neck under overalls
        o=s.o; C=s.b['chest']; b=s.b['pelvis']
        if o.get('turtle'): loft([oval((0,0,.45),.066,.068,10),oval((0,-.002,.535),.059,.062,10)],top,.004,C)
        else: loft([oval((0,0,.45),.066,.068,10),oval((0,-.002,.488),.060,.062,10)],mat(o['rib'],'cloth'),.004,C)
        if o.get('belt'):
            loft([ring(-.075,.176,.131,.121),ring(-.035,.176,.131,.121)],mat(o['belt'],'paint'),.003,b); g=mat('#cbb98c','metal')
            for c,z in(((0,-.137,-.038),(.060,.010,.008)),((0,-.137,-.072),(.060,.010,.008)),((-.027,-.137,-.055),(.008,.010,.042)),((.027,-.137,-.055),(.008,.010,.042))): box(c,z,g,.002,par=b)
        for z,c in o.get('stripes',[]): # knitted bands round the body and both sleeves
            m=mat(c,'cloth'); w,f,k=[key(z,K) for K in([[-.02,.157],[.12,.168],[.26,.186],[.37,.192],[.43,.178]],[[-.02,.114],[.12,.126],[.26,.134],[.37,.122],[.43,.094]],[[-.02,.104],[.12,.112],[.26,.118],[.37,.112],[.43,.100]])]
            loft([ring(z-.009,w+.002,f+.002,k+.002),ring(z+.009,w+.002,f+.002,k+.002)],m,.001,C)
        for q in('r','l'):
            for z,c in o.get('arm',[]): loft([oval((0,0,-z-.009),.0585,.0645),oval((0,0,-z+.009),.0595,.0655)],mat(c,'cloth'),.001,s.b['ua_'+q])
            for z,c in o.get('fore',[]): u=key(z,[[.02,.055],[.11,.051],[.21,.042]]); loft([oval((0,0,-z-.008),u,u+.004),oval((0,0,-z+.008),u+.001,u+.005)],mat(c,'cloth'),.001,s.b['fa_'+q])
            if o.get('turnup'): loft([oval((0,0,-.375),.088,.096),oval((0,0,-.300),.086,.094)],mat(o['turnup'],'cloth'),.004,s.b['sh_'+q])
        if o.get('bib'): # overalls
            g=mat('#c98f3c','metal'); f=lambda x,z,e:V((x,fy(z)*(1-.30*max(0,(abs(x)-.085)/.10)**1.3)-e-.004,z))
            def plate(P,m,e0,e1): a=[f(x,z,e1) for x,z in P]; c=[f(x,z,e0) for x,z in P]; n=len(P); obj('pl',a+c,[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]+[(i,i+n,(i+1)%n+n,(i+1)%n) for i in range(n)],m,.002,par=C)
            plate([(-.105,.305),(0,.305),(.105,.305),(.112,.20),(.118,.10),(.120,-.02),(0,-.02),(-.120,-.02),(-.118,.10),(-.112,.20)],pa,-.006,.010); plate([(-.055,.255),(.055,.255),(.055,.15),(-.055,.15)],mat(o['turnup'],'cloth'),.008,.014)
            loft([ring(-.070,.176,.132,.122),ring(.10,.170,.126,.116)],pa,.006,b); loft([ring(-.02,.166,.118,.112),ring(.085,.170,.124,.114)],pa,.004,C)
            for q in(-1,1):
                P=[f(q*.085,.285,.012),f(q*.088,.37,.010),V((q*.092,-.06,.462)),V((q*.092,.03,.468)),V((q*.075,.108,.40)),V((q*.045,.128,.20)),V((q*.03,.122,.08))]; h=.021; n=len(P); obj('strap',[v+V((d*h,0,0)) for d in(-1,1) for v in P]+[v+V((d*h,0,0))+(V((0,-.006,0)) if i<2 else V((0,0,.008)) if i<4 else V((0,.006,0))) for d in(-1,1) for i,v in enumerate(P)],[(i,i+1,n+i+1,n+i) for i in range(n-1)]+[(2*n+i,2*n+i+1,3*n+i+1,3*n+i) for i in range(n-1)]+[(i,i+1,2*n+i+1,2*n+i) for i in range(n-1)]+[(n+i,n+i+1,3*n+i+1,3*n+i) for i in range(n-1)],pa,0,par=C)
                c=f(q*.085,.278,.020); ball(c,(.014,.006,.014),g,C,14)
    def _skirt(s,c,L,w=(.192,.150,.140),h=(.250,.215,.205)):
        P=s.b['pelvis']; r=lambda u:oval((0,.0,-.04-L*u),*[w[0]+(h[0]-w[0])*u,w[1]+(h[1]-w[1])*u],12); loft([oval((0,0,.05),.186,.140,12)]+[r(u) for u in(0,.33,.66,1)],mat(c,'cloth'),.006,P)
    def _guard(s): # a mackintosh worn for thirty years, a rust sash, a whistle, a flat cloth cap
        o=s.o; C=s.b['chest']; P=s.b['pelvis']; F=s.fc; wn=o.get('worn'); c=worn(o['shirt'],z=(.0,-.62)) if wn else mat('#8fa392','cloth'); c2=worn(o['shirt'],z=(-.16,-.50),amt=.72) if wn else c; d=worn(o['cuff'],amt=.7) if wn else mat('#66786a','cloth'); rs=worn('#7d4630',z=(-.9,-1.),amt=.5) if wn else mat('#a3572f','cloth'); k=.93
        W=lambda z:(key(z,[[-.06,.176],[.12,.186],[.26,.196],[.37,.196],[.44,.170],[.475,.110]]),key(z,[[-.06,.142],[.12,.150],[.26,.152],[.37,.138],[.44,.108],[.475,.082]]),key(z,[[-.06,.130],[.12,.140],[.26,.146],[.37,.136],[.44,.112],[.475,.084]]))
        def R(z,e=0): a,f,b=W(z); return [V(((a+e)*k*math.sin(math.tau*i/14),-(f+e if math.cos(math.tau*i/14)>0 else b+e)*math.cos(math.tau*i/14),z)) for i in range(14)]
        def on(x,z,e): a,f,b=W(z); return V((x,-(f+e)*math.sqrt(max(.02,1-(x/(a*k))**2)),z))
        loft([R(z) for z in(-.06,.12,.26,.37,.44,.475)],c,.006,C)
        sk=lambda z,e=0:oval((0,0,z),key(z,[[-.54,.222],[-.05,.190],[.06,.176]])+e,key(z,[[-.54,.196],[-.05,.158],[.06,.146]])+e,14,0)
        if not wn: loft([sk(z) for z in(.06,-.05,-.22,-.40,-.46)],c,.006,P); loft([sk(-.455,.002),sk(-.54,.003)],d,.005,P) # hem gone dark with road water
        else: # the hem hangs by its last stitches; a square has been let in by somebody who was not a tailor
            rh=random.Random(7); lo=[v+V((rh.uniform(-.006,.006),rh.uniform(-.006,.006),rh.uniform(-.020,.026)-(.030 if i in(4,5) else 0))) for i,v in enumerate(sk(-.535,.004))]; loft([sk(z) for z in(.06,-.05,-.22,-.40)]+[sk(-.47,.001),lo],c2,.006,P)
            pz=mat('#4f5a4e','cloth'); th=mat('#b9ad90','cloth'); yy=lambda z:-key(z,[[-.54,.196],[-.05,.158]]); a_=[V((x,yy(z)*math.sqrt(1-(x/.215)**2)-.004,z)) for x,z in((-.125,-.285),(-.045,-.270),(-.038,-.372),(-.120,-.385))]; obj('patch',a_+[v+V((0,.006,0)) for v in a_],[(0,1,2,3),(7,6,5,4)]+[(i,(i+1)%4,4+(i+1)%4,4+i) for i in range(4)],pz,.001,par=P)
            for i in range(4):
                for j in range(5): v=a_[i].lerp(a_[(i+1)%4],(j+.5)/5); q=(v-(a_[0]+a_[2])/2); q.y=0; q.normalize(); rod(v+q*.007+V((0,-.002,0)),v-q*.007+V((0,-.003,0)),.0012,th,P,4)
            for q in('r','l'): loft([oval((0,-.0,-.235),.0585,.0640),oval((0,0,-.285),.0560,.0600)],mat('#4f5a4e','cloth'),.003,s.b['ua_'+q])
        def strip(Q,h,m,e=.007): # a band lying on the coat through the points Q
            n=len(Q); up=V((0,0,1)); v=[]
            for j,q in enumerate(Q): t=(Q[min(n-1,j+1)]-Q[max(0,j-1)]).normalized(); o_=V((q.x,q.y*1.6,0)).normalized(); w=t.cross(o_).normalized()*h; v+=[q+w,q-w,q-w+o_*e,q+w+o_*e]
            obj('band',v,[(4*j+a,4*j+(a+1)%4,4*j+4+(a+1)%4,4*j+4+a) for j in range(n-1) for a in range(4)]+[(0,1,2,3),tuple(range(4*n-4,4*n))],m,.001,par=C)
        strip([on(-.150+.30*u,.02+.40*u,.001) for u in [i/10 for i in range(11)]],.026,rs); strip([V((.150-.30*u,W(.02+.40*(1-u))[2]*math.sqrt(1-((.150-.30*u)/(W(.02+.40*(1-u))[0]*k))**2)+.002,.02+.40*(1-u))) for u in [i/10 for i in range(11)]],.026,rs)
        loft([R(-.035,.006),R(.020,.006)],rs,.003,C); q=on(.0,-.008,.012); box(q,(.056,.012,.046),mat('#a8975f','metal'),.003,par=C)
        for z,m in(((.38,'#4a4238'),(.11,'#9a8d70')) if wn else ((.38,'#4a4238'),(.29,'#4a4238'),(.11,'#9a8d70'))): ball(on(.012,z,.003),(.0125,.007,.0125),mat(m,'gloss'),C,12)
        for z in(-.13,-.26): q=sk(z)[0]; ball((.012,-key(z,[[-.54,.196],[-.05,.158]])-.003,z),(.0125,.007,.0125),mat('#4a4238','gloss'),P,12)
        for q in(-1,1): # collar and pocket flaps
            A=[on(q*.014,.395,.012),on(q*.030,.452,.014),V((q*.092,-.050,.492)),V((q*.128,-.052,.440)),on(q*.100,.372,.016)]; B=[v+V((0,.010,-.002)) for v in A]; obj('lapel',A+B,[(0,1,2,3,4),(9,8,7,6,5)]+[(i,(i+1)%5,5+(i+1)%5,5+i) for i in range(5)],d,.002,par=C)
            box((q*.105,-.156,-.15-.008*q),(.090,.014,.030),d,.004,rot=(4,3*q,q*24),par=P)
        loft([oval((0,.006,.470),.080,.080,12),oval((0,.014,.512),.070,.072,12)],d,.004,C)
        for a,b in((V((-.062,-.062,.488)),on(-.035,.235,.014)),(V((.062,-.062,.488)),on(-.035,.235,.014))): rod(a,(a+b)/2+V((0,-.030,0)),.0022,mat('#b9ad90','cloth'),C,6); rod((a+b)/2+V((0,-.030,0)),b,.0022,mat('#b9ad90','cloth'),C,6)
        q=on(-.035,.215,.014); rod(q+V((-.020,0,0)),q+V((.020,0,0)),.009,mat('#9a958a','metal'),C,12)
        # face: tired, seventy, sorry to trouble you
        sh=mat('#a5735f','skin'); wh=mat('#d9d4c6','hair'); lw=mat('#b98a74','skin')
        for q in(-1,1):
            s.brow[q].hide_render=True
            for o2 in s.brow[q].children: o2.hide_render=True
            box((0,-.003,.002),(.050,.018,.015),wh,.004,par=s.brow[q]); box((q*.034,-.006,-.006),(.018,.016,.014),wh,.004,rot=(0,q*28,0),par=s.brow[q])
            obj('bag',[V((q*x,y,z)) for x,y,z in((.016,-.0800,-.012),(.036,-.0835,-.019),(.056,-.0735,-.013),(.052,-.0745,-.020),(.036,-.0820,-.026),(.020,-.0800,-.020))],[(0,1,4,5),(1,2,3,4)],sh,0,par=F)
            rod((q*.021,-.0845,-.040),(q*.036,-.0790,-.064),.0017,sh,F,6); rod((q*.036,-.0790,-.064),(q*.037,-.0730,-.084),.0015,sh,F,6)
        # a soft driver's cap: pancake of cloth sitting low, small peak in the same cloth
        cp=mat('#8b8468','cloth'); cd=mat('#6f6a54','cloth'); K=s.cap=empty('cap',F); K.location=(0,.004,.066); K.rotation_euler=(D(-7),D(4),0)
        loft([oval((0,.004,-.006),.093,.103,14,0),oval((0,.004,.022),.092,.102,14,0)],cd,.004,K); loft([oval((0,.002,.018),.094,.104,14,0),oval((.002,.008,.036),.116,.126,14,0),oval((.005,.014,.058),.108,.116,14,0),oval((.006,.020,.072),.066,.070,14,0)],cp,.006,K)
        A=[V((math.sin(a)*.088,.004-math.cos(a)*.098,.002)) for a in [D(x) for x in(-52,-30,-10,10,30,52)]]; B=[V((math.sin(a)*.086,-.006-math.cos(a)*.140,-.014)) for a in [D(x) for x in(-44,-27,-9,9,27,44)]]; n=6; obj('peak',A+B+[v-V((0,0,.006)) for v in A+B],[tuple(range(n))+tuple(range(2*n-1,n-1,-1)),tuple(range(2*n,3*n))+tuple(range(4*n-1,3*n-1,-1))]+[(n+i,n+i+1,3*n+i+1,3*n+i) for i in range(n-1)],cd,.002,par=K)
    def _cloud(s,F,hr): # big faceted curls, open round the face
        o=s.o; rd=random.Random(o.get('seed',4)); k=o.get('cloud',1.)
        for x,y,z,r in((0,.0,.120,.060),(-.045,-.030,.128,.042),(.040,-.036,.130,.044),(.005,-.058,.126,.036),(-.050,-.066,.098,.028),(.052,-.066,.100,.027),(-.082,-.020,.102,.042),(.082,-.020,.102,.042),(-.105,.000,.055,.044),(.105,.000,.055,.044),(-.116,.004,.005,.046),(.116,.004,.005,.046),(-.112,.006,-.045,.046),(.112,.006,-.045,.046),(-.092,.014,-.088,.040),(.092,.014,-.088,.040),(-.05,.070,.105,.055),(.05,.070,.105,.055),(-.075,.075,.045,.055),(.075,.075,.045,.055),(0,.095,.06,.060),(-.07,.070,-.03,.055),(.07,.070,-.03,.055),(0,.09,-.02,.060),(-.045,.066,-.09,.045),(.045,.066,-.09,.045),(0,.072,-.095,.045)):
            lump((x*(1+(k-1)*.8),y,z),(r*k,r*k,r*.95*k),hr,(rd.random()*90,rd.random()*90,0),1,F,jit=.10,seed=int(x*999+z*77),bevel=.0015)
        if o.get('ear'):
            for q in(-1,1):
                P=[V((q*.096,-.004+.016*math.sin(a),-.046+.018*math.cos(a))) for a in [i*math.tau/14 for i in range(14)]]
                for a,c in zip(P,P[1:]+P[:1]): rod(a,c,.0032,mat('#d9a441','metal'),F,6)
        if o.get('clip'): box((-.060,-.094,.108),(.030,.010,.013),mat('#efe3c4','gloss'),.002,rot=(0,35,0),par=F)
        for i in range(o.get('freckles',0)): a=rd.uniform(.018,.056)*(1 if i%2 else -1); z=rd.uniform(-.034,-.014); y=-.0795+.10*max(0,abs(a)-.034)**1.0; ball((a,y-.0008,z),(.0015,.0012,.0015),mat('#9c5a38','skin'),F,6)
    def _hand(s,sd):
        k='r' if sd<0 else 'l'; H=s.b['ha_'+k]; m=mat(s.o['skin'],'skin'); x=sd
        if s.o.get('guard'): # stuffed cloth gloves as wide as a tea tray
            G=empty('glove',H); G.scale=(2.05,2.25,1.85); m=mat(s.o['glove'],'cloth') if not s.o.get('worn') else worn(s.o['glove'],'#5d4c36',z=(-.06,-.20),amt=.60); loft([oval((0,0,.115),.046,.050),oval((0,0,.05),.060,.064),oval((0,0,-.02),.058,.050)],mat('#a89c7e','cloth'),.005,H); H=G; ball((0,-.014,-.055),(.030,.010,.030),mat('#9c9078' if not s.o.get('worn') else '#6d604a','cloth'),G,12)
        if s.o.get('big'): G=empty('big',H); G.scale=(s.o['big'],)*3; H=G
        loft([oval((0,0,.030),.026,.031,8),oval((0,0,0),.030,.026,8),oval((x*.002,0,-.035),.040,.020,8),oval((0,0,-.075),.042,.017,8),oval((0,0,-.090),.039,.0145,8)],m,.005,H); F=[]
        for i,(fx,L,r) in enumerate([(.0285,.072,.0100),(.0095,.080,.0104),(-.0098,.074,.0098),(-.0275,.058,.0086)]): # index sits on the thumb side
            a=empty('f',H); a.location=(x*fx,0,-.086); loft([oval((0,0,.008),r,r*1.02,6),oval((0,0,-L*.5),r*.96,r*.98,6)],m,.002,a); b=empty('g',a); b.location=(0,0,-L*.48); loft([oval((0,0,.004),r*.95,r*.97,6),oval((0,0,-L*.38),r*.88,r*.88,6),oval((0,0,-L*.52),r*.52,r*.5,6)],m,.002,b); F.append((a,b))
        a=empty('t',H); a.location=(x*.030,-.004,-.026); loft([oval((0,0,.016),.0165,.0165,6),oval((0,0,-.044),.0125,.0125,6)],m,.003,a); b=empty('u',a); b.location=(0,0,-.040); loft([oval((0,0,.006),.0122,.0122,6),oval((0,0,-.026),.0108,.0108,6),oval((0,0,-.038),.006,.006,6)],m,.002,b); s.fing[k]=(F,(a,b),x)
    POSE=dict(relax=([14,18,22,26],[22,26,30,34],(28,14,16),1.5),flat=([2,0,0,3],[4,4,4,6],(38,4,6),3),grip=([62,66,70,72],[78,80,82,82],(34,48,40),0),hold=([38,42,46,50],[46,48,50,52],(30,38,24),1),spread=([-4,-2,-2,0],[10,8,10,14],(58,0,8),8),point=([6,60,68,72],[8,78,82,82],(30,44,36),0),press=([-6,-8,-6,-4],[14,16,16,18],(52,4,10),5))
    def fingers(s,k,p):
        F,T,x=s.fing[k]; A,B,t,sp=s.POSE[p] if isinstance(p,str) else p
        for i,(a,b) in enumerate(F): a.rotation_euler=(D(-A[i]),D(x*(1.5-i)*sp*-1),0); b.rotation_euler=(D(-B[i]),0,0)
        T[0].rotation_euler=(D(-t[1]),D(-x*t[0]),0); T[1].rotation_euler=(D(-t[2]*.4),D(x*t[2]*.6),0)
    @staticmethod
    def mix(s,a,b,u): A,B=[Puppet.POSE[q] if isinstance(q,str) else q for q in(a,b)]; l=lambda p,q:p+(q-p)*u; return ([l(*q) for q in zip(A[0],B[0])],[l(*q) for q in zip(A[1],B[1])],tuple(l(*q) for q in zip(A[2],B[2])),l(A[3],B[3]))
    def _head(s):
        o=s.o; H=s.b['head']; s.fc=F=empty('fc',H); F.location=(0,-.014,.130); F.scale=V(o.get('face',(1,1,1)))*1.22*o.get('head',1.); sk=mat(o['skin'],'skin'); hr=mat(o['hair'],'hair'); dk=mat(o['dark'],'skin')
        S=[(-.44,-1),(.44,-1),(.84,-.70),(1,-.08),(.90,.55),(.48,1),(-.48,1),(-.90,.55),(-1,-.08),(-.84,-.70)]
        R=[(-.118,.040,.078,.000),(-.108,.046,.081,.010),(-.074,.065,.086,.036),(-.032,.0775,.087,.072),(.012,.080,.084,.088),(.050,.079,.083,.092),(.085,.072,.076,.086),(.112,.052,.052,.064)]
        loft([[V((x*w,y*(f if y<0 else max(b,.004)),z)) for x,y in S] for z,w,f,b in R],sk,.0035,F)
        obj('nose',[V((-.0095,-.080,.030)),V((.0095,-.080,.030)),V((-.0055,-.090,.026)),V((.0055,-.090,.026)),V((-.0195,-.080,-.036)),V((.0195,-.080,-.036)),V((-.0125,-.117,-.031)),V((.0125,-.117,-.031)),V((-.010,-.108,-.040)),V((.010,-.108,-.040))],[(0,1,3,2),(2,3,7,6),(0,2,6,4),(1,5,7,3),(6,7,9,8),(4,6,8),(5,9,7),(4,8,9,5)],sk,.0025,par=F)
        s.eye={}; s.lid={}; s.brow={}
        for q in(-1,1):
            e=empty('eye',F); e.location=(q*.0345,-.0745,.0045); e.rotation_euler=(0,0,D(q*10)); e.scale=(.0200,.0120,.0122); ball((0,0,0),(1,1,1),mat('#e9e3d2','eye'),e,24); p=empty('pup',e); ball((0,-.80,0),(.43,.26,.70),mat('#0d0806','eye'),p,18); ball((q*-.0-.14,-1.03,.24),(.10,.05,.16),mat('#ffffff','glow',e=2.),p,8); s.eye[q]=p
            up=empty('ul',e); ball((0,0,0),(1.13,1.16,1.13),sk,up,24,'up'); lo=empty('ll',e); ball((0,0,0),(1.10,1.10,1.10),sk,lo,24,'up'); s.lid[q]=(up,lo)
            b=empty('brow',F); b.location=(q*.036,-.0835,.0335); box((0,0,0),(.046,.011,.0085),mat(o['hair'] if not o.get('temple') else '#4a342c','hair'),.002,par=b); s.brow[q]=b
            loft([[V((q*x,y,z))+V((0,0,0)) for y,z in((-.002,-.030+.0),( .014,-.024),(.022,-.002),(.016,.022),(.0,.026),(-.008,.004))] for x in(.074,.090,.094)],sk,.002,F); lump((q*.0945,.006,.0),(.004,.0085,.017),dk,(0,0,0),1,F)
            if not o.get('woman'): box((q*.0795,-.022,.024),(.010,.020,.052),hr,.002,par=F)
            if o.get('temple'): box((q*.082,-.018,.052),(.014,.046,.030),mat(o['temple'],'hair'),.003,par=F)
        s.up=empty('lipu',F); s.lo=empty('lipl',F); s.mo=empty('mo',F); lip=lambda c,zs:obj('lip',[V((x*.0265,-.0865-d,z)) for x,d,z in zs],[(0,1,2,3),(4,7,6,5),(0,3,7,4),(1,5,6,2),(0,4,5,1),(3,2,6,7)],dk,.0015,par=c)
        ball((0,-.0895,.0022),(.0270,.0060,.0042),dk,s.up,16); ball((0,-.0895,-.0022),(.0235,.0065,.0046),dk,s.lo,16); ball((0,-.0840,0),(.0215,.0045,1.),mat('#1a0606','paint'),s.mo,16); s.lips=[(q.data,[v.co.copy() for v in q.data.vertices]) for q in(s.up.children[0],s.lo.children[0])]; s.teeth=box((0,-.0868,0),(.027,.003,.0045),mat('#e6dcc6','gloss'),.001,par=s.up); s.teeth.location=(0,0,-.0020)
        if o.get('stache'): s.st=box((0,-.0905,-.0525),(.050,.008,.0075),hr,.002,par=F)
        if o.get('woman'): s._cloud(F,hr)
        elif o.get('curl'):
            rd=random.Random(3)
            for i,(x,y,z,r) in enumerate([(-.072,-.055,.100,.034),(-.040,-.074,.108,.035),(-.004,-.080,.112,.037),(.034,-.075,.108,.035),(.068,-.056,.100,.034),(-.088,-.01,.096,.034),(.088,-.01,.096,.034),(-.05,-.03,.138,.040),(0,-.038,.144,.043),(.05,-.03,.138,.040),(-.062,.03,.132,.042),(0,.03,.146,.047),(.062,.03,.132,.042),(-.085,.045,.085,.040),(.085,.045,.085,.040),(-.045,.082,.095,.046),(.045,.082,.095,.046),(0,.088,.060,.048),(-.062,.070,.035,.038),(.062,.070,.035,.038),(0,.082,.015,.045)]): lump((x*.92,y*.92,min(z,.062)) if o.get('hat') else (x,y,z),(r,r,r*1.05) if not o.get('hat') else (r*.9,r*.9,r*.95),hr,(rd.random()*90,rd.random()*90,rd.random()*90),2,F,.10,i)
        elif o.get('guard'):
            for x,y,z,r in((-.066,.040,.030,.030),(.066,.040,.030,.030),(-.045,.070,.020,.034),(.045,.070,.020,.034),(0,.080,.020,.036),(-.03,.074,-.010,.028),(.03,.074,-.010,.028)): lump((x,y,z),(r,r,r),hr,(20,30,40),2,F,.10,3)
        else: # parted, combed over, a little too careful
            sec=lambda c,w,d,h,t:[[V(c)+Matrix.Rotation(D(t),3,'Y')@V((x*w*k,y*d*k,z*h)) for x,y in((-.5,-1),(.5,-1),(1,-.45),(1,.5),(.5,1),(-.5,1),(-1,.5),(-1,-.45))] for z,k in((-1,.86),(-.2,1.),(.55,.86),(1,.5))]
            loft(sec((.020,-.010,.108),.074,.094,.034,9),hr,.005,F); loft(sec((-.056,-.012,.100),.034,.088,.028,-26),hr,.005,F); loft(sec((0,.052,.070),.084,.052,.058,0),hr,.006,F); loft(sec((0,.070,.005),.068,.030,.050,0),hr,.006,F); lump((.030,-.084,.104),(.046,.022,.020),hr,(0,12,-8),2,F)
        if o.get('glasses'):
            g=s.gl=empty('gl',F); k=mat('#0e0a0a','gloss'); y=-.1015
            for q in(-1,1):
                for c,z in(((q*.0365,y,.0235),(.060,.006,.0058)),((q*.0365,y,-.0165),(.060,.006,.0045)),((q*.0365-.0285,y,.0035),(.0052,.006,.043)),((q*.0365+.0285,y,.0035),(.0052,.006,.043))): box(c,z,k,.0012,par=g)
                box((q*.0790,-.050,.018),(.0045,.108,.0055),k,.001,par=g)
            box((0,y,.0155),(.016,.006,.005),k,.001,par=g)
    def face(s,look=(0,0),blink=0.,lid=.16,low=.10,brow=(0,0),brow_in=0.,mouth=0.,wide=0.,smile=0.): # look degrees (x+ his left, y+ up); brow raise mm each side; brow_in tilt+ worried
        for q in(-1,1):
            s.eye[q].rotation_euler=(D(-look[1]*1.2),0,D(look[0]*1.25)); u=max(lid,blink); s.lid[q][0].rotation_euler=(D(92-92*u*1.02),0,0) if 0 else (D(-72+96*u),0,0); s.lid[q][1].rotation_euler=(D(180+70-80*max(low,blink*.5)),0,0)
            b=s.brow[q]; b.location.z=.0335+brow[0 if q<0 else 1]*.001; b.rotation_euler=(0,D(q*(7+brow_in)),D(q*14))
        z=-.0685; o=mouth; s.up.location=(0,0,z+.0045*o); s.lo.location=(0,.0,z-.0150*o); sx=1+wide*.16-o*.12; s.up.scale=(sx,1,1); s.lo.scale=(sx,1,1); s.mo.location=(0,.001,z-.005*o); s.mo.scale=(sx,1,.0008+.0105*o); s.mo.hide_render=o<.05; s.teeth.hide_render=o<.25
        for me,B in s.lips: # the corners of the mouth
            for v,c in zip(me.vertices,B): u=c.x/.027; v.co=(c.x,c.y+.004*abs(u)**2*max(smile,0),c.z+.0075*smile*(u*u-.25))
            me.update()
    def pose(s,p): # people of other sizes are posed at full size and then scaled about the world's origin
        k=s.o.get('size',1.)
        if k==1.: return s._pose(p)
        p=dict(p); p['at']=V(p.get('at',(0,0,0)))/k
        for h in('hr','hl'):
            if h in p and 'p' in p[h] and p[h].get('world'): p[h]=dict(p[h],p=V(p[h]['p'])/k)
        s._pose(p); Z=Matrix.Scale(k,4)
        for n,m in s.W.items(): s.W[n]=Z@m; s.b[n].matrix_world=s.W[n]
    def _pose(s,p):
        M=Matrix; T=M.Translation; E=lambda a:Euler([D(x) for x in a]).to_matrix().to_4x4(); B=s.b; W={}
        root=T(V(p.get('at',(0,0,0))))@M.Rotation(D(p.get('yaw',0)),4,'Z'); hp=V(p.get('hips',(0,0,s.HIP))); W['pelvis']=root@T(hp)@E(p.get('hip_r',(0,0,0))); W['chest']=W['pelvis']@T(V((0,0,.08)))@E(p.get('chest',(0,0,0))); W['neck']=W['chest']@T(V((0,.004,.470)))@E(p.get('neck',(0,0,0))); W['head']=W['neck']@T(V((0,-.006,.060)))@E(p.get('head',(0,0,0)))
        def ik(a,t,la,lb,pole):
            d=t-a; L=min(max(d.length,abs(la-lb)+.01),(la+lb)*.998); d=d.normalized(); pole=(pole-d*pole.dot(d)).normalized(); c=(la*la+L*L-lb*lb)/(2*la*L); e=a+(d*c+pole*math.sqrt(max(0,1-c*c)))*la; return e,(a+d*L-e).normalized(),pole
        def seg(o,d,fw): z=-d.normalized(); y=-(fw-z*fw.dot(z)).normalized(); x=y.cross(z); return M(((x.x,y.x,z.x,o.x),(x.y,y.y,z.y,o.y),(x.z,y.z,z.z,o.z),(0,0,0,1)))
        for sd in(-1,1):
            k='r' if sd<0 else 'l'; C=W['chest']; sh=C@V((sd*.188*s.o.get('w',1.),.002,.398+p.get('shrug',0))); h=p.get('h'+k,{}); R=root.to_3x3()
            w=(lambda v:V(v)) if h.get('world') else (lambda v:root@V(v)); wd=(lambda v:V(v)) if h.get('world') else (lambda v:R@V(v))
            t=w(h.get('p',(sd*.27,-.03,hp.z-.045))); f=wd(h.get('f',(0,-.12,-1))); n=wd(h.get('n',(-sd,0,0))); pole=wd(h.get('pole',(sd*.35,.9,-.3))); e,d2,pl=ik(sh,t,s.UA,s.FA,pole); s.miss=getattr(s,'miss',{}); s.miss[k]=(t-(e+d2*s.FA)).length; W['ua_'+k]=seg(sh,e-sh,-pl); W['fa_'+k]=seg(e,d2,-pl); W['ha_'+k]=seg(e+d2*s.FA,f,n); s.fingers(k,h.get('fist','relax'))
            hj=W['pelvis']@V((sd*.088,0,-.02)); q=p.get('f'+k,{}); a=root@V(q.get('p',(sd*.10,0,.083))); kn,d2,pl=ik(hj,a,s.TH,s.SH,R@V((sd*.12,-1,0))); W['th_'+k]=seg(hj,kn-hj,pl); W['sh_'+k]=seg(kn,d2,pl); W['ft_'+k]=T(kn+d2*s.SH)@root.to_3x3().to_4x4()@E(q.get('r',(0,0,sd*9)))
        for n,m in W.items(): B[n].matrix_world=m
        s.W=W
