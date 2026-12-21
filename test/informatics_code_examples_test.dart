import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_code_examples.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_code_example_card.dart';

InformaticsConcept _concept(String unit) => parseInformaticsConcept(
  File('docs/informatics_pilot/units/$unit.txt').readAsStringSync(),
  imageExists: (_) => true,
);

void main() {
  test('every code example follows exactly one authored Step', () {
    expect(informaticsCodeExamples, hasLength(10));
    expect(informaticsCodeExamples.map((e) => e.id).toSet(), hasLength(10));
    for (final e in informaticsCodeExamples) {
      final plan = _concept(e.unitId).lesson.plan!;
      expect(
        plan.steps.where((s) => s.title.trim() == e.afterStep),
        hasLength(1),
        reason: e.id,
      );
      expect(e.code.trim(), isNotEmpty);
      expect(e.output.trim(), isNotEmpty);
    }
  });

  test('INF-21 def hello(): choice keeps its own reaction without warnings', () {
    final concept = _concept('INF-21');
    expect(concept.warnings, isEmpty);
    final prompt = concept.lesson.plan!.steps
        .expand((s) => s.beats)
        .map((b) => b.prompt)
        .firstWhere((p) => p != null && p.question == '함수 hello를 실행하는 표현은?')!;
    expect(prompt.choices, contains('def hello():'));
    expect(prompt.reactions['def hello():'], contains('콜론 뒤에 들여쓴 본문'));
  });

  test('INF-18 Step 4 asks the list value and then the return value', () {
    final prompts = _concept('INF-18').lesson.plan!.steps
        .firstWhere((s) => s.title.trim() == '원소 추가')
        .beats
        .map((b) => b.prompt)
        .whereType<Object>()
        .toList();
    expect(prompts, hasLength(2));
  });

  test('concept reveal text is not repeated in the Step dialogue (11-30)', () {
    for (var n = 11; n <= 30; n++) {
      final unit = 'INF-$n';
      for (final step in _concept(unit).lesson.plan!.steps) {
        final talk = step.beats.map((b) => b.speech).join(' ');
        for (final beat in step.beats) {
          final reveal = beat.prompt?.reveal ?? '';
          if (reveal.isEmpty) continue;
          expect(talk.contains(reveal), isFalse, reason: '$unit ${step.title}');
        }
      }
    }
  });

  testWidgets('run result stays hidden until the learner asks', (tester) async {
    final example = informaticsCodeExamplesFor('INF-18').single;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: InformaticsCodeExampleCard(example: example)),
      ),
    );
    expect(find.byKey(const ValueKey('informatics-code-output')), findsNothing);
    expect(find.text(example.code), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('informatics-code-reveal')));
    await tester.pump();
    expect(find.byKey(const ValueKey('informatics-code-output')), findsOneWidget);
    expect(find.text('[1, 2, 3]\nNone'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('informatics-code-hide')));
    await tester.pump();
    expect(find.byKey(const ValueKey('informatics-code-output')), findsNothing);
  });
}
