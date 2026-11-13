import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/review_function_practice.dart';

/// H-FN-30은 Word 이식(2026-11-10) 뒤 새 은행(ReviewFunctionBank)이라
/// 옛 템플릿 검사(함수가 아닌 대응 등)는 review_function_*_test가 맡는다.
void main() {
  test('H-FN-30 종합은 여섯 유형을 고르게 섞고 보기 구조가 맞다', () {
    final typeIds = ReviewFunctionPractice.types.map((t) => t.id).toSet();
    for (var seed = 0; seed < 3; seed++) {
      final problems = HighFunctionProblemGenerator(
        random: Random(seed),
      ).generate('H-FN-30', 30);
      expect(problems, hasLength(30));
      expect(problems.map((p) => p.practiceTypeId).toSet(), typeIds);
      for (final problem in problems) {
        final options = RegExp(r'^\d+\. .+$', multiLine: true)
            .allMatches(problem.question)
            .map((match) => match.group(0)!)
            .toList();
        expect(options, hasLength(5), reason: problem.question);
        expect(problem.explanation, contains('③'));
      }
    }
  });

  test('H-FN-30 종합에는 옳은 것·옳지 않은 것을 고르는 문항이 모두 있다', () {
    final problems = [
      for (var seed = 0; seed < 6; seed++)
        ...HighFunctionProblemGenerator(
          random: Random(20261030 + seed),
        ).generate('H-FN-30', 30),
    ];
    final stems = {
      for (final problem in problems) problem.question.split('\n').first,
    };
    expect(stems.length, greaterThanOrEqualTo(9));
    expect(problems.any((p) => p.question.contains('옳지 않은')), isTrue);
    expect(problems.any((p) => p.question.contains('옳은')), isTrue);
  });
}