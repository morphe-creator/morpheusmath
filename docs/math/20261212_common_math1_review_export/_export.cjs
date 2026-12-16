
'use strict';
const fs=require('fs'), p=require('path'), assert=require('assert/strict');
const root=process.cwd();
const out=process.argv[2]; 
const read=(...s)=>fs.readFileSync(p.join(root,...s),'utf8').replace(/^\uFEFF/,'').replace(/\r\n/g,'\n');
const write=(name,value)=>fs.writeFileSync(p.join(out,name),value.replace(/\n*$/,'')+'\n','utf8');
const compiler='lib/features/math_training/elementary/data';
const compiledConcepts=read(compiler,'elem_concept_sources.g.dart');
const compiledGuides=read(compiler,'elem_two_pass_guides.g.dart');
const rows=[
['01','다항식','polynomial',5,22,96],
['02','방정식과부등식','equation',6,20,115],
['03','경우의수','counting',3,10,70],
['04','행렬','matrix',2,8,56],
];
const headers=[];
const all=[];
const letters=['①','②','③','④','⑤'];
const stringPat="'((?:[^'\\\\]|\\\\.)*)'";
const stringRe=new RegExp(stringPat,'g');
const tupleRe=new RegExp('^\\s*\\('+stringPat+',\\s*'+stringPat+',\\s*\\[(.*)\\],\\s*'+stringPat+'\\),?\\s*$');
function unescape(s){
 const escapeMap={'n':'\n','r':'\r','t':'\t',"'":"'",'"':'"','\\':'\\','$':'$'};
 return s.replace(/\\(u\{[0-9a-fA-F]+\}|u[0-9a-fA-F]{4}|x[0-9a-fA-F]{2}|.)/g, (_,ch)=>{
 if (ch[0]==='u'||ch[0]==='x') return String.fromCodePoint(parseInt(ch.slice(1).replace(/[{}]/g,''),16));
 assert(Object.hasOwn(escapeMap,ch),'Unhandled escape '+ch);return escapeMap[ch];
 });
}
function lookup(compiled,key){
 const sig="'"+key+"': r"+"'''";
 const i=compiled.indexOf(sig);
 assert(i>=0,key);
 const j=compiled.indexOf("'''",i+sig.length);
 assert(j>i,key);
 return compiled.slice(i+sig.length,j).trimEnd();
}
for(const [n,name,key,count,numTypes,numItems] of rows) {
 const id='h1-'+key;
 const concept=read('assets/elementary_concepts',id+'.md').trimEnd();
 assert.equal(read('docs/elementary_concepts',id+'.md').trimEnd(),concept,id+' docs vs asset');
 assert.equal(lookup(compiledConcepts,id),concept,id+' compiled concept');
 const guide=read('docs/elementary_concepts',id+'.guide.txt').trimEnd();
 assert.equal(lookup(compiledGuides,id),guide,id+' compiled guide');
 const titles=Array.from(concept.matchAll(/^@title\s+(.+)$/gm),m=>m[1]);
 const prompts=Array.from(concept.matchAll(/^물음:/gm)).length;
 const guideTitles=new Map(Array.from(guide.matchAll(/^## 유형 (\S+)\s+(.+)$/gm),m=>[m[1],m[2]]));
 assert.equal(titles.length,count,id);
 assert.equal(guideTitles.size,numTypes,id);
 const bankCode=read(compiler,'high1_'+key+'.dart');
 const polyLookup=new Map(Array.from(bankCode.matchAll(/_bank\((_\w+),\s*'([A-Z]{3}-\d+)'\)/g),m=>[m[1],m[2]]));
 const baseLookup=new Map(Array.from(bankCode.matchAll(/^\s*'([A-Z]{3}-\d+)':\s*(_\w+),/gm),m=>[m[2],m[1]]));
 const names=key==='polynomial'?polyLookup:baseLookup;
 const found=new Map();
 let cur;
 for(const line of bankCode.split('\n')){
   const group=line.match(/^const (_\w+) = <_Q>\[/);
   if(group){
     cur=names.get(group[1]);
     assert(cur&&guideTitles.has(cur),'bank guide not found '+line);
     assert(!found.has(cur),'duplicate bank '+cur);
     found.set(cur,[]);
     continue;
   }
   const tuple=line.match(tupleRe);
   if(!tuple)continue;
   assert(found.has(cur),'unknown bank heading for '+line);
   const [,q,a,options,exp]=tuple;
   const opts=Array.from(options.matchAll(stringRe),m=>unescape(m[1]));
   const answer=unescape(a);
   assert.equal(opts.length,5,line);
   assert.equal(new Set(opts).size,5,line);
   assert.equal(opts.filter(x=>x===answer).length,1,line);
   const list=found.get(cur);
   list.push([unescape(q),answer,opts,unescape(exp)]);
 }
 assert.equal(found.size,numTypes,id);
 const items=[...found.values()].reduce((sum,x)=>sum+x.length,0);
 assert.equal(items,numItems,id);
 const questions=[...guideTitles].map(([tid,title])=>{
   let items=found.get(tid);
   assert(items&&items.length,tid);
   return '## '+tid+' '+title+'\n\n'+items.map(([q,a,opts,exp],i)=>
      '['+tid+'-'+String(i+1).padStart(2,'0')+'] '+q+'\n'+
      opts.map((opt,j)=>letters[j]+' '+opt).join('\n')+
      '\n정답: '+letters[opts.indexOf(a)]+' '+a+'\n해설: '+exp
   ).join('\n\n');
 }).join('\n\n');
 const prefix=n+'_'+name;
 write(prefix+'_개념대화.txt',concept);
 write(prefix+'_유형별풀이학습.txt',guide);
 write(prefix+'_고정문제와정답해설.txt',questions);
 headers.push(n+'. '+name+' · 개념 '+count+'차시 · 대화 속 확인 '+prompts+'개 · 풀이학습 '+numTypes+'유형 · 고정 연습 '+items+'문항\n'+titles.map((x,i)=>'   '+(i+1)+'. '+x).join('\n'));
 all.push('============================================================\n'+n+' '+name+'\n============================================================\n\n[개념 대화 · 마지막 정리]\n\n'+concept+'\n\n[유형별 풀이 학습]\n\n'+guide+'\n\n[고정 연습 문제 · 정답과 해설]\n\n'+questions);
}
const prov='모페스쿨 · 고1 공통수학1 검토용 TXT\n2026-12-12 · 현재 개발 프로젝트 기준 · 앱 설치본/배포본 아님\n\n전 범위: 네 단원, 호롱이 개념 대화 16차시, 유형별 풀이학습 60유형, 고정 연습 문제 337문항.\n\n'+headers.join('\n\n')+'\n\n[읽는 방법]\n1. 먼저 개념 대화와 「마지막 정리」를 읽고, 그다음 유형별 풀이 학습과 연습 문제를 검토하세요.\n2. 개념 대화와 풀이 학습은 개발 앱이 읽는 원문과 내용 일치를 확인했습니다. 예전 다항식 초안 및 별도 구 나머지정리 수업은 중복을 피하기 위해 넣지 않았습니다.\n3. 고정 문제는 현재 Dart 문제은행의 지문·보기·정답·해설을 읽기 좋게 펼쳤습니다. PDF 시험지와 별도의 동적 출제 사례는 포함하지 않았습니다. 이 TXT는 앱 등록용 파일이 아닙니다.\n4. 「그림:」·「정리그림:」은 앱 그림 참조입니다. 시각 자료 원본과 화면 디자인은 이 텍스트 자료에 포함하지 않습니다.\n';
write('00_검토안내.txt',prov);
write('공통수학1_전범위_검토용_합본.txt',prov+'\n\n'+all.join('\n\n'));
console.log(headers.join('\n\n'));
