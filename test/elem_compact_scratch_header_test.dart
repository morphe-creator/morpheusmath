import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';

Finder _key(String key) => find.byKey(ValueKey(key));
int _strokes(Finder surface) {
  final paints = find.descendant(of:surface, matching: find.byType(CustomPaint));
  final painter = paints.evaluate().map((e)=>(e.widget as CustomPaint).painter).whereType<ElemInkPainter>().single;
  return painter.strokes.length;
}
void main() {
  for (final size in [const Size(915,412), const Size(844,390)]) {
    testWidgets('real course scratch header at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.devicePixelRatio=1;
      tester.view.physicalSize=size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final store=await ElemProgressStore.open();
      const stageId='고1-경우-02/compute';
      await store.saveRun(stageId, passed:true, correct:10, averageSeconds:1, grade:ElemGrade.a);
      final captureDir=Platform.environment['MOPHE_SCRATCH_CAPTURE'];
      if (captureDir!=null) {
        await tester.runAsync(() async {
          final regular=ByteData.sublistView(File('assets/fonts/worksheet/GothicA1-Regular.ttf').readAsBytesSync());
          final bold=ByteData.sublistView(File('assets/fonts/worksheet/GothicA1-Bold.ttf').readAsBytesSync());
          for(final family in ['MopheCapture','Roboto','Noto Sans KR']) {
            final font=FontLoader(family)..addFont(Future.value(regular))..addFont(Future.value(bold));
            await font.load();
          }
          final icons=FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(r'C:\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf').readAsBytesSync())));
          await icons.load();
        });
      }
      await tester.pumpWidget(RepaintBoundary(key:const ValueKey('scratch-capture'),child:ProviderScope(child:MaterialApp(debugShowCheckedModeBanner:false,theme:captureDir==null?null:ThemeData(fontFamily:'MopheCapture'),home:ElemCourseScreen(grade:10, store:store, enableSound:false, initialUnitId:'h1-counting', initialTreeId:'고1-경우-02')))));

      await tester.pumpAndSettle();
      final row=_key('elem-stage-$stageId');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row); await tester.pumpAndSettle();
      await tester.tap(_key('elem-basic-practice-$stageId')); await tester.pumpAndSettle();
      expect(find.byType(ElemPracticeScreen), findsOneWidget);
      expect(find.byType(ElemProblemPracticeBody), findsOneWidget);
      final surface=_key('elem-pad-ink');
      final title=find.text('연습장');
      final page=_key('elem-pad-page-label');
      expect(surface,findsOneWidget);
      expect(title,findsOneWidget);
      final sr=tester.getRect(surface), tr=tester.getRect(title), pr=tester.getRect(page);
      debugPrint('SCRATCH_LAYOUT ${size.width.toInt()}x${size.height.toInt()} paper=${sr.width.toStringAsFixed(1)}x${sr.height.toStringAsFixed(1)} titleY=${tr.center.dy.toStringAsFixed(1)} pageY=${pr.center.dy.toStringAsFixed(1)}');
      if(captureDir!=null) {
        await tester.runAsync(() async {
          final boundary=tester.renderObject<RenderRepaintBoundary>(_key('scratch-capture'));
          final image=await boundary.toImage(pixelRatio:2);
          final data=(await image.toByteData(format:ui.ImageByteFormat.png))!;
          final label=const bool.fromEnvironment('SCRATCH_BASELINE')?'before':'after';
          Directory(captureDir).createSync(recursive:true);
          File('$captureDir/${size.width.toInt()}x${size.height.toInt()}_$label.png').writeAsBytesSync(data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes)); image.dispose();
        });
      }
      if (const bool.fromEnvironment('SCRATCH_BASELINE')) return;
      expect((tr.center.dy-pr.center.dy).abs(), lessThan(5));
      expect(tr.right, lessThan(pr.left));
      expect(sr.top, greaterThan(pr.bottom));
      for (final k in ['elem-pad-prev','elem-pad-next','elem-pad-add','elem-scratch-pen','elem-scratch-eraser','elem-scratch-undo','elem-scratch-redo','elem-scratch-clear']) {
        final control=_key(k);
        expect(control,findsOneWidget);
        expect(tester.getRect(control).bottom, lessThanOrEqualTo(sr.top));
        expect(tester.getRect(control).right, lessThanOrEqualTo(sr.right+1));
      }
      await tester.drag(surface,const Offset(35,20)); await tester.pump();
      expect(_strokes(surface),1);
      await tester.tap(_key('elem-pad-add')); await tester.pumpAndSettle();
      expect(find.text('2 / 2쪽'),findsOneWidget); expect(_strokes(surface),0);
      await tester.drag(surface,const Offset(25,20)); await tester.pump(); expect(_strokes(surface),1);
      await tester.tap(_key('elem-scratch-eraser')); await tester.pump();
      await tester.drag(surface,const Offset(25,15)); await tester.pump(); expect(_strokes(surface),2);
      await tester.tap(_key('elem-scratch-undo')); await tester.pump(); expect(_strokes(surface),1);
      await tester.tap(_key('elem-scratch-redo')); await tester.pump(); expect(_strokes(surface),2);
      await tester.tap(_key('elem-scratch-clear')); await tester.pump(); expect(_strokes(surface),0);
      await tester.tap(_key('elem-pad-prev')); await tester.pumpAndSettle();
      expect(find.text('1 / 2쪽'),findsOneWidget); expect(_strokes(surface),1);
      await tester.tap(_key('elem-pad-next')); await tester.pumpAndSettle(); expect(_strokes(surface),0);
      final body=tester.widget<ElemProblemPracticeBody>(find.byType(ElemProblemPracticeBody));
      if (body.problem.isChoice && _key('elem-choice-0').evaluate().isNotEmpty) {
        final answerIndex=body.problem.choices!.indexOf(body.problem.answer);
        expect(answerIndex,greaterThanOrEqualTo(0));
        final choice=_key('elem-choice-$answerIndex');
        await tester.ensureVisible(choice);
        await tester.tap(choice); await tester.pump();
        // Sound is disabled in this actual entry route, so a correct answer auto-advances.
        await tester.pump(const Duration(milliseconds:950)); await tester.pumpAndSettle();
        expect(tester.widget<ElemProblemPracticeBody>(find.byType(ElemProblemPracticeBody)).padKey,'1');
        expect(find.text('1 / 1쪽'),findsOneWidget);
        expect(_strokes(surface),0);
      } else {
        expect(_key('elem-answer-box').evaluate().isNotEmpty || _key('elem-frac-box-num').evaluate().isNotEmpty || _key('elem-frac-box-den').evaluate().isNotEmpty,isTrue);
      }
      expect(tester.takeException(),isNull);
    });
  }
}

