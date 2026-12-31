import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'dart:math' as math;
import 'package:morpheusmath/features/math_training/elementary/data/h2_static4_geometry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h2_static4_view.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_astra_review_screen.dart';
import 'h2_astra_text24_test.dart' as actual;
Finder k(String s)=>find.byKey(ValueKey(s));
Future<void> tap(WidgetTester t,String s)async{
 final f=k(s);if(f.evaluate().isEmpty){await t.scrollUntilVisible(f,100,scrollable:find.descendant(of:k('h2-right'),matching:find.byType(Scrollable)),maxScrolls:30);}
 await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();expect(t.takeException(),isNull,reason:s);
}
Future<void> shot(WidgetTester t,String name)async{
 await t.runAsync(()async{
  final b=actual.capture.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1);final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('h2_static4_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();
 });
}
String activeCode='';
H2StaticFigure? fig(String state,{required bool revealed}){
 expect(find.byType(ElemFigureView),findsNothing);
 if(activeCode=='L1'&&state=='variant-pre'){
  expect(k('h2-graph-$state'),findsNothing);expect(find.byType(H2StaticGeometryView),findsNothing);expect(k('h2-graph-zoom'),findsNothing);return null;
 }
 expect(k('h2-graph-$state'),findsOneWidget);expect(find.byType(H2StaticGeometryView),findsOneWidget);
 final f=find.byType(H2StaticGeometryView).evaluate().single.widget as H2StaticGeometryView,p=f.figure;
 expect(p.revealed,revealed);expect(p.phase,state);expect(p.code,activeCode);
 if(!revealed){expect(p.arcs.every((a)=>!a.fill),true);expect(p.rightAt,isNull);expect(p.marks.every((m)=>!m.label.contains('H(')&&m.label!='H'&&!m.label.startsWith('a=')),true);}
 return p;
}
Future<void> zoom(WidgetTester t,String name,{required bool revealed})async{
 if(activeCode=='L1'&&name.endsWith('variant-pre')){expect(k('h2-graph-zoom'),findsNothing);await shot(t,name);return;}
 await tap(t,'h2-graph-zoom');expect(find.byType(Dialog),findsOneWidget);
 final v=find.descendant(of:find.byType(Dialog),matching:find.byType(H2StaticGeometryView));expect(v,findsOneWidget);
 expect(t.widget<H2StaticGeometryView>(v).figure.revealed,revealed);
 await shot(t,name);await tap(t,'h2-graph-close');expect(find.byType(Dialog),findsNothing);
}
double dist(H2Point a,H2Point b)=>math.sqrt(math.pow(a.$1-b.$1,2)+math.pow(a.$2-b.$2,2));
void main(){
 test('Static4 exact native geometry, previous36 and no unexpected stages',(){
  expect(h2Static4Reviews.keys.toSet(),h2Static4Codes);expect(h2Graph4Reviews.length,4);expect(h2Graph4bReviews.length,4);expect(h2Graph4cReviews.length,4);expect(h2AstraText24Reviews.length,24);
  for(final r in h2Static4Reviews.values){
   expect(h1AstraReviewFor(r.stageIds.single,r.code)?.code,r.code);expect(r.isH2Static4,true);
   for(final v in [false,true]){
    final safe=h2Static4Figure(r.code,variant:v,revealed:false),post=h2Static4Figure(r.code,variant:v,revealed:true)!;
    expect(post.revealed,true);expect(post.view.$2>post.view.$1&&post.view.$4>post.view.$3,true);
    for(final sz in [const Size(240,180),const Size(640,100)]){final u=H2StaticGeometryPainter.equalScale(post.view,sz,15);expect(u,isPositive);expect(u*(post.view.$2-post.view.$1),lessThanOrEqualTo(sz.width-30+1e-8));expect(u*(post.view.$4-post.view.$3),lessThanOrEqualTo(sz.height-30+1e-8));}
    if(r.code=='L1'){
     expect(post.arcs.length,2);expect(post.arcs[0].radius,v?6:4);expect(post.arcs[0].sweep,closeTo(v?math.pi/2:7*math.pi/8,1e-12));expect(post.arcs[0].fill,true);expect(post.arcs[1].fill,false);
     if(v){expect(safe,isNull);}else{expect(safe!.arcs.every((a)=>!a.fill),true);expect(safe.caption,isNot(contains('넓이')));}
    }else if(r.code=='L2'){
     expect(safe!.axes,true);expect(post.axes,true);expect(safe.lines.length,v?0:1);expect(safe.marks.length,v?0:3);
     final p=post.lines[0].b,h=post.lines[1].b;expect(p,v?(-40.0,9.0):(-12.0,35.0));expect(h,(p.$1,0.0));expect(dist((0.0,0.0),p),closeTo(v?41:37,1e-10));
     final end=H2StaticGeometryPainter.rayEnd(post.lines[0].a,p,post.view);expect(end.$1*p.$2-end.$2*p.$1,closeTo(0,1e-8));expect(end.$1>=post.view.$1-1e-8&&end.$2<=post.view.$4+1e-8,true);expect(dist((0.0,0.0),end),greaterThan(dist((0.0,0.0),p)));
    }else if(r.code=='L5'){
     expect(safe!.arcs.length,1);expect(safe.arcs.single.radius,1);expect(safe.arcs.single.sweep,closeTo(2*math.pi,1e-12));expect(safe.lines,isEmpty);expect(safe.marks,isEmpty);expect(safe.axes,false);
     final dots=post.marks.where((m)=>m.dot).toList();expect(dots.length,v?3:2);for(final m in dots)expect(dist((0.0,0.0),m.p),closeTo(1,1e-12));expect(post.lines.length,v?5:3);
    }else if(r.code=='L8'){
     expect(safe!.lines.length,3);expect(safe.marks.any((m)=>m.label=='a'),true);expect(safe.rightAt,isNull);expect(post.lines.length,v?5:4);expect(post.rightAt,isNotNull);
     expect(dist(post.lines[0].a,post.lines[0].b),closeTo(v?8:12,1e-10));expect(dist(post.lines[1].a,post.lines[1].b),closeTo(v?7:20,1e-10));expect(dist(post.lines[2].a,post.lines[2].b),closeTo(v?13:4*math.sqrt(19),1e-10));expect(post.arcs.single.sweep,closeTo(v?2*math.pi/3:math.pi/3,1e-12));
    }
   }
  }
 });
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024),const Size(844,390)]){
  for(final r in h2Static4Reviews.values){
   testWidgets('${r.code} actual route ${size.width}x${size.height} full disclosure, progress',(t)async{
    activeCode=r.code;final tag='${r.code}-${size.width.toInt()}';
    final font=FontLoader('ElemKoK')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
    // Actual grade-11 course entry at app landscape; resize the already-open native review to requested shape.
    final (prefs,store)=await actual.route(t,r,const Size(892,412));
    final before=actual.snapshot(prefs);
    t.view.physicalSize=size;await t.pumpAndSettle();expect(t.takeException(),isNull);
    expect(find.byType(H1AstraReviewScreen),findsOneWidget);expect(find.byType(ElemFigureView),findsNothing);expect(find.byType(H2StaticGeometryView),findsNothing);
    await tap(t,'h2-novice');expect(find.byType(ElemFigureView),findsNothing);expect(find.byType(H2StaticGeometryView),findsNothing);expect(k('h2-novice-answer'),findsOneWidget);
    await tap(t,'h2-novice-return');fig('rep-pre',revealed:false);await zoom(t,'$tag-rep-pre',revealed:false);
    await tap(t,'h2-rep-help');
    for(var i=0;i<6;i++){
     fig('rep-pre',revealed:false);final s=r.steps[i];
     if(i<3){final c=s['answerId'] as String;final wrong=(s['choiceIds'] as List).firstWhere((x)=>x!=c);await tap(t,'h2-choice-$wrong');fig('rep-pre',revealed:false);expect(k('h2-board-$i-0'),findsNothing);await tap(t,'h2-choice-$c');}
     else{await tap(t,'h2-reading');}
     if(i==0){await tap(t,'h2-mini-open');expect(find.byType(ElemFigureView),findsNothing);expect(find.byType(H2StaticGeometryView),findsNothing);await tap(t,'h2-mini-resume');fig('rep-pre',revealed:false);}
     if(i<5){fig('rep-pre',revealed:false);await tap(t,'h2-next');}
    }
    fig('rep-post',revealed:true);await zoom(t,'$tag-rep-post',revealed:true);
    await tap(t,'h2-prev');fig('rep-pre',revealed:false);
    await tap(t,'h2-reading');await tap(t,'h2-next');await tap(t,'h2-reading');fig('rep-post',revealed:true);
    await tap(t,'h2-next');fig('variant-pre',revealed:false);expect(k('h2-variant-answer'),findsNothing);await zoom(t,'$tag-variant-pre',revealed:false);
    if(size.width==320||size.width==844){
     await t.enterText(k('h2-variant-attempt'),'풀이 시도');await t.pumpAndSettle();fig('variant-pre',revealed:false);expect(k('h2-variant-answer'),findsNothing);await tap(t,'h2-variant-check');
    }else{await tap(t,'h2-variant-reveal');}
    fig('variant-post',revealed:true);expect(k('h2-variant-answer'),findsOneWidget);await zoom(t,'$tag-variant-post',revealed:true);
    await tap(t,'h2-variant-back');fig('rep-pre',revealed:false);expect(k('h2-variant-answer'),findsNothing);
    expect(actual.snapshot(prefs),before);
    // Restore landscape before returning to the actual course page; no practice or progress write.
    t.view.physicalSize=const Size(892,412);await t.pumpAndSettle();await tap(t,'h2-back');expect(find.byType(H1AstraReviewScreen),findsNothing);
    expect(actual.snapshot(prefs),before);await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();expect(t.takeException(),isNull);
   });
  }
 }
}