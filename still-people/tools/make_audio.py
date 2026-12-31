#!/usr/bin/env python3
"""Synthesises every sound and loop in the game. No samples, no outside audio. Usage: make_audio.py  (numpy only)"""
import numpy as np, wave, os, sys, zlib
SR=22050; OUT=os.path.join(os.path.dirname(__file__),'..','assets','audio'); os.makedirs(OUT,exist_ok=True)
def rg(n): return np.random.default_rng(zlib.crc32(n.encode()))
def T(d): return np.arange(int(SR*d))/SR
def lp(x,f,o=2,wrap=False):
    X=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X/(1+(w/f)**(2*o))**.5,len(x))
def hp(x,f,o=2): 
    X=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(X*(w/f)**o/(1+(w/f)**(2*o))**.5,len(x))
def bp(x,a,b): return hp(lp(x,b),a)
def env(t,a,d,p=1.): return np.minimum(t/max(a,1e-4),1)*np.exp(-np.maximum(t-a,0)/d)**p
def noise(n,r): return r.standard_normal(n)
def ring(t,fs,ds,amps): return sum(A*np.sin(2*np.pi*f*t)*np.exp(-t/d) for f,d,A in zip(fs,ds,amps))
def crush(x,b=9): q=2**(b-1); return np.round(x*q)/q
def save(name,x,pk=.8,loop=False):
    x=np.asarray(x); x=x/max(np.abs(x).max(),1e-6)*pk
    if not loop: k=min(200,len(x)//4); x[-k:]*=np.linspace(1,0,k)
    d=(crush(x,11)*32000).astype('<i2')
    with wave.open(f'{OUT}/{name}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())
def bell(t,f,d=1.2): return ring(t,[f*.5,f,f*1.19,f*1.56,f*2.0,f*2.66,f*3.01],[d*1.6,d,d*.8,d*.6,d*.45,d*.3,d*.2],[.5,1,.6,.4,.5,.25,.2])
def sfx():
    # footsteps: heel body + surface grain
    for sf,(body,g,lo,hi,dc) in dict(carpet=(70,.25,100,500,.05),grass=(60,.7,900,4000,.07),lino=(120,.5,600,3500,.03),wood=(105,.45,250,1800,.05),concrete=(95,.6,700,4200,.03),asphalt=(85,.6,500,3000,.035),gravel=(70,1.1,1200,6000,.09),bell=(180,.4,300,2500,.2)).items():
        for i in range(1,4):
            r=rg(sf+str(i)); t=T(.22); x=np.sin(2*np.pi*body*(1+.1*r.random())*t*(1-t))*env(t,.002,.03)+g*bp(noise(len(t),r),lo,hi)*env(t,.004,dc)+.5*g*bp(noise(len(t),r),lo,hi)*np.roll(env(t,.004,dc),int(SR*.06))*(t>.06)
            if sf=='bell': x+=.4*bell(t,330,.1)
            if sf=='wood' and i==3: x+=.12*np.sin(2*np.pi*(420+90*np.sin(30*t))*t)*env(t,.03,.06)
            save(f'step_{sf}_{i}',x,.7)
    def hit(name,f,d,gr,cl):
        for i in (1,2):
            r=rg(name+str(i)); t=T(d); f0=f*(1+.12*r.random()); x=np.sin(2*np.pi*f0*np.cumsum(np.exp(-t*14)+.35)/SR)*env(t,.001,d*.25)+gr*bp(noise(len(t),r),300,2600)*env(t,.001,d*.12)+cl*bp(noise(len(t),r),2000,7000)*env(t,.0005,.012); save(f'{name}_{i}',np.tanh(2*x),.85)
    hit('hit',150,.25,.7,.8); hit('hit_heavy',95,.45,.9,.9)
    for n,d,lo,hi in (('swing',.2,500,2600),('swing_heavy',.32,250,1700),('dodge',.28,300,1800),('cloth',.25,900,4500)):
        r=rg(n); t=T(d); x=bp(noise(len(t),r),lo,hi)*np.sin(np.pi*t/d)**2.5; save(n,x,.5)
    r=rg('m'); t=T(.6); save('parry',bell(t,1450,.22)+.6*noise(len(t),r)*env(t,.0005,.01),.8); t=T(.3); save('block',ring(t,[210,540,830],[.05,.04,.03],[1,.7,.5])+.5*bp(noise(len(t),r),400,3000)*env(t,.001,.03),.75)
    t=T(.8); save('stagger',np.sin(2*np.pi*np.cumsum(220*np.exp(-t*2.4)+40)/SR)*env(t,.01,.35)+.3*lp(noise(len(t),r),900)*env(t,.01,.2),.7)
    t=T(1.1); save('held',(np.sin(2*np.pi*220*t+6*np.sin(2*np.pi*7*t))+np.sin(2*np.pi*331*t))*env(t,.02,.5),.5); save('hush',bp(noise(len(t),r),400,2500)*np.sin(np.pi*t/1.1)**2,.4)
    for n,f in (('blue',440),('brass',311),('white',659)):
        t=T(1.4); save('tune_'+n,ring(t,[f,f*2.01,f*5.4],[.7,.3,.05],[1,.25,.2]),.45)
    t=T(.35); save('fork_up',ring(t,[880,1320],[.12,.1],[1,.5])*np.minimum(t/.05,1),.35); t=T(.7); save('fork_hum',np.sin(2*np.pi*(330+160*t)*t)*(t/.7)*(1+.4*np.sin(2*np.pi*13*t)),.45)
    t=T(.9); save('fork_bolt',np.sin(2*np.pi*np.cumsum(1500*np.exp(-t*7)+240)/SR)*env(t,.002,.2)+bell(t,520,.4)*.6+.4*hp(noise(len(t),r),3000)*env(t,.001,.05),.8); t=T(1.0); save('fork_tap',ring(t,[988,1980,2960],[.4,.2,.1],[1,.3,.2]),.55)
    t=T(.15); save('empty',ring(t,[180,240],[.03,.02],[1,.6]),.4); t=T(.7); x=np.zeros(len(t))
    for d0,a in ((0,1),(.12,.6),(.21,.4),(.28,.25),(.33,.15)): k=int(d0*SR); x[k:]+=a*ring(t[:len(t)-k],[3100,4720,6230],[.07,.05,.03],[1,.7,.4])
    save('coin',x,.6); t=T(.4); save('pickup',ring(t,[660],[.1],[1])+np.roll(ring(t,[990],[.14],[1]),int(.07*SR))*(t>.07),.4); save('mint',bp(noise(len(t),r),1500,6000)*(np.sin(2*np.pi*11*t)>.3)*env(t,.01,.2),.4); t=T(.9); save('skill',sum(np.roll(ring(t,[f],[.25],[1]),int(i*.09*SR))*(t>i*.09) for i,f in enumerate((523,659,784,1046))),.45)
    t=T(.4); save('mantle',bp(noise(len(t),r),200,1400)*env(t,.05,.12)+.6*np.sin(2*np.pi*80*t)*env(t,.2,.05),.5); t=T(1.1); save('replay',(bp(noise(len(t),r),700,3000)*.5+np.sin(2*np.pi*np.cumsum(180+900*(t/1.1)**2)/SR))*(t/1.1)**1.5*(1+.6*np.sign(np.sin(2*np.pi*24*t))),.5)
    t=T(.7); crk=np.sin(2*np.pi*np.cumsum(260+130*np.sin(2*np.pi*3*t)+50*np.sin(2*np.pi*19*t))/SR); saw=np.sign(crk)*np.abs(crk)**.5
    save('door_open',bp(saw,300,2200)*np.sin(np.pi*t/.7)*.6+np.sin(2*np.pi*90*t)*env(t,.002,.03)*1.5+bp(noise(len(t),r),800,3000)*env(t,.001,.02),.55); t=T(.45); save('door_close',np.sin(2*np.pi*75*t)*env(t,.001,.07)+.6*bp(noise(len(t),r),300,1800)*env(t,.001,.05)+.5*np.roll(ring(t,[900,1400],[.02,.02],[1,1]),int(.05*SR)),.75)
    t=T(1.5); save('door_ease',bp(np.sign(np.sin(2*np.pi*np.cumsum(120+60*np.sin(2*np.pi*.9*t))/SR)),300,1500)*(.3+.7*np.abs(np.sin(2*np.pi*2.2*t)))*np.sin(np.pi*t/1.5),.35); t=T(.35); x=ring(t,[260,410],[.03,.03],[1,.8]); save('locked',x+np.roll(x,int(.13*SR))*(t>.13),.6)
    t=T(.35); save('pickup_phone',ring(t,[500,760,1300],[.03,.03,.02],[1,.7,.6])+.3*bp(noise(len(t),r),400,3000)*env(t,.05,.05),.5); save('hangup',ring(t,[320,480,900],[.05,.04,.03],[1,.8,.5])+np.roll(bell(t,1100,.08)*.3,int(.03*SR)),.6)
    t=T(1.9); save('phone_ring',bell(t,1080,.4)*0+(np.sin(2*np.pi*1080*t)+.8*np.sin(2*np.pi*1360*t)+.4*np.sin(2*np.pi*2710*t))*(np.sin(2*np.pi*20*t)>0)*np.exp(-(t%.05)*30)*(t<1.5)+.15*np.sin(2*np.pi*1080*t)*np.exp(-np.maximum(t-1.5,0)*6)*(t>1.5),.6)
    t=T(3.2); save('bell_toll',bell(t,98,1.6)+.5*bell(t,196.5,1.1)+.3*noise(len(t),r)*env(t,.0005,.01),.95); t=T(1.0); save('shell',bell(t,420,.25)*(1+np.sign(np.sin(2*np.pi*31*t)))*.6+.8*bp(noise(len(t),r),1500,7000)*env(t,.001,.12),.8); t=T(1.7); save('roll',lp(noise(len(t),r),300)*(1+.5*np.sin(2*np.pi*9*t))*np.minimum(t*4,1)*np.minimum((1.7-t)*6,1),.6); t=T(.9); x=np.zeros(len(t))
    for i in range(14): k=int(r.random()**2*.45*SR); x[k:]+=ring(t[:len(t)-k],[900+700*r.random(),1700+900*r.random()],[.03,.02],[1,.6])*(.4+r.random())
    save('pins',x,.75); t=T(1.4); save('board',np.sign(np.sin(2*np.pi*9*t))*0+sum(np.roll(ring(t,[300+30*i,700],[.02,.015],[1,.7]),int(i*.12*SR))*(t>=i*.12) for i in range(10)),.6); t=T(.8); save('breaker',np.sin(2*np.pi*70*t)*env(t,.001,.08)+.6*bp(noise(len(t),r),500,4000)*env(t,.001,.03)+.3*np.sign(np.sin(2*np.pi*60*t))*env(t,.05,.2),.85)
    t=T(4.5); save('bus',lp(np.sign(np.sin(2*np.pi*np.cumsum(62-24*t/4.5)/SR)),400)*np.minimum(t,1)*np.minimum((4.5-t),1)+.5*hp(noise(len(t),r),2500)*np.exp(-np.abs(t-3.6)*5),.8); t=T(1.6); save('sting',sum(np.sin(2*np.pi*f*t*(1+.004*np.sin(2*np.pi*6*t))) for f in (233,247,330,349))*env(t,.01,.6)+np.sin(2*np.pi*52*t)*env(t,.002,.4)*2,.75); t=T(.7); save('alert',sum(np.sin(2*np.pi*f*t) for f in (554,587,784))*env(t,.004,.2),.6)
    for n,f,d in (('coat',90,.45),('pin',420,.3),('watch',700,.4),('alma',147,.6)): t=T(d); save('tell_'+n,(np.sin(2*np.pi*np.cumsum(f*(1+.9*t/d))/SR)+.4*bp(noise(len(t),r),300,3000)*.6)*(t/d)**1.5*np.minimum((d-t)*30,1),.6)
    for n,f in (('coat',70),('pin',300),('watch',500),('alma',110)): t=T(1.4); save('die_'+n,np.sin(2*np.pi*np.cumsum(f*np.exp(-t*1.6)+30)/SR)*env(t,.01,.5)+.5*bp(noise(len(t),r),200,2200)*env(t,.05,.3)+(bell(t,110,.8) if n=='alma' else 0),.8)
    # the interface is office machinery: a card flicked past, a tape-deck key, a relay that will not close, a file tab, a lamp coming ready
    r=rg('ui'); t=T(.04); save('ui_move',bp(noise(len(t),r),1800,5200)*env(t,.0006,.006)+.25*ring(t,[1650],[.006],[1]),.22)
    t=T(.13); x=.7*bp(noise(len(t),r),500,3800)*env(t,.0005,.007)+ring(t,[190,620],[.018,.01],[1,.5]); k=int(.052*SR); x[k:]+=.55*x[:len(x)-k]; save('ui_ok',x,.4)
    t=T(.14); x=.5*bp(noise(len(t),r),300,2200)*env(t,.0008,.012)+ring(t,[150,410],[.025,.012],[1,.4]); save('ui_back',x,.36)
    t=T(.16); x=ring(t,[96,143],[.03,.02],[1,.7])+.35*bp(noise(len(t),r),200,1400)*env(t,.0005,.01); k=int(.07*SR); x[k:]+=.7*x[:len(x)-k]; save('ui_no',x,.4)
    t=T(.2); save('ui_tab',bp(noise(len(t),r),900,5200)*np.sin(np.pi*np.minimum(t/.12,1))**2*(.6+.4*np.sin(2*np.pi*38*t))+.35*np.roll(ring(t,[240],[.012],[1]),int(.11*SR)),.34)
    t=T(.34); save('ui_ready',ring(t,[659,988],[.05,.09],[.5,1])*np.minimum(t/.004,1)+.12*bp(noise(len(t),r),2000,6000)*env(t,.001,.01),.28)
    # interface and introductions
    r=rg('ui2'); t=T(.32); save('stamp',np.sin(2*np.pi*np.cumsum(130*np.exp(-t*22)+48)/SR)*env(t,.001,.07)*1.3+.7*bp(noise(len(t),r),300,2400)*env(t,.001,.02)+.25*bp(noise(len(t),r),900,4000)*env(t,.05,.03),.85)
    t=T(.5); save('paper',bp(noise(len(t),r),1400,6500)*(np.sin(np.pi*t/.5)**2)*(.5+.5*np.sin(2*np.pi*9*t+2*np.sin(2*np.pi*3*t))),.32); t=T(.22); save('ui_note',ring(t,[523,1046],[.06,.03],[1,.25]),.25); t=T(1.6); save('place',lp(noise(len(t),r),300)*env(t,.3,.4)*.6+ring(t,[65.4,98,196],[.9,.7,.4],[1,.5,.15])*np.minimum(t/.03,1),.55)
    t=T(2.6); buzz=lp(np.sign(np.sin(2*np.pi*120*t)),2600)*.4+.2*np.sin(2*np.pi*60*t); gate=np.where(t<1.9,(np.sin(2*np.pi*3.3*t+4*np.sin(2*np.pi*1.7*t))>-.1),1.)*np.minimum((2.6-t)*3,1); save('neon',buzz*gate+.6*np.sin(2*np.pi*41*t)*env(t,.02,1.1),.6); t=T(.12); save('neon_tick',ring(t,[2100,3700],[.012,.008],[1,.6])+.5*lp(np.sign(np.sin(2*np.pi*120*t)),2500)*env(t,.01,.05),.5)
    # introductions: June = typewriter bell and a low clarinet; the Receiver = dial tone that bends; Alma = pins, then the bell
    t=T(2.8); x=np.zeros(len(t))
    for d0 in (.02,.14,.22,.38,.46): k=int(d0*SR); x[k:]+=.5*(ring(t[:len(t)-k],[430,1650,2900],[.012,.01,.006],[1,.7,.4]))
    k=int(.62*SR); x[k:]+=.45*bell(t[:len(t)-k],1760,.35); cl=lambda f: np.sin(2*np.pi*f*t)+.33*np.sin(2*np.pi*3*f*t)+.12*np.sin(2*np.pi*5*f*t)
    save('intro_june',x+.3*(cl(146.8)*env(np.maximum(t-.3,0),.4,.8)+cl(174.6)*env(np.maximum(t-1.,0),.4,.7)*(t>1))*(t>.3),.6)
    t=T(3.2); bend=1-.12*np.clip(t-1.2,0,1)**2; ph1=np.cumsum(350*bend)/SR; ph2=np.cumsum(440*bend)/SR; x=(np.sin(2*np.pi*ph1)+np.sin(2*np.pi*ph2))*np.minimum(t*20,1)*np.exp(-np.maximum(t-1.6,0)*1.6); x*=np.where((t>.5)&(t<.62)|(t>.8)&(t<.86),0,1); save('intro_receiver',bp(x,300,3000)+.25*bp(noise(len(t),r),600,2800)*env(t,1.2,.8)+.6*np.sin(2*np.pi*38*t)*env(np.maximum(t-1.1,0),.1,.8)*(t>1.1),.6)
    t=T(3.4); x=np.zeros(len(t))
    for i in range(12): k=int((.02+r.random()**2*.35)*SR); x[k:]+=ring(t[:len(t)-k],[900+700*r.random(),1700+900*r.random()],[.03,.02],[1,.6])*(.3+.5*r.random())
    k=int(.55*SR); x[k:]+=1.2*bell(t[:len(t)-k],87.3,1.3)+.6*bell(t[:len(t)-k],92.5,1.); save('intro_alma',x+.3*lp(noise(len(t),r),500)*env(t,.6,.8),.85)
    # murmured speech grains
    for g,f,forms,br in (('low',105,(500,900),.1),('thin',235,(700,1900),.12),('reed',170,(420,2100),.05),('gravel',85,(600,1200),.5),('radio',140,(900,1700),.35)):
        for i in range(1,5):
            r=rg(g+str(i)); t=T(.14); f0=f*(1+.15*(r.random()-.5)); src=((t*f0*(1+.06*np.sin(20*t)))%1)*2-1; src+=br*2*noise(len(t),r); x=sum(bp(src,F*(.8+.35*r.random()),F*1.3) for F in forms)*np.sin(np.pi*np.minimum(t/.13,1))**.7
            if g=='radio': x=np.tanh(4*bp(x,500,2600))
            save(f'vox_{g}_{i}',x,.5)
def note(m): return 440*2**((m-69)/12)
def loopify(x,xf=1.0): k=int(SR*xf); a=x[:-k].copy(); w=np.linspace(0,1,k); a[:k]=a[:k]*w+x[-k:]*(1-w); return a
def pad(t,m,det=.004,br=.0): return sum(np.sin(2*np.pi*note(m)*(1+d)*t+p)+.35*np.sin(4*np.pi*note(m)*(1+d)*t+p*2)+.12*np.sin(6*np.pi*note(m)*(1-d)*t) for d,p in ((0,0),(det,1),(-det,2)))
def pluck(L,at,m,x,a=.5,d=.5,tone='ep'):
    k=int(at*SR); t=np.arange(min(int(SR*d*5),len(x)-k))/SR
    if len(t)<10: return
    f=note(m); y=(np.sin(2*np.pi*f*t+1.6*np.exp(-t*9)*np.sin(2*np.pi*f*2*t))+.2*np.sin(2*np.pi*f*7*t)*np.exp(-t*30)) if tone=='ep' else bell(t,f,d*.5)*.5 if tone=='bell' else np.sign(np.sin(2*np.pi*f*t))*.3
    x[k:k+len(t)]+=a*y*np.exp(-t/d)*np.minimum(t/.004,1)
def tape(x,r,amt=.0025): # wow and flutter, then lofi
    n=np.arange(len(x)); t=n/SR; L=len(x)/SR; w=np.round(.45*L)/L; f=np.round(5.3*L)/L; return lp(np.interp((n+SR*amt*(np.sin(2*np.pi*w*t)+.25*np.sin(2*np.pi*f*t)))%len(x),n,x),4200)
def seq(name,bpm,bars,chords,mel,tone,bass,hiss,mode):
    r=rg(name); b=60/bpm; L=bars*4*b; t=T(L); x=np.zeros(len(t)); cl=L/len(chords)
    for i,c in enumerate(chords):
        a=int(i*cl*SR); e=int((i+1)*cl*SR); tt=t[a:e]-t[a]; w=np.sin(np.pi*tt/cl)**.6
        for m in c: x[a:e]+=.07*pad(tt,m)*w
        for q in range(bass and int(cl/b)): 
            if bass==1 and q%2: continue
            pluck(L,i*cl+q*b,c[0]-12,x,.33,.35)
    for at,m in mel: pluck(L,at*b,m,x,.22,.9 if tone!='sq' else .15,tone)
    if mode=='waltzghost':
        for q in range(int(L/b)):
            k=int(q*b*SR); tt=np.arange(1200)/SR; x[k:k+1200]+=(.05 if q%4 else .1)*hp(noise(1200,r),4000)*np.exp(-tt*60)
    x=tape(x,r); nz=lp(noise(len(x),r),3000)*hiss; k=SR//2; nz[:k]=nz[:k]*np.linspace(0,1,k)+nz[-k:]*np.linspace(1,0,k)*0+0; nz[-k:]*=np.linspace(1,0,k); return save(name,x+nz,.62,True)
def music():
    seq('music_title',66,8,[[45,52,57,60],[41,48,57,60],[43,50,55,59],[40,47,56,59]],[(0,76),(1.5,72),(3,71),(8,74),(9.5,72),(11,69),(16,71),(17.5,67),(19,74),(24,71),(25,68),(26,64),(30,76)],'bell',1,.02,'')
    seq('music_booth',92,8,[[48,55,64,67],[45,52,61,64],[50,57,65,69],[43,50,59,65]],[(i*1.0+(.5 if i%3==2 else 0),[72,76,79,75,74,72,69,73,76,77,74,69,71,74,77,68][i//2%16]) for i in range(0,32,2)]+[(i+.5,84) for i in range(3,32,8)],'ep',2,.008,'waltzghost')
    seq('music_dusk',58,8,[[41,48,56,60],[39,46,55,58],[37,44,53,56],[36,43,52,58]],[(2,72),(3.5,68),(10,67),(11,70),(18,65),(19.5,68),(26,64),(27,67),(29,61)],'ep',1,.012,'')
    seq('music_night',74,8,[[38,45,53,56],[38,46,53,58],[36,44,51,56],[37,44,52,55]],[(i*2+(1 if i%4==3 else 0),[62,65,68,61][i%4]+(12 if i%5==0 else 0)) for i in range(16)],'bell',2,.015,'waltzghost')
    seq('music_day',72,8,[[48,55,60,64],[53,57,60,65],[45,52,57,64],[43,50,55,62]],[(2,72),(3,76),(6,74),(11,67),(12,69),(15,72),(19,76),(20,74),(23,69),(27,67),(28,64)],'ep',1,.008,'')
    seq('music_dawn',60,8,[[48,55,64,71],[45,52,60,67],[41,48,57,64],[43,50,59,62]],[(1,79),(2,76),(5,74),(9,76),(10,72),(13,71),(17,72),(18,69),(21,67),(25,71),(26,74),(29,76)],'ep',1,.01,'')
def amb():
    r=rg('amb'); t=T(13); sw=.55+.3*np.sin(2*np.pi*t/13*2)+.15*np.sin(2*np.pi*t/13*5); wind=bp(noise(len(t),r),120,700)*sw; save('amb_wind',loopify(wind+.25*np.sin(2*np.pi*60*t)*.12),.4,True)
    rain=hp(noise(len(t),r),1200)*.5+bp(noise(len(t),r),200,900)*.4
    for i in range(420): k=int(r.random()*(len(t)-900)); rain[k:k+600]+=1.6*r.random()*np.sin(2*np.pi*(1200+2500*r.random())*t[:600])*np.exp(-t[:600]*140)
    save('amb_rain',loopify(rain),.45,True); x=wind*.35
    for i in range(26):
        k=int(r.random()*(len(t)-SR//2)); q=T(.12); f=2500+1800*r.random(); 
        for j in range(1+int(3*r.random())): kk=k+int(j*.14*SR); y=.25*np.sin(2*np.pi*(f+600*np.sin(2*np.pi*14*q))*q)*np.sin(np.pi*q/.12); kk<len(x)-len(y) and x.__setitem__(slice(kk,kk+len(y)),x[kk:kk+len(y)]+y*np.random.default_rng(i).random())
    save('amb_birds',loopify(x),.35,True)
def put(x,k,y): # add a sound at sample k, wrapping past the end so a loop has no seam
    k=int(k)%len(x); m=min(len(y),len(x)-k); x[k:k+m]+=y[:m]
    if m<len(y): x[:len(y)-m]+=y[m:]
def bark(f,r): q=T(.16); return np.tanh(3*np.sin(2*np.pi*np.cumsum(f*(1+.5*np.sin(np.pi*q/.16)))/SR)+1.2*bp(noise(len(q),r),500,2500))*np.sin(np.pi*q/.16)**.6
def places(): # what each part of town sounds like when nothing in particular is happening. Seventeen seconds, so they never line up with the weather
    L=17; t=T(L+1)
    def bed(n,lo,hi,g): r=rg(n); return r,bp(noise(len(t),r),lo,hi)*g
    r,x=bed('alder',150,900,.12); mow=np.sign(np.sin(2*np.pi*np.cumsum(88+5*np.sin(2*np.pi*t/9))/SR)); x+=lp(mow,520)*.2*(.35+.65*np.sin(np.pi*t/(L+1))**2) # somebody mowing, two gardens over
    for at in (3.1,3.5,11.2,11.55,11.9): put(x,at*SR,lp(bark(330,r),1500)*.16)
    save('place_alder',loopify(x),.3,True)
    r,x=bed('orchardp',200,1200,.1)
    for i in range(22): put(x,r.random()*L*SR,ring(T(2.2),[note(q) for q in ((84,88,91,96,98)[int(r.random()*5)],)]+[note(103)],[.9,.2],[.16*r.random()+.04,.01])) # chimes on somebody's porch
    save('place_orchard',loopify(x),.28,True)
    r,x=bed('commons',120,700,.12) # a wireless through a wall, and children a long way off
    for b in range(int(L*2)): put(x,b*.5*SR,lp(sum(np.sin(2*np.pi*note(m)*T(.42)) for m in ((57,60,64),(55,59,62),(53,57,60),(55,59,65))[(b//4)%4])*np.sin(np.pi*T(.42)/.42),700)*.07)
    for i in range(12):
        q=T(.5+.4*r.random()); f=620+380*r.random(); put(x,r.random()*L*SR,lp(np.sin(2*np.pi*np.cumsum(f*(1+.18*np.sin(2*np.pi*3.1*q)))/SR)*np.sin(np.pi*q/q[-1])**2,1600)*.07)
    save('place_commons',loopify(x),.3,True)
    r,x=bed('jubileep',60,400,.16); x+=lp(np.sign(np.sin(2*np.pi*120*t)),900)*.05*(1+.5*np.sign(np.sin(2*np.pi*.7*t+2*np.sin(t)))) # neon, traffic that never arrives, a juke box behind a door
    for b in range(int(L/.46)): put(x,b*.46*SR,lp(np.sin(2*np.pi*np.cumsum(90*np.exp(-T(.3)*9)+45)/SR)*np.exp(-T(.3)*9),180)*.5*(1 if b%4 in (0,2,3) else .3)); put(x,b*.46*SR,lp(np.sin(2*np.pi*note((33,33,36,31)[(b//8)%4])*T(.4))*np.exp(-T(.4)*5),260)*.3)
    save('place_jubilee',loopify(x),.34,True)
    r,x=bed('channelp',90,500,.1); x+=(np.sin(2*np.pi*60*t)*.3+np.sin(2*np.pi*120*t)*.2+np.sin(2*np.pi*180.3*t)*.08)*(.8+.2*np.sin(2*np.pi*t/4.5))+.006*np.sin(2*np.pi*7800*t) # the substation, and the whistle of a set nobody has turned off
    for i in range(7): q=T(.35); put(x,r.random()*L*SR,bp(noise(len(q),r),1500,6000)*np.sin(np.pi*q/.35)*.1)
    save('place_channel',loopify(x),.3,True)
    r,x=bed('outp',70,380,.3); x*=.6+.4*np.sin(2*np.pi*t/8.5)
    for i in range(5): # crows, and the mill leaning on itself
        k=r.random()*L*SR
        for j in range(3): q=T(.22); put(x,k+j*.31*SR,bp(np.sign(np.sin(2*np.pi*np.cumsum(520-300*q)/SR))+.5*noise(len(q),r),700,2600)*np.sin(np.pi*q/.22)*.16)
    for at in (5.2,13.4): q=T(2.4); put(x,at*SR,bp(np.sign(np.sin(2*np.pi*np.cumsum(58+16*np.sin(2*np.pi*.4*q))/SR)),200,900)*np.sin(np.pi*q/2.4)**2*.12)
    save('place_out',loopify(x),.32,True)
    r,x=bed('nightp',100,500,.1); ch=np.sin(2*np.pi*4300*t)*(np.sin(2*np.pi*38*t)>0)*(np.sin(2*np.pi*.9*t)>-.2)*.035+np.sin(2*np.pi*3700*t)*(np.sin(2*np.pi*29*t)>.2)*(np.sin(2*np.pi*.53*t+1)>0)*.03; x+=ch # crickets
    put(x,9*SR,lp(bark(240,r),900)*.08); save('place_night',loopify(x),.24,True)
    r=rg('acts'); q=T(.42); save('act_sweep',bp(noise(len(q),r),900,5200)*np.sin(np.pi*q/.42)**2,.3); q=T(.22); save('act_hammer',ring(q,[610,1420,2380],[.05,.03,.02],[1,.6,.4])+.6*bp(noise(len(q),r),300,2500)*env(q,.0005,.015),.45)
    q=T(1.2); save('act_water',bp(noise(len(q),r),1800,7000)*np.sin(np.pi*q/1.2)**.7*(.7+.3*np.sin(2*np.pi*13*q)),.25); q=T(.3); save('act_ball',np.sin(2*np.pi*np.cumsum(170*np.exp(-q*20)+70)/SR)*env(q,.001,.05)+.2*ring(q,[840],[.02],[1]),.5); q=T(.3); save('act_bark',np.pad(bark(300,r),(0,400)),.5)
    for n,ch in enumerate(((45,52,57,60,64),(41,48,53,57,60),(48,55,60,64,67),(43,50,55,59,62))): q=T(2.0); x=np.zeros(len(q)+2000); [put(x,i*.028*SR,sum(np.sin(2*np.pi*note(m)*h*q)*np.exp(-q*(1.6+h*1.4))/h for h in range(1,6))) for i,m in enumerate(ch)]; save(f'act_strum_{n+1}',x,.42)
import sys
if 'places' in sys.argv: places(); print('places only'); sys.exit()
sfx();music();amb();places();print(len(os.listdir(OUT)),'files')
