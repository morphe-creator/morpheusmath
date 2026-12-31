import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_approved_type_review.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_astra_review_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';

final capture=GlobalKey();
Finder key(String s)=>find.byKey(ValueKey(s));
Future<void> tap(WidgetTester t,String k)async{
 final f=key(k); await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull);
}
Future<void> shot(WidgetTester t,String name)async{
 if(!Directory('render').existsSync())return;
 await t.runAsync(()async{
  final b=capture.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1.5);
  final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  im.dispose();
 });
}
void main(){
 test('exact 3 routes, all other codes and stage keys untouched',(){
  expect(h1AstraPilotReviews.keys.toSet(),{'C3','D2','H9'});
  expect(h1AstraFigures.length,33);
  expect(h1ApprovedReviews.length,448);
  expect(h1ApprovedStageReviews.length,203);
  final stages=ElemCourses.forGrade(10)!.units.expand((u)=>u.allTrees).expand((t)=>t.stages).map((s)=>s.id).toSet();
  for(final r in h1AstraPilotReviews.values){
   expect(stages.containsAll(r.stageIds),isTrue);
   expect(r.steps.length,6);
  }
  expect(h1AstraReviewFor('고1-방정식-06/compute3','D5')!.code,'D5');
  expect(h1AstraReviewFor('고1-원-01/compute','C3'),isNull);
 });
 for(final code in ['C3','D2','H9']){
 testWidgets('$code actual course route, staged board, variant, same practice key',(t)async{
  t.view.devicePixelRatio=1;t.view.physicalSize=const Size(1080,540);
  addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final prefs=await SharedPreferences.getInstance();final store=ElemProgressStore(prefs);
  final r=h1AstraPilotReviews[code]!;
  final id=r.stageIds.single,tree=id.split('/').first;
  final unit=ElemCourses.forGrade(10)!.units.firstWhere((u)=>u.allTrees.any((x)=>x.id==tree));
  await store.saveRun(id,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
  final font=FontLoader('AstraCaptureFont')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
  await t.pumpWidget(RepaintBoundary(key:capture,child:ProviderScope(child:MaterialApp(
   debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'AstraCaptureFont'),
   home:ElemCourseScreen(grade:10,store:store,enableSound:false,initialUnitId:unit.id,initialTreeId:tree)))));
  await t.pumpAndSettle();
  await tap(t,'elem-stage-$id');await tap(t,'elem-basic-review-$id-$code');
  expect(find.byType(H1AstraReviewScreen),findsOneWidget);
  expect(key('astra-board-0-0'),findsNothing);
  await tap(t,'astra-prereq-0');
  if(code=='C3')expect(key('astra-table-initial'),findsOneWidget);
  if(code=='H9')expect(key('astra-figure-figures/H9_before.svg'),findsOneWidget);
  expect(key('astra-board-0-0'),findsNothing);
  await shot(t,'$code-before');
  for(var i=0;i<r.steps.length;i++){
   final s=r.steps[i];final choices=(s['choices'] as List).cast<String>();
   final right=choices.indexOf(s['answer'] as String? ?? '');
   final board=key('astra-board-$i-0');expect(board,findsNothing);
   final after=s['figureAfterAsset'] as String?;
   if(after!=null)expect(key('astra-figure-$after'),findsNothing);
   if(choices.isNotEmpty){
    if(i==0){
     final wrong=right==0?1:0;
     await tap(t,'astra-option-$wrong');
     expect(key('astra-feedback'),findsOneWidget);
     expect(board,findsNothing);
     expect(t.widget<FilledButton>(key('astra-next')).onPressed,isNull);
     await shot(t,'$code-wrong');
    }
    await tap(t,'astra-option-$right');
   }else{
    final tables=(s['tableAfter'] as List?)??const [];
    final n=tables.isEmpty?1:tables.length;
    for(var j=0;j<n;j++){
     if(code=='C3'&&i==1&&j<3)expect(find.textContaining('6−6=0으로 이어져',findRichText:true),findsNothing);
     await tap(t,'astra-read');
     if(tables.isNotEmpty)expect(key('astra-table-$i-${j+1}'),findsOneWidget);
     if(j<n-1)expect(board,findsNothing);
     if(code=='C3'&&i==1)await shot(t,'C3-table-${j+1}');
    }
   }
   expect(board,findsOneWidget);
   if(after!=null)expect(key('astra-figure-$after'),findsOneWidget);
   if(i==4){
    await shot(t,'$code-after');
    await tap(t,'astra-prev');
    expect(board,findsNothing);
    if(after!=null)expect(key('astra-figure-$after'),findsNothing);
    await tap(t,'astra-next');
    expect(board,findsOneWidget);
   }
   await tap(t,'astra-next');
  }
  expect(key('astra-variant-reveal'),findsOneWidget);
  expect(t.widget<FilledButton>(key('astra-finish')).onPressed,isNull);
  await tap(t,'astra-variant-reveal');await shot(t,'$code-variant');
  await tap(t,'astra-finish');
  final practice=t.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
  expect(practice.tree.stages[practice.stageIndex].id,id);
  expect(store.passed(id),isTrue);
  await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();
 });
 }
}