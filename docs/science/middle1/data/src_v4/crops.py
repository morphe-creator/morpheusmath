import sys,os
from PIL import Image
from audit import boxes, check
import json
OUT=os.environ.get('OUT','out')
tiles=[]
for fid in sys.argv[2:]:
    d=json.load(open(f'{OUT}/labels/{fid}.json')); im=Image.open(f'{OUT}/{fid}.png')
    flagged={t for k,t in check(fid)}
    for t,x0,y0,x1,y1,sz in boxes(d):
        if t in flagged or any(t in f for f in flagged):
            cx,cy=(x0+x1)/2,(y0+y1)/2
            box=(int(cx-200),int(cy-100),int(cx+200),int(cy+100))
            tiles.append(im.crop(box))
n=len(tiles); cols=2; rows=(n+1)//2
s=Image.new('RGB',(400*cols+10,200*rows+10*rows),(90,90,90))
for i,t in enumerate(tiles): s.paste(t,((i%cols)*410,(i//cols)*210))
s.save(sys.argv[1])
