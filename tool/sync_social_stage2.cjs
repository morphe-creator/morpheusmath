// Applies only the reviewed staged practice/feedback files.
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const file = p => path.join(root,p);
const ex = p => fs.existsSync(file(p));
const read = p => fs.readFileSync(file(p), 'utf8').replace(/^\uFEFF/, '');
const json = p => JSON.parse(read(p));
const stage = 'docs/social_concept_versions/20261211_stage2';
const int1 = 'docs/social_concept_versions/20261211_int1_ox_data_stage';
const int2 = 'docs/social_concept_versions/20261211_int2_ox_data_staging';
const units = [...Array.from({length:12},(_,i)=>'INT1-'+String(i+1).padStart(2,'0')),
  ...Array.from({length:16},(_,i)=>'INT2-'+String(i+1).padStart(2,'0')),
  'INT2-07B'];
const fail = (message) => {throw new Error(message);};
const normalized = s => s.normalize('NFKC').replace(/[\s\p{P}\p{S}]/gu,'');
const text = s => typeof s === 'string' && s.trim() !== '';
function checkReasons(q,reasons) {
  if (!Array.isArray(reasons) || reasons.length !== 5 ||
      reasons.some((r,i) => typeof r !== 'string' || (i===q.correctIndex ? r.trim() !== '' : r.trim() === '')) ||
      new Set(reasons.filter(text).map(normalized)).size !== 4) {
    fail('Missing or duplicate wrong-choice reasons: '+q.id);
  }
  if (reasons.some(r => /질문에서 요구하는 판단 기준에 맞지 않아요/.test(r))) {
    fail('Template filler needs subject-specific rationale: '+q.id);
  }
}
function checkData(unit,items) {
  if (!Array.isArray(items) || items.length !== 3) fail(unit+' needs three data drills');
  const ids = new Set();
  const stems = new Set();
  for (const q of items) {
    if (!new RegExp('^'+unit+'-D-0[1-3]$').test(q.id) || ids.has(q.id) ||
        !text(q.prompt) || !text(q.why) ||
        (!text(q.source) && !q.tables?.length && !q.imageAsset) ||
        !Array.isArray(q.choices) || q.choices.length !== 5 ||
        !q.choices.every(text) || new Set(q.choices.map(normalized)).size !== 5 ||
        !Number.isInteger(q.correctIndex) || q.correctIndex < 0 || q.correctIndex > 4) fail('Invalid data drill: '+q.id);
    ids.add(q.id);
    const sig=normalized((q.source??'')+' '+q.prompt);
    if(stems.has(sig)) fail('Duplicate data drill '+q.id);
    stems.add(sig);
    for (const table of q.tables??[]) {
      if (!Array.isArray(table) || table.length < 2 || table[0].length < 2 ||
          table.some(r=>!Array.isArray(r)||r.length!==table[0].length||!r.every(text))) fail('Invalid table '+q.id);
    }
    if (q.imageAsset && !ex(q.imageAsset)) fail('Image missing '+q.id);
    if (q.wrongReasons !== undefined) checkReasons(q,q.wrongReasons);
  }
}
function checkOx(unit,source, count) {
  const lines=source.split(/\r?\n/).map(s=>s.trim()).filter(s=>s&&!s.startsWith('#'));
  if(lines.shift()!=='@단원 '+unit||lines.length!==count)fail('Bad OX header/count '+unit);
  const seen=new Set();const ids=new Set();const counts={O:0,X:0};
  for(const line of lines) {
    const parts=line.split('|').map(x=>x.trim());
    const [num,key,s,idx,fix,why,origin]=parts;
    if(parts.length!==7 || !parts.every(text) || !/^\d{2,3}$/.test(num) ||
       ids.has(num) || !['O','X'].includes(key) || !text(why) || !text(origin))
      fail('Bad OX row '+unit+' '+num);
    const clauses=s.split('/').map(a=>a.trim());
    if(clauses.length<2||clauses.length>5||!clauses.every(text)||
       new Set(clauses).size!==clauses.length||
       seen.has(normalized(clauses.join(' '))))fail('Duplicate/invalid clauses '+unit+' '+num);
    if(key==='O' ? (idx!=='-'||fix!=='-') :
       (!/^[1-5]$/.test(idx)||+idx>clauses.length||fix==='-'||normalized(fix)===normalized(clauses[+idx-1])))
      fail('Bad incorrect clause '+unit+' '+num);
    if (/올바른 핵심 설명이에요|질문에서 요구하는 판단 기준에 맞지 않아요/.test(why))fail('Generic OX feedback '+unit+' '+num);
    counts[key]++;ids.add(num);seen.add(normalized(clauses.join(' ')));
  }
  if(counts.O !== count/2 || counts.X !== count/2)fail('Unbalanced OX '+unit);
}
// The task permits staging subset checks; --apply always requires all data.
const apply=process.argv.includes('--apply');
const strict=apply||process.argv.includes('--strict');
const flags=fs.existsSync(file(stage))?fs.readdirSync(file(stage)):[];
const wanted=['feedback_INT2_02_06.json','feedback_INT2_07_11.json','feedback_INT2_12_16.json'];
const feedback=new Map();
for (const name of wanted.filter(n=>flags.includes(n))) {
  for (const [id,reasons] of Object.entries(json(stage+'/'+name))) {
    if(feedback.has(id)) fail('Duplicate staged feedback '+id);
    feedback.set(id,reasons);
  }
}
const planned = new Map();const allIds=new Set();
const dataUnits=[];const oxUnits=[];const used=new Set();let total=0;
let substantive=0, optionNotes=0;
for(const unit of units){
  const b=unit.slice(0,4).toLowerCase();
  const examPath='assets/social/'+b+'/'+unit+'_exam_v2.json';
  const oxPath='assets/social/'+b+'/'+unit+'_ox.txt';
  const items=json(examPath);
  let ox=ex(oxPath)?read(oxPath):null;
  const sourceDir=b==='int1'?int1:int2;
  const oxCandidate=sourceDir+'/'+unit+'_ox.txt';
  const dataCandidate=sourceDir+'/'+unit+(b==='int1'?'_data.json':'_data_practice.json');
  try {
    if(!ox && ex(oxCandidate))ox=read(oxCandidate);
    if(ox){checkOx(unit,ox,unit==='INT2-01'?50:10);oxUnits.push(unit);if(!ex(oxPath))planned.set(oxPath,ox);}
    else if(strict)fail('Missing OX '+unit);
    if(!items.dataPractice&&ex(dataCandidate))items.dataPractice=json(dataCandidate).dataPractice;
    if(items.dataPractice){checkData(unit,items.dataPractice);dataUnits.push(unit);}
    else if(strict)fail('Missing data drills '+unit);
    const prompts=new Set();
    for(const q of [...items.schoolExam,...items.csatStyle]){
      if(allIds.has(q.id))fail('Repeated exam ID '+q.id);
      allIds.add(q.id);total++;
      prompts.add(normalized(q.prompt));
      if(feedback.has(q.id)){const reasons=feedback.get(q.id);checkReasons(q,reasons);q.wrongReasons=reasons;used.add(q.id);}
      if(q.wrongReasons){checkReasons(q,q.wrongReasons);substantive++;optionNotes+=4;}
      else if(strict)fail('Missing exam feedback '+q.id);
    }
    for(const q of items.dataPractice??[]){
      if(allIds.has(q.id) || prompts.has(normalized(q.prompt)))fail('Data practice duplicates exam '+q.id);
      allIds.add(q.id);
    }
    if(items.dataPractice||[...items.schoolExam,...items.csatStyle].some(q=>used.has(q.id))) planned.set(examPath, JSON.stringify(items,null,2)+'\n');
  }catch(e){
    if(strict) throw e;
    console.error(e.message);
  }
}
if(total!==580 && strict)fail('Not all exam rows covered');
if(feedback.size!==used.size&&strict)fail('Feedback references unknown exam items');
if(!apply){
 console.log(JSON.stringify({exam:total,oxUnits:oxUnits.length,dataUnits:dataUnits.length,stagedExamFeedback:used.size,examWithReasons:substantive,optionNotes}));process.exit(0);
}
if(oxUnits.length!==29||dataUnits.length!==29||substantive!==580||used.size!==320)fail('Incomplete stage registration');
const oxDomain='lib/features/social/domain/social_ox_bank.dart';
const examDomain='lib/features/social/domain/social_reviewed_exam_bank.dart';
function patch(p,re,value){
 const s=read(p);if(!re.test(s))fail('Source marker missing '+p);return s.replace(re,()=>value);
}
const oxMap='const socialOxAssetsByUnit = {\n'+units.map(u=>
 '  \''+u+'\': \'assets/social/'+u.slice(0,4).toLowerCase()+'/'+u+'_ox.txt\',').join('\n')+'\n};';
