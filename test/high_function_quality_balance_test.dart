import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';

void main() {
  test('H-FN-23~30 생성문항은 정답 최장 보기 편향이 40% 이하이다', () {
    for (var level = 23; level <= 30; level++) {
      var longestCorrect = 0;
      var checked = 0;

      for (var seed = 0; seed < 5; seed++) {
        final problems = HighFunctionProblemGenerator(
          random: Random(seed),
        ).generate('H-FN-${level.toString().padLeft(2, '0')}', 20);

        for (final problem in problems) {
          final options = RegExp(r'^\d+\. (.+)$', multiLine: true)
              .allMatches(problem.question)
              .map((match) => match.group(1)!.replaceAll(' ', ''))
              .toList();
          final answerIndex = int.parse(problem.answer) - 1;
          expect(answerIndex, inInclusiveRange(0, options.length - 1));
          expect(options.toSet(), hasLength(options.length));

          final longest = options.map((option) => option.runes.length).reduce(max);
          final answerLength = options[answerIndex].runes.length;
          if (answerLength == longest &&
              options.where((option) => option.runes.length == longest).length == 1) {
            longestCorrect++;
          }
          checked++;
        }
      }

      expect(checked, 100, reason: 'H-FN-$level');
      expect(
        longestCorrect / checked,
        lessThanOrEqualTo(0.4),
        reason: 'H-FN-$level: $longestCorrect/$checked',
      );
    }
  });
}
