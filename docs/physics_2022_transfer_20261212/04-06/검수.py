from pathlib import Path
from collections import Counter
from PIL import Image
import re
p=Path(__file__).parent
ns=[(4,12,4,5,5)]*3
all_stems=set(); longest=0
for i,(q,x,d,a,b) in enumerate(ns,4):
 uid=f'PHY22-{i:02}'
 text=next(p.glob(uid+'_*txt')).read_text()
 assert '@unit '+uid in text and '마지막 정리' in text
 concept=re.findall(r'^물음: .+\n보기: (.+)\n정답: (.+)((?:\n반응 .+)+)',text,re.M)
 assert len(concept)==q,uid
 for options,key,reply in concept:
  options=options.split(' | ')
  assert len(set(options))==3 and key in options
  assert Counter(re.findall(r'^반응 (.+?): .+$',reply,re.M))==Counter(options)
 s=(p/(uid+'.practice.txt')).read_text()
 assert '@unit '+uid in s
 items=re.findall(r'^@(자료|진술|문항) (\S+)\n(.*?)(?=^@(자료|진술|문항) |\Z)',s,re.M|re.S)
 counts=Counter(); sources=set(); seq={k:[] for k in 'DPR'}
 for typ,code,body,_ in items:
  if typ=='자료':
   assert code not in sources
   sources.add(code)
   continue
  assert '해설:' in body
  counts[code[0]]+=1
  stem=re.search(r'^(?:질문|진술): (.+)$',body,re.M)[1]
  assert stem not in all_stems
  all_stems.add(stem)
  if typ=='진술':
   if '정답: X' in body:
    err=re.search(r'^오류구절: (.+)$',body,re.M)[1]
    fix=re.search(r'^교정: (.+)$',body,re.M)[1]
    assert err!=fix and stem.count(err)==1
  else:
   key=int(re.search(r'^정답: (\d+)$',body,re.M)[1])
   opts=re.findall(r'^보기: (.+)$',body,re.M)
   mat=re.search(r'^자료: (.+)$',body,re.M)[1]
   assert mat in sources and (mat.startswith('R')==(code[0]=='R'))
   assert len(set(opts))==5 and 1<=key<=5
   assert len(re.search(r'^해설: (.+)$',body,re.M)[1])>25
   seq[code[0]].append(key)
   longest+=len(opts[key-1])>max(len(z) for j,z in enumerate(opts,1) if j!=key)
 for keys in seq.values():assert len(set(keys[:5]))==min(5,len(keys))
 assert counts==dict(zip('XDPR',(x,d,a,b)))
imgs=list((p/'자료판').glob('*.webp'))
assert len(imgs)==3
for img in imgs:
 with Image.open(img) as im:
  assert im.size==(1200,1200) and im.format=='WEBP'
  im.load()
assert len(all_stems)==78 and longest<=8
print('대화 확인 12개, 문제은행 78개, WebP 3개. 실제 앱 실행 별도.')
