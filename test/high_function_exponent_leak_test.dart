import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 발문에 밑의 거듭제곱을 미리 적거나, 정답 보기에 `(=값)` 을 붙이면
/// 지수 계산을 하지 않고 답을 고를 수 있다.
void main() {
  String picked(MathProblem problem) {
    final n = int.parse(problem.answer.trim());
    final choices = RegExp(r'^\d+\.\s*(.+)$', multiLine: true)
        .allMatches(problem.question)
        .map((m) => m.group(1)!.trim())
        .toList();
    return choices[n - 1];
  }

  String? pickedWhere(String levelId, bool Function(String question) match) {
    final gen = HighFunctionProblemGenerator();
    for (final problem in gen.generate(levelId, 48)) {
      if (match(problem.question)) return picked(problem);
    }
    return null;
  }

  test('지수·로그 객관식은 밑 변환과 계산 결과를 발문에 미리 적지 않는다', () {
    final gen = HighFunctionProblemGenerator();
    final leak = RegExp(
      r'\(\s*\d+\s*=\s*\d+\s*[\^⁰¹²³⁴⁵⁶⁷⁸⁹ˣⁿ]'
      r'|\(\s*=\s*[−-]?\d'
      r'|5×0\.4771\s*='
      r'|−4\s*\+\s*0\.990',
    );
    for (var n = 31; n <= 46; n++) {
      final id = 'H-FN-${n.toString().padLeft(2, '0')}';
      final problems = gen.generate(id, 40);
      expect(problems, isNotEmpty, reason: id);
      for (final problem in problems) {
        expect(
          leak.hasMatch(problem.question),
          isFalse,
          reason: '$id\n${problem.question}',
        );
        expect(
          picked(problem).contains('(='),
          isFalse,
          reason: '$id ${picked(problem)}',
        );
      }
    }
  });

  test('밑을 맞춰야 하는 지수 문항은 맞춘 꼴만 정답으로 둔다', () {
    expect(
      pickedWhere('H-FN-32', (q) => q.contains('8 / 2³')),
      '2⁰',
    );
    expect(
      pickedWhere('H-FN-36', (q) => q.contains('4ˣ = 2⁶')),
      '3',
    );
    expect(
      pickedWhere('H-FN-36', (q) => q.contains('4ˣ = 8')),
      '3/2',
    );
    expect(
      pickedWhere('H-FN-36', (q) => q.contains('9ˣ = 3⁴')),
      '2',
    );
    expect(
      pickedWhere('H-FN-36', (q) => q.contains('8ˣ = 2ˣ⁺⁶')),
      '3',
    );
    expect(
      pickedWhere('H-FN-41', (q) => q.contains('2ˣ = 16')),
      'log_2 16',
    );
    expect(
      pickedWhere('H-FN-39', (q) => q.contains('3⁵ 의 자리수')),
      '3',
    );
    expect(
      pickedWhere('H-FN-39', (q) => q.contains('2¹⁰ 의 자리수')),
      '4',
    );
    expect(
      pickedWhere('H-FN-39', (q) => q.contains('(1/2)¹⁰')),
      '4번째',
    );
  });
}
