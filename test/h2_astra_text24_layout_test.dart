
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h1_astra_batch_review.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/h1_astra_review_screen.dart';
Finder k(String s)=>find.byKey(ValueKey(s));
final capture=GlobalKey();
Future<void> tap(WidgetTester t,String name) async {
 final f=k(name);
 if(f.evaluate().isEmpty)await t.scrollUntilVisible(f,100,scrollable:find.descendant(of:k('h2-right'),matching:find.byType(Scrollable)),maxScrolls:25);
 await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();
 expect(t.takeException(),isNull,reason:name);
}
Future<void> shot(WidgetTester t,String name)async{
 if(!Directory('render').existsSync())return;
 await t.runAsync(()async{
  final b=capture.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final im=await b.toImage(pixelRatio:1);
  final bytes=await im.toByteData(format:ui.ImageByteFormat.png);
  File('render/h2-$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());im.dispose();
 });
}
void main(){
 for(final size in [const Size(380,650),const Size(320,568)]){
  testWidgets('H2 learned, novice and back disclosure ${size.width}x${size.height}',(t)async{
   t.view.devicePixelRatio=1;t.view.physicalSize=size;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
   final font=FontLoader('AstraCaptureFont')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
   final r=h2AstraText24Reviews['O2']!;
   await t.pumpWidget(RepaintBoundary(key:capture,child:MaterialApp(theme:ThemeData(fontFamily:'AstraCaptureFont'),home:H1AstraReviewScreen(review:r))));
   await t.pumpAndSettle();expect(t.takeException(),isNull);
   await tap(t,'h2-novice');expect(k('h2-novice-answer'),findsOneWidget);expect(k('h2-board-0-0'),findsNothing);await shot(t,'portrait-${size.width}-novice');
   await tap(t,'h2-novice-return');await tap(t,'h2-rep-help');
   final s=r.steps[0];final correct=s['answerId'] as String,wrong=(s['choiceIds'] as List).firstWhere((id)=>id!=correct) as String;
   await tap(t,'h2-choice-$wrong');expect(k('h2-board-0-0'),findsNothing);expect(k('h2-feedback'),findsOneWidget);
   await tap(t,'h2-choice-$correct');expect(k('h2-board-0-0'),findsOneWidget);await shot(t,'portrait-${size.width}-step');
   await tap(t,'h2-next');expect(k('h2-board-1-0'),findsNothing);
   await tap(t,'h2-prev');expect(k('h2-board-0-0'),findsNothing);
   await tap(t,'h2-prev');await tap(t,'h2-rep-return');await tap(t,'h2-learned');expect(k('h2-rep-attempt'),findsOneWidget);
   expect(k('h2-novice-answer'),findsNothing);expect(k('h2-board-0-0'),findsNothing);
   await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();
  });
 }
}
