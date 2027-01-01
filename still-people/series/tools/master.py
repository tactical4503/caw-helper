#!/usr/bin/env python3
"""series/tools/master.py <frames dir> <mix.wav> <captions.json> <out prefix> [seconds]
Four-times nearest enlargement (the pixels stay square), 24 fps, clean and captioned, plus an .srt.
captions.json: [[start, end, "text", optional height 0..1], ...]"""
import sys,json,subprocess,os,tempfile
from PIL import Image,ImageDraw,ImageFont
fr,wav,cj,out=sys.argv[1:5]; dur=sys.argv[5] if len(sys.argv)>5 else '15'
C=json.load(open(cj)); w,h=Image.open(f'{fr}/0000.png').size; W,H=w*4,h*4; tall=H>W
F=ImageFont.truetype(os.path.join(os.path.dirname(__file__),'../../assets/fonts/barlow-semi-condensed-latin-600-normal.woff2'),76 if tall else 72)
ts=lambda t:'%02d:%02d:%02d,%03d'%(t//3600,t//60%60,t%60,round(t%1*1000))
open(out+'.srt','w').write('\n'.join(f'{i+1}\n{ts(a)} --> {ts(b)}\n{s}\n' for i,(a,b,s,*_) in enumerate(C)))
tmp=tempfile.mkdtemp(); inp=[]; g=f'[0:v]scale={W}:{H}:flags=neighbor,format=yuv420p[v0]'
for i,(a,b,s,*at) in enumerate(C):
    im=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(im); y=H*(at[0] if at else .70 if tall else .865); L=[]  # tall: clear of the app's own buttons
    for word in s.split():
        if L and d.textlength(L[-1]+' '+word,F)<W*.76: L[-1]+=' '+word
        else: L.append(word)
    for j,l in enumerate(L): d.text((W/2,y+(j-(len(L)-1)/2)*88),l,font=F,fill=(244,236,214,255),stroke_width=7,stroke_fill=(12,8,6,255),anchor='mm')
    im.save(f'{tmp}/{i}.png'); inp+=['-i',f'{tmp}/{i}.png']; g+=f";[v{i}][{i+2}:v]overlay=0:0:enable='between(t,{a},{b})'[v{i+1}]"
enc=['-c:v','libx264','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:a','aac','-b:a','256k','-ar','48000','-t',dur,'-movflags','+faststart']
base=['ffmpeg','-y','-v','error','-framerate','24','-i',f'{fr}/%04d.png','-i',wav]
p=[subprocess.Popen(base+['-vf',f'scale={W}:{H}:flags=neighbor']+enc+[out+'_clean.mp4']),subprocess.Popen(base+inp+['-filter_complex',g,'-map',f'[v{len(C)}]','-map','1:a']+enc+[out+'_captioned.mp4'])]
sys.exit(any(q.wait() for q in p))
