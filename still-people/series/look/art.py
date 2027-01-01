"""Draws the flat art: fruit wallpaper, lino, WTS sign, clock face. python3 art.py <dir>"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFilter,ImageFont
O=sys.argv[1]; R=random.Random(7); Q=2
def paper():
    N=1024*Q; im=Image.new('RGB',(N,N),'#d9c9a2'); d=ImageDraw.Draw(im,'RGBA')
    for i in range(16): x=i*N/16; d.rectangle((x,0,x+N/64,N),fill=(205,186,140,90))
    def leaf(x,y,a,L,c): P=[]; 
    def lf(x,y,a,L,c):
        P=[]; 
        for t in range(13): u=t/12; w=math.sin(u*math.pi)*L*.26; P.append((x+math.cos(a)*L*u-math.sin(a)*w,y+math.sin(a)*L*u+math.cos(a)*w))
        for t in range(12,-1,-1): u=t/12; w=-math.sin(u*math.pi)*L*.26; P.append((x+math.cos(a)*L*u-math.sin(a)*w,y+math.sin(a)*L*u+math.cos(a)*w))
        d.polygon(P,fill=c); d.line([(x,y),(x+math.cos(a)*L,y+math.sin(a)*L)],fill=(74,78,44,200),width=3)
    def pear(x,y,s): d.ellipse((x-s*.62,y-s*.1,x+s*.62,y+s*1.05),fill='#b98f3e'); d.ellipse((x-s*.36,y-s*.72,x+s*.36,y+s*.35),fill='#b98f3e'); d.ellipse((x-s*.42,y+s*.1,x-s*.05,y+s*.75),fill=(214,178,98,150)); d.line([(x,y-s*.65),(x+s*.12,y-s*1.05)],fill='#5a4426',width=7); lf(x+s*.05,y-s*.95,-.3,s*.8,(108,112,64,235)); lf(x,y-s*.9,3.5,s*.7,(122,122,70,235))
    def apple(x,y,s): d.ellipse((x-s*.75,y-s*.6,x+s*.1+s*.1,y+s*.75),fill='#a4503a'); d.ellipse((x-s*.2,y-s*.6,x+s*.75,y+s*.75),fill='#a4503a'); d.ellipse((x-s*.55,y-s*.4,x-s*.15,y+s*.15),fill=(206,128,96,140)); d.line([(x,y-s*.5),(x+s*.08,y-s*.95)],fill='#5a4426',width=7); lf(x+s*.05,y-s*.8,-.45,s*.75,(108,112,64,235))
    def cherry(x,y,s):
        for q in(-1,1): d.line([(x,y-s),(x+q*s*.45,y+s*.2)],fill='#6a6238',width=5); d.ellipse((x+q*s*.45-s*.3,y+s*.1,x+q*s*.45+s*.3,y+s*.7),fill='#96402f'); d.ellipse((x+q*s*.45-s*.18,y+s*.2,x+q*s*.45,y+s*.38),fill=(216,140,110,160))
        lf(x,y-s,-.2,s*.8,(122,122,70,235))
    def plum(x,y,s):
        for a,b in((-.5,0),(0,0),(.5,0),(-.25,.45),(.25,.45),(0,.9)): d.ellipse((x+a*s-s*.28,y+b*s-s*.28,x+a*s+s*.28,y+b*s+s*.28),fill='#6f4a58'); d.ellipse((x+a*s-s*.18,y+b*s-s*.18,x+a*s-s*.02,y+b*s-s*.02),fill=(160,124,134,170))
        lf(x,y-s*.3,-.7,s*.7,(108,112,64,235)); lf(x,y-s*.3,3.9,s*.6,(122,122,70,235))
    G=[pear,cherry,apple,plum]; k=0
    for j in range(6):
        for i in range(4):
            x=(i+.5+(.5 if j%2 else 0))*N/4%N; y=(j+.5)*N/6; f=G[(i+j*2)%4]
            for ox in(-N,0,N):
                if -200<x+ox<N+200: f(x+ox,y,N*.050)
            lf(x+N/8,y+14,-.9,44,(140,136,88,200)); lf(x+N/8,y+14,-2.2,44,(140,136,88,200))
    im=Image.blend(im.filter(ImageFilter.GaussianBlur(1.2)),Image.new('RGB',(N,N),'#cdb98e'),.38); im.resize((2048,2048)).save(O+'/paper.png')
def lino():
    N=1024; im=Image.new('RGB',(N,N),'#a98a62'); d=ImageDraw.Draw(im); n=N//4
    for i in range(4):
        for j in range(4): c=R.choice([0,4,8]); b=(176-c,146-c,106-c) if (i+j)%2 else (142-c,98-c,68-c); d.rectangle((i*n+3,j*n+3,i*n+n-4,j*n+n-4),fill=b); d.regular_polygon((i*n+n/2,j*n+n/2,n*.16),4,fill=tuple(max(0,q-22) for q in b))
    im.save(O+'/lino.png')
paper(); lino()
