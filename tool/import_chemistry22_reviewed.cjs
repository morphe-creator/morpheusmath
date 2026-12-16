const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const root = path.resolve('docs/chemistry_2022_import');
const source = path.join(root, 'reviewed');
const dest = path.resolve('assets/science/chemistry_2022');
const base = 'assets/science/chemistry_2022/';
const sha = crypto.createHash('sha256').update(fs.readFileSync(path.join(root, 'chem22_reviewed.zip'))).digest('hex');
if (sha !== '79ecee132b863e83452048006731d762c591f6d56924ec63aaa4495eb7082337') throw Error('Reviewed archive checksum mismatch');
const read = (f) => fs.readFileSync(path.join(source, f), 'utf8').replace(/\r\n/g,'\n');
const index = JSON.parse(read('index.json'));
const anchors = {
  1:[[1,'-C01','겉보기는 같은 두 시료와 확인해야 할 검사 항목','화면 속 두 시료'],
     [2,'-C02','응집 · 침전 · 여과를 거치는 입자의 변화','작은 입자들이 큰 덩어리'],
     [3,'-C03','활성탄 표면에 붙는 물질 A의 모형']],
  2:[[3,'-C03','9.0 g의 물과 22.0 g의 이산화 탄소를 각 몰질량으로 나눈 결과']],
  3:[[1,'-C01','반응 전후 수소·산소 원자의 재배열']],
  4:[[3,'-conduct','수용액과 고체의 전기 신호 비교'],
     [4,'-electro','물의 전기 분해에서 관찰한 두 기체의 부피']],
  5:[[3,'-table','같은 주기와 같은 족의 전기 음성도 비교'],
     [4,'-dipole','염화 수소와 염소 분자의 전하 치우침']],
  6:[[3,'-lewis','전자 영역과 분자 모양 비교'],
     [5,'-shapes','다섯 분자의 전자 영역과 모양']],
  7:[[2,'-compare','두 분자에서 결합의 극성이 모이는 방향'],
     [4,'-mix','섞이는 변화와 새 물질이 생기는 변화']],
  8:[[3,'-concept','시간에 따라 달라진 두 반응의 속도','왼쪽 그래프는']],
  9:[[3,'-concept','두 용기에서 농도는 다르지만 평형 상수가 같은 예']],
  10:[[3,'-concept','현재 세 용기의 반응 지수와 K 기준선 비교']],
  11:[[2,'-concept','A를 더했을 때 순간 변화와 새 평형으로의 접근']],
  12:[[5,'_concept','25 ℃에서 같은 강산 용액을 묽게 만든 모의 기록','왼쪽의 별도 개념 그림']],
  13:[[4,'_concept','모의 표준 용액을 만드는 순서']],
  14:[[3,'_concept','강산과 강염기의 혼합에서 반응 전후 이온 양']],
  15:[[3,'_concept','뷰렛에서 사용한 용액의 부피와 종말점 판정']],
};
const output = new Map();
function put(f,v){if(output.has(f))throw Error('duplicate '+f);output.set(f,v)}
if (index.units.length!==15) throw Error('Expected 15 lessons');
let total = 0, figs = 0;
for (const [i, u] of index.units.entries()){
 const n=i+1,id='CHEM22-'+String(n).padStart(2,'0');
 if(u.lesson!==id)throw Error('wrong unit '+u.lesson);
 for(const pathname of u.webp){
   const img=fs.readFileSync(path.join(source,pathname));
   if(img.toString('ascii',0,4)!=='RIFF'||img.toString('ascii',8,12)!=='WEBP')throw Error('not WebP '+pathname);
   put(path.basename(pathname),img); figs++;
 }
 let concept = read(u.concept).replace(/^@성취기준.*\n/gm,'').replace(/^@tree .+$/m,'@tree 선택-화학-'+id.slice(-2)).replace(/^자료:\s+CHEM22-.*\.svg\n/gm,'').replace(/^## 마지막 정리\s*$/m,'## Step 6 마지막 정리');
 if(!concept.startsWith('@교과 화학'))throw Error('Header '+id);
 const blocks=concept.trimEnd().split(/(?=^## )/m);
 const intro=blocks.findIndex(b=>b.startsWith('## 인트로'));
 if(intro>=0) {
   const ls=blocks[intro].trimEnd().split('\n');
   const spoken=ls.slice(1).filter(x=>/^(호롱이?|학생|선생님?):/.test(x));
   if(!ls.some(x=>x.startsWith('질문:'))) {
     ls.splice(1,0,'질문: 오늘의 장면에서는 어떤 화학 원리를 발견할 수 있을까요?');
   }
   if(spoken.length){
     blocks[intro]=ls.filter(x=>!spoken.includes(x)).join('\n')+'\n';
     blocks[intro+1]=blocks[intro+1].replace('\n','\n'+spoken.join('\n')+'\n');
   }else blocks[intro]=ls.join('\n')+'\n';
 }
 for(const [no,suffix,caption,spoken] of anchors[n]){
   const file=id+suffix+'.webp';if(!output.has(file))throw Error('Missing anchored figure '+file);
   const b=blocks.findIndex(t=>t.startsWith('## Step '+no+' '));
   if(b<0)throw Error('Missing step '+id+' '+no);
   const fig='그림: '+base+file+' | '+caption;
   if(spoken){
     const ls=blocks[b].trimEnd().split('\n');
     const idx=ls.findIndex(l=>l.startsWith('호롱:')&&l.includes(spoken));
     if(idx>=0){ls.splice(idx+1,0,fig);blocks[b]=ls.join('\n')+'\n\n';continue}
   }
   blocks[b]=blocks[b].trimEnd()+'\n호롱: 왼쪽 그림을 보며 이 단계의 내용을 정리해 볼까요?\n'+fig+'\n\n';
 }
 concept=blocks.join('').trimEnd()+'\n';
 put(id+'.concept.txt',concept);
 const alts={}, hints={};
 const practice=read(u.practice).replace(/^@concept자료.*$/m,'@concept자료 -')
   .split(/(?=^@자료 |^@진술 |^@문항 )/m).map(block=>{
    const m=/^@자료 (\S+)/.exec(block);
    if(!m){
      const q=/^@문항 (\S+)/.exec(block);
      const h=/^힌트:\s*(.+)$/m.exec(block);
      if(q&&h) hints[q[1]]=h[1];
      return block.replace(/^힌트:.*\n/gm,'');
    }
    const key=m[1];
    const alt=/^대체텍스트:\s*(.+)$/m.exec(block);
    if(alt)alts[key]=alt[1];
    block=block.replace(/^대체텍스트:.*\n/gm,'').replace(/^이미지:\s*([^\n]+)\.svg$/m,(_,x)=>{
      const img=path.basename(x)+'.webp'; if(!output.has(img)) throw Error('No artwork '+img);
      return '이미지: '+base+img;
    });
    if(n===3&&key==='R3'){
      const sourceLine=/^본문:.*$/m.exec(block)?.[0];
      if(!sourceLine)throw Error('No graph source');
      alts[key]='산소 투입량(mol) 0.5, 1.0, 2.0, 3.0. 이산화 탄소 생성량(mol) 1.0, 2.0, 4.0, 4.0.';
      block=block.replace(sourceLine,'본문: 2CO + O₂ → 2CO₂의 모의 반응을 완결했어요. CO의 처음 양은 매회 4.0 mol이에요. O₂ 투입량과 CO₂ 생성량은 그래프에서 확인하세요.\n이미지: '+base+id+'-R3.webp');
    }
    return block;
   }).join('');
 put(id+'.practice.txt',practice);
 const review=JSON.parse(read(u.feedback));
 const feedback=review.assessment?{}:review;
 put(id+'.runtime.json',JSON.stringify({feedback,alts,hints},null,2)+'\n');
 let count=[...practice.matchAll(/^@(진술|문항) /gm)].length;
 if(count!==u.total) throw Error(id+' lost assessments '+count);
 total+=count;
}
if(total!==362||figs!==23||output.size!==68)throw Error('Totals wrong '+[total,figs,output.size]);
fs.mkdirSync(dest,{recursive:true});
for(const [f,v] of output)fs.writeFileSync(path.join(dest,f),v);
console.log('Imported',index.units.length,'lessons',total,'assessments',figs,'WebP files');
