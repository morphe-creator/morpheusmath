import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

void main() {
  test('i의 거듭제곱 합 보기는 0인 성분을 붙여 쓰지 않는다', () {
    final problems = MathProblemGenerator().generate('H-CPX-06', 40);
    expect(problems, isNotEmpty);

    final bad = <String>[];
    for (final problem in problems) {
      final choices = problem.question.split('\n').skip(1).map(
            (line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim(),
          );
      for (final choice in choices) {
        if (choice.contains('+0i') ||
            choice.contains('-0i') ||
            choice == '00i' ||
            RegExp(r'^-?\d{2}i$').hasMatch(choice)) {
          bad.add(choice);
        }
      }
    }
    expect(bad, isEmpty, reason: '잘못 이어 붙인 복소수 보기: $bad');
  });
}
