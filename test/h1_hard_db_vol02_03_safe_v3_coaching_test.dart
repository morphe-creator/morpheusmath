import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_coaching_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

import 'dart:math';
import 'dart:convert';
import 'dart:io';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_line_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_circle_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_movement.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_counting.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

class FixedRandom implements Random {
 final int v; FixedRandom(this.v);
 @override int nextInt(int max)=>v%max;
 @override bool nextBool()=>v.isEven;
 @override double nextDouble()=>0.5;
}
void check(bool ok,String msg){if(!ok)throw StateError(msg);}
String sig(ElemProblem p)=>jsonEncode([p.prompt,p.answer,p.choices,p.explanation]);
void probe(){
 final expected={
 'h1-counting':{2:[208,209,212],3:[211,214],4:[215]},
 'h1-line':{2:[303,305,308],3:[307],4:[301,304,306]},
 'h1-circle':{2:[309,311],3:[312],4:[313]},
 'h1-movement':{3:[314,315],5:[]},
 };
 final data=Directory('lib/features/math_training/elementary/data/advanced');
 final src=['h1_counting_advanced.dart','h1_line_hard_addon.dart','h1_circle_movement_hard_addon.dart'].map((n)=>File('${data.path}/$n').readAsStringSync()).join('\n');
 final re=RegExp(r'const _t(\d+)Bank\s*=\s*<_Q>\[(.*?)\n\];',dotAll:true);
 final rowsRe=RegExp(r"\(\s*'([^']*)',\s*'([^']*)',\s*\[(.*?)\],\s*'([^']*)',\s*\),",dotAll:true);
 final bankMap=<int,List<List<String>>>{};
 for(final bank in re.allMatches(src)){
  final id=int.parse(bank.group(1)!);
  bankMap[id]=[for(final m in rowsRe.allMatches(bank.group(2)!))[m.group(1)!,m.group(2)!,m.group(3)!,m.group(4)!]];
 }
 check(bankMap.length==20,'held or missing bank: ${bankMap.keys}');
 final oldLadders={'h1-line':h1LineBaselineLadder,'h1-circle':h1CircleBaselineLadder,'h1-movement':h1MovementBaselineLadder};
 final seenIds=<String>{},seenBankPrompts=<String>{}; int bankChecks=0,oldChecks=0,guideChecks=0,examRuns=0,questions=0,duplicateRuns=0,stageChecks=0; final failures=[];
 final allLadders=[...ElemAdvancedRegistry.all,...ElemAdvancedRegistry.mid,...ElemAdvancedRegistry.high];
 check(allLadders.map((e)=>e.unitId).toSet().length==allLadders.length,'unit registry collision');
 check(allLadders.map((e)=>e.treeId).toSet().length==allLadders.length,'tree registry collision');
 for(final entry in expected.entries){
  final unit=entry.key,l=ElemAdvancedRegistry.forUnit(unit)!;
  check(ElemAdvancedRegistry.forTree(l.treeId)==l,'tree registration mismatch');
  final old=oldLadders[unit];
  check(l.steps.map((s)=>s.level.number).toList().join(',')==List.generate(l.steps.length,(i)=>i+2).join(','),'level gap $unit');
  if(unit=='h1-counting'){
   check(l.steps.length==3 && l.step(4)!=null && l.step(5)==null,'counting levels');
   check(l.treeId==unitH1Counting.trees.first.id,'counting base key');
   check(ElemAdvanced.unlocked(unitH1Counting,l,2,(_)=>true),'counting level2 unlock');
   check(!ElemAdvanced.unlocked(unitH1Counting,l,3,(_)=>false),'counting level3 locked');
   check(ElemAdvanced.unlocked(unitH1Counting,l,3,(id)=>id==ElemAdvanced.stageId(l.treeId,2)),'counting level3 unlock');
  } else {check(l.treeId==old!.treeId,'legacy ladder key changed');}
  for(final step in l.steps){
   final lv=step.level.number; final ids=entry.value[lv];
   if(ids==null){check(identical(step,old!.step(lv)),'untouched level changed');check(ElemAdvancedStudyCatalog.plans(unit,step)==null,'untouched direct route changed');continue;}
   final plans=ElemAdvancedStudyCatalog.plans(unit,step)!;
   check(plans.length==step.typeTitles.length,'plan count $unit/$lv');
   final oldCount=old?.step(lv)?.typeTitles.length??0;
   check(plans.length==oldCount+ids.length,'count $unit/$lv');
   for(var i=0;i<oldCount;i++){
    final op=old!.step(lv)!;
    check(step.typeTitles[i]==op.typeTitles[i],'old title mismatch');
    check(step.guideSource==op.guideSource,'old guide source mismatch');
    if(unit=='h1-movement'){
      final slots=lv==3?[0,2,4,6,8,10]:[0,2];
      check(plans[i].slots.toString()==slots.toString(),'movement slots');
      check(plans[i].guide.length==op.guideScreens.length,'movement guide pages');
    } else {
      check(op.guideScreens.length==3,'old guide length $unit/$lv');
      check(plans[i].guide.length==1&&plans[i].guide.single.title==op.guideScreens[i].title,'guide slice $unit/$lv/$i'); 
    }
    guideChecks++;
    for(final slot in plans[i].slots) for(var seed=0;seed<100;seed++){
      final oldSlot=unit=='h1-movement'?slot~/2:slot;
      check(sig(step.gen(Random(seed),slot).problem)==sig(op.gen(Random(seed),oldSlot).problem),'old generator mismatch $unit/$lv/$slot/$seed');
      oldChecks++;
    }
   }
   final base=ElemTree(id:l.treeId,title:'stub base',cycle:ElemCycle.applied,achievementCodes:const [],summary:'',screens:const [],stages:const []);
   final stageId=ElemAdvanced.stageId(l.treeId,lv);
   for(var j=0;j<ids.length;j++){
    final id=ids[j],i=oldCount+j,plan=plans[i],c=plan.coaching!;
    final suffix=id.toString().substring(1);
    check(c.typeId.endsWith('_$suffix'),'coach mapping $unit/$lv/$id => ${c.typeId}');
    check(seenIds.add(c.typeId),'coach duplicate');
    check(c.steps.length==4&&c.steps.where((s)=>s.correctIndex==0).length==2,'coach balance');
    const fixed15=[0,1,2,3,4,5,6,7,8,9];
    if(id==215){
      check(plan.slots.toString()==fixed15.toString(),'fixed 02-15 slots');
    } else if(unit=='h1-movement' && id==315){
      check(plan.slots.length==1&&plan.slots.single==3,'moved 03-15 slot');
    } else {
      check(plan.slots.length==1&&plan.slots.single==i,'new gen slot');
    }
    final bank=bankMap[id]!;
    final expectedLength=(id==214||id==215)?10:5;
    check(bank.length==expectedLength,'bank length $id');
    for(var v=0;v<expectedLength;v++){
      final slot=id==215?v:plan.slots.first;
      final p=step.gen(FixedRandom(v),slot).problem;
      check(p.prompt==bank[v][0]&&p.answer==bank[v][1]&&p.explanation==bank[v][3],'bank route mismatch $id/$v');
      check(p.choices!.length==5&&p.choices!.toSet().length==5&&p.choices!.contains(p.answer),'choice mismatch $id/$v');
      check(seenBankPrompts.add(p.prompt),'duplicate bank prompt');
      bankChecks++;
    }
    final pr=ElemAdvancedStudy.practice(base,step,i,plan);
    final preserved=<int,String>{
      212:'${l.treeId}/adv3/type-2',
      214:'${l.treeId}/adv3/type-3',
      308:'${l.treeId}/adv3/type-5',
      312:'${l.treeId}/adv3/type-5',
      315:'${l.treeId}/adv5/type-2',
    };
    check(pr.id==(preserved[id]??'$stageId/type-${i+1}')&&pr.stages.single.id==pr.id,'practice id mismatch');
    stageChecks++;
   }
   final assessment=ElemAdvancedStudy.assessment(base,step);
   check(assessment.id=='$stageId/type-final','assessment id');
   stageChecks++;
   for(var seed=0;seed<100;seed++){
    final q=ElemAdvancedStudy.assessmentSet(Random(seed),step,plans);
    final n=ElemAdvancedStudy.assessmentQuestionCount(plans.length);
    check(q.length==n,'assessment count $unit/$lv/$seed');
    if(q.map((p)=>p.prompt).toSet().length!=n){
      duplicateRuns++;failures.add('$unit/$lv/$seed : ${q.length}/${q.map((p)=>p.prompt).toSet().length}');
    }
    examRuns++;questions+=q.length;
   }
  }
 }
 check(seenIds.length==19&&bankChecks==105&&!seenIds.contains('h1_cir_hd_10'),'candidate totals');
 print(jsonEncode({'banks':bankChecks,'coaches':seenIds.length,'oldGeneratorComparisons':oldChecks,'guideChecks':guideChecks,'stageIds':stageChecks,'assessmentRuns':examRuns,'assessmentQuestions':questions,'duplicateRuns':duplicateRuns,'duplicateFailures':failures,'heldIds':[302], 'excludedIds':[310]}));
}



