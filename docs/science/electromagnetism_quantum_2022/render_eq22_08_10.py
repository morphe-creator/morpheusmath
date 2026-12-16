from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import math

target=Path('assets/science/eq22_preview')
navy='#203650'
blue='#1C5A97'
amber='#A54F12'
outline='#B9C8D9'
bg='#F5F8FD'
font=lambda size: ImageFont.truetype(r'C:\Windows\Fonts\malgun.ttf',size)
bold=lambda size: ImageFont.truetype(r'C:\Windows\Fonts\malgunbd.ttf',size)

def panel(d,box):
    d.rounded_rectangle(box,radius=21,fill='white',outline=outline,width=2)

def text(d,xy,s,size=24,c=navy,b=False):
    d.text(xy,s,font=(bold if b else font)(size),fill=c,anchor='mm')

def save(im,name):
    p=target/name
    if p.exists():
        raise FileExistsError(p)
    im.save(p,'WEBP',quality=89,method=6)
    with Image.open(p) as check:
        assert check.size==im.size
        check.verify()
    print(name,p.stat().st_size)

im=Image.new('RGB',(900,440),bg)
d=ImageDraw.Draw(im)
text(d,(450,34),'P와 Q에서 만나는 두 파동',30,b=True)
for block,phase,label in [(26,0,'P'),(472,math.pi,'Q')]:
    panel(d,(block,70,block+402,377))
    text(d,(block+201,100),label,31,b=True)
    for row,c,p,name in [(177,blue,0,'파동 1'),(286,amber,phase,'파동 2')]:
        text(d,(block+53,row),name,23,c,b=True)
        d.line((block+109,row,block+385,row),fill='#C0C9D4',width=2)
        d.line([(block+110+i,row-32*math.sin(i/274*4*math.pi+p)) for i in range(275)],
               fill=c,width=5)
        for x in range(block+111,block+385,68):
            d.line((x,row+42,x,row+49),fill='#8796AA',width=2)
text(d,(450,408),'같은 가로 눈금은 같은 시간 · 두 파동의 진폭은 같다',23)
save(im,'EQ22-08_R1_two_waves.webp')

im=Image.new('RGB',(900,410),bg)
d=ImageDraw.Draw(im)
text(d,(450,35),'세 편광판의 통과축 배치',30,b=True)
for x,name,dx,dy,c in [(160,'첫 번째 판',0,53,blue),(450,'중간 판',39,39,amber),(740,'마지막 판',53,0,blue)]:
    panel(d,(x-101,84,x+101,312))
    text(d,(x,116),name,23,b=True)
    d.ellipse((x-68,141,x+68,277),outline=outline,width=2)
    d.line((x-dx,209+dy,x+dx,209-dy),fill=c,width=7)
    text(d,(x,289),'통과축',19,c)
for a,b in [(274,333),(564,623)]:
    d.line((a,209,b,209),fill=navy,width=4)
    d.polygon([(b,209),(b-12,200),(b-12,218)],fill=navy)
text(d,(450,361),'빛은 그림에서 왼쪽 → 오른쪽으로 진행한다',24)
save(im,'EQ22-10_R3_polarizer_axes.webp')
