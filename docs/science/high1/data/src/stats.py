import json,sys
d=json.load(open(sys.argv[1],encoding='utf-8'))
def st(name,L):
    n=len(L)
    if not n: print(name,0); return
    combo=sum(1 for i in L if i.get('boxes'))
    data=sum(1 for i in L if i.get('material'))
    gr=sum(1 for i in L if isinstance(i.get('material'),dict))
    pos=[sum(1 for i in L if i['answerIndex']==k) for k in range(5)]
    dif={}
    for i in L: dif[i['difficulty']]=dif.get(i['difficulty'],0)+1
    print(f"{name}: n={n} combo={combo}({combo*100//n}%) data={data}({data*100//n}%) graph={gr}({gr*100//n}%) pos={pos} diff={dif}")
st('practice',d['practiceMc']); st('exam',d['exam']); st('advanced',d.get('advanced',[]))
print('O/X',len(d['statements']),'figs',len(d['figures']),'essay',len(d['essaySlots']))
