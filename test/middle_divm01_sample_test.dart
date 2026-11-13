import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_problem_generator.dart';

void main() {
  test('M-DIVM-01 samples vertical MC', () {
    final g = MiddleDivisorProblemGenerator();
    final problems = g.generate('M-DIVM-01', 8);
    expect(problems.length, 8);
    for (var i = 0; i < problems.length; i++) {
      final p = problems[i];
      // ignore: avoid_print
      print('--- Q$i horiz=${p.horizontalLayout} ---');
      // ignore: avoid_print
      print(p.question);
      // ignore: avoid_print
      print('ANS: ${p.answer}');
      expect(p.horizontalLayout, isFalse, reason: 'Q$i should be vertical');
      expect(p.question.contains('\n'), isTrue, reason: 'Q$i needs newlines');
    }
  });
}
