import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/middle_review_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/middle_review_data.g.dart';
import 'package:morpheusmath/features/math_training/elementary/data/m1_native_first4.dart';
import 'package:morpheusmath/features/math_training/elementary/data/m1_native_first4_prototype_data.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/middle_review_screen.dart';

Finder key(String s)=>find.byKey(ValueKey(s));
Future<void> visible(WidgetTester t,String s,{bool left=false})async{
 final f=key(s);
 if(f.evaluate().isEmpty&&find.byType(MiddleReviewScreen).evaluate().isNotEmpty){
  final list=left?find.descendant(of:key('middle-left-pane'),matching:find.byType(Scrollable)).first:find.descendant(of:find.byType(MiddleReviewScreen),matching:find.byType(Scrollable)).last;
  await t.scrollUntilVisible(f,100,scrollable:list,maxScrolls:25);
 }
 expect(f,findsOneWidget,reason:s);await t.ensureVisible(f);await t.pumpAndSettle();
}
Future<void> tap(WidgetTester t,String s,{bool left=false})async{
 await visible(t,s,left:left);await t.tap(key(s));await t.pumpAndSettle();expect(t.takeException(),isNull,reason:s);
}
Future<void> shot(WidgetTester t,GlobalKey k,String name)async{
 await t.runAsync(()async{
  final b=k.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1);final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('m1_native_first4_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();
 });
}
void main(){
 test('exact four approved default route only, original 594 unchanged and malformed blocked',(){
  expect(middleReviewCatalog.entries.length,602);
  expect(middleReviewCatalog.entries.where((e)=>e.grade==7).length,203);
  expect(middleReviewCatalog.entries.where((e)=>e.grade==8).length,223);
  expect(middleReviewCatalog.entries.where((e)=>e.grade==9).length,176);
  expect(middleReviewCatalog.entries.where((e)=>e.nativePrototype!=null).map((e)=>e.typeId).toSet(),m1NativePrototypeIds);
  expect(middleReviewCatalog.rejected,isEmpty);
  expect(MiddleReviewCatalog.read(jsonEncode(m1NativeApprovedRows)).entries.length,4);
  final unapproved=m1NativeApprovedRows.map((r)=>({...r as Map<String,dynamic>, 'liveApproved':false})).toList();
  expect(MiddleReviewCatalog.read(jsonEncode(unapproved)).entries,isEmpty);
  expect(MiddleReviewCatalog.read(jsonEncode(unapproved)).rejected.length,4);
  for(final raw in m1NativeApprovedRows){
   final copy=jsonDecode(jsonEncode(raw)) as Map<String,dynamic>;
   copy['pre']['prompt']='changed source';
   expect(MiddleReviewCatalog.read(jsonEncode([copy])).entries,isEmpty);
  }
 });
 final attempts={'M1-GEO-01-C':'50÷2','M1-GEO-02-C':'4x+17=x+59','M1-GEOX-A2':'360−65','M1-PL-04-C':'12×3×11'};
 final variants={'M1-GEO-01-C':'46÷2','M1-GEO-02-C':'4x+5=2x+41','M1-GEOX-A2':'360−43','M1-PL-04-C':'8×5×4'};
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024),const Size(844,390)]){
  for(final id in m1NativePrototypeIds){
   testWidgets('$id real course route ${size.width} staged exact', (t)async{
    final oldError=FlutterError.onError; FlutterError.onError=(d){debugPrint(d.toString());oldError?.call(d);}; addTearDown(()=>FlutterError.onError=oldError); final e=middleReviewCatalog.entries.singleWhere((e)=>e.typeId==id);
    expect(e.nativePrototype,isNotNull);final stage=e.stageId!;
    t.view.devicePixelRatio=1;t.view.physicalSize=const Size(920,414);addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
    final font=FontLoader('ElemKoK')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
    final uiFont=FontLoader('M1Route')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await uiFont.load();
    SharedPreferences.setMockInitialValues({});final store=await ElemProgressStore.open();
    final capture=GlobalKey();
    await t.pumpWidget(RepaintBoundary(key:capture,child:ProviderScope(child:MaterialApp(theme:ThemeData(fontFamily:'M1Route'),home:ElemCourseScreen(grade:7,store:store,enableSound:false,initialUnitId:e.unit,initialTreeId:e.tree)))));await t.pumpAndSettle();
    await tap(t,'elem-stage-$stage');await tap(t,'middle-entry-$stage-$id');expect(find.byType(MiddleReviewScreen),findsOneWidget);
    t.view.physicalSize=size;await t.pumpAndSettle();
    final name='actual-$id-${size.width.toInt()}';
    final fig=key('middle-native-given');
    await visible(t,'middle-native-given',left:true);
    expect(t.widget<ElemFigureView>(fig).figure,same(e.nativePrototype!.figure));
    expect(key('middle-final-answer'),findsNothing);expect(key('middle-check-final'),findsNothing);
    await shot(t,capture,'$name-pre');
    await tap(t,'middle-native-zoom',left:true);
    expect(t.widget<ElemFigureView>(key('middle-native-zoom-figure')).figure,same(e.nativePrototype!.figure));
    await shot(t,capture,'$name-zoom-pre');await tap(t,'middle-native-close');
    await tap(t,'middle-review');expect(key('middle-mini-answer'),findsOneWidget);expect(key('middle-native-given'),findsNothing);expect(key('middle-final-answer'),findsNothing);
    await tap(t,'middle-concept-next');await tap(t,'middle-first-skip');
    final wrong=(e.pre['options'] as List).firstWhere((o)=>o['id']!=e.evaluation['answerId'])['id'];
    await tap(t,'middle-option-$wrong');expect(key('middle-reveal'),findsNothing);
    await tap(t,'middle-option-${e.evaluation['answerId']}');expect(key('middle-final-answer'),findsNothing);
    await visible(t,'middle-attempt');await t.enterText(key('middle-attempt'),attempts[id]!);await t.testTextInput.receiveAction(TextInputAction.done);await t.pumpAndSettle();
    await tap(t,'middle-reveal');expect(key('middle-final-answer'),findsNothing);
    for(var i=1;i<e.solution.length;i++){
     await tap(t,'middle-solution-next');if(i<e.solution.length-1){expect(key('middle-final-answer'),findsNothing);expect(key('middle-check-final'),findsNothing);}
    }
    await visible(t,'middle-final-answer',left:true);expect(key('middle-check-final'),findsOneWidget);await shot(t,capture,'$name-post');
    expect(key('middle-native-post'),findsNothing);expect(store.stage(stage),isNull);
    await tap(t,'middle-extra-next');expect(key('middle-variant-prompt'),findsOneWidget);expect(key('middle-native-given'),findsNothing);expect(key('middle-final-answer'),findsNothing);expect(key('middle-check-final'),findsNothing);
    await shot(t,capture,'$name-variant-pre');
    await visible(t,'middle-variant-attempt');await t.enterText(key('middle-variant-attempt'),variants[id]!);await t.testTextInput.receiveAction(TextInputAction.done);await t.pumpAndSettle();await tap(t,'middle-variant-reveal');expect(key('middle-finish'),findsOneWidget);await shot(t,capture,'$name-variant-post');
    await tap(t,'middle-finish');expect(store.stage(stage),isNull);expect(store.bestGrade(stage),isNull);
    t.view.physicalSize=const Size(920,414);await t.pumpAndSettle();
    await store.saveRun(stage,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
    await tap(t,'middle-existing-$stage');expect(t.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen)).tree.stages.any((s)=>s.id==stage),isTrue);
    await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();expect(t.takeException(),isNull);
   });
  }
 }
}
