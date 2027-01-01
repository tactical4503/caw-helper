"""Side by side. python3 compare.py <old frames dir> <new film> <out.png>"""
import sys,subprocess,io
from PIL import Image,ImageDraw,ImageFont
O,N,out=sys.argv[1:4]; P=[('05',31.0,'Hal'),('30',4.5,'Hand on the fridge'),('36',23.0,'The voice at the door'),('39',17.9,'Hand on the front door'),('45',27.15,'The chain')]
W,H,g,t,b=480,853,16,96,56; S=Image.new('RGB',(5*W+6*g,t+2*(H+b)+g*2+40),'#14120f'); d=ImageDraw.Draw(S); F=lambda s:ImageFont.truetype('/home/user/caw-helper/still-people/assets/fonts/barlow-semi-condensed-latin-600-normal.woff2',s)
for r,(y,l) in enumerate(((t,'EPISODE 1 NOW'),(t+H+b+g+40,'NEW LOOK TEST'))): d.text((g,y-14),l,font=F(54),fill='#e9dcc0',anchor='ls')
for i,(o,n,l) in enumerate(P):
    x=g+i*(W+g); S.paste(Image.open(f'{O}/{o}.png').convert('RGB').resize((W,H),Image.NEAREST),(x,t))
    q=subprocess.run(['ffmpeg','-v','error','-ss',str(n),'-i',N,'-frames:v','1','-f','image2pipe','-c:v','png','-'],capture_output=True).stdout
    y=t+H+b+g+40; S.paste(Image.open(io.BytesIO(q)).convert('RGB').resize((W,H),Image.LANCZOS),(x,y)); d.text((x+W/2,y+H+24),l,font=F(34),fill='#e9dcc0',anchor='mm')
S.save(out)
