from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import shutil

docs=Path('docs/science/matter_energy_2022')
target=Path('assets/science/matter_energy_2022')
target.mkdir(exist_ok=True)

for n in (1,2,3):
    for suffix in ('.txt','.practice.txt'):
        p=docs/f'ME22-{n:02d}{suffix}'
        q=target/p.name
        if q.exists() and p.read_bytes()!=q.read_bytes():
            raise ValueError(f'existing modified runtime {q}')
        shutil.copyfile(p,q)

fg='#183553'; muted='#58718F'; blue='#21679E'; orange='#A95919'; edge='#BFD0DE'; bg='#F6F9FD'
font=lambda s: ImageFont.truetype(r'C:\Windows\Fonts\malgun.ttf',s)
bold=lambda s: ImageFont.truetype(r'C:\Windows\Fonts\malgunbd.ttf',s)
def canvas(title):
    im=Image.new('RGB',(900,410),bg)
    d=ImageDraw.Draw(im)
    label(d,(450,35),title,30,b=True)
    return im,d
def label(d,pt,t,size=25,c=fg,b=False):
    d.text(pt,t,font=(bold if b else font)(size),fill=c,anchor='mm')
def save(im,name):
    p=target/name
    im.save(p,'WEBP',quality=89,method=6)
    with Image.open(p) as test:
        assert test.size==(900,410)
        test.verify()
    print(p,p.stat().st_size)
def panel(d,box):
    d.rounded_rectangle(box,radius=21,fill='white',outline=edge,width=2)

im,d=canvas('같은 온도에서 주사기를 천천히 눌렀어요')
for x,n,vol,pr,width in [(45,'처음','30 mL','150 kPa',259),(495,'나중','18 mL','? kPa',155)]:
    panel(d,(x,79,x+360,357))
    label(d,(x+180,112),n,29,b=True)
    y=187; left=x+52
    d.rounded_rectangle((left,y,left+262,y+76),radius=14,fill='#F4F8FE',outline=fg,width=3)
    d.rounded_rectangle((left+5,y+5,left+width,y+71),radius=9,fill='#CBE6F9')
    d.line((left+width,y-4,left+width,y+80),fill=fg,width=7)
    d.line((left+width,y+38,left+285,y+38),fill=fg,width=4)
    label(d,(x+180,297),f'부피  {vol}',27,c=blue,b=True)
    label(d,(x+180,330),f'절대압  {pr}',24)
label(d,(450,386),'기체 몰수와 온도는 일정함 · 부피는 모형으로 표시',23)
save(im,'ME22-01_R1_syringe.webp')

im,d=canvas('A와 B는 서로 섞여 용기 전체를 채워요')
panel(d,(116,83,538,357))
points=[(186,143,'B'),(356,127,'A'),(291,209,'B'),(455,209,'B'),(160,260,'B'),(440,122,'B'),(362,292,'A'),(486,303,'B')]
for x,y,t in points:
    c=blue if t=='A' else orange
    if t=='A': d.ellipse((x-24,y-24,x+24,y+24),fill=c)
    else:d.rounded_rectangle((x-22,y-22,x+22,y+22),radius=6,fill=c)
    label(d,(x,y),t,24,c='#FFFFFF',b=True)
label(d,(701,133),'전체 압력',25)
label(d,(701,176),'160 kPa',32,b=True)
label(d,(701,249),'● A  2.0 mol',23,c=blue)
label(d,(701,291),'■ B  6.0 mol',23,c=orange)
label(d,(450,389),'각 기호 하나는 1.0 mol을 뜻하는 비율 모형입니다.',23)
save(im,'ME22-02_R1_mixture.webp')

im,d=canvas('가상 액체 X의 온도에 따른 증기압')
panel(d,(28,73,868,383))
lx,rx,ty,by=163,791,115,311
d.line((lx,ty,lx,by,rx,by),fill=fg,width=3)
label(d,(77,193),'압력',22,b=True)
label(d,(77,222),'(kPa)',20)
label(d,(478,367),'온도 (°C)',23,b=True)
def px(t): return lx+(t-45)/30*(rx-lx)
def py(p): return by-(p-20)/70*(by-ty)
for p in [20,35,55,82,90]:
    y=py(p); d.line((lx-5,y,lx+2,y),fill=fg,width=2)
    label(d,(lx-30,y),str(p),19)
for t in [45,50,60,70,75]:
    x=px(t); d.line((x,by,x,by+6),fill=fg,width=2)
    label(d,(x,by+23),str(t),19)
y=py(55)
for x in range(lx+3,rx,16): d.line((x,y,min(x+8,rx),y),fill=orange,width=3)
label(d,(680,y+22),'바깥 압력 55 kPa',20,c=orange,b=True)
coords=[(px(t),py(p)) for t,p in [(50,35),(60,55),(70,82)]]
d.line(coords,fill=blue,width=4)
for x,y in coords:d.ellipse((x-6,y-6,x+6,y+6),fill=blue)
save(im,'ME22-03_R2_vapor_pressure.webp')
