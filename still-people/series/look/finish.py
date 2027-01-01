"""Puts a look test together: slow push in, captions clear of faces and hands, 1080x1920. python3 finish.py <frames> <mix.wav> <captions.json> <cuts.json> <out.mp4> <seconds>"""
import sys,json,subprocess,os
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
D,wav,cj,kj,out,T=sys.argv[1:7]; C=json.load(open(cj)); K=json.load(open(kj)); T=float(T); W,H=1080,1920
F=ImageFont.truetype('/home/user/caw-helper/still-people/assets/fonts/barlow-semi-condensed-latin-600-normal.woff2',64)
p=subprocess.Popen(['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','24','-i','-','-i',wav,'-c:v','libx264','-preset','medium','-crf','16','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:a','aac','-b:a','256k','-t',str(T),'-movflags','+faststart',out],stdin=subprocess.PIPE)
rng=np.random.default_rng(2); G=[rng.normal(0,2.2,(H//2,W//2)).astype(np.float32) for _ in range(6)]; G=[np.asarray(Image.fromarray(g).resize((W,H),Image.BICUBIC)) for g in G]; cache=(None,None)
y,x=np.mgrid[0:H,0:W]; vg=(1-.16*np.clip((((x-W/2)/(W*.62))**2+((y-H/2)/(H*.60))**2)-.45,0,1))[...,None].astype(np.float32)
for f in range(int(T*24)):
    t=f/24; g=f-f%2
    if cache[0]!=g: cache=(g,Image.open(f'{D}/{g:04d}.png').convert('RGB'))
    k=[q for q in K if q['a']<=t][-1]; u=(t-k['a'])/(k['b']-k['a']); z=k.get('s',1)+k.get('z',.03)*u; w,h=cache[1].size; cx,cy=k.get('c',[.5,.45]); bw,bh=w/z,h/z; x0=(w-bw)*cx; y0=(h-bh)*cy
    im=cache[1].resize((W,H),Image.LANCZOS,box=(x0,y0,x0+bw,y0+bh)); a=np.asarray(im,np.float32)/255; l=a.mean(2,keepdims=True); a=l+(a-l)*.90; a=(1-(1-np.clip(a,0,1))**1.0)**.86; a=a*255*vg+G[g//2%6][...,None] # a little lighter and less heavy, for a phone; im=Image.fromarray(np.clip(a,0,255).astype(np.uint8))
    for s,e,txt,*yy in C:
        if s<=t<e:
            d=ImageDraw.Draw(im); d.text((W/2,H*(yy[0] if yy else .845)),txt,font=F,fill='#f6efdd',stroke_width=5,stroke_fill='#14100c',anchor='mm')
    p.stdin.write(im.tobytes())
p.stdin.close(); sys.exit(p.wait())
