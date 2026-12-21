import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';

int evaluate(List<int> coefficients, int x) => coefficients.reversed.fold(
  0,
  (value, coefficient) => value * x + coefficient,
);

int productCoefficient(List<int> a, List<int> b, int degree) {
  final full = List.filled(a.length + b.length - 1, 0);
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b.length; j++) {
      full[i + j] += a[i] * b[j];
    }
  }
  return full[degree];
}

void main() {
  test('9개 보강 문항의 답을 별도 계수 계산으로 확인한다', () {
    final answers = <int>[
      evaluate([-3, -1], 2),
      evaluate([-2, 3 - 1], 3),
      evaluate([4, -5], -1),
      (1 - (-5)) ~/ 2,
      (-4 - 2) ~/ 3,
      (-4 - 2) ~/ 2,
      productCoefficient([-3, 4, -1, 2], [5, -2, 3], 3),
      productCoefficient([3, -5, 2, 1], [-2, 4, -1, 2], 4),
      productCoefficient([-4, 1, 0, -2, 3], [-1, 5, 1], 3),
    ];
    expect(
      mathGapBatchItems.map((i) => i.problem.answer),
      answers.map((v) => v.toString()),
    );
    expect(mathGapBatchItems.map((i) => i.id).toSet(), hasLength(9));
    expect(mathGapBatchItems.map((i) => i.typeId).toSet(), hasLength(3));
    expect(
      mathGapBatchItems.every((i) => i.problem.explanation.isNotEmpty),
      isTrue,
    );
  });

  test('학습에서 쓰는 동기·비동기 생성기 모두 레벨별로 연결된다', () async {
    final generator = MathProblemGenerator();
    for (final level in ['H-POLY-02', 'H-POLY-04', 'H-POLY-05']) {
      final add = mathGapBatchItems.where((i) => i.levelId == level).toList();
      final sync = generator.generate(level, 13);
      final asynchronous = await generator.generateAsync(level, 13);
      expect(sync, hasLength(13));
      expect(asynchronous, hasLength(13));
      expect(sync.map((p) => p.question).toSet(), hasLength(13));
      for (var i = 0; i < add.length; i++) {
        expect(sync[2 + 5 * i].question, add[i].problem.question);
        expect(asynchronous[2 + 5 * i].question, add[i].problem.question);
      }
      final short = generator.generate(level, 2);
      expect(short.map((p) => p.question), sync.take(2).map((p) => p.question));
    }
    final untargeted = await generator.generateAsync('H-POLY-03', 13);
    final questions = mathGapBatchItems.map((i) => i.problem.question).toSet();
    expect(untargeted.any((p) => questions.contains(p.question)), isFalse);
  });
}
