import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_sampler.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_short_answer.dart';

ElemProblem p(String prompt, String answer, [List<String>? choices]) =>
    ElemProblem(
      prompt: prompt,
      answer: answer,
      choices: choices,
      explanation: 'Review only.',
    );

void main() {
  test('selects verified scalar targets and keeps review explanation', () {
    final item = mathMockShortAnswer(
      p('2x = −6일 때 x의 값은?', '−3', ['-3', '-2', '3']),
    )!;
    expect(item.isChoice, isFalse);
    expect(item.signed, isTrue);
    expect(item.explanation, 'Review only.');
    expect(item.isCorrect('-3'), isTrue);
    expect(item.isCorrect('3'), isFalse);
    expect(mathMockShortAnswer(p('자리 수를 써 보세요.', '13')), isNotNull);
  });

  test(
    'rejects dependent, ambiguous, duplicate and nonnumeric alternatives',
    () {
      for (final item in [
        p('다음 중 x의 값으로 옳은 것은?', '2', ['2', '3']),
        p('ㄱ, ㄴ, ㄷ 중 옳은 문장의 개수는?', '2', ['1', '2']),
        p('위 값의 짝을 고르세요.', '2', ['2', '3']),
        p('x의 값은?', '2', ['2', '정의되지 않는다']),
        p('x의 값은?', '0.5', ['0.5', '{1/2}', '2']),
        p('x의 값은?', '2', ['1', '3']),
        p('결과는?', '2', ['1', '2']),
        p('x의 값은?', '1/0'),
        p('x의 값은?', '1 1/2'),
        p('x의 값은?', '1234/999'),
        p('x의 값은?', '√2', ['√2', '2']),
      ]) {
        expect(mathMockShortAnswer(item), isNull, reason: item.prompt);
      }
    },
  );

  test(
    'finite decimal grading uses exact values and accepts trailing zeros',
    () {
      final item = mathMockShortAnswer(p('차이는?', '-0.00001'))!;
      expect(item.isCorrect('-0.00001'), isTrue);
      expect(item.isCorrect('-0.000010'), isTrue);
      expect(item.isCorrect('0'), isFalse);
      expect(item.isCorrect('-1e-5'), isFalse);
      final tiny = mathMockShortAnswer(p('차이는?', '0.0000001'))!;
      expect(tiny.isCorrect('0.0000002'), isFalse);
      expect(tiny.isCorrect('.0000001'), isFalse);
    },
  );

  test('fraction uses two input boxes and preserves grade-level reduction', () {
    final item = mathMockShortAnswer(
      p('확률은?', '{3/4}', ['{3/4}', '1/2', '1/4']),
    )!;
    expect(item.isFraction, isTrue);
    expect(item.answer, '3/4');
    expect(
      ElemFractionPolicy.accepts(grade: 10, problem: item, input: '3/4'),
      isTrue,
    );
    expect(
      ElemFractionPolicy.accepts(grade: 10, problem: item, input: '6/8'),
      isFalse,
    );
    expect(
      ElemFractionPolicy.accepts(grade: 4, problem: item, input: '6/8'),
      isTrue,
    );
  });
  testWidgets(
    'native mock UI accepts keypad fractions and hides solutions until result',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final item = mathMockShortAnswer(
        p('계산한 값은?', '{-3/4}', ['{-3/4}', '1/2', '1/4']),
      )!;
      final stage = MathMockStage(
        id: 'mock/input',
        items: [item],
        secondsPerQuestion: 60,
      );
      final tree = ElemTree(
        id: '고-range-mock-10',
        title: '시험',
        cycle: ElemCycle.foundation,
        achievementCodes: const [],
        summary: '',
        screens: const [],
        stages: [stage],
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: ElemPracticeScreen(
              tree: tree,
              stageIndex: 0,
              enableSound: false,
              mockGrade: 10,
              questionCount: 1,
              onRunReward: (_) async =>
                  fail('mock must not grant ordinary rewards'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-choice-0')), findsNothing);
      expect(find.byKey(const ValueKey('elem-frac-box-num')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-frac-box-den')), findsOneWidget);
      for (final key in ['-', '3', 'slash', '4', 'ok']) {
        await tester.tap(find.byKey(ValueKey('elem-key-' + key)));
        await tester.pumpAndSettle();
      }
      expect(find.text('Review only.'), findsNothing);
      expect(find.byKey(const ValueKey('elem-feedback')), findsNothing);
      await tester.tap(find.text('결과 보기'));
      await tester.pumpAndSettle();
      expect(find.text('정답 1 / 1문항'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('math-range-mock-review-0')));
      await tester.pumpAndSettle();
      expect(find.text('Review only.'), findsOneWidget);
    },
  );
}
