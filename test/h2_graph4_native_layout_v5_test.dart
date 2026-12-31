import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h2_graph4_native.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_astra_review_screen.dart';
import 'h2_astra_text24_test.dart' as actual;

Finder k(String s)=>find.byKey(ValueKey(s));
final capture=GlobalKey();
Future<void> tap(WidgetTester t,String s)async{
 final f=k(s);
 if(f.evaluate().isEmpty){await t.scrollUntilVisible(f,100,scrollable:find.descendant(of:k('h2-right'),matching:find.byType(Scrollable)),maxScrolls:30);}
 await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull,reason:s);
}
Future<void> shot(WidgetTester t,String name,GlobalKey key)async{
 await t.runAsync(()async{
  final b=key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1);final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('graph4_layout_v5_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();
 });
}
void fig(String state,{required bool revealed}){
 expect(k('h2-graph-$state'),findsOneWidget);
 expect(find.byType(ElemFigureView),findsOneWidget);
 final f=find.byType(ElemFigureView).evaluate().single.widget as ElemFigureView;
 final p=f.figure as ElemPlaneFigure;
 expect(p.isGuide,revealed);expect(f.hideComputedLabels,!revealed);
 if(!revealed){
  expect(p.dots,isEmpty);expect(p.segs,isEmpty);expect(p.tris,isEmpty);expect(p.notes,isEmpty);
  expect(p.points,isEmpty);expect(p.curves,isEmpty);expect(p.lines,isEmpty);expect(p.parabolas,isEmpty);expect(p.grid,false);
 }else{expect(p.dots,isNotEmpty);}
}
Future<void> zoom(WidgetTester t,String name,GlobalKey key,{required bool revealed})async{
 await tap(t,'h2-graph-zoom');
 expect(find.byType(Dialog),findsOneWidget);
 final v=find.descendant(of:find.byType(Dialog),matching:find.byType(ElemFigureView));
 expect(v,findsOneWidget);
 expect((t.widget<ElemFigureView>(v).figure as ElemPlaneFigure).isGuide,revealed);
 await shot(t,name,key);
 await tap(t,'h2-graph-close');expect(find.byType(Dialog),findsNothing);
}
void main(){
 test('Graph4 exact native object contracts',(){
  expect(h2Graph4Reviews.keys.toSet(),h2Graph4Codes);
  for(final r in h2Graph4Reviews.values){
   expect(h1AstraReviewFor(r.stageIds.single,r.code)?.code,r.code);
   for(final v in [false,true]){
    final safe=h2Graph4Figure(r.code,variant:v,revealed:false),post=h2Graph4Figure(r.code,variant:v,revealed:true);
    expect(safe.isGuide,false);expect(safe.segs,isEmpty);expect(safe.tris,isEmpty);expect(safe.dots,isEmpty);
    expect(post.isGuide,true);expect(post.dots,isNotEmpty);
    if(r.code=='P4')expect(post.tris.length,320);
    if(r.code=='N1'&&v){expect(post.dots.first.hollow,true);expect(post.dots.first.y,19);expect(post.dots.last.hollow,false);expect(post.dots.last.y,10);}
   }
  }
 });
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024)]){
  for(final r in h2Graph4Reviews.values){
   testWidgets('${r.code} native ${size.width}x${size.height} exact staged disclosure',(t)async{
    final defaultFont=FontLoader('ElemKoK')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await defaultFont.load();
    final tag='${r.code}-${size.width.toInt()}';
    final key=size.width==800?actual.capture:capture;
    if(size.width==800){
      await actual.route(t,r,size);
    }else{
      t.view.devicePixelRatio=1;t.view.physicalSize=size;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
      final font=FontLoader('Graph4Font')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
      await t.pumpWidget(RepaintBoundary(key:key,child:MaterialApp(theme:ThemeData(fontFamily:'Graph4Font'),home:H1AstraReviewScreen(review:r))));await t.pumpAndSettle();
    }
    expect(find.byType(ElemFigureView),findsNothing);
    await tap(t,'h2-novice');expect(find.byType(ElemFigureView),findsNothing);expect(k('h2-novice-answer'),findsOneWidget);
    await tap(t,'h2-novice-return');fig('rep-pre',revealed:false);
    await zoom(t,'$tag-rep-pre',key,revealed:false);
    await tap(t,'h2-rep-help');
    for(var i=0;i<6;i++){
     fig('rep-pre',revealed:false);
     final s=r.steps[i];
     if(i<3){final c=s['answerId'] as String;final wrong=(s['choiceIds'] as List).firstWhere((x)=>x!=c);await tap(t,'h2-choice-$wrong');fig('rep-pre',revealed:false);await tap(t,'h2-choice-$c');}
     else{await tap(t,'h2-reading');}
     if(i<5){fig('rep-pre',revealed:false);await tap(t,'h2-next');}
    }
    fig('rep-post',revealed:true);await zoom(t,'$tag-rep-post',key,revealed:true);
    await tap(t,'h2-prev');fig('rep-pre',revealed:false);
    await tap(t,'h2-reading');await tap(t,'h2-next');await tap(t,'h2-reading');fig('rep-post',revealed:true);
    await tap(t,'h2-next');fig('variant-pre',revealed:false);expect(k('h2-variant-answer'),findsNothing);
    await zoom(t,'$tag-variant-pre',key,revealed:false);
    await tap(t,'h2-variant-reveal');fig('variant-post',revealed:true);expect(k('h2-variant-answer'),findsOneWidget);
    await zoom(t,'$tag-variant-post',key,revealed:true);
    await tap(t,'h2-variant-back');fig('rep-pre',revealed:false);expect(k('h2-variant-answer'),findsNothing);
    await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();expect(t.takeException(),isNull);
   });
  }
 }
}