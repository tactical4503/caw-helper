"""Sound for look test 1, and the mouth track. python3 test1_mix.py <audio dir> <out.wav> <lips.json>"""
import sys,json,numpy as np,soundfile as sf
from scipy.signal import resample_poly,butter,sosfiltfilt,sosfilt
A,out,lj=sys.argv[1:4]; SR=48000; T=17.0; N=int(T*SR); M=np.zeros((N,2)); LP={}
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
K=.0 # the kitchen
put(fade(loop(snd('room_kitchen'),7),.1,.05),0,.45); put(fade(loop(snd('fridge_hum'),7),.2,.04),0,.34,.35)
for t in(.22,.82): put(snd('chain_miss') if 0 else snd('stove_knob')[:int(.3*SR)],t,.16,.3)
put(snd('fridge_shut'),1.86,.75,.3,.15); put(snd('cloth_move'),1.25,.35); line(say('hollis','There you go.',.95),2.25,.62,rev=.10)
put(lp(snd('knock_door'),1500),4.5,1.15,-.45,.5)
put(snd('cloth_move'),5.55,.4)
put(fade(lp(loop(snd('fridge_hum'),10),240),.02,.3)[:int(6.2*SR)],7.,.16,-.5); put(fade(loop(snd('room_living'),6.2),.05,.05),7.,.35)
for i,t in enumerate((7.08,7.62)): put(snd(f'sock_{i+1}'),t,.7)
put(snd('hands_on_door'),8.02,.55,.1); put(snd('wood_creak_1'),8.35,.16,.1)
line(say('hollis','Who is it?',.92),9.45,.55,rev=.08)
put(snd('breath_held','voices'),11.05,.9); put(lp(snd('cloth_turn'),500),10.84,.5,.2)
m=snd('voice_maintenance','voices'); m=m/abs(m).max()*.7; put(lp(m,1900),11.75,.95,.15,.12)
put(snd('chain_rattle')[:int(.5*SR)],12.5,.16,.1)
put(fade(loop(snd('room_studio'),3.8),.03,.3),13.2,.4); h=say('hal','Maintenance will never ask to come in.',.98); line(h,13.38,.62,rev=.05); print('hal',len(h)/SR,'maint',len(m)/SR)
b=sosfilt(butter(1,6000,'lp',fs=SR,output='sos'),M,axis=0); M=b; r=np.sqrt((M**2).mean()); M*=10**(-19/20)/r; M=np.tanh(M*1.05)/1.05; M*=min(1,.86/abs(M).max()); sf.write(out,M,SR); json.dump(LP,open(lj,'w')); print('rms',20*np.log10(np.sqrt((M**2).mean())),'peak',abs(M).max())
