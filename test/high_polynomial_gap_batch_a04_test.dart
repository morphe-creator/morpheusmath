import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a04.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

String stem(MathProblem p) => p.question.split('\n1.').first;
List<String> opts(MathProblem p) => p.question
    .split('\n')
    .where((line) => RegExp(r'^[1-4]\. ').hasMatch(line))
    .map((line) => line.substring(3))
    .toList();

List<int> expand(String option) {
  final match = RegExp(
    r'^(\d*)\((\d+)x([+-]\d+)y\)\((\d+)x²([+-]\d+)xy([+-]\d+)y²\)$',
  ).firstMatch(option.replaceAll(' ', '').replaceAll('−', '-'))!;
  final scale = int.tryParse(match[1]!) ?? 1;
  final linear = [int.parse(match[2]!), int.parse(match[3]!)];
  final quadratic = [
    int.parse(match[4]!),
    int.parse(match[5]!),
    int.parse(match[6]!),
  ];
  final result = List.filled(4, 0);
  for (var i = 0; i < linear.length; i++) {
    for (var j = 0; j < quadratic.length; j++) {
      result[i + j] += scale * linear[i] * quadratic[j];
    }
  }
  return result;
}

void main() {
  test(
    'every displayed option expands to a distinct expression and the key matches',
    () {
      const expected = [
        [8, 0, 0, -125],
        [27, 0, 0, 64],
        [54, 0, 0, -16],
      ];
      expect(mathGapA04Items.map((item) => item.id).toSet(), hasLength(3));
      for (var i = 0; i < expected.length; i++) {
        final p = mathGapA04Items[i].problem;
        final expanded = opts(p).map(expand).toList();
        expect(expanded.map((e) => e.join(',')).toSet(), hasLength(4));
        expect(expanded[int.parse(p.answer) - 1], expected[i]);
      }
    },
  );

  test(
    'real generators retain Lv11 counts, keyed answers and matching lesson',
    () async {
      final generator = MathProblemGenerator();
      const level = 'H-POLY-27';
      final sync = generator.generate(level, 13);
      final asyncSet = await generator.generateAsync(level, 13);
      expect(sync.map(stem).toSet(), hasLength(13));
      expect(asyncSet.map(stem), sync.map(stem));
      for (var i = 0; i < mathGapA04Items.length; i++) {
        final added = mathGapA04Items[i].problem;
        final correct = opts(added)[int.parse(added.answer) - 1];
        for (final set in [sync, asyncSet]) {
          final actual = set[2 + 5 * i];
          expect(stem(actual), stem(added));
          expect(opts(actual)[int.parse(actual.answer) - 1], correct);
        }
      }
      final theory = MathTheoryPagesCatalog.pagesFor(level).join('\n');
      expect(theory, contains('x³ + 8'));
      expect(theory, contains('64x³ + 8y³'));
      expect(theory, contains('(4x + 2y)(16x² − 8xy + 4y²)'));
    },
  );
}
