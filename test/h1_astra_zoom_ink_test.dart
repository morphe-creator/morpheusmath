import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';

final capture=GlobalKey();
Finder k(String s)=>find.byKey(ValueKey(s));
Future<void> tap(WidgetTester t,String name)async {
 final f=k(name);expect(f,findsOneWidget);await t.ensureVisible(f);
 await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull,reason:name);
}
Future<void> shot(WidgetTester t,String name)async{
 if(!Directory('render').existsSync())return;
 await t.runAsync(()async{
  final b=capture.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1.5);
  final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('render/zoom-ink-$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  im.dispose();
 });
}
ElemInkController ink(WidgetTester t)=>t.widget<ElemInkToolbar>(find.byType(ElemInkToolbar)).controller;
InteractiveViewer viewer(WidgetTester t,String name)=>t.widget<InteractiveViewer>(k('astra-zoom-view-$name'));
Offset canon(RenderBox box,Offset global) {
 final p=box.globalToLocal(global);
 return Offset(p.dx/box.size.width*680,p.dy/box.size.height*410);
}
void near(Offset a,Offset b){expect(a.dx,closeTo(b.dx,1));expect(a.dy,closeTo(b.dy,1));}
Future<void> pinch(WidgetTester t,Offset center,{int pointer=31})async{
 final a=await t.startGesture(center+const Offset(-30,0),pointer:pointer);
 final b=await t.startGesture(center+const Offset(30,0),pointer:pointer+1);
 await a.moveTo(center+const Offset(-82,0));await t.pump();
 await b.moveTo(center+const Offset(82,0));await t.pump();
 await a.up();await b.up();await t.pumpAndSettle();
 expect(t.takeException(),isNull);
}
void main(){
 testWidgets('actual enlarged before-figure: pan/pinch separate from handwriting; canonical ink, undo clear resize reset',(t)async{
  t.view.devicePixelRatio=1;t.view.physicalSize=const Size(892,412);
  addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
  const code='CV1';
  final r=h1AstraBatch2Reviews[code]!;
  final id=r.stageIds.first,tree=id.split('/').first;
  final unit=ElemCourses.forGrade(10)!.units.firstWhere((u)=>u.allTrees.any((x)=>x.id==tree));
  SharedPreferences.setMockInitialValues({});
  final prefs=await SharedPreferences.getInstance();final store=ElemProgressStore(prefs);
  await store.saveRun(id,passed:true,correct:10,averageSeconds:1,grade:ElemGrade.a);
  final font=FontLoader('AstraCaptureFont')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
  final icons=File(r'C:\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf');
  if(icons.existsSync()){
    final data=ByteData.sublistView(icons.readAsBytesSync());
    final loader=FontLoader('MaterialIcons')..addFont(Future.value(data));await loader.load();
  }
  await t.pumpWidget(RepaintBoundary(key:capture,child:ProviderScope(child:MaterialApp(
    debugShowCheckedModeBanner:false,theme:ThemeData(fontFamily:'AstraCaptureFont'),
    home:ElemCourseScreen(grade:10,store:store,enableSound:false,initialUnitId:unit.id,initialTreeId:tree)))));
  await t.pumpAndSettle();
  await tap(t,'elem-stage-$id');await tap(t,'elem-basic-review-$id-$code');
  final routes=(r.prerequisite['routes'] as List).cast<AstraJson>();
  final begin=routes.indexWhere((x)=>h1AstraPrereqAction(x)==H1AstraPrereqAction.begin);
  await tap(t,'astra-prereq-$begin');
  final name=r.steps.first['figureBeforeAsset'] as String;
  final future=r.steps.firstWhere((s)=>s['figureAfterAsset']!=null)['figureAfterAsset'] as String;
  expect(k('astra-figure-$name'),findsOneWidget);
  expect(k('astra-figure-$future'),findsNothing);expect(k('astra-zoom-$future'),findsNothing);
  expect(k('astra-board-0-0'),findsNothing);
  await tap(t,'astra-zoom-$name');
  expect(ink(t).strokeCount,0);
  expect(viewer(t,name).panEnabled,isTrue);expect(viewer(t,name).scaleEnabled,isTrue);
  await shot(t,'01-view');
  final view=k('astra-zoom-view-$name');
  final surface=k('astra-zoom-ink-surface');
  final center=t.getCenter(view);
  await t.drag(view,const Offset(35,20));await t.pumpAndSettle();
  await pinch(t,center);
  final ctrl=viewer(t,name).transformationController!;
  expect(ctrl.value.getMaxScaleOnAxis(),greaterThan(1.2));
  expect(ink(t).strokeCount,0);
  final scale=ctrl.value.getMaxScaleOnAxis();
  await tap(t,'astra-zoom-mode-ink');
  expect(viewer(t,name).panEnabled,isFalse);expect(viewer(t,name).scaleEnabled,isFalse);
  expect(ctrl.value.getMaxScaleOnAxis(),closeTo(scale,0.001));
  final box=t.renderObject<RenderBox>(surface);
  final start=center+const Offset(-55,-15),end=center+const Offset(55,18);
  final expectedStart=canon(box,start),expectedEnd=canon(box,end);
  final g=await t.startGesture(start,pointer:41);await t.pump();
  await g.moveTo(center+const Offset(-10,-35));await t.pump();
  await g.moveTo(end);await t.pump();await g.up();await t.pumpAndSettle();
  expect(ink(t).strokeCount,1);
  final first=ink(t).strokes.single.points;
  expect(first.length,greaterThan(2));near(first.first,expectedStart);near(first.last,expectedEnd);
  expect(first.every((p)=>p.dx>=0&&p.dx<=680&&p.dy>=0&&p.dy<=410),isTrue);
  await shot(t,'02-drawing');
  // Two-finger touch in ink mode cancels a pending preview, leaves no stroke.
  await pinch(t,center,pointer:51);expect(ink(t).strokeCount,1);
  expect(ctrl.value.getMaxScaleOnAxis(),closeTo(scale,0.001));
  await tap(t,'elem-scratch-undo');expect(ink(t).strokeCount,0);
  await tap(t,'elem-scratch-redo');expect(ink(t).strokeCount,1);
  await tap(t,'elem-scratch-clear');expect(ink(t).strokeCount,0);
  await tap(t,'elem-scratch-undo');expect(ink(t).strokeCount,1);
  final preserved=List<Offset>.of(ink(t).strokes.single.points);
  await tap(t,'astra-zoom-mode-view');expect(viewer(t,name).panEnabled,isTrue);
  await t.drag(view,const Offset(20,-18));await t.pumpAndSettle();
  expect(ink(t).strokes.single.points,preserved);
  final beforePan=ctrl.value.clone();
  await pinch(t,center,pointer:61);expect(ink(t).strokes.single.points,preserved);
  expect(ctrl.value.getMaxScaleOnAxis(),greaterThanOrEqualTo(beforePan.getMaxScaleOnAxis()));
  await shot(t,'03-view-after-ink');
  // Resize preserves canonical strokes and common transformed bounds.
  for(final size in [const Size(1080,540),const Size(640,360)]){
    t.view.physicalSize=size;await t.pumpAndSettle();
    expect(t.takeException(),isNull);
    expect(ink(t).strokes.single.points,preserved);
    final inkBox=t.renderObject<RenderBox>(surface);
    final graph=t.renderObject<RenderBox>(k('astra-zoom-canvas-$name'));
    expect(inkBox.size,graph.size);
    near(inkBox.localToGlobal(inkBox.size.center(Offset.zero)),graph.localToGlobal(graph.size.center(Offset.zero)));
  }
  t.view.physicalSize=const Size(892,412);await t.pumpAndSettle();
  await tap(t,'astra-zoom-back');
  expect(view,findsNothing);expect(k('astra-figure-$future'),findsNothing);
  expect(k('astra-board-0-0'),findsNothing);
  await tap(t,'astra-zoom-$name');
  expect(ink(t).strokeCount,0);expect(viewer(t,name).panEnabled,isTrue);
  expect(viewer(t,name).transformationController!.value.getMaxScaleOnAxis(),closeTo(1,0.001));
  await shot(t,'04-reopened-clean');
  await tap(t,'astra-zoom-back');
  expect(k('astra-figure-$future'),findsNothing);expect(k('astra-zoom-$future'),findsNothing);
  expect(store.passed(id),isTrue);
  await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();
 });
}