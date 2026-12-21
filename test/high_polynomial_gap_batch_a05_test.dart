import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a05.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';

void main() {
  test(
    'original quartics equal factored products, including each marked root constant',
    () {
      final left = <int Function(int)>[
        (x) => (x * x + 2 * x) * (x * x + 2 * x + 9) + 14,
        (x) => (x * x - 4 * x + 1) * (x * x - 4 * x - 8) + 20,
        (x) => (x - 3) * (x - 1) * (x + 4) * (x + 6) + 33,
      ];
      const right = [(2, 2, 7), (-4, -4, -3), (3, -15, -7)];
      for (var i = 0; i < right.length; i++) {
        final (linear, a, b) = right[i];
        expect(a, lessThanOrEqualTo(b));
        for (final x in [-2, -1, 0, 1, 2]) {
          final t = x * x + linear * x;
          expect(left[i](x), (t + a) * (t + b));
        }
        expect(mathGapA05Items[i].problem.answer, '${i == 1 ? a : b}');
      }
    },
  );

  test(
    'only visible Lv13 receives A05 in both actual practice generators',
    () async {
      const id = 'H-POLY-10';
      final g = MathProblemGenerator();
      final sync = g.generate(id, 13);
      final asynchronous = await g.generateAsync(id, 13);
      expect(sync.map((p) => p.question).toSet(), hasLength(13));
      expect(asynchronous.map((p) => p.question), sync.map((p) => p.question));
      final match = mathGapA05Items.map((i) => i.problem.question).toSet();
      for (var i = 0; i < 3; i++) {
        expect(sync[i * 5 + 2].question, mathGapA05Items[i].problem.question);
      }
      expect(
        g.generate('H-POLY-28', 13).any((p) => match.contains(p.question)),
        isFalse,
      );
      expect(
        MathTheoryPagesCatalog.pagesFor(id).join('\n'),
        contains('반복되는 이차식을 한 문자로'),
      );
    },
  );
}
