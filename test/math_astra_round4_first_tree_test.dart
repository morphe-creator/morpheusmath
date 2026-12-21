import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_book.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const ids={'g1-compare','g1-shapetime','g2-len1','g2-sort','g2-len2','g3-mul1','g3-lentime','g3-circle','g4-move','g4-bar','g4-decadd','g5-reduce','g5-fracadd','g5-sym','g6-ratio','g6-graph','g6-decdiv2','m2-system','m2-quad','h1-matrix','h1-remainder','h1-set','h3-seqlim','h3-diff2','h3-space','h3-ai-intro'};
void main(){
 final all=[grade1Course,grade2Course,grade3Course,grade4Course,grade5Course,grade6Course,middle1Course,middle2Course,middle3Course,high1Course,high2Course,high3Course];
 final selected=[for(final c in all) for(final u in c.units) if(ids.contains(u.id))u];
 test('round 4 first trees each have lesson text and stable answer options', (){
  expect(selected.map((x)=>x.id).toSet(),ids);
  final issues=<String>[];
  var questions=0, screens=0, figureItems=0;
  for(final u in selected){
   final t=u.trees.firstOrNull??u.applied;
   final ss=ElemConceptBook.screensFor(t.id)??t.screens;
   expect(ss,isNotEmpty,reason:t.id);
   screens+=ss.length;
   for(final s in ss)expect(s.lines.isNotEmpty||s.figure!=null||s.figures.isNotEmpty,isTrue,reason:t.id+s.title);
   for(final stage in t.stages){
    for(var i=0;i<96;i++){
     final seed=20265400+i*59;
     final q=stage.gen(Random(seed),i);
     final o=q.choices;
     questions++;
     if(q.figure!=null||q.choiceFigures?.isNotEmpty==true) figureItems++;
     if(q.prompt.trim().isEmpty||q.answer.trim().isEmpty ||
       (o!=null&&(o.toSet().length!=o.length||o.where((x)=>x==q.answer).length!=1))){
      if(issues.length<25)issues.add('${stage.id} seed $seed #$i ${q.prompt} ${q.answer} $o');
     }
    }
   }
  }
  // ignore: avoid_print
  print('Round 4: ${selected.length} units, $screens screens, $questions generated items, $figureItems visual items');
  expect(issues,isEmpty);
 });
 test('known confusing conditions are corrected in runtime concept and practice', (){
  ElemTree t(String id){ final u=selected.singleWhere((x)=>x.id==id);return u.trees.first;}
  String prose(String id){ final tree=t(id); return (ElemConceptBook.screensFor(tree.id)??tree.screens).expand((p)=>p.lines).map((x)=>x.text).join('\n');}
  expect(prose('g6-decdiv2'),contains('7.5 ÷ 5'));
  expect(prose('m2-system'),contains('a, b가 각각 0이 아니면'));
  expect(prose('h3-diff2'),contains('ln |x| + C'));
  expect(prose('h3-space'),contains('서로 다른 두 평면'));
  expect(prose('h3-ai-intro'),contains('거리가 같으면'));
  expect(prose('g4-decadd'),contains('0.001 cm'));
  for(var i=0;i<80;i++){
   final variant=t('h1-set').stages[2].gen(Random(90+i),4*i);
   expect(variant.prompt,contains('양의 정수'));
   expect(variant.choices!.where((s)=>s==variant.answer),hasLength(1));
  }
 });
}
