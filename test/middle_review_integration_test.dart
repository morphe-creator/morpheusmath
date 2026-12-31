import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/middle_review_data.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/middle_review_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/middle_review_screen.dart';
import 'elementary_upper_kit.dart';

Finder key(String s)=>find.byKey(ValueKey(s));
Future<void> tap(WidgetTester t,String s)async{
 final f=key(s);expect(f,findsOneWidget,reason:s);
 await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull,reason:s);
}
Future<ElemProgressStore> route(WidgetTester t,MiddleReviewEntry e)async{
 await setLandscape(t);
 SharedPreferences.setMockInitialValues({});
 final store=await ElemProgressStore.open();
 await t.pumpWidget(elemTestApp(ElemCourseScreen(grade:e.grade,store:store,enableSound:false,initialUnitId:e.stageId==null?null:e.unit,initialTreeId:e.stageId==null?null:e.tree)));
 await t.pumpAndSettle();return store;
}
void main(){
 test('all approved IDs resolve exact existing stage / advanced slot; held not in registry',(){
  final all=middleReviewCatalog.entries.where((e)=>e.nativePrototype==null&&!e.m3NativeReview).toList();
  expect(all.length,594);
  expect(middleReviewCatalog.rejected,isEmpty);
  final routed=<String>{};
  for(final e in all){
   final course=ElemCourses.forGrade(e.grade)!;
   final tree=course.treeById(e.tree)!;
   expect(course.unitOfTree(e.tree)!.id,e.unit,reason:e.typeId);
   if(e.stageId!=null){
    final stage=tree.stages.singleWhere((s)=>s.id==e.stageId);
    expect(stage.typeId,e.typeId,reason:e.typeId);
    expect(middleReviewCatalog.direct(grade:e.grade,tree:e.tree,stage:stage.id,type:stage.typeId).single.typeId,e.typeId);
    expect(routed.add(stage.id),isTrue);
   }else{
    final ladder=ElemAdvancedRegistry.forUnit(e.unit)!;
    expect(ladder.treeId,e.tree,reason:e.typeId);
    final step=ladder.step(e.level!)!;
    expect(e.slot!,inInclusiveRange(1,step.typeTitles.length),reason:e.typeId);
    expect(middleReviewCatalog.advanced(grade:e.grade,unit:e.unit,tree:e.tree,level:e.level!,slots:step.typeTitles.length).where((x)=>x.typeId==e.typeId).length,1);
    expect(routed.add('${e.progressStageKey}/type-${e.slot}'),isTrue);
   }
  }
  expect(all.where((e)=>e.grade==7).length,199);
  expect(all.where((e)=>e.grade==8).length,223);
  expect(all.where((e)=>e.grade==8&&e.variant!=null).length,173);
  expect(all.where((e)=>e.grade==7&&e.variant!=null).length,168);
  expect(all.singleWhere((e)=>e.typeId=='M2-SYS-01-C').variant,isNull);
  expect(all.where((e)=>e.extra!=null),isEmpty);
  expect(all.where((e)=>e.prerequisite!=null).length,594);
  expect(all.where((e)=>e.grade<9).map((e)=>e.prerequisite!['question']).toSet().length,422);
  expect(all.where((e)=>e.grade==9).length,172);
  expect(all.where((e)=>e.grade==9&&e.variant!=null).length,172);
  expect(all.where((e)=>e.grade==9&&e.predictionMini!=null).length,172);
  expect(all.where((e)=>e.grade==9&&e.unit=='m3-quadrel'),isEmpty);
  expect(all.where((e)=>e.grade==9&&e.raw['figureState']['typeHold']==true),isEmpty);
  expect(all.where((e)=>e.grade==9&&e.comparison!=null).length,24);
  expect(all.every((e)=>e.solution.last['key']=='예제답'),isTrue);
  expect(all.where((e)=>e.grade<9&&e.comparison!=null).length,32);
  expect(middleReviewCatalog.entries.where((e)=>e.typeId=='m2-ineq/L3/T5'),isEmpty);
 });
 for(final g in [7,8]){
  final e=middleReviewCatalog.entries.firstWhere((e)=>e.grade==g&&e.stageId!=null);
  testWidgets('grade $g direct actual route: no answer until reveal, no progress, legacy practice unchanged',(t)async{
   final store=await route(t,e);final id=e.stageId!;
   await tap(t,'elem-stage-$id');await tap(t,'middle-entry-$id-${e.typeId}');
   expect(find.byType(MiddleReviewScreen),findsOneWidget);
   expect(key('middle-solution-next'),findsNothing);
   await tap(t,'middle-known');await tap(t,'middle-first-skip');
   final opts=(e.pre['options'] as List).cast<Map>();
   final wrong=opts.firstWhere((o)=>o['id']!=e.evaluation['answerId'])['id'];
   await tap(t,'middle-option-$wrong');expect(key('middle-reveal'),findsNothing);
   await tap(t,'middle-option-${e.evaluation['answerId']}');
   expect(key('middle-reveal'),findsOneWidget);
   expect(store.stage(id),isNull);
   expect(key('middle-check-final'),findsNothing);
   expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-reveal');
   if(e.solution.length>1)expect(key('middle-check-final'),findsNothing);
   for(var i=1;i<e.solution.length;i++){
     await tap(t,'middle-solution-next');
     if(i<e.solution.length-1){expect(key('middle-check-final'),findsNothing);expect(key('middle-final-answer'),findsNothing);}
   }
   final leftScrollable=find.descendant(of:key('middle-left-pane'),matching:find.byType(Scrollable)).first;
   await t.scrollUntilVisible(key('middle-check-final'),120,scrollable:leftScrollable,maxScrolls:20);
   expect(key('middle-check-final'),findsOneWidget);
   expect(key('middle-final-answer'),findsOneWidget);
   await tap(t,'middle-extra-next');
   if(e.variant!=null){expect(key('middle-variant-reveal'),findsOneWidget);expect(key('middle-finish'),findsNothing);expect(key('middle-variant-prompt'),findsOneWidget);expect(key('middle-final-answer'),findsNothing);expect(key('middle-check-final'),findsNothing);expect(key('middle-representative-prompt'),findsNothing);await tap(t,'middle-variant-reveal');await tap(t,'middle-finish');}
   expect(store.stage(id),isNull);expect(store.bestGrade(id),isNull);
   await store.saveRun(id,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
   await tap(t,'middle-existing-$id');
   final practice=t.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
   expect(practice.tree.stages[practice.stageIndex].id,id);
   expect(practice.skipTypeGuidance,isFalse);
  });
  final a=middleReviewCatalog.entries.firstWhere((e)=>e.grade==g&&e.stageId==null&&e.level==2);
  testWidgets('grade $g advanced actual review-only route returns to existing level menu',(t)async{
   final store=await route(t,a);
   await tap(t,'elem-adv-node-${a.unit}-${a.level}');
   await tap(t,'middle-entry-${a.progressStageKey}-${a.typeId}');
   expect(find.byType(MiddleReviewScreen),findsOneWidget);
   expect(store.stage(a.progressStageKey!),isNull);
   await tap(t,'middle-known');await tap(t,'middle-first-skip');
   await tap(t,'middle-prediction-skip');await tap(t,'middle-reveal');
   if(a.comparison!=null)await tap(t,'middle-compare-reveal');
   for(var i=1;i<a.solution.length;i++)await tap(t,'middle-solution-next');
   await tap(t,'middle-extra-next');
   if(a.variant!=null)await tap(t,'middle-variant-skip');
   expect(store.stage(a.progressStageKey!),isNull);
   await tap(t,'middle-existing-${a.progressStageKey}');
   expect(key('elem-adv-level-sheet-${a.level}'),findsOneWidget);
  });
 }
 testWidgets('comparison keeps both student solutions behind independent attempt and explicit decision',(t)async{
   await setLandscape(t);
   final e=middleReviewCatalog.entries.firstWhere((e)=>e.comparison!=null);
   await t.pumpWidget(MaterialApp(home:MiddleReviewScreen(entry:e)));
   await t.pumpAndSettle();
   expect(key('middle-compare-reveal'),findsNothing);
   await tap(t,'middle-known');await tap(t,'middle-first-skip');
   await tap(t,'middle-prediction-skip');
   expect(key('middle-compare-reveal'),findsNothing);
   expect(key('middle-solution-next'),findsNothing);
   await tap(t,'middle-reveal');
   expect(key('middle-solution-next'),findsNothing);
   final button=key('middle-compare-reveal');
   if(button.evaluate().isEmpty){
    await t.scrollUntilVisible(button,140,scrollable:find.descendant(of:find.byKey(const PageStorageKey('middle-_Phase.compare')),matching:find.byType(Scrollable)).first,maxScrolls:30);
   }
   await tap(t,'middle-compare-reveal');
   expect(key('middle-solution-next'),findsOneWidget);
 });
 for(final grade in [7,8]){
  testWidgets('grade $grade novice explicit small example then optional prediction skip, no answer/progress',(t)async{
   final e=middleReviewCatalog.entries.firstWhere((e)=>e.grade==grade&&e.stageId!=null);
   final store=await route(t,e);final id=e.stageId!;
   await tap(t,'elem-stage-$id');await tap(t,'middle-entry-$id-${e.typeId}');
   expect(key('middle-mini-question'),findsNothing);expect(key('middle-mini-answer'),findsNothing);
   expect(key('middle-final-answer'),findsNothing);expect(key('middle-check-final'),findsNothing);
   await tap(t,'middle-review');expect(key('middle-mini-question'),findsOneWidget);
   expect(key('middle-mini-answer'),findsOneWidget);expect(key('middle-mini-why'),findsOneWidget);
   expect(key('middle-representative-prompt'),findsNothing);expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-concept-next');expect(key('middle-mini-answer'),findsNothing);
   expect(key('middle-representative-prompt'),findsOneWidget);await tap(t,'middle-direct-attempt');
   expect(key('middle-prediction-skip'),findsNothing);expect(key('middle-final-answer'),findsNothing);
   expect(key('middle-reveal'),findsOneWidget);expect(store.stage(id),isNull);
   await tap(t,'middle-reveal');expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-back');expect(store.stage(id),isNull);expect(store.bestGrade(id),isNull);
  });
 }
 test('malformed optional prerequisite fails closed but original representative remains',(){
  final e=middleReviewCatalog.entries.first;
  final bad=Map<String,dynamic>.from(e.raw)..['prerequisite']={'kind':'mini','verified':false,'question':'hidden','immediateAnswer':'hidden','why':'hidden'};
  final cat=MiddleReviewCatalog.read(jsonEncode([bad]));
  expect(cat.entries.length,1);expect(cat.entries.single.prerequisite,isNull);
 });

 for(final size in [const Size(390,844),const Size(1280,800)]){
  testWidgets('final navigation pinned on ${size.width.toInt()}px screen',(t)async{
   t.view.devicePixelRatio=1;t.view.physicalSize=size;
   addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final e=middleReviewCatalog.entries.singleWhere((x)=>x.typeId=='M2-RAT-01-C');
   await t.pumpWidget(MaterialApp(home:MiddleReviewScreen(entry:e)));await t.pumpAndSettle();
   await tap(t,'middle-known');await tap(t,'middle-direct-attempt');await tap(t,'middle-reveal');
   expect(key('middle-final-answer'),findsNothing);
   for(var i=1;i<e.solution.length;i++)await tap(t,'middle-solution-next');
   final f=key('middle-extra-next');expect(f.hitTestable(),findsOneWidget);
   final rect=t.getRect(f);expect(rect.left,greaterThanOrEqualTo(0));expect(rect.bottom,lessThanOrEqualTo(size.height));
   expect(t.takeException(),isNull);await tap(t,'middle-extra-next');
   expect(key('middle-variant-prompt'),findsOneWidget);expect(key('middle-check-final'),findsNothing);
   expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-variant-skip');
  });
 }


 testWidgets('grade 9 direct novice, immediate mini, no answer or progress until own reveal',(t)async{
   final e=middleReviewCatalog.entries.firstWhere((e)=>e.grade==9&&e.stageId!=null);
   final store=await route(t,e);final id=e.stageId!;
   await tap(t,'elem-stage-$id');await tap(t,'middle-entry-$id-${e.typeId}');
   expect(find.byType(MiddleReviewScreen),findsOneWidget);
   expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-review');expect(key('middle-mini-question'),findsOneWidget);
   expect(key('middle-mini-answer'),findsOneWidget);expect(key('middle-representative-prompt'),findsNothing);
   await tap(t,'middle-concept-next');await tap(t,'middle-first-skip');
   await tap(t,'middle-prediction-skip');expect(key('middle-post-mini-answer'),findsNothing);
   await tap(t,'middle-post-mini');expect(key('middle-post-mini-question'),findsOneWidget);
   expect(key('middle-post-mini-answer'),findsOneWidget);expect(key('middle-representative-prompt'),findsNothing);
   await tap(t,'middle-post-mini-next');expect(key('middle-post-mini-answer'),findsNothing);
   expect(key('middle-final-answer'),findsNothing);expect(store.stage(id),isNull);
   await tap(t,'middle-reveal');expect(key('middle-check-final'),findsNothing);
   for(var i=1;i<e.solution.length;i++)await tap(t,'middle-solution-next');
   final leftScrollable=find.descendant(of:key('middle-left-pane'),matching:find.byType(Scrollable)).first;
   await t.scrollUntilVisible(key('middle-check-final'),120,scrollable:leftScrollable,maxScrolls:20);
   expect(key('middle-final-answer'),findsOneWidget);expect(key('middle-check-final'),findsOneWidget);
   await tap(t,'middle-extra-next');expect(key('middle-variant-prompt'),findsOneWidget);
   expect(key('middle-final-answer'),findsNothing);expect(key('middle-representative-prompt'),findsNothing);
   await tap(t,'middle-variant-reveal');await tap(t,'middle-finish');expect(store.stage(id),isNull);
   await store.saveRun(id,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
   await tap(t,'middle-existing-$id');expect(find.byType(ElemPracticeScreen),findsOneWidget);
 });
 testWidgets('grade 9 advanced comparison and variant claims after independent attempt only',(t)async{
   final e=middleReviewCatalog.entries.firstWhere((e)=>e.grade==9&&e.stageId==null&&e.comparison!=null&&e.level==2);
   final store=await route(t,e);final id=e.progressStageKey!;
   await tap(t,'elem-adv-node-${e.unit}-${e.level}');await tap(t,'middle-entry-$id-${e.typeId}');
   expect(key('middle-compare-reveal'),findsNothing);await tap(t,'middle-known');await tap(t,'middle-direct-attempt');
   expect(key('middle-compare-reveal'),findsNothing);expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-reveal');expect(key('middle-compare-reveal'),findsOneWidget);
   expect(key('middle-final-answer'),findsNothing);await tap(t,'middle-compare-reveal');
   for(var i=1;i<e.solution.length;i++)await tap(t,'middle-solution-next');
   await tap(t,'middle-extra-next');expect(key('middle-variant-claims'),findsNothing);
   expect(key('middle-variant-compare-reveal'),findsNothing);expect(key('middle-final-answer'),findsNothing);
   await tap(t,'middle-variant-reveal');expect(key('middle-variant-claims'),findsOneWidget);
   expect(key('middle-finish'),findsNothing);await tap(t,'middle-variant-compare-reveal');
   await tap(t,'middle-finish');expect(store.stage(id),isNull);
   await tap(t,'middle-existing-$id');expect(key('elem-adv-level-sheet-${e.level}'),findsOneWidget);
 });
 test('grade 9 required gates reject invalid, previous 7/8 routes unchanged',(){
   final a=middleReviewCatalog.entries.firstWhere((e)=>e.grade==9);
   for(final field in ['prerequisiteVerified','variantVerified','safeCandidate']){
     final bad=Map<String,dynamic>.from(a.raw)..[field]=false;
     expect(MiddleReviewCatalog.read(jsonEncode([bad])).entries,isEmpty);
   }
   final b=Map<String,dynamic>.from(a.raw)..['figureState']={'requiresFigure':false,'typeHold':true,'originalSampleCount':1};
   expect(MiddleReviewCatalog.read(jsonEncode([b])).entries,isEmpty);
 });

}