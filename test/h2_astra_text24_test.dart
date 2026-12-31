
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

Finder k(String s)=>find.byKey(ValueKey(s));
final capture=GlobalKey();
Future<void> tap(WidgetTester t,String key,{bool right=false})async{
 final f=k(key);
 if(f.evaluate().isEmpty&&right){
  final scroll=find.descendant(of:k('h2-right'),matching:find.byType(Scrollable));
  await t.scrollUntilVisible(f,100,scrollable:scroll,maxScrolls:25);
 }
 await t.ensureVisible(f);await t.pumpAndSettle();
 await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull,reason:key);
}
Future<void> shot(WidgetTester t,String name)async{
 if(!Directory('render').existsSync())return;
 await t.runAsync(()async{
  final b=capture.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1);
  final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('render/h2-$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  im.dispose();
 });
}
Map<String,Object?> snapshot(SharedPreferences p)=>{for(final k in p.getKeys()) k:p.get(k)};
Future<(SharedPreferences,ElemProgressStore)> route(WidgetTester t,H1AstraReview r,Size size)async{
 t.view.devicePixelRatio=1;t.view.physicalSize=size;
 addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
 SharedPreferences.setMockInitialValues({});
 final prefs=await SharedPreferences.getInstance();final store=ElemProgressStore(prefs);
 final id=r.stageIds.first, tree=id.split('/').first;
 final unit=ElemCourses.forGrade(11)!.units.firstWhere((u)=>u.allTrees.any((x)=>x.id==tree));
 await store.saveRun(id,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
 final font=FontLoader('AstraCaptureFont')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
 await t.pumpWidget(RepaintBoundary(key:capture,child:ProviderScope(child:MaterialApp(
  debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'AstraCaptureFont'),
  home:ElemCourseScreen(grade:11,store:store,enableSound:false,initialUnitId:unit.id,initialTreeId:tree)))));
 await t.pumpAndSettle();
 await tap(t,'elem-stage-$id');await tap(t,'elem-basic-review-$id-${r.code}');
 expect(find.byType(H1AstraReviewScreen),findsOneWidget);
 return (prefs,store);
}
void main(){
 test('H2 24 codes /22 stages, H1 exact all83, graph28 held and graph4 isolated, no optional/figures',(){
  expect(h2AstraText24Reviews.length,24);expect(h1AstraBatch1Reviews.length+h1AstraBatch2Reviews.length,83);
  expect(h2AstraText24Reviews.values.expand((x)=>x.stageIds).toSet().length,22);
  expect(h1ApprovedReviews.length,448);
  for(final e in h1ApprovedStageReviews.entries){for(final c in e.value){
   expect(h1AstraReviewFor(e.key,c)!=null,h1AstraBatch1Codes.contains(c)||h1AstraBatch2Codes.contains(c)|| (e.key.startsWith('고2-')&&(h2AstraText24Codes.contains(c)||h2Graph4Codes.contains(c)||h2Graph4bCodes.contains(c)||h2Graph4cCodes.contains(c)||h2Static4Codes.contains(c))),reason:'${e.key}/$c');
  }}
  for(final r in h2AstraText24Reviews.values){
   expect(r.raw['liveApproved'],false);
   expect(r.raw.containsKey('optionalVariants'),false);
   expect(r.raw['novicePrerequisiteCandidate'],isNotNull);
   for(final s in r.steps){expect(s['figureBefore'],isNull);expect(s['figureAfter'],isNull);expect(s['tableBefore'],isNull);expect(s['tableAfter'],isNull);}
  }
 });
 for(final r in h2AstraText24Reviews.values){
  testWidgets('${r.code} actual route novice, all choices, mini, variant and progress',(t)async{
   final (prefs,store)=await route(t,r,const Size(892,412));
   final before=snapshot(prefs);
   expect(k('h2-novice-answer'),findsNothing);expect(k('h2-board-0-0'),findsNothing);
   await tap(t,'h2-novice',right:true);expect(k('h2-novice-answer'),findsOneWidget);expect(k('h2-board-0-0'),findsNothing);
   expect(k('h2-choice-${r.steps[0]['answerId']}'),findsNothing);
   if(r.code=='K1')await shot(t,'K1-novice');
   await tap(t,'h2-novice-return',right:true);
   expect(k('h2-rep-attempt'),findsOneWidget);expect(k('h2-board-0-0'),findsNothing);
   await tap(t,'h2-rep-help',right:true);
   for(var i=0;i<6;i++){
    final s=r.steps[i];expect(k('h2-board-$i-0'),findsNothing,reason:'before step $i');
    if(i<3){
     final ids=(s['choiceIds'] as List).cast<String>();
     final correct=s['answerId'] as String,wrong=ids.firstWhere((id)=>id!=correct);
     await tap(t,'h2-choice-$wrong',right:true);expect(k('h2-feedback'),findsOneWidget);expect(k('h2-board-$i-0'),findsNothing);
     await tap(t,'h2-choice-$correct',right:true);
    }else{await tap(t,'h2-reading',right:true);}
    expect(k('h2-board-$i-0'),findsOneWidget);
    final pos=t.widget<SingleChildScrollView>(k('h2-left')).controller!.position;
    expect(pos.pixels,closeTo(pos.maxScrollExtent,1),reason:'latest board visible');
    if(i==0){
     await tap(t,'h2-mini-open',right:true);expect(k('h2-mini-answer'),findsNothing);expect(k('h2-board-0-0'),findsNothing);
     await tap(t,'h2-mini-reveal',right:true);expect(k('h2-mini-answer'),findsOneWidget);
     await tap(t,'h2-mini-resume',right:true);expect(k('h2-board-0-0'),findsOneWidget);
     if(r.code=='K1')await shot(t,'K1-step');
    }
    await tap(t,'h2-next',right:true);
   }
   expect(k('h2-variant-answer'),findsNothing);expect(k('h2-board-0-0'),findsNothing);
   if(r.code=='K1'){
    await t.enterText(k('h2-variant-attempt'),'a');await t.pumpAndSettle();
    expect(k('h2-variant-answer'),findsNothing);await tap(t,'h2-variant-check',right:true);
   }else{await tap(t,'h2-variant-reveal',right:true);}
   expect(k('h2-variant-answer'),findsOneWidget);
   if(r.code=='P3')await shot(t,'P3-variant');
   expect(snapshot(prefs),before);
   // Exit via back rather than start legacy practice; exact no-write contract.
   if(r.code=='K1') {
    await tap(t,'h2-finish',right:true);final practice=t.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));expect(practice.tree.stages[practice.stageIndex].id,r.stageIds.first);
    final resumed=snapshot(prefs);const key='elem_ui_v1:last_lab_high';
    expect(resumed[key],'${before[key]}${practice.tree.stages[practice.stageIndex].title}');
    expect(Map.of(resumed)..remove(key),Map.of(before)..remove(key));
   }else{await tap(t,'h2-back');expect(find.byType(H1AstraReviewScreen),findsNothing);}
   expect(store.passed(r.stageIds.first),isTrue);if(r.code!='K1')expect(snapshot(prefs),before);
   await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();
  });
 }
}
