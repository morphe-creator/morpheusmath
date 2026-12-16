from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import shutil, random
root=Path('docs/science/matter_energy_2022')
assets=Path('assets/science/matter_energy_2022')
for n in range(4,7):
    for ext in ('.txt','.practice.txt'):
        p=root/f'ME22-{n:02d}{ext}'
        shutil.copyfile(p,assets/p.name)
navy='#213851'; blue='#246697'; gold='#a54f19'; gray='#C6D2DD'
def font(s,b=False):return ImageFont.truetype(r'C:\Windows\Fonts\malgun'+('bd' if b else '')+'.ttf',s)
def label(d,xy,text,size=24,c=navy,b=False):d.text(xy,text,font=font(size,b),fill=c,anchor='mm')
def canvas(title):
    im=Image.new('RGB',(900,410),'#F7FAFD');d=ImageDraw.Draw(im)
    label(d,(450,33),title,29,b=True)
    return im,d
def panel(d,rect):d.rounded_rectangle(rect,radius=18,fill='white',outline=gray,width=2)
def save(im,name):
    p=assets/name
    im.save(p,'WEBP',quality=88,method=6)
    with Image.open(p) as i:
        assert i.size==(900,410)
        i.verify()
    print(p,p.stat().st_size)
im,d=canvas('성분이 같은 두 고체의 입자 배열 모형')
rng=random.Random(229)
for x,t in [(46,'A'),(484,'B')]:
    panel(d,(x,73,x+368,339))
    label(d,(x+182,108),t,28,b=True)
    for row in range(4):
        for col in range(7):
            dx=x+54+col*43;dy=150+row*48
            if t=='B':dx+=rng.randint(-15,15);dy+=rng.randint(-17,17)
            d.ellipse((dx-8,dy-8,dx+8,dy+8),fill=blue,outline=navy,width=1)
label(d,(450,378),'입자 종류·결정 구조를 표시한 그림이 아니라 배열의 반복을 보는 모형입니다.',22)
save(im,'ME22-04_R1_solid_arrangements.webp')

im,d=canvas('질량이 같은 액체 물과 얼음의 부피')
for x,n,volume in [(46,'A  액체 물',46),(484,'B  얼음',50)]:
    panel(d,(x,75,x+368,339))
    label(d,(x+184,122),n,27,b=True)
    label(d,(x+184,169),'질량 46 g',24)
    bx=x+36
    d.rounded_rectangle((bx,217,bx+281,252),radius=8,fill='#EAF0F7')
    d.rounded_rectangle((bx,217,bx+5*volume,252),radius=8,fill=blue)
    label(d,(x+184,292),f'부피 {volume} mL',26,b=True)
label(d,(450,378),'같은 눈금으로 나타낸 가상 부피 비교',22)
save(im,'ME22-05_R1_ice_volume.webp')

im,d=canvas('같은 용매의 두 증기압 곡선')
panel(d,(30,68,870,387)); lx,rx,ty,by=158,804,102,312
def fx(x):return lx+(x-98)*(rx-lx)/4
def fy(y):return by-(y-90)*(by-ty)/22
d.line((lx,ty,lx,by,rx,by),fill=navy,width=3)
label(d,(81,175),'증기압',22,b=True);label(d,(81,207),'(kPa)',20)
label(d,(478,369),'온도 (°C)',22,b=True)
for x in [98,100,102]:
    xp=fx(x);d.line((xp,by,xp,by+6),fill=navy,width=2)
    label(d,(xp,by+24),str(x),20)
for y in [90,95,101,105,110]:
    yp=fy(y);d.line((lx-8,yp,lx,yp),fill=navy,width=2)
    label(d,(lx-31,yp),str(y),20)
y=fy(101)
for x in range(lx+1,rx,17):d.line((x,y,min(rx,x+9),y),fill=gray,width=3)
label(d,(253,y-13),'바깥 압력 101 kPa',20)
for data,c in [([94,101,109],blue),([92,99,107],gold)]:
    pts=[(fx(x),fy(y)) for x,y in zip([98,100,102],data)]
    d.line(pts,fill=c,width=4)
    for (x,y) in pts:
        if c==blue:d.ellipse((x-6,y-6,x+6,y+6),fill=c)
        else:d.rectangle((x-5,y-5,x+5,y+5),fill=c)
label(d,(270,122),'● 순수한 물',21,c=blue,b=True)
label(d,(459,122),'■ 묽은 용액',21,c=gold,b=True)
save(im,'ME22-06_R2_solution_vapor_pressure.webp')
