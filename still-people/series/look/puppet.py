"""The cast as jointed puppets, built to the reference sheets. Rigid parts on joints, like a stop-motion figure."""
from wh import *
HOLLIS=dict(skin='#bb7650',dark='#8a3a22',hair='#1d120c',shirt='#2f668f',pants='#47606e',shoe='#4a2413',belt='#1d2f38',stache=True,curl=True)
HAL=dict(skin='#d8a582',dark='#a5482f',hair='#5b4037',temple='#cfcabb',shirt='#f2ecdd',jacket='#9c4a26',pants='#2a2026',shoe='#171214',glasses=True,tie='#dfa94e')
R_,N_='#9a4526','#39415f'
JO=dict(skin='#cf9268',dark='#9c5038',hair='#4f2f20',shirt='#9c3f1f',cuff='#9c3f1f',pants='#3b466f',shoe='#6e3c20',belt='#2a1c16',plain=True,turtle=True,woman=True,ear=True,cloud=1.06,size=.965,w=.90,waist=.07,face=(.97,.95,.96))
RUTH=dict(skin='#d09a72',dark='#a8553c',hair='#4a2c1e',shirt='#d3c6ae',cuff='#d3c6ae',rib='#c0ab90',pants='#8c3a1c',shoe='#3f2a20',turnup='#a9542a',plain=True,bib=True,woman=True,clip=True,freckles=18,cloud=.98,seed=9,size=.78,head=1.20,w=.92,face=(1.04,.94,.88),stripes=[(.36,R_),(.31,N_),(.15,R_)],arm=[(.07,R_),(.15,N_),(.23,R_)],fore=[(.06,N_),(.14,R_)])
DALE=dict(HOLLIS,skin='#b9754a',shirt='#cdbd98',cuff='#2b3d63',pants='#3a5263',hat=True)
class Puppet:
    UA,FA,TH,SH=.285,.262,.44,.41; HIP,SHO=.93,.52 # shoulder height above the hips
    def __init__(s,o):
        s.o=o; s.root=empty('root'); s.b={n:empty(n) for n in('pelvis','chest','neck','head','ua_r','fa_r','ha_r','ua_l','fa_l','ha_l','th_r','sh_r','ft_r','th_l','sh_l','ft_l')}; s.fing={}
        s._body(); s._head()
        for sd in(-1,1): s._hand(sd)
    def _body(s):
        o=s.o; top=mat(o.get('jacket',o['shirt']),'cloth'); pa=mat(o['pants'],'cloth'); B=s.b
        def ring(z,w,f,b,n=10): # a soft-cornered chest section
            P=[(-.45,-1),(.45,-1),(.88,-.62),(1,0),(.84,.66),(.42,1),(-.42,1),(-.84,.66),(-1,0),(-.88,-.62)]; w*=o.get('w',1.)*(1-o.get('waist',0)*max(0,1-abs(z-.08)/.16)); return [V((x*w,(y*f if y<0 else y*b),z)) for x,y in P]
        if 'jacket' in o: loft([ring(-.20,.196,.152,.150),ring(-.06,.180,.140,.134),ring(.10,.162,.120,.110)],top,.006,B['pelvis'])
        else: loft([ring(-.10,.170,.122,.120),ring(-.055,.168,.124,.114)],pa,.006,B['pelvis']); loft([ring(-.070,.172,.128,.118),ring(.10,.162,.120,.110)],top,.006,B['pelvis'])
        loft([ring(-.02,.157,.114,.104),ring(.12,.168,.126,.112),ring(.26,.186,.134,.118),ring(.37,.192,.122,.112),ring(.430,.178,.094,.100),ring(.478,.090,.066,.072)],top,.008,B['chest'])
        for sd in(-1,1):
            k='r' if sd<0 else 'l'
            ua=s.UA; fa=s.FA; cu=mat(o.get('cuff','#27567a' if 'jacket' not in o else '#f2ecdd'),'cloth')
            loft([oval((0,0,.048),.034,.040),oval((0,0,.024),.056,.062),oval((0,.0,-.03),.062,.068),oval((0,0,-.14),.056,.062),oval((0,0,-ua-.015),.050,.054)],top,.005,B['ua_'+k])
            loft([oval((0,0,.035),.040,.044),oval((0,0,-.02),.053,.057),oval((0,0,-.11),.049,.053),oval((0,0,-fa+.045),.039,.043)],top,.005,B['fa_'+k]); loft([oval((0,0,-fa+.055),.042,.046),oval((0,0,-fa+.008),.040,.044)],cu,.003,B['fa_'+k])
            loft([oval((0,0,.0),.070,.072),oval((0,0,-.07),.088,.094),oval((0,0,-.25),.080,.086),oval((0,0,-s.TH-.01),.066,.070)],pa,.006,B['th_'+k]); loft([oval((0,0,.03),.060,.064),oval((0,0,-.05),.067,.071),oval((0,0,-.36),.078,.086)],pa,.006,B['sh_'+k])
            box((0,-.055,-.030),(.10,.27,.085),mat(o['shoe'],'paint'),.018,par=B['ft_'+k]); box((0,-.055,-.074),(.106,.28,.018),mat('#120b0c','paint'),.004,par=B['ft_'+k])
        sk=mat(o['skin'],'skin'); loft([oval((0,0,-.04),.056,.060),oval((0,-.004,.10),.052,.056)],sk,.004,B['neck'])
        C=B['chest']; fy=lambda z:-key(z,[[-.02,.114],[.12,.126],[.26,.134],[.37,.122],[.435,.092],[.475,.066]])
        if o.get('plain'): s._plain(ring,fy,top,pa)
        elif 'jacket' not in o:
            li=mat('#3b769f','cloth')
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
            for i,(x,y,z,r) in enumerate([(-.072,-.055,.100,.034),(-.040,-.074,.108,.035),(-.004,-.080,.112,.037),(.034,-.075,.108,.035),(.068,-.056,.100,.034),(-.088,-.01,.096,.034),(.088,-.01,.096,.034),(-.05,-.03,.138,.040),(0,-.038,.144,.043),(.05,-.03,.138,.040),(-.062,.03,.132,.042),(0,.03,.146,.047),(.062,.03,.132,.042),(-.085,.045,.085,.040),(.085,.045,.085,.040),(-.045,.082,.095,.046),(.045,.082,.095,.046),(0,.088,.060,.048),(-.062,.070,.035,.038),(.062,.070,.035,.038),(0,.082,.015,.045)]): lump((x,y,z),(r,r,r*1.05),hr,(rd.random()*90,rd.random()*90,rd.random()*90),2,F,.10,i)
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
