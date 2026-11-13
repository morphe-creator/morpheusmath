import json,glob,sys,os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
FB='/usr/share/fonts/truetype/sand-box/google/Gothic A1/GothicA1-Bold.ttf'
OUT=os.environ.get('OUT','out')
def boxes(d):
    W,H=d['canvas']; res=[]
    for L in d['labels']:
        if not L['text'].strip(): continue
        sz=L['size']*H; f=ImageFont.truetype(FB,int(round(sz)))
        lines=L['text'].split('\n'); lh=sz*1.25; tot=lh*len(lines)
        x=L['x']*W; y=L['y']*H
        y0=y-(tot/2 if L['va']=='center' else 0 if L['va']=='top' else tot)
        dm=ImageDraw.Draw(Image.new('L',(10,10)))
        ws=[dm.textlength(l,font=f) for l in lines]; w=max(ws)
        x0=x-(w/2 if L['ha']=='center' else 0 if L['ha']=='left' else w)
        # tight glyph box: lines' ink approx 0.78*size tall, centred on line mid
        top=y0+lh/2-0.42*sz; bot=y0+lh*(len(lines)-1)+lh/2+0.42*sz
        res.append((L['text'],x0,top,x0+w,bot,sz))
    return res
def check(fid, verbose=False):
    d=json.load(open(f'{OUT}/labels/{fid}.json')); W,H=d['canvas']
    base=np.asarray(Image.open(f'{OUT}/base/{fid}.webp').convert('RGB').resize((W,H),Image.LANCZOS)).astype(int)
    bx=boxes(d); issues=[]
    for t,x0,y0,x1,y1,sz in bx:
        if x0<8 or y0<8 or x1>W-8 or y1>H-8: issues.append(('edge',t))
        a,b,c_,e=int(x0)+2,int(y0)+3,int(x1)-2,int(y1)-3
        reg=base[max(b,0):e,max(a,0):c_]
        if reg.size==0: continue
        flat=reg.reshape(-1,3); med=np.median(flat,axis=0)
        diff=np.abs(flat-med).max(axis=1)
        frac=(diff>28).mean()
        if frac>float(os.environ.get("TH","0.02")): issues.append(('overlap%.0f%%'%(frac*100),t))
    # text-text overlap
    for i in range(len(bx)):
        for j in range(i+1,len(bx)):
            A=bx[i];B=bx[j]
            ox=min(A[3],B[3])-max(A[1],B[1]); oy=min(A[4],B[4])-max(A[2],B[2])
            if ox>2 and oy>2: issues.append(('textxtext',A[0]+' | '+B[0]))
    return issues
if __name__=='__main__':
    ids=sys.argv[1:] or sorted(os.path.basename(p)[:-5] for p in glob.glob(f'{OUT}/labels/*.json'))
    bad=0
    for i in ids:
        r=check(i)
        if r:
            bad+=1; print(i,len(r)); [print('   ',k,repr(t)[:40]) for k,t in r[:12]]
    print('figs',len(ids),'flagged',bad)
