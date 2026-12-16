import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

final lessons = ElemConceptMarkdown.parseDocument(
  File('docs/math/공통수학1_01_다항식의연산_호롱이_개념정리_3차개정.txt').readAsStringSync(),
);
void main() {
  test('3 units; all choices and 7 multiplication diagram frames parse', () {
    expect(lessons, hasLength(3));
    final steps = lessons[1].plan!.steps;
    final figures = steps
        .expand((s) => s.beats)
        .map((b) => b.figure)
        .whereType<ElemTableFigure>()
        .toList();
    expect(figures, hasLength(7));
    expect(figures[2].rows[1], ['b', 'ba', '□', '□']);
    expect(figures[3].rows[2], ['c', 'ca', 'cb', 'c²']);
    var count = 0;
    for (final lesson in lessons) {
      for (final b in lesson.plan!.steps.expand((s) => s.beats)) {
        final p = b.prompt;
        if (p == null) continue;
        count++;
        expect(p.choices.where(p.accepts), [p.answer]);
        expect(p.reactions.keys.toSet(), p.choices.toSet());
      }
    }
    expect(count, 13);
  });

  testWidgets('square diagram changes from partial grid to all 9 cells', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1050, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final square = lessons[1].plan!.steps.firstWhere(
      (s) => s.title.startsWith('세 항의 제곱'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ElemStepConceptView(
          title: '세 항의 제곱',
          wrapChoices: true,
          accumulateDialogue: true,
          plan: ElemLessonPlan(
            unitId: 'h1-polynomial',
            treeId: '고1-다항식-02',
            title: '세 항의 제곱',
            steps: [square],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = find.byKey(const ValueKey('elem-chalkboard'));
    final empty = find.descendant(of: board, matching: find.text('□'));
    expect(board, findsOneWidget);
    expect(empty, findsWidgets);
    await tester.tap(find.byKey(const ValueKey('elem-step-choice-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(empty, findsNothing);
    expect(
      find.descendant(of: board, matching: find.text('cb')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
