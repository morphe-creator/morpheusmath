import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  test('H-EQ 생성 해설은 비격식 말투이며 임시 조건식이 남지 않는다', () {
    final generator = MathProblemGenerator();
    final forbidden = <String>[
      '입니다.',
      '합니다.',
      '됩니다.',
      '나옵니다.',
      '쉽습니다.',
      '있습니다.',
      '않습니다.',
      '풀이합니다.',
      'isAnd ?',
      's ? ',
      ' for ',
      'and=between',
    ];

    for (var n = 1; n <= 23; n++) {
      final id = 'H-EQ-${n.toString().padLeft(2, '0')}';
      final problems = generator.generate(id, 4);
      expect(problems.length, 4, reason: id);
      for (final problem in problems) {
        for (final phrase in forbidden) {
          expect(problem.explanation.contains(phrase), isFalse,
              reason: '$id: $phrase\n${problem.explanation}');
        }
      }
    }
  });
}
