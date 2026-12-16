import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'elementary_upper_kit.dart';

final plan = ElemConceptMarkdown.parseDocument(elemConceptSources['h1-fn']!)
    .map((source) => source.plan!)
    .singleWhere((plan) => plan.treeId.endsWith('-15'));

void main() {
  test(
    'optional intersection sequence preserves the main lesson and includes all boundary cases',
    () {
      expect(plan.steps, hasLength(5)); // Intro and four original steps.
      expect(plan.supplementAfter, 4);
      expect(plan.supplements, hasLength(4));
      final intro = plan.supplements.first.beats;
      final exampleIndex = intro.indexWhere(
        (beat) => beat.speech.contains('(9, 3)'),
      );
      expect(exampleIndex, greaterThanOrEqualTo(0));
      expect(
        intro.indexWhere((beat) => beat.prompt != null),
        greaterThan(exampleIndex),
      );
      final correct = <String>[];
      for (final step in plan.supplements) {
        final question = step.beats.map((beat) => beat.prompt).nonNulls.single;
        expect(question.choices, hasLength(5));
        expect(question.choices.where(question.accepts), [question.answer]);
        expect(question.reactions.keys.toSet(), question.choices.toSet());
        expect(question.hint, isNotEmpty);
        correct.add(question.answer);
      }
      expect(correct, [
        '(2, 0)만',
        '0 ≤ k < {1/4}',
        'k ≤ 1',
        'm ≤ 0 또는 m = {1/4}',
      ]);
    },
  );

  testWidgets(
    'students can open and exit the optional work without changing progression',
    (tester) async {
      await setLandscape(tester);
      await tester.pumpWidget(
        elemTestApp(
          ElemStepConceptView(
            title: plan.title,
            plan: plan,
            accumulateDialogue: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byKey(const ValueKey('elem-concept-supplement'));
      expect(button, findsNothing);
      final step = find.byKey(
        ValueKey('elem-step-chip-${plan.steps.length - 1}'),
      );
      await tester.ensureVisible(step);
      await tester.tap(step);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('elem-page-supplement')),
        findsOneWidget,
      );
      expect(find.byType(ElemRadical), findsWidgets);
      expect(find.byKey(const ValueKey('elem-radical-x')), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('elem-concept-main')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-page-supplement')), findsNothing);
      expect(button, findsOneWidget);
    },
  );

  testWidgets('the parameter boundary uses a stacked fraction', (tester) async {
    final prompt = plan.supplements.last.beats
        .map((beat) => beat.prompt)
        .nonNulls
        .single;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: elemMathText(prompt.answer))),
    );
    expect(find.byKey(const ValueKey('elem-frac-1-4')), findsOneWidget);
    expect(find.byType(ElemStackedFraction), findsOneWidget);
  });
}
