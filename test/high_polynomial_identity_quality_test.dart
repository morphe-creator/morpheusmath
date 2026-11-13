import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

const _identityLevels = <String>[
  'H-POLY-06',
  'H-POLY-07',
  'H-POLY-23',
  'H-POLY-24',
];

void main() {
  test('곱셈공식 문제는 실효성 있는 4지선다와 충분한 변형을 제공한다', () {
    final generator = HighPolynomialProblemGenerator();

    for (final levelId in _identityLevels) {
      final problems = generator.generate(levelId, 80);
      expect(problems.length, 80, reason: levelId);

      final stems = <String>{};
      final answerPositions = <int, int>{};
      var longestCorrect = 0;
      var padded = 0;

      for (final problem in problems) {
        final options = _options(problem);
        expect(options.length, 4, reason: '$levelId\n${problem.question}');
        expect(options.toSet().length, 4,
            reason: '같은 보기: $levelId\n${problem.question}');
        if (options.any((option) =>
            option.contains('+ 0') || option.contains('0·('))) {
          padded++;
        }

        final answerPosition = int.parse(problem.answer);
        expect(answerPosition, inInclusiveRange(1, 4), reason: levelId);
        answerPositions.update(
          answerPosition,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
        final stem = problem.question.split('\n1.').first;
        stems.add(stem);

        final correct = options[answerPosition - 1];
        final lengths = options.map(_visualLength).toList();
        if (lengths[answerPosition - 1] >
            lengths
                .asMap()
                .entries
                .where((entry) => entry.key != answerPosition - 1)
                .map((entry) => entry.value)
                .reduce((a, b) => a > b ? a : b)) {
          longestCorrect++;
        }
        expect(correct.trim(), isNotEmpty, reason: levelId);
        expect(problem.explanation.trim(), isNotEmpty, reason: levelId);
      }

      // 80문항에서 한 문장만 반복되면 연습 효과가 없으므로 변형 수를 확인한다.
      expect(stems.length, greaterThanOrEqualTo(20), reason: '$levelId stems');
      // 정답 위치가 한두 칸에 고정되면 위치를 외워 풀 수 있으므로 네 칸을 모두 사용한다.
      expect(answerPositions.keys, containsAll(<int>[1, 2, 3, 4]),
          reason: '$levelId answers=$answerPositions');
      // 정답이 항상 가장 긴 보기인 문항은 없어야 한다.
      expect(longestCorrect, lessThan(60),
          reason: '$levelId longestCorrect=$longestCorrect/80');
      expect(padded, 0, reason: '$levelId padded=$padded/80');
    }
  });
}

List<String> _options(MathProblem problem) {
  return problem.question
      .split('\n')
      .where((line) => RegExp(r'^[1-4]\. ').hasMatch(line))
      .map((line) => line.substring(3).trim())
      .toList();
}

int _visualLength(String value) => value.replaceAll(' ', '').runes.length;
