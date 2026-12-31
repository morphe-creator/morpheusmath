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
Finder k(String s)=>find.byKey(ValueKey(s));
Future<void> tap(WidgetTester t,String name,{int? step})async {
 final f=k(name);
 if(f.evaluate().isEmpty&&step!=null){
  final scroll=find.descendant(of:k('astra-step-$step'),matching:find.byType(Scrollable));
  expect(scroll,findsOneWidget);
  await t.scrollUntilVisible(f,100,scrollable:scroll,maxScrolls:20);
 }
 await t.ensureVisible(f);await t.pumpAndSettle();
 await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull,reason:name);
}
Future<void> shot(WidgetTester t,String name)async{
 if(!Directory('render').existsSync())return;
 await t.runAsync(()async{
  final b=capture.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1);
  final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('render/batch2-$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  im.dispose();
 });
}
Future<ElemProgressStore> route(WidgetTester t,String id,String code,{required Size size})async{
 t.view.devicePixelRatio=1;t.view.physicalSize=size;
 addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
 SharedPreferences.setMockInitialValues({});
 final prefs=await SharedPreferences.getInstance();final store=ElemProgressStore(prefs);
 final tree=id.split('/').first;
 final unit=ElemCourses.forGrade(10)!.units.firstWhere((u)=>u.allTrees.any((x)=>x.id==tree));
 await store.saveRun(id,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
 final font=FontLoader('AstraCaptureFont')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
 await t.pumpWidget(RepaintBoundary(key:capture,child:ProviderScope(child:MaterialApp(
  debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'AstraCaptureFont'),
  home:ElemCourseScreen(grade:10,store:store,enableSound:false,initialUnitId:unit.id,initialTreeId:tree)))));
 await t.pumpAndSettle();
 await tap(t,'elem-stage-$id');await tap(t,'elem-basic-review-$id-$code');
 expect(find.byType(H1AstraReviewScreen),findsOneWidget);
 return store;
}
Future<void> zoom(WidgetTester t,String name,String label,{bool inline=false}) async {
 if(inline) await shot(t,'$label-inline');
 final z=k('astra-zoom-$name');
 expect(z,findsOneWidget);
 await t.ensureVisible(z);await t.pumpAndSettle();
 await tap(t,'astra-zoom-$name');
 final view=k('astra-zoom-view-$name');
 expect(view,findsOneWidget);expect(k('astra-zoom-canvas-$name'),findsOneWidget);
 expect(find.byType(InteractiveViewer),findsOneWidget);
 final widget=t.widget<InteractiveViewer>(view);
 expect(widget.maxScale,4);expect(widget.minScale,1);
 await shot(t,label);
 await tap(t,'astra-zoom-back');
 expect(view,findsNothing);
 expect(k('astra-figure-$name'),findsOneWidget);
}
void main(){
 test('42 new types, 22 stages, 43 pairs, 252 steps, 85 choice 167 reading, 93 SVG and combined 83/59',(){
  expect(h1AstraBatch1Reviews.length,41);
  expect(h1AstraBatch2Reviews.length,42);
  expect(h1ApprovedReviews.length,448);
  expect(h1ApprovedStageReviews.length,203);
  final ids=<String>{};final assets=<String>{};int pairs=0,choice=0,reading=0;
  for(final r in h1AstraBatch2Reviews.values){
   ids.addAll(r.stageIds);pairs+=r.stageIds.length;
   expect(r.steps.length,6);
   for(final s in r.steps){
    if(s['question']==null){reading++;}else{choice++;}
    for(final field in ['figureBeforeAsset','figureAfterAsset']){
     if(s[field] case String name) assets.add(name);
    }
   }
   if(r.variant['figureAfterAsset'] case String name)assets.add(name);
  }
  expect(ids.length,22);expect(pairs,43);expect(choice,85);expect(reading,167);
  expect(assets,h1AstraBatch2Figures.keys.toSet());expect(assets.length,93);
  expect(h1AstraBatch1Codes.intersection(h1AstraBatch2Codes),isEmpty);
  expect({...h1AstraBatch1Reviews.values.expand((r)=>r.stageIds),...ids}.length,59);
  expect(h1AstraFigures.keys.toSet().intersection(assets),isEmpty);
  for(final data in h1AstraBatch2Figures.values) {expect(data.where((p)=>p['tag']=='clipStart').length,1);expect(data.where((p)=>p['tag']=='clipEnd').length,1);}
  for(final e in h1ApprovedStageReviews.entries){
   for(final code in e.value){
    expect(h1AstraReviewFor(e.key,code)!=null,h1AstraBatch1Codes.contains(code)||h1AstraBatch2Codes.contains(code)||(e.key.startsWith('고2-')&&(h2AstraText24Codes.contains(code)||h2Graph4Codes.contains(code)||h2Graph4bCodes.contains(code)||h2Graph4cCodes.contains(code)||h2Static4Codes.contains(code))));
   }
  }
  expect(h1ApprovedReviews.keys.where((c)=>!h1AstraBatch1Codes.contains(c)&&!h1AstraBatch2Codes.contains(c)).length,365);
 });
 int n=0;
 for(final code in h1AstraBatch2Codes){
  final r=h1AstraBatch2Reviews[code]!;
  final useKnown=(n++).isEven;
  final size=useKnown?const Size(892,412):const Size(1080,540);
  testWidgets('$code all six actual routed steps, feedback, phased figures and unchanged practice',(t)async{
   final id=r.stageIds.first;
   final store=await route(t,id,code,size:size);
   expect(k('astra-board-0-0'),findsNothing);
   // Exercise both known/unknown prerequisite routes; no points awarded.
   final routes=(r.prerequisite['routes'] as List).cast<AstraJson>();
   final action=useKnown?H1AstraPrereqAction.begin:H1AstraPrereqAction.review;
   final routeIndex=routes.indexWhere((x)=>h1AstraPrereqAction(x)==action);
   await tap(t,'astra-prereq-$routeIndex');
   if(!useKnown)await tap(t,'astra-prereq-continue');
   for(var i=0;i<r.steps.length;i++){
    final s=r.steps[i], board=k('astra-board-$i-0');
    final choices=(s['choices'] as List).cast<String>();
    final right=choices.indexOf(s['answer'] as String? ?? '');
    final before=s['figureBeforeAsset'] as String?;
    final after=s['figureAfterAsset'] as String?;
    expect(board,findsNothing);
    if(before!=null){
     expect(k('astra-figure-$before'),findsOneWidget);
     await t.ensureVisible(k('astra-figure-$before'));await t.pumpAndSettle();
     await zoom(t,before,'$code-before-$i',inline:code=='CQ3'||code=='CV1');
    }
    if(after!=null){expect(k('astra-figure-$after'),findsNothing);expect(k('astra-zoom-$after'),findsNothing);}
    if(choices.isNotEmpty){
     final wrong=right==0?1:0;
     await tap(t,'astra-option-$wrong',step:i);
     expect(k('astra-feedback'),findsOneWidget);
     expect(board,findsNothing);
     expect(t.widget<FilledButton>(k('astra-next')).onPressed,isNull);
     await tap(t,'astra-option-$right',step:i);
    }else{
     final tables=(s['tableAfter'] as List?)??const [];
     for(var j=0;j<(tables.isEmpty?1:tables.length);j++){
      await tap(t,'astra-read',step:i);
      if(tables.isNotEmpty)expect(k('astra-table-$i-${j+1}'),findsOneWidget);
      if(j<tables.length-1)expect(board,findsNothing);
     }
    }
    expect(board,findsOneWidget);
    if(after!=null){
     final f=k('astra-figure-$after');
     expect(f,findsOneWidget);await t.ensureVisible(f);await t.pumpAndSettle();
     await zoom(t,after,'$code-after-$i',inline:code=='CQ3'||code=='CV1');
     if(i>0){
      await tap(t,'astra-prev');
      expect(k('astra-figure-$after'),findsNothing);expect(k('astra-zoom-$after'),findsNothing);expect(board,findsNothing);
      await tap(t,'astra-next');expect(k('astra-figure-$after'),findsOneWidget);
     }
    }
    await tap(t,'astra-next');
   }
   expect(k('astra-variant-reveal'),findsOneWidget);
   if(r.variant['figureAfterAsset'] case String name)expect(k('astra-zoom-$name'),findsNothing);
   expect(t.widget<FilledButton>(k('astra-finish')).onPressed,isNull);
   await tap(t,'astra-variant-reveal');
   if(r.variant['figureAfterAsset'] case String name){
    final f=k('astra-figure-$name');expect(f,findsOneWidget);
    await t.ensureVisible(f);await t.pumpAndSettle();await zoom(t,name,'$code-variant',inline:code=='CQ3');
   }
   await tap(t,'astra-finish');
   final practice=t.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
   expect(practice.tree.stages[practice.stageIndex].id,id);
   expect(store.passed(id),isTrue);
   await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();
  });
  for(final id in r.stageIds.skip(1)){
   testWidgets('$code alias $id opens exact lesson; skip returns without practice',(t)async{
    final store=await route(t,id,code,size:const Size(892,412));
    await tap(t,'astra-prereq-2');
    expect(find.byType(H1AstraReviewScreen),findsNothing);
    expect(find.byType(ElemPracticeScreen),findsNothing);
    expect(store.passed(id),isTrue);
    await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();
   });
  }
 }
}