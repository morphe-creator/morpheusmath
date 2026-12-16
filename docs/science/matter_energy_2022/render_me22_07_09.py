from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import shutil, math
root=Path('docs/science/matter_energy_2022')
assets=Path('assets/science/matter_energy_2022')
for n in range(7,10):
    for ext in ('.txt','.practice.txt'):
        p=root/f'ME22-{n:02d}{ext}'
        shutil.copyfile(p,assets/p.name)
navy='#203650'; blue='#1B6097'; gold='#916332'; outline='#BDCADA'
def font(s,b=False):return ImageFont.truetype(r'C:\Windows\Fonts\malgun'+('bd' if b else '')+'.ttf',s)
def label(d,xy,text,size=24,c=navy,b=False):d.text(xy,text,font=font(size,b),fill=c,anchor='mm')
def make(title):
    im=Image.new('RGB',(900,410),'#F5F8FD')
    d=ImageDraw.Draw(im); label(d,(450,33),title,30,b=True)
    d.rounded_rectangle((24,65,875,380),radius=18,fill='white',outline=outline,width=2)
    return im,d
def save(im,n):
    p=assets/n
    im.save(p,'WEBP',quality=89,method=6)
    with Image.open(p) as i:
        assert i.size==(900,410)
        i.verify()
    print(n,p.stat().st_size)
def arrow(d,a,b,c=navy):
    d.line((*a,*b),fill=c,width=4)
    ang=math.atan2(b[1]-a[1],b[0]-a[0])
    d.polygon([b,*[(b[0]-15*math.cos(ang+j),b[1]-15*math.sin(ang+j)) for j in [-.48,.48]]],fill=c)
im,d=make('물만 통과하는 U자관의 처음 상태')
d.polygon([(192,189),(299,189),(299,267),(445,267),(445,315),(192,315)],fill='#BEDDF0')
d.polygon([(456,267),(601,267),(601,189),(708,189),(708,315),(456,315)],fill='#E6CEA0')
d.line([(192,126),(192,315),(708,315),(708,126)],fill=navy,width=5)
d.line([(299,126),(299,267),(601,267),(601,126)],fill=navy,width=5)
d.line((192,189,299,189),fill=blue,width=3);d.line((601,189,708,189),fill=gold,width=3)
for y in range(268,315,8):d.line((450,y,450,y+4),fill=navy,width=3)
label(d,(244,102),'왼쪽 2% 설탕물',24,blue,b=True)
label(d,(657,102),'오른쪽 6% 설탕물',24,gold,b=True)
label(d,(450,147),'처음 수위는 같다',25,b=True)
label(d,(450,350),'반투과성 막 (물만 통과)',22,b=True)
save(im,'ME22-07_R1_osmosis.webp')

im,d=make('반응을 둘러싼 온도 관측 모형')
d.rounded_rectangle((100,110,800,331),radius=25,fill='#E6F1F8',outline=blue,width=3)
d.rounded_rectangle((283,166,617,276),radius=23,fill='white',outline=navy,width=3)
label(d,(450,129),'주변 용액',26,b=True)
label(d,(450,220),'계: 반응하는 물질',25,b=True)
label(d,(450,304),'주변 용액이 22 kJ의 열을 받았다',25,blue,b=True)
label(d,(450,355),'같은 압력 · 열손실 및 다른 종류의 일은 무시',22)
save(im,'ME22-08_R1_system.webp')

im,d=make('같은 출발·도착을 잇는 두 경로')
for x,y,t in [(150,220,'A'),(450,125,'B'),(750,220,'C')]:
    d.ellipse((x-42,y-42,x+42,y+42),fill='#EAF3F9',outline=blue,width=3)
    label(d,(x,y),t,29,b=True)
arrow(d,(192,202),(407,141),blue);arrow(d,(493,142),(708,202),blue)
label(d,(296,145),'+15 kJ',25,blue,b=True);label(d,(605,145),'−38 kJ',25,blue,b=True)
arrow(d,(150,267),(150,310),gold);arrow(d,(150,310),(750,310),gold);arrow(d,(750,310),(750,266),gold)
label(d,(452,348),'한 단계로 가는 경로의 열: ?',23,gold,b=True)
save(im,'ME22-09_R1_hess_paths.webp')
