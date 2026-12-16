import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';

import 'elementary_upper_kit.dart';

List<Offset> _strokePoints(Finder surface) {
  final paint = find.descendant(of: surface, matching: find.byType(CustomPaint));
  final widget = paint.evaluate().single.widget as CustomPaint;
  final painter = widget.painter as ElemInkPainter;
  return [for (final s in painter.strokes) ...s.points];
}

int _strokeCount(Finder surface) {
  final paint = find.descendant(of: surface, matching: find.byType(CustomPaint));
  final widget = paint.evaluate().single.widget as CustomPaint;
  return (widget.painter as ElemInkPainter).strokes.length;
}

void main() {
  test('전체 지우기와 지우개 획은 되돌리기·다시하기로 복구된다', () {
    final ink = ElemInkController();
    ink.beginStroke(const Offset(1, 1));
    ink.appendPoint(const Offset(8, 8));
    ink.endStroke();
    expect(ink.strokeCount, 1);

    ink.setEraser(true);
    ink.beginStroke(const Offset(3, 3));
    ink.appendPoint(const Offset(4, 4));
    ink.endStroke();
    expect(ink.strokeCount, 2);
    expect(ink.strokes.last.eraser, isTrue);

    ink.undo();
    expect(ink.strokeCount, 1);
    expect(ink.strokes.single.eraser, isFalse);
    ink.redo();
    expect(ink.strokeCount, 2);

    ink.clear();
    expect(ink.strokes, isEmpty);
    ink.undo();
    expect(ink.strokeCount, 2);
    ink.redo();
    expect(ink.strokes, isEmpty);

    ink.reset();
    expect(ink.canUndo, isFalse);
    expect(ink.canRedo, isFalse);
  });

  testWidgets('그림과 연습장을 오가도 각 필기가 남고, 그림 위에 그릴 수 있다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(
      elemTestApp(
        const Scaffold(
          body: SizedBox(
            width: 480,
            height: 400,
            child: ElemFigurePanel(
              figure: ElemTenFrameFigure(first: 3),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final figureInk = find.byKey(const ValueKey('elem-figure-ink'));
    expect(figureInk, findsOneWidget);
    await tester.drag(figureInk, const Offset(70, 40));
    await tester.pump();
    expect(_strokeCount(figureInk), 1);
    final figurePts = _strokePoints(figureInk);

    await tester.tap(find.byKey(const ValueKey('elem-side-tab-pad')));
    await tester.pumpAndSettle();
    expect(figureInk, findsNothing);
    final pad = find.byKey(const ValueKey('elem-scratch-pad'));
    expect(pad, findsOneWidget);
    await tester.drag(pad, const Offset(50, 30));
    await tester.pump();
    expect(_strokeCount(pad), 1);
    final padPts = _strokePoints(pad);

    await tester.tap(find.byKey(const ValueKey('elem-side-tab-figure')));
    await tester.pumpAndSettle();
    expect(figureInk, findsOneWidget);
    expect(_strokeCount(figureInk), 1);
    expect(_strokePoints(figureInk), figurePts);

    await tester.tap(find.byKey(const ValueKey('elem-side-tab-pad')));
    await tester.pumpAndSettle();
    expect(_strokeCount(pad), 1);
    expect(_strokePoints(pad), padPts);

    await tester.tap(find.byKey(const ValueKey('elem-scratch-clear')));
    await tester.pump();
    expect(_strokeCount(pad), 0);
    await tester.tap(find.byKey(const ValueKey('elem-scratch-undo')));
    await tester.pump();
    expect(_strokeCount(pad), 1);
  });

  testWidgets('개념 설명은 필기를 켠 뒤에만 그려지고 Step을 다녀와도 남는다', (tester) async {
    await setLandscape(tester);
    final plan = ElemLessonPlan(
      unitId: 'u',
      treeId: 't',
      title: '필기',
      steps: [
        const ElemConceptStep(
          title: '첫째',
          beats: [ElemStepBeat(speech: '첫 설명을 보자.')],
        ),
        const ElemConceptStep(
          title: '둘째',
          beats: [ElemStepBeat(speech: '다음 설명이다.')],
        ),
      ],
    );
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '필기', plan: plan)));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('elem-ink-toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-concept-ink')), findsOneWidget);
    // 끄면 필기 층이 손동작을 받지 않는다.
    expect(_strokeCount(find.byKey(const ValueKey('elem-concept-ink'))), 0);

    await tester.tap(find.byKey(const ValueKey('elem-ink-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('필기 끄기'), findsOneWidget);
    await tester.drag(find.byKey(const ValueKey('elem-concept-ink')), const Offset(60, 40));
    await tester.pump();
    expect(_strokeCount(find.byKey(const ValueKey('elem-concept-ink'))), 1);
    final first = _strokePoints(find.byKey(const ValueKey('elem-concept-ink')));

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-1')));
    await tester.pumpAndSettle();
    expect(_strokeCount(find.byKey(const ValueKey('elem-concept-ink'))), 0);

    await tester.tap(find.byKey(const ValueKey('elem-step-chip-0')));
    await tester.pumpAndSettle();
    expect(_strokeCount(find.byKey(const ValueKey('elem-concept-ink'))), 1);
    expect(_strokePoints(find.byKey(const ValueKey('elem-concept-ink'))), first);
  });
}
