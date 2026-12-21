
import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';

void main() {
 test('all exact 78 Astra round 3 seeds retain answers; only C047 options change', () {
   const path=r'D:\Mophe_Math_Astra_Review\round3\review';
   final ids=<String>{};
   var changedPrompt=0,changedExplanation=0;
   for(final (file,gOffset) in [('01_elementary',0),('02_middle',6),('03_high',9)]) {
     final qs=(jsonDecode(File('$path/${file}_questions.json').readAsStringSync()) as List).cast<Map<String,dynamic>>();
     final ks={for(final m in (jsonDecode(File('$path/${file}_keys.json').readAsStringSync()) as List).cast<Map<String,dynamic>>()) m['id']:m};
     expect(ks.length,qs.length);
     for(final j in qs) {
       final id=j['id'] as String;
       expect(ids.add(id),isTrue,reason:id);
       final grade=gOffset+(j['grade'] as int);
       final units=ElemCourses.forGrade(grade)!.units.toList();
       final u=units.indexWhere((v)=>v.id==j['unitId']);
       expect(u,greaterThanOrEqualTo(0),reason:id);
       final tree=units[u].allTrees.singleWhere((t)=>t.id==j['treeId']);
       final slash=id.lastIndexOf('/');
       final stageId=id.substring(id.indexOf('/')+1,slash);
       final stageIndex=tree.stages.indexWhere((s)=>s.id==stageId);
       expect(stageIndex,isNonNegative,reason:id);
       final seed=int.parse(id.substring(slash+2));
       final n=seed-(20270317+(grade-1)*10000+u*61);
       expect(n,inInclusiveRange(0,11),reason:id);
       final q=tree.stages[stageIndex].gen(Random(seed),n);
       expect(q.answer,ks[id]!['answer'],reason:id);
       if (id == '중2-부등식-01/중2-부등식-01/compute/s20340440') {
         expect(q.choices, hasLength(5), reason:id);
         expect(q.choices!.toSet(), hasLength(5), reason:id);
         expect(q.choices, isNot(equals(j['choices'])), reason:id);
       } else {
         expect(q.choices,j['choices'],reason:id);
       }
       if(j["unitId"]=="g2-time"){expect(q.prompt,contains("쪽을 가리키면"),reason:id);} if((j["stem"] as String).contains("왼쪽의 값은?")){expect(q.prompt,contains("일 때, 왼쪽 식의 값은?"),reason:id);} if(q.prompt!=j['stem']) changedPrompt++;
       if(q.explanation!=ks[id]!['explanation']) changedExplanation++;
     }
   }
   expect(ids,hasLength(78));
   stdout.writeln('exact 78 stems sampled; answer keys unchanged; C047 only revised choices; revised prompts: $changedPrompt; revised explanations: $changedExplanation');
 });
}