void main(){
  test('v3 safe 18 actual source route, original generator, guide and assessment invariants', probe);
  testWidgets('movement old guide and new coaching/practice/assessment reward preserve IDs', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ElemProgressStore(prefs);
    final base=unitH1Movement.trees.last;
    final step=h1MovementLadder.step(3)!;
    final plans=ElemAdvancedStudyCatalog.plans('h1-movement',step)!;
    final levelId=ElemAdvanced.stageId(base.id,3);
    await store.saveRun(levelId,passed:true,correct:10,averageSeconds:8,grade:ElemGrade.s);
    var rewardCalled=false;
    await tester.pumpWidget(ProviderScope(child:MaterialApp(home:ElemAdvancedStudyScreen(
      base:base,step:step,plans:plans,store:store,enableSound:false,practiceCount:5,
      levelLabel:'Lv 3',contentGrade:10,onAssessmentReward:(passed)async{rewardCalled=true;return passed?'별빛 결정 +1 획득!':null;},
    ))));
    await tester.pumpAndSettle();
    expect(find.textContaining('최고 등급 S'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-guide-0')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemConceptScreen),findsOneWidget);
    expect(tester.takeException(),isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-guide-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCoachingScreen),findsOneWidget);
    for(final s in plans[1].coaching!.steps){
      await tester.tap(find.byKey(ValueKey('elem-coaching-option-${s.correctIndex}')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-coaching-feedback')),findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-coaching-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('elem-coaching-summary')),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-coaching-start-practice')));
    await tester.pumpAndSettle();
    final direct=tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(direct.tree.id,'$levelId/type-2');
    expect(direct.mirrorStageId,isNull);
    expect(direct.onRunReward,isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-assessment')));
    await tester.pumpAndSettle();
    final assessment=tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(assessment.tree.id,'$levelId/type-final');
    expect(assessment.mirrorStageId,levelId);
    expect(await assessment.onRunReward!(true),'별빛 결정 +1 획득!');
    expect(rewardCalled,isTrue);
    expect(tester.takeException(),isNull);
  });
}
