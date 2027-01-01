"""Sound for look test 2, and the mouth track. python3 test2_mix.py <audio dir> <out.wav> <lips.json>"""
import sys,json,numpy as np,soundfile as sf
from scipy.signal import resample_poly,butter,sosfiltfilt,sosfilt
A,out,lj=sys.argv[1:4]; SR=48000; T=33.4; N=int(T*SR); M=np.zeros((N,2)); LP={}
from kokoro_onnx import Kokoro
k=Kokoro(A+'/models/kokoro-v1.0.onnx',A+'/models/voices-v1.0.bin'); I={'hal':({'am_michael':.6,'am_echo':.4},.96),'hollis':({'am_puck':.6,'am_onyx':.4},1.0)}
def say(w,t,sp=1.):
    V,s=I[w]; x,_=k.create(t,voice=sum(k.get_voice_style(v)*np.float32(g) for v,g in V.items()),speed=s*sp,lang='en-us'); x=resample_poly(np.squeeze(x),2,1); x=sosfiltfilt(butter(2,70,'hp',fs=SR,output='sos'),x); x/=abs(x).max()/.7; e=np.where(abs(x)>.006)[0]; x=x[max(0,e[0]-700):e[-1]+2500].copy(); x[:300]*=np.linspace(0,1,300); x[-900:]*=np.linspace(1,0,900); return x
def snd(n,d='snd'): x,_=sf.read(f'{A}/{d}/{n}.wav'); return x if x.ndim==1 else x.mean(1)
def put(x,t,g=1.,pan=0.,rev=0.):
    if rev: r=np.random.default_rng(1).standard_normal((int(.35*SR)))*np.exp(-np.arange(int(.35*SR))/SR*13); r/=np.sqrt((r**2).sum()); x=np.r_[x,np.zeros(len(r))]; x=x+rev*np.convolve(x,r)[:len(x)]
    i=int(t*SR); x=x[:max(0,N-i)]*g; a=(pan+1)*np.pi/4; M[i:i+len(x),0]+=x*np.cos(a)*1.41; M[i:i+len(x),1]+=x*np.sin(a)*1.41
def lips(x,t):
    for f in range(int(t*24),int((t+len(x)/SR)*24)+1): a=int((f/24-t)*SR); s=x[max(0,a-900):a+1300]; LP[str(f)]=max(LP.get(str(f),0),round(float(min(1,(np.sqrt((s**2).mean())/.17)**.8)) if len(s) else 0,3))
def line(x,t,g,**q): lips(x,t); put(x,t,g,**q)
lp=lambda x,f:sosfilt(butter(2,f,'lp',fs=SR,output='sos'),x); loop=lambda x,d:np.tile(x,int(d*SR/len(x))+1)[:int(d*SR)]
def fade(x,a,b): x=x.copy(); i,j=int(a*SR),int(b*SR); x[:i]*=np.linspace(0,1,i); x[-j:]*=np.linspace(1,0,j); return x
kn=snd('knock_door')
def crush(n,a,b): x=snd(n); return x[int(a*SR):int(b*SR)]
# ---- kitchen. The refrigerator is off until the door is shut
put(fade(loop(snd('room_kitchen'),13.4),.1,.06),0,.42); hum=loop(snd('fridge_hum'),9.5)*np.clip((np.arange(int(9.5*SR))/SR)/.5,0,1)
put(crush('hands_on_door',0,.5),1.24,.30,.2); put(snd('stove_knob')[:int(.25*SR)],1.52,.22,.25); put(snd('fridge_open')[:int(.25*SR)] if 0 else snd('fixture_squeak')[:int(.6*SR)],2.05,.07,.25)
put(snd('fridge_shut'),2.70,.95,.3,.12); put(snd('cloth_move'),3.1,.25); put(crush('hands_on_door',0,.6),3.70,.34,.3); put(snd('motor_start')[:int(1.2*SR)],3.95,.26,.35); put(fade(hum,.01,.06)[:int(9.3*SR)],4.1,.36,.35)
line(say('hollis','There you go.',.93),5.05,.60,rev=.10)
for t in(6.25,6.50): put(crush('hands_on_door',0,.4),t,.34,.3)
put(lp(kn,1500),8.0,1.2,-.45,.5)
put(snd('breath_held','voices'),8.95,.45); put(crush('hands_on_door',0,.4)*.6,11.58,.2,.3); put(snd('cloth_move'),12.0,.35)
# ---- hall. Everything has gone quiet except the refrigerator, a room away
put(fade(lp(loop(snd('fridge_hum'),16),240),.05,.1)[:int(16*SR)],13.4,.15,-.5); put(fade(loop(snd('room_living'),16),.05,.05),13.4,.32)
for i,t in enumerate((13.5,14.03,14.48,15.93,16.28)): put(snd(f'sock_{i%4+1}'),t,.75)
put(crush('hands_on_door',0,.7),16.38,.55,.15); put(snd('wood_creak_1'),16.75,.15,.1)
line(say('hollis','Who is it?',.90),19.45,.55,rev=.08)
put(lp(snd('cloth_turn'),500),22.22,.6,.2); put(snd('breath_held','voices'),22.5,.8)
m=snd('voice_maintenance','voices'); m=m/abs(m).max()*.7; put(lp(m,1900),23.55,.95,.15,.12)
put(snd('chain_rattle')[:int(.25*SR)],26.3,.30); put(snd('chain_rattle'),26.78,.55); put(snd('lamp_click'),27.24,.35); put(snd('doorknob')[:int(1.1*SR)],27.92,.60,.1); put(snd('breath_held','voices'),28.4,.5)
put(fade(loop(snd('room_studio'),4.1),.03,.35),29.4,.4); line(say('hal','Maintenance will never ask to come in.',.98),29.95,.62,rev=.05)
b=sosfilt(butter(1,6000,'lp',fs=SR,output='sos'),M,axis=0); M=b; r=np.sqrt((M**2).mean()); M*=10**(-19/20)/r; M=np.tanh(M*1.05)/1.05; M*=min(1,.86/abs(M).max()); sf.write(out,M,SR); json.dump(LP,open(lj,'w')); print('rms',20*np.log10(np.sqrt((M**2).mean())),'peak',abs(M).max())
