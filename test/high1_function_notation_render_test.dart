import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'elementary_upper_kit.dart';

void main() {
  final plans = ElemConceptMarkdown.parseDocument(
    elemConceptSources['h1-fn']!,
  ).map((source) => source.plan!).toList();
  for (final radical in [false, true]) {
    testWidgets(
      radical
          ? 'Renders a radical in the actual concept screen'
          : 'Renders stacked fractions in the actual concept screen',
      (t) async {
        final suffix = radical ? '-15' : '-10';
        final source = plans.singleWhere(
          (plan) => plan.treeId.endsWith(suffix),
        );
        final marker = radical ? '√{' : '{2x + 1/x − 1}';
        final beat = source.steps
            .expand((s) => s.beats)
            .firstWhere((b) => b.speech.contains(marker));
        await setLandscape(t);
        await t.pumpWidget(
          elemTestApp(
            ElemStepConceptView(
              title: source.title,
              plan: ElemLessonPlan(
                unitId: source.unitId,
                treeId: source.treeId,
                title: source.title,
                steps: [
                  ElemConceptStep(
                    title: source.title,
                    beats: [ElemStepBeat(speech: beat.speech)],
                  ),
                ],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        if (radical) {
          expect(find.byType(ElemRadical), findsWidgets);
          expect(
            find.descendant(
              of: find.byType(ElemRadical),
              matching: find.byType(CustomPaint),
            ),
            findsWidgets,
          );
        } else {
          expect(
            find.byKey(const ValueKey('elem-frac-2x + 1-x − 1')),
            findsWidgets,
          );
          final fraction = find.byType(ElemStackedFraction).first;
          final numerator = find.descendant(
            of: fraction,
            matching: find.text('2x + 1'),
          );
          final denominator = find.descendant(
            of: fraction,
            matching: find.text('x − 1'),
          );
          expect(
            t.getCenter(numerator).dy,
            lessThan(t.getCenter(denominator).dy),
          );
        }
        expect(t.takeException(), isNull);
      },
    );
  }
}
