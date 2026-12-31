import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_graph4b_native.dart';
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
  File('graph4b_v2_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();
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
 test('Graph4B exact native geometry, old 28 and no unexpected stages',(){
  expect(h2Graph4bReviews.keys.toSet(),h2Graph4bCodes);expect(h2Graph4Reviews.length,4);expect(h2AstraText24Reviews.length,24);
  for(final r in h2Graph4bReviews.values){
   expect(h1AstraReviewFor(r.stageIds.single,r.code)?.code,r.code);expect(r.isH2Graph4,false);expect(r.isH2Graph4b,true);
   for(final v in [false,true]){
    final safe=h2Graph4bFigure(r.code,variant:v,revealed:false),post=h2Graph4bFigure(r.code,variant:v,revealed:true);
    expect(safe.isGuide,false);expect(safe.segs,isEmpty);expect(safe.tris,isEmpty);expect(safe.dots,isEmpty);
    expect(post.isGuide,true);expect(post.functionPlotAxisScale,true);expect(const ElemPlaneFigure().functionPlotAxisScale,false);expect(post.dots,isNotEmpty);
    if(r.code=='L7'){
     final dash=post.segs.where((x)=>x.style==ElemSegStyle.dash).toList();expect(dash.length,v?4:2);
     for(final s in post.segs.where((x)=>x.style!=ElemSegStyle.dash)){expect(dash.any((x)=>x.x1>=s.x1 && x.x1<=s.x2),false);expect(s.y1.isFinite&&s.y2.isFinite,true);}
    }
    if(r.code=='N4'){expect(safe.verticals,v?[2,5]:[4,7]);expect(post.dots.map((d)=>(d.x,d.y)).toList(),v?[(2.0,4.0),(5.0,10.0)]:[(4.0,12.0),(7.0,21.0)]);expect(post.dots.every((d)=>!d.hollow),true);}
    if(r.code=='N5'&&v){expect(post.segs.every((s)=>s.x1>=3&&s.x2<=6),true);expect(post.dots.map((d)=>(d.x,d.y)).toList(),[(3.0,3.0),(6.0,18.0)]);}
    if(r.code=='T4'){expect(post.tris.length,v?640:720);expect(post.tris.map((t)=>t.color).toSet(),{1,2});}
   }
  }
 });
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024),const Size(844,390)]){
  for(final r in h2Graph4bReviews.values){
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