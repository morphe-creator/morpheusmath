import 'dart:io';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
String norm(String s)=>s.replaceAll(RegExp(r'[^\p{L}\p{N}]+',unicode:true),'').toLowerCase();
String content(SocialQuestion q){
 final s=(q.source??'').trim(); 
 return q.sourceTable.isNotEmpty?q.sourceTable.map((r)=>r.join('｜')).join('\n'):(s.length>12?s:'');
}
bool attr(SocialQuestion q) => content(q).isNotEmpty || RegExp(r'\n|\(가\)|자료|보기').hasMatch(q.prompt);
bool long(SocialQuestion q)=>q.choices[q.answerIndex].length>q.choices.asMap().entries.where((e)=>e.key!=q.answerIndex).map((e)=>e.value.length).reduce((a,b)=>a>b?a:b);
bool abrupt(SocialQuestion q)=>q.choices.asMap().entries.where((e)=>e.key!=q.answerIndex).any((e)=>RegExp('무조건|자동으로|확정된다|어떤 경우에도|전혀|아무런|모든 문제').hasMatch(e.value));
bool invariant(SocialQuestion q) => q.choices.length==5 && q.answerIndex>=0 && q.answerIndex<q.choices.length && q.choices.map(norm).toSet().length==q.choices.length && q.choices.every((x)=>x.trim().isNotEmpty) && q.explanation.trim().isNotEmpty;
String cell(String s)=>s.replaceAll(RegExp(r'[\r\n\t]+'),' ');
void main(List<String> args){
 final ids = ['05','06','07','07B','08','09','10','11','12','13','14','15','16'];
 final out=StringBuffer('단원\t문항ID\t후보묶음\t자료 판정\t정답 단독 최장\t오답절대어\t기존 문항\n');
 final summaries=StringBuffer('단원\t실전5지\t오답모양·참조 형식 제외 후\tR1 후보\tR2 자료 후보\t추가 보강 필요 최소\n');
 for(final u in socialIntegrated2Units.where((x)=>ids.contains(x.id.split('-').last))){
  final seen=<String>{};
  // Marker only: compare repeated full prompts and do not repeat one distinct stated source.
  final q=u.examQuestions.where(invariant).where((q)=>seen.add(norm(q.prompt))).toList();
  final stems={for(final x in q)x.id:attr(x)};
  q.sort((a,b){int rank(SocialQuestion x)=>(long(x)?2:0)+(abrupt(x)?3:0); final c=rank(a).compareTo(rank(b));return c!=0?c:a.id.compareTo(b.id);});
  final r2seen=<String>{};
  final r2=q.where((x)=>stems[x.id]!).where((x)=>content(x).isEmpty||r2seen.add(norm(content(x)))).take(10).toList();
  final keep=r2.map((x)=>x.id).toSet();
  final r1=q.where((x)=>!keep.contains(x.id)).take(10).toList();
  for(final tag in [(name:'R1 개념·적용 후보',qs:r1),(name:'R2 자료 후보',qs:r2)]) {
    for(final x in tag.qs){out.writeln([u.id,x.id,tag.name,content(x).isNotEmpty?'별도 출처/표':attr(x)?'본문 레이블·본문 포함 가능':'없음',long(x)?'Y':'N',abrupt(x)?'Y':'N',cell(x.prompt)].join('\t'));}
  }
  summaries.writeln([u.id,u.examQuestions.where((x)=>x.choices.length==5).length,q.length,r1.length,r2.length,20-r1.length-r2.length].join('\t'));
 }
 File('${args[0]}/기존실전_재사용후보_세부.tsv').writeAsStringSync(out.toString());
 File('${args[0]}/기존실전_재사용후보_요약.tsv').writeAsStringSync(summaries.toString());
 stdout.write(summaries.toString());
}
