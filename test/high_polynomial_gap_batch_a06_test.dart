import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a05.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a06.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';

void main() {
  test('first expand in x, then compare coefficients to find the unique k', () {
    const factors = [
      [0, -2, 4, 6],
      [-4, -2, 6, 8],
      [-8, -4, 2, 6],
    ];
    for (var i = 0; i < factors.length; i++) {
      var polynomial = <num>[1];
      for (final a in factors[i]) {
        final next = List<num>.filled(polynomial.length + 1, 0);
        for (var j = 0; j < polynomial.length; j++) {
          next[j] += a * polynomial[j];
          next[j + 1] += polynomial[j];
        }
        polynomial = next;
      }
      // A square with leading coefficient 1 can always take positive leading sign.
      // In (x² + b x + c)², cubic and quadratic coefficients fix b and c.
      final b = polynomial[3] / 2;
      final c = (polynomial[2] - b * b) / 2;
      expect(polynomial[1], 2 * b * c);
      final k = c * c - polynomial[0];
      expect(int.parse(mathGapA06Items[i].problem.answer), k);
    }
  });

  test(
    'same level serves six independent slots in real sync and async routes',
    () async {
      const id = 'H-POLY-10';
      final g = MathProblemGenerator();
      final sync = g.generate(id, 14);
      final asynchronous = await g.generateAsync(id, 14);
      expect(sync.map((p) => p.question).toSet(), hasLength(14));
      expect(asynchronous.map((p) => p.question), sync.map((p) => p.question));
      for (var i = 0; i < 3; i++) {
        expect(sync[i * 5 + 2].question, mathGapA05Items[i].problem.question);
        expect(sync[i * 5 + 3].question, mathGapA06Items[i].problem.question);
        expect(
          asynchronous[i * 5 + 3].answer,
          mathGapA06Items[i].problem.answer,
        );
      }
      final short = g.generate(id, 3);
      expect(short.map((p) => p.question), sync.take(3).map((p) => p.question));
      expect(
        MathTheoryPagesCatalog.pagesFor(id).join('\n'),
        contains('T의 계수는 k를 바꿔도 그대로야.'),
      );
    },
  );

  test('turning off A06 does not turn off A05', () {
    const id = 'H-POLY-10';
    final base = HighPolynomialProblemGenerator().generate(id, 3);
    final withA05 = List.generate(14, (i) => base[i % base.length]);
    expect(
      identical(mixMathGapA06(id, withA05, enabled: false), withA05),
      isTrue,
    );
    expect(
      identical(
        mixMathGapA06(
          id,
          withA05,
          disabledTypes: {'FACTOR-PERFECT-SQUARE-CONSTANT'},
        ),
        withA05,
      ),
      isTrue,
    );
    expect(withA05[2].question, mathGapA05Items.first.problem.question);
  });
}