planned.set(oxDomain,patch(oxDomain,/const socialOxAssetsByUnit = \{[\s\S]*?\n\};/,oxMap));
const dataSet='static const dataPracticeUnits = <String>{\n'+units.map(u=>"    '"+u+"',").join('\n')+'\n  };';
let mod=patch(examDomain,/static const dataPracticeUnits = <String>\{[\s\S]*?\};/,dataSet);
const old=/      \/\/ These reviewed manuscripts[\s\S]*?      \}\.contains\(unitId\);/;
if(!old.test(mod))fail('Feedback scope marker missing');
mod=mod.replace(old,'      // Formative practice may show a question-level rationale; exams carry option-level reasons.\n      final allowItemExplanationOnly = dataPractice;');
planned.set(examDomain,mod);
const backup = path.join(file(stage),'production_backup_'+new Date().toISOString().replace(/[:.]/g,'_'));
for(const [dest] of planned){
 if(!ex(dest))continue;
 const copy=path.join(backup,dest);
 fs.mkdirSync(path.dirname(copy),{recursive:true});fs.copyFileSync(file(dest),copy);
}
for(const [dest,content] of planned) fs.writeFileSync(file(dest),content,{encoding:'utf8'});
console.log(JSON.stringify({exam:total,oxUnits:oxUnits.length,oxQuestions:330,dataUnits:dataUnits.length,dataQuestions:87,stagedExamFeedback:used.size,examWithReasons:substantive,optionNotes}));

