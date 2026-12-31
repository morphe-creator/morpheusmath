import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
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
import 'package:morpheusmath/features/math_training/elementary/data/m3_trig4_native.dart';
import 'package:morpheusmath/features/math_training/elementary/data/m3_trig4_native_rows.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/middle_review_screen.dart';
import 'm1_native_first4_actual_route_test.dart' as actual;
Finder k(String s)=>find.byKey(ValueKey(s));
Future<void> tap(WidgetTester t,String s,{bool left=false})=>actual.tap(t,s,left:left);
Future<void> visible(WidgetTester t,String s,{bool left=false})=>actual.visible(t,s,left:left);
Future<void> shot(WidgetTester t,GlobalKey c,String name)async{await t.runAsync(()async{final b=c.currentContext!.findRenderObject() as RenderRepaintBoundary;final im=await b.toImage(pixelRatio:1);final bytes=await im.toByteData(format:ui.ImageByteFormat.png);File('m3_trig4_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();});}
Future<void> phase(WidgetTester t,GlobalKey c,String id,String name,{required bool variant,required bool revealed})async{
 final state=variant?(revealed?'variant-post':'variant-pre'):(revealed?'rep-post':'rep-pre'),f=m3Trig4Figure(id,variant:variant,revealed:revealed);
 if(f==null){expect(k('middle-m3-zoom'),findsNothing);expect(find.byType(ElemFigureView),findsNothing);await shot(t,c,name);return;}
 await visible(t,'middle-m3-zoom',left:true);expect(k('middle-m3-native-$state'),findsOneWidget);
 final inline=find.descendant(of:k('middle-m3-native-$state'),matching:find.byType(ElemFigureView));expect(inline,findsOneWidget);expect(t.widget<ElemFigureView>(inline).figure,same(f));expect(t.widget<ElemFigureView>(inline).hideComputedLabels,!revealed);
 await tap(t,'middle-m3-zoom',left:true);final zoom=find.descendant(of:find.byType(Dialog),matching:find.byType(ElemFigureView));expect(zoom,findsOneWidget);expect(t.widget<ElemFigureView>(zoom).figure,same(f));await shot(t,c,name);await tap(t,'middle-m3-close');
}
double dist((double,double) a,(double,double) b)=>math.sqrt(math.pow(a.$1-b.$1,2)+math.pow(a.$2-b.$2,2));
void main(){
 test('M3 exact four review-only routes, unchanged old 598 and original40 HOLD',(){
  expect(middleReviewCatalog.rejected,isEmpty);expect(middleReviewCatalog.entries.length,602);expect(middleReviewCatalog.entries.where((e)=>e.grade==9).length,176);
  expect(middleReviewCatalog.entries.where((e)=>e.m3NativeReview).map((e)=>e.typeId).toSet(),m3Trig4NativeIds);expect(middleReviewCatalog.entries.where((e)=>e.nativePrototype!=null).length,4);
  final exact=MiddleReviewCatalog.read(jsonEncode(m3Trig4NativeRows));expect(exact.entries.length,4);expect(exact.rejected,isEmpty);
  for(final raw in m3Trig4NativeRows){
   final e=MiddleReviewEntry(raw);expect(e.m3NativeReview,true);if(e.typeId=='M3-TRGX-A4'){expect(e.title,'정삼각형의 넓이');expect(e.meta['title'],'높이 먼저 · 두 단계');}else{expect(e.title,e.meta['title']);}expect(e.progressStageKey,isNull);expect(e.raw['figureState']['originalSampleCount'],10);expect(e.raw['figureState']['typeHold'],true);expect(e.raw['nativeM3Review']['originalGeneratorHold'],true);
   expect(middleReviewCatalog.direct(grade:9,tree:e.tree,stage:e.stageId!,type:e.typeId).single.typeId,e.typeId);
   for(final mutate in [0,1,2,3,4]){final bad=jsonDecode(jsonEncode(raw)) as Map<String,dynamic>;switch(mutate){case 0:bad['pre']['prompt']='wrong';case 1:bad['variant']['id']='wrong';case 2:bad['nativeM3Review']['metaSha']='wrong';case 3:bad['figureState']['holdSampleKeys']=[];case 4:bad['nativeM3Review']['originalGeneratorHold']=false;}expect(MiddleReviewCatalog.read(jsonEncode([bad])).entries,isEmpty);}
   for(final variant in [false,true]){
    final pre=m3Trig4Figure(e.typeId,variant:variant,revealed:false),post=m3Trig4Figure(e.typeId,variant:variant,revealed:true)!;
    if(e.typeId=='M3-TRG-01-C2'&&variant){expect(pre,isNull);expect(post.caption,contains('BC:AC:AB=7:24:25'));}else{expect(pre,isNotNull);expect(pre!.dashed,isEmpty);expect(pre.sideLabels,isEmpty);expect(pre.polygon,isEmpty);expect(pre.points.any((p)=>p.$1=='H'),false);expect(pre.caption.contains('\n'),false);}
    expect(post.segments.length,3);expect(post.polygon,isEmpty);expect(post.caption.contains('\n'),true);
    if(e.typeId=='M3-TRG-01-C'){expect(dist(post.at('A')!,post.at('B')!),closeTo(variant?29:34,1e-9));expect(post.rightAngles.single,('A','C','B'));}
    if(e.typeId=='M3-TRG-01-C2'){expect(dist(post.at('A')!,post.at('B')!),closeTo(variant?25:17,1e-9));expect(post.rightAngles.single,('A','C','B'));}
    if(e.typeId=='M3-TRG-03-C2'){expect(dist(post.at('A')!,post.at('C')!),closeTo(variant?12:4,1e-9));expect(post.angles.single.$4,variant?'60°':'30°');expect(post.rightAngles.single,('A','B','C'));}
    if(e.typeId=='M3-TRGX-A4'){expect(post.ticks.length,3);expect(post.dashed.single,('A','H'));expect(post.rightAngles.single,('A','H','B'));expect(dist(post.at('B')!,post.at('C')!),variant?8:2);expect(pre!.ticks,post.ticks);}
   }
  }
 });
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024),const Size(844,390)]){
  for(final id in m3Trig4NativeIds){testWidgets('$id actual course ${size.width} exact phase native', (t)async{
   final e=middleReviewCatalog.entries.singleWhere((e)=>e.typeId==id),stage=e.stageId!;
   t.view.devicePixelRatio=1;t.view.physicalSize=const Size(920,414);addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final font=FontLoader('ElemKoK')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();final uiFont=FontLoader('M3Route')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await uiFont.load();
   SharedPreferences.setMockInitialValues({});final store=await ElemProgressStore.open(),prefs=await SharedPreferences.getInstance();
   final cap=GlobalKey();await t.pumpWidget(RepaintBoundary(key:cap,child:ProviderScope(child:MaterialApp(debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'M3Route'),home:ElemCourseScreen(grade:9,store:store,enableSound:false,initialUnitId:e.unit,initialTreeId:e.tree)))));await t.pumpAndSettle();
   await tap(t,'elem-stage-$stage');await tap(t,'middle-entry-$stage-$id');expect(find.byType(MiddleReviewScreen),findsOneWidget);
   t.view.physicalSize=size;await t.pumpAndSettle();final before={for(final k in prefs.getKeys())k:prefs.get(k)};final tag='$id-${size.width.toInt()}';
   expect(k('middle-final-answer'),findsNothing);await phase(t,cap,id,'$tag-rep-pre',variant:false,revealed:false);
   await tap(t,'middle-review');expect(k('middle-mini-answer'),findsOneWidget);expect(k('middle-m3-zoom'),findsNothing);expect(k('middle-final-answer'),findsNothing);
   await tap(t,'middle-concept-next');await tap(t,'middle-first-skip');final wrong=(e.pre['options'] as List).firstWhere((o)=>o['id']!=e.evaluation['answerId'])['id'];await tap(t,'middle-option-$wrong');expect(k('middle-final-answer'),findsNothing);
   await tap(t,'middle-post-mini-wrong');expect(k('middle-m3-zoom'),findsNothing);await tap(t,'middle-post-mini-next');await tap(t,'middle-option-${e.evaluation['answerId']}');
   await visible(t,'middle-attempt');await t.enterText(k('middle-attempt'),'내 풀이');await t.testTextInput.receiveAction(TextInputAction.done);await t.pumpAndSettle();await tap(t,'middle-reveal');expect(k('middle-final-answer'),findsNothing);expect(k('middle-m3-native-rep-post'),findsNothing);
   for(var i=1;i<e.solution.length;i++){await tap(t,'middle-solution-next');if(i<e.solution.length-1){expect(k('middle-final-answer'),findsNothing);expect(k('middle-m3-native-rep-post'),findsNothing);}}
   await phase(t,cap,id,'$tag-rep-post',variant:false,revealed:true);await visible(t,'middle-final-answer',left:true);expect(k('middle-check-final'),findsOneWidget);expect(store.stage(stage),isNull);
   await tap(t,'middle-extra-next');expect(k('middle-variant-prompt'),findsOneWidget);expect(k('middle-final-answer'),findsNothing);expect(k('middle-m3-native-rep-post'),findsNothing);await phase(t,cap,id,'$tag-variant-pre',variant:true,revealed:false);
   await visible(t,'middle-variant-attempt');await t.enterText(k('middle-variant-attempt'),'독립 풀이');await t.testTextInput.receiveAction(TextInputAction.done);await t.pumpAndSettle();await tap(t,'middle-variant-reveal');await phase(t,cap,id,'$tag-variant-post',variant:true,revealed:true);await tap(t,'middle-finish');
   expect(store.stage(stage),isNull);expect(store.bestGrade(stage),isNull);expect({for(final k in prefs.getKeys())k:prefs.get(k)},before);await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();expect(t.takeException(),isNull);
  });}
 }
}