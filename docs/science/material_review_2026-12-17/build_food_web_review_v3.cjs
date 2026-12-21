
const fs=require('fs');const path=require('path');const dir='docs/science/material_review_2026-12-17/';
const doc=JSON.parse(fs.readFileSync(dir+'SCI2-11_food_web_bank_v2.json','utf8'));
const asset='docs/science_concepts/sci2_final/SCI2-11_material_types.json';
const revised={
 FW23:['이 생태계에는 분해자가 존재하지 않는다.',false,'그림에 분해자가 없다고 해서 실제 생태계에도 없다고 판단할 수는 없어.'],
 FW24:['(나)에서 뱀은 항상 2차 소비자이다.',false,'들쥐를 먹는 경로에서는 2차, 개구리를 먹는 경로에서는 3차야.'],
 FW27:['(나)에서 풀은 뱀의 간접 먹이이다.',true,'풀에 저장된 에너지 일부가 들쥐나 메뚜기·개구리를 거쳐 뱀에 이르러. 뱀이 풀을 직접 먹는 것은 아니야.'],
 FW13:['(나)에서 개구리와 어치는 모두 메뚜기를 먹는다.'],
 FW14:['뱀에게 향하는 화살표는 뱀의 이동 방향이다.'],
 FW15:['풀은 메뚜기와 들쥐의 먹이다.'],
 FW16:['먹이사슬 한 줄이 길어지면 먹이그물이 된다.'],
 FW17:['뱀의 직접 먹이는 (나)가 (가)보다 한 종류 더 많다.'],
 FW18:['(가) 끝에 매를 붙이면 메뚜기의 포식자가 늘어난다.'],
 FW19:['어치의 먹이는 (나)에서만 확인할 수 있다.'],
 FW20:['화살표가 교차하면 새로운 먹이 관계가 생긴다.'],
 FW21:['(나)에는 매를 잡아먹는 생물이 표시되어 있지 않다.'],
 FW22:['뱀과 어치는 모두 매의 직접 먹이이다.',true,'뱀과 어치에서 매로 각각 화살표가 이어져.'],
 FW25:['(나)에서 어치와 개구리는 모두 2차 소비자이다.'],
 FW26:['뱀은 들쥐를 먹을 때와 개구리를 먹을 때 소비자 단계가 같다.'],
 FW28:['매의 두 먹이는 항상 같은 소비자 단계이다.'],
 FW29:['개구리→뱀만 지우면 뱀의 직접 먹이는 들쥐만 남는다.'],
 FW30:['풀에서 어치를 거쳐 매에 이르려면 개구리도 지나야 한다.'],
 FW31:['(가)의 먹이 관계는 모두 (나)에 들어 있다.'],
 FW32:['풀에서 매까지 화살표 세 개짜리 길은 모두 들쥐를 지난다.','X','어치를 지나는 경로도 화살표가 세 개야.'],
 FW34:['어치와 개구리는 모두 메뚜기를 먹으므로 서로 먹고 먹힌다.'],
 FW37:['풀에서 매까지 가는 길은 들쥐 쪽보다 메뚜기 쪽에 더 많다.'],
 FW38:['풀에서 매까지 가는 세 길의 길이는 모두 다르다.'],
 FW39:['풀에서 매까지 가장 긴 길은 개구리와 뱀을 모두 지난다.'],
 FW40:['들쥐→뱀만 지우면 매가 3차 소비자인 길은 모두 끊긴다.'],
 FW43:['어치가 사라져도 뱀이 직접 먹는 생물의 종류는 그대로다.'],
 FW44:['뱀을 없앨 때와 어치를 없앨 때 남는 풀→매 경로 수는 같다.'],
 FW46:['메뚜기가 사라져도 (가)와 (나) 모두 풀→뱀 경로가 남는다.'],
 FW48:['매가 뱀을 먹었다면 매는 반드시 4차 소비자이다.'],
 FW49:['메뚜기와 들쥐가 모두 사라지면 풀에서 매로 가는 길은 없다.'],
 FW50:['풀과 매를 남기고 생물 한 종류만 빼도 풀→매의 모든 길을 끊을 수 있다.'],
 FW51:['들쥐와 개구리가 모두 사라지면 풀→매는 남고 풀→뱀은 끊긴다.'],
 FW52:['개구리와 어치가 모두 사라지면 풀→들쥐→뱀→매도 끊긴다.'],
 FW54:['뱀이 줄면 매는 어치를 반드시 더 많이 먹는다.'],
 FW56:['풀이 줄어드는 영향을 받는 두 초식 동물이 줄면 매도 반드시 동시에 줄어든다.',false,'개체 수가 언제 얼마나 달라질지는 그림만으로 알 수 없어.'],
 FW58:['(나)는 어떤 교란이 와도 (가)보다 빨리 평형을 되찾는다.'],
 FW60:['풀에서 매까지 가장 긴 길이 에너지도 가장 많이 전달한다.'],
};
const rows=Object.fromEntries(doc.statements.map(r=>{
 const z=revised[r.id];
 return [r.id,{...r,statement:z?.[0]??r.statement,answer:z?.length>1?(z[1]===true||z[1]==='O'):r.answer,explanation:z?.[2]??r.explanation}];
}));
// Replace the one denominator changed by shortening so the original concept stays intact.
rows.FW32.statement='풀에서 매까지 화살표 세 개짜리 길은 모두 들쥐를 지난다.';
rows.FW56.statement='메뚜기와 들쥐가 줄면 매도 반드시 동시에 줄어든다.';
const srcAB={title:'그림 (가), (나) · 풀밭의 먹이 관계',kind:'foodWeb',columns:['자료','관계'],rows:[['(가)','풀 → 메뚜기 → 개구리 → 뱀'],['(나)','풀 → 메뚜기, 풀 → 들쥐, 메뚜기 → 개구리, 메뚜기 → 어치, 개구리 → 뱀, 들쥐 → 뱀, 어치 → 매, 뱀 → 매']],note:'화살표는 먹이에서 먹는 생물로 향해요. 그림에 제시된 관계만 고려해요.'};
const srcE={title:'자료 E · 한 먹이사슬의 에너지양',columns:['측정','풀','메뚜기','개구리','뱀'],rows:[['에너지양(상댓값)','1600','240','30','6']],note:'전달 효율 = 다음 단계의 에너지양 ÷ 직전 단계의 에너지양 × 100.'};
const srcT={title:'자료 T · 개체 수 변화',columns:doc.cards.T.columns,rows:doc.cards.T.rows.map(r=>r.map(String)),note:'가상 자료. 다른 요인은 통제하지 않았어요.'};
const src={AB:srcAB,E:srcE,T:srcT};
let seen=new Set;
const ids=(a,b)=>Array.from({length:b-a+1},(_,i)=>'FW'+String(i+a).padStart(2,'0'));
const pick=(pool,t)=> {
 const a=pool.map(n=>rows[n]);const first=['FW01','FW15','FW23','FW24','FW27','FW29','FW26','FW28']; const cmp=(x,y)=>(first.includes(x.id)?first.indexOf(x.id):100)-(first.includes(y.id)?first.indexOf(y.id):100); const yes=a.filter(x=>x.answer).sort(cmp),no=a.filter(x=>!x.answer).sort(cmp);
 const out=[];for(let k=0;k<2;k++){for(const l of [yes,no])out.push(l[(t*2+k)%l.length]);}
 out.forEach(x=>seen.add(x.id));return out.map(x=>({id:x.id,level:x.level,statement:x.statement,answer:x.answer?'O':'X',explanation:x.explanation}));
};
const presets=[
['먹이사슬과 먹이그물 비교',['먼저 (가)와 (나)를 한 번씩 따라가 봐요.','화살표가 만나는 자리에서 출발점과 도착점을 따로 보세요.'],srcAB],
['직접 먹이와 소비자 단계',['비교할 경로를 하나 골라 출발점부터 세어 봐요.','같은 생물도 어느 경로에 놓이는지 확인해 보세요.'],srcAB],
['먹이 관계가 달라질 때',['관계를 하나 빼고도 이어지는 길이 있는지 살펴봐요.','길이 남는지와 개체 수가 유지되는지는 다른 질문이에요.'],srcAB],
['먹이사슬과 에너지양',['표에서 비교할 두 칸을 먼저 찾아요.','에너지양과 전달 효율을 구분해요.'],srcE],
['시간에 따른 개체 수',['두 시점에서 같은 생물의 값을 비교해요.','관찰한 변화와 그 변화의 원인은 따로 생각해요.'],srcT]
];
let rounds=[];
for(let t=0;t<6;t++){
 let sets=[pick([...ids(1,24)],t),pick(ids(25,36),t),pick(ids(37,60),t),pick(ids(61,66),t),pick(ids(67,72),t)];
 let gg=presets.map(([title,guide,stimulus],i)=>({title,guide,stimulus,ox:sets[i]}));
 let q=doc.practice[t];let question={stimulus:src[q.material],stem:q.stem+'\n옳은 것만 고르시오.\n'+q.items.map(y=>y.label+'. '+y.statement).join('\n'),options:q.choices,answerIndex:q.answer-1,explanation:q.items.map(y=>y.label+'. '+(y.answer?'O':'X')+' · '+y.explanation).join('\n')};
 rounds.push({unit:doc.unit,...gg[0],additionalTypes:gg.slice(1),finalQuestion:question});
}
// Fill any displaced IDs by replacing a duplicated entry, preferring same level and same stance.
let occurrences=()=>new Map(rounds.flatMap(r=>[r,...r.additionalTypes]).flatMap(r=>r.ox).map(q=>[q.id,0]));
let map=occurrences();for(const r of rounds)for(const g of [r,...r.additionalTypes])for(const q of g.ox)map.set(q.id,map.get(q.id)+1);
const groups=[...ids(1,24).map(()=>0),...ids(25,36).map(()=>1),...ids(37,60).map(()=>2),...ids(61,66).map(()=>3),...ids(67,72).map(()=>4)];
for(const z of Object.values(rows)){
 if(map.has(z.id))continue;
 let done=false;
 for(let k=rounds.length-1;k>=1&&!done;k--){
  let r=rounds[k],g=[r,...r.additionalTypes][groups[+z.id.slice(2)-1]];
  let i=g.ox.findIndex(q=>map.get(q.id)>1 && (q.answer==='O')===z.answer);
  if(i<0)continue;
  map.set(g.ox[i].id,map.get(g.ox[i].id)-1);map.set(z.id,1);g.ox[i]={id:z.id,level:z.level,statement:z.statement,answer:z.answer?'O':'X',explanation:z.explanation};done=true;
 }
 if(!done)throw Error('uncovered '+z.id);
}
if(map.size!==72||rounds.some(r=>[r,...r.additionalTypes].some(g=>g.ox.filter(x=>x.answer==='O').length!==2)))throw Error('invalid coverage');
fs.writeFileSync(asset,JSON.stringify({unit:doc.unit,rounds},null,2));
fs.writeFileSync(dir+'SCI2-11_food_web_bank_v3.json',JSON.stringify({...doc,status:'developer_review_app_only',statements:Object.values(rows)},null,2));
console.log('6 rounds, 72 unique statements, 20 OX per pass, 6 practice questions');
