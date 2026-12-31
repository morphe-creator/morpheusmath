import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_graph4c_native.dart';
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
  File('graph4c_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();
 });
}
ElemPlaneFigure fig(String state,{required bool revealed}){
 expect(k('h2-graph-$state'),findsOneWidget);expect(find.byType(ElemFigureView),findsOneWidget);
 final f=find.byType(ElemFigureView).evaluate().single.widget as ElemFigureView;final p=f.figure as ElemPlaneFigure;
 expect(p.isGuide,revealed);expect(f.hideComputedLabels,!revealed);expect(p.labelFontFamily,'ElemKoK');expect(p.functionPlotAxisScale,revealed);
 if(!revealed){expect(p.dots,isEmpty);expect(p.segs,isEmpty);expect(p.tris,isEmpty);expect(p.notes,isEmpty);expect(p.points,isEmpty);expect(p.curves,isEmpty);expect(p.lines,isEmpty);expect(p.parabolas,isEmpty);expect(p.grid,false);}
 return p;
}
Future<void> zoom(WidgetTester t,String name,{required bool revealed})async{
 await tap(t,'h2-graph-zoom');expect(find.byType(Dialog),findsOneWidget);
 final v=find.descendant(of:find.byType(Dialog),matching:find.byType(ElemFigureView));expect(v,findsOneWidget);
 expect((t.widget<ElemFigureView>(v).figure as ElemPlaneFigure).isGuide,revealed);
 await shot(t,name);await tap(t,'h2-graph-close');expect(find.byType(Dialog),findsNothing);
}
void main(){
 test('Graph4C exact native geometry, old 32 and no unexpected stages',(){
  expect(h2Graph4cReviews.keys.toSet(),h2Graph4cCodes);expect(h2Graph4Reviews.length,4);expect(h2Graph4bReviews.length,4);expect(h2AstraText24Reviews.length,24);
  for(final r in h2Graph4cReviews.values){
   expect(h1AstraReviewFor(r.stageIds.single,r.code)?.code,r.code);expect(r.isH2Graph4,false);expect(r.isH2Graph4c,true);
   for(final v in [false,true]){
    final safe=h2Graph4cFigure(r.code,variant:v,revealed:false),post=h2Graph4cFigure(r.code,variant:v,revealed:true);
    expect(safe.isGuide,false);expect(safe.segs,isEmpty);expect(safe.tris,isEmpty);expect(safe.dots,isEmpty);
    expect(post.isGuide,true);expect(post.functionPlotAxisScale,true);expect(const ElemPlaneFigure().functionPlotAxisScale,false);expect(post.dots,isNotEmpty);expect(const ElemPlaneFigure().functionPlotAxisRatioCap,6.0);expect(const ElemPlaneFigure().functionPlotSparseGrid,false);expect(safe.functionPlotAxisRatioCap,6.0);expect(safe.functionPlotSparseGrid,false);expect(post.functionPlotAxisRatioCap,r.code=='O5'?18.0:6.0);expect(post.functionPlotSparseGrid,r.code=='O5');
    if(r.code=='L6'){
     expect(post.dots.map((d)=>d.y).toList(),v?[-2.0,1.0,4.0,1.0,-2.0]:[4.0,1.5,-1.0,1.5,4.0]);
     expect(post.segs.length,240);expect(post.segs.every((s)=>s.y1.isFinite&&s.y2.isFinite),true);
    }
    if(r.code=='N4_2'){expect(safe.verticals,[1,2]);expect(post.dots.map((d)=>(d.x,d.y)).toList(),v?[(1.0,2.0),(2.0,6.0)]:[(1.0,3.0),(2.0,5.0)]);expect(post.dots.every((d)=>!d.hollow),true);}
    if(r.code=='O5'){expect(post.segs.every((s)=>s.x1>=0&&s.x2<=(v?5:7)),true);expect(post.dots.map((d)=>(d.x,d.y)).toList(),v?[(0.0,-1.0),(1.0,3.0),(3.0,-1.0),(5.0,19.0)]:[(0.0,-3.0),(2.0,17.0),(4.0,13.0),(7.0,67.0)]);}
    if(r.code=='R1'){expect(post.tris.length,v?400:480);expect(post.tris.map((t)=>t.color).toSet(),{1});expect(post.dots.map((d)=>(d.x,d.y)).toList(),v?[(1.0,0.0),(3.0,0.0),(2.0,-2.0)]:[(1.0,0.0),(5.0,0.0),(3.0,-12.0)]);}
   }
  }
 });
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024),const Size(844,390)]){
  for(final r in h2Graph4cReviews.values){
   testWidgets('${r.code} actual route ${size.width}x${size.height} full disclosure, progress',(t)async{
    final tag='${r.code}-${size.width.toInt()}';
    final font=FontLoader('ElemKoK')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
    // Actual grade-11 course entry at app landscape; resize the already-open native review to requested shape.
    final (prefs,store)=await actual.route(t,r,const Size(892,412));
    final before=actual.snapshot(prefs);
    t.view.physicalSize=size;await t.pumpAndSettle();expect(t.takeException(),isNull);
    expect(find.byType(H1AstraReviewScreen),findsOneWidget);expect(find.byType(ElemFigureView),findsNothing);
    await tap(t,'h2-novice');expect(find.byType(ElemFigureView),findsNothing);expect(k('h2-novice-answer'),findsOneWidget);
    await tap(t,'h2-novice-return');fig('rep-pre',revealed:false);await zoom(t,'$tag-rep-pre',revealed:false);
    await tap(t,'h2-rep-help');
    for(var i=0;i<6;i++){
     fig('rep-pre',revealed:false);final s=r.steps[i];
     if(i<3){final c=s['answerId'] as String;final wrong=(s['choiceIds'] as List).firstWhere((x)=>x!=c);await tap(t,'h2-choice-$wrong');fig('rep-pre',revealed:false);expect(k('h2-board-$i-0'),findsNothing);await tap(t,'h2-choice-$c');}
     else{await tap(t,'h2-reading');}
     if(i==0){await tap(t,'h2-mini-open');expect(find.byType(ElemFigureView),findsNothing);await tap(t,'h2-mini-resume');fig('rep-pre',revealed:false);}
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