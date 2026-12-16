from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import sys
p=Path(sys.argv[1])
im=Image.new('RGB',(900,410),'#F2F6FA')
d=ImageDraw.Draw(im)
fb=ImageFont.truetype(r'C:\Windows\Fonts\malgunbd.ttf',29)
f=ImageFont.truetype(r'C:\Windows\Fonts\malgun.ttf',25)
navy='#192B42'; gray='#647688'; blue='#1C5DA8'
d.rounded_rectangle((17,16,882,394),radius=25,fill='#FCFDFE',outline='#C7D3E0',width=2)
d.text((450,48),'접촉과 접지가 없는 배치',font=fb,fill=navy,anchor='mm')
d.rounded_rectangle((126,154,293,216),radius=19,fill='#D8EBFD',outline=blue,width=3)
for x in (160,208,256):
    d.line((x-10,185,x+10,185),fill=blue,width=4)
d.text((208,260),'음전하 막대',font=f,fill=navy,anchor='mm')
d.ellipse((477,99,655,277),fill='#E4E9EE',outline=navy,width=4)
d.text((566,187),'금속 구',font=f,fill=navy,anchor='mm')
d.line((567,277,567,329),fill=gray,width=8)
d.rounded_rectangle((500,322,632,342),radius=8,fill='#92AACA')
d.text((566,367),'절연 받침대',font=f,fill=navy,anchor='mm')
d.line((425,136,481,161),fill=gray,width=3)
d.line((712,136,651,161),fill=gray,width=3)
for x,label in [(404,'A'),(733,'B')]:
    d.rounded_rectangle((x-22,100,x+22,144),radius=10,fill='#E0ECF7')
    d.text((x,122),label,font=fb,fill=navy,anchor='mm')
im.save(p,'WEBP',quality=88,method=6)
v=Image.open(p)
v.verify()
print(f'{p.name}: {p.stat().st_size} bytes, {im.size}')
