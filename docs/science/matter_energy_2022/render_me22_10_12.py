from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import shutil
root=Path('docs/science/matter_energy_2022')
assets=Path('assets/science/matter_energy_2022')
for n in range(10,13):
    for ext in ('.txt','.practice.txt'):
        f=root/f'ME22-{n:02d}{ext}'
        shutil.copyfile(f,assets/f.name)
navy='#203954'; blue='#225F91'; red='#A24B32'; edge='#BDCDDC'
def font(s,b=False):return ImageFont.truetype(r'C:\Windows\Fonts\malgun'+('bd' if b else '')+'.ttf',s)
def label(d,xy,t,s=24,c=navy,b=False):d.text(xy,t,font=font(s,b),fill=c,anchor='mm')
def make(t):
    im=Image.new('RGB',(900,410),'#F5F9FC');d=ImageDraw.Draw(im)
    label(d,(450,33),t,29,b=True)
    d.rounded_rectangle((25,64,875,385),radius=18,fill='white',outline=edge,width=2)
    return im,d
def save(im,n):
    p=assets/n
    im.save(p,'WEBP',quality=88,method=6)
    with Image.open(p) as c:
        assert c.size==(900,410)
        c.verify()
    print(n,p.stat().st_size)
im,d=make('따뜻한 A와 차가운 B를 맞댔어요')
d.rounded_rectangle((126,134,445,285),radius=18,fill='#F5DCCD',outline=red,width=3)
d.rounded_rectangle((446,134,765,285),radius=18,fill='#D9ECFA',outline=blue,width=3)
label(d,(286,185),'물체 A',31,red,b=True);label(d,(286,234),'온도가 더 높음',25)
label(d,(604,185),'물체 B',31,blue,b=True);label(d,(604,234),'온도가 더 낮음',25)
label(d,(450,338),'단열 상자: 두 물체 사이에는 열만 오감',24,b=True)
save(im,'ME22-10_R1_thermal_contact.webp')

im,d=make('농도와 초기 속도를 함께 보기')
xs=[90,225,418,608,808];ys=[90,151,214,276,338]
for i in range(4):
    y=ys[i]
    d.rectangle((xs[0],y,xs[-1],ys[i+1]),fill='#E3EFF7' if i==0 else ['#F8FAFD','#FFFFFF','#F8FAFD'][i-1],outline=edge,width=1)
for x in xs:d.line((x,ys[0],x,ys[-1]),fill=edge,width=1)
table=[['실험','[A] (mol/L)','[B] (mol/L)','초기 v (mol/(L·s))'],['P','0.10','0.10','0.003'],['Q','0.20','0.10','0.006'],['R','0.10','0.20','0.012']]
for i,row in enumerate(table):
    for j,text in enumerate(row):label(d,((xs[j]+xs[j+1])/2,(ys[i]+ys[i+1])/2),text,22,b=(i==0))
label(d,(450,359),'온도와 다른 실험 조건은 동일',21)
save(im,'ME22-11_R1_initial_rates.webp')

im,d=make('가상 반응물의 농도 관측값')
lx,rx,ty,by=160,795,102,302
d.line((lx,ty,lx,by,rx,by),fill=navy,width=3)
def x(t):return lx+t/24*(rx-lx)
def y(c):return by-c/.80*(by-ty)
for c in [0,.10,.20,.40,.80]:
    yp=y(c)
    d.line((lx-8,yp,lx+3,yp),fill=navy,width=2);label(d,(lx-35,yp),f'{c:.2f}',19)
for t in [0,8,16,24]:
    xp=x(t)
    d.line((xp,by,xp,by+8),fill=navy,width=2);label(d,(xp,by+25),str(t),20)
pts=[(x(t),y(c)) for t,c in ((0,.80),(8,.40),(16,.20),(24,.10))]
d.line(pts,fill=blue,width=3)
for xp,yp in pts:d.ellipse((xp-6,yp-6,xp+6,yp+6),fill=blue)
label(d,(84,151),'농도',21,b=True)
label(d,(84,178),'(mol/L)',19)
label(d,(468,360),'시간 (s) · 꺾은선은 관측점만 연결',21)
save(im,'ME22-12_R1_halving_graph.webp')
