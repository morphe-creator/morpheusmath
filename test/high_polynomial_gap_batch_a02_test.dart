import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a02.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

int value(int x, int power) => power == 2 ? x * x : x * x * x;

void main() {
  test('each key matches direct evaluation on independent valid witnesses', () {
    const pairs = [(1, 7), (3, -2), (-6, 2), (-2, -3), (5, -2), (4, -3)];
    const conditions = [(8, 7), (5, -6), (-4, -12), (-5, 6), (3, -10), (1, 25)];
    expect(mathGapA02Items.map((i) => i.id).toSet(), hasLength(6));
    expect(mathGapA02Items.map((i) => i.typeId).toSet(), hasLength(2));
    for (var i = 0; i < pairs.length; i++) {
      final (x, y) = pairs[i];
      final (first, second) = conditions[i];
      expect(i == 1 ? x - y : x + y, first);
      expect(i == 5 ? x * x + y * y : x * y, second);
      final p = mathGapA02Items[i].problem;
      final options = p.question
          .split('\n')
          .skip(1)
          .map((line) => int.parse(line.substring(3).replaceAll('−', '-')))
          .toList();
      expect(options.toSet(), hasLength(4));
      final power = i < 3 ? 2 : 3;
      expect(
        options[int.parse(p.answer) - 1],
        value(x, power) + value(y, power),
      );
    }
  });

  test(
    'sync and async practice preserve counts and inject only targeted slots',
    () async {
      final generator = MathProblemGenerator();
      for (final level in ['H-POLY-06', 'H-POLY-07']) {
        final added = mathGapA02Items.where((i) => i.levelId == level).toList();
        final sync = generator.generate(level, 13);
        final asyncSet = await generator.generateAsync(level, 13);
        final short = generator.generate(level, 2);
        String stem(String question) => question.split('\n1.').first;
        String correctChoice(String question, String answer) {
          final options = question
              .split('\n')
              .where((line) => RegExp(r'^[1-4]\. ').hasMatch(line))
              .toList();
          return options[int.parse(answer) - 1].substring(3);
        }

        expect(sync.map((p) => stem(p.question)).toSet(), hasLength(13));
        expect(
          asyncSet.map((p) => stem(p.question)),
          sync.map((p) => stem(p.question)),
        );
        expect(
          short.map((p) => stem(p.question)),
          sync.take(2).map((p) => stem(p.question)),
        );
        for (var i = 0; i < added.length; i++) {
          final expected = added[i].problem;
          for (final set in [sync, asyncSet]) {
            final actual = set[2 + i * 5];
            expect(stem(actual.question), stem(expected.question));
            expect(
              correctChoice(actual.question, actual.answer),
              correctChoice(expected.question, expected.answer),
            );
          }
        }
      }
      final questions = mathGapA02Items.map((i) => i.problem.question).toSet();
      for (final level in [
        'H-POLY-08',
        'H-POLY-09',
        'H-POLY-23',
        'H-POLY-24',
      ]) {
        final generated = await generator.generateAsync(level, 13);
        expect(generated.any((p) => questions.contains(p.question)), isFalse);
      }
    },
  );

  test('batch, type and individual disable controls preserve the base', () {
    const level = 'H-POLY-06';
    final generator = MathProblemGenerator();
    final original = List.generate(
      13,
      (_) => generator.generate(level, 2).first,
    );
    expect(
      identical(mixMathGapA02(level, original, enabled: false), original),
      isTrue,
    );
    expect(
      identical(
        mixMathGapA02(
          level,
          original,
          disabledTypes: {'IDENTITY-SQUARE-VALUE'},
        ),
        original,
      ),
      isTrue,
    );
    final item = mathGapA02Items.first;
    final skipped = MathGapItem(
      id: item.id,
      levelId: item.levelId,
      typeId: item.typeId,
      difficulty: item.difficulty,
      problem: item.problem,
      enabled: false,
    );
    expect(
      identical(mixMathGapA02(level, original, items: [skipped]), original),
      isTrue,
    );
  });
}
