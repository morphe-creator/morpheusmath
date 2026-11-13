import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('표시 Lv12 은 M-FN-32 반비례', () {
    expect(middleFunctionDisplayLevel('M-FN-32'), 12);
    expect(
      middleLinearFunctionLevelIds[11],
      'M-FN-32',
    );
  });

  test('M-FN-32 고유 문항이 충분히 많다', () {
    final ps = gen.generate('M-FN-32', 40);
    expect(ps.length, 40);
    final qs = ps.map((p) => p.question).toSet();
    // 예전: 2문항 순환 → 고유 2개. 이제는 대부분 고유
    expect(qs.length, greaterThanOrEqualTo(30),
        reason: 'unique=${qs.length}');
  });

  test('M-FN-32 정답이 1~4 범위', () {
    final ps = gen.generate('M-FN-32', 30);
    for (final p in ps) {
      final a = int.tryParse(p.answer);
      expect(a, isNotNull);
      expect(a! >= 1 && a <= 4, isTrue, reason: p.question);
      expect(p.question.contains('\n1.'), isTrue);
    }
  });

  test('반비례 그래프 위의 점 보기에는 정답 좌표가 하나만 있다', () {
    final ps = gen.generate('M-FN-32', 200);
    final coordinatePattern = RegExp(
      r'^\d+\.\s*\((-?\d+),\s*(-?\d+)\)$',
      multiLine: true,
    );

    for (final p in ps.where((p) => p.question.contains('그래프 위에 있는 점은?'))) {
      final a = int.parse(RegExp(r'y=(-?\d+)/x').firstMatch(p.question)!.group(1)!);
      final points = coordinatePattern
          .allMatches(p.question)
          .map((m) => (
                int.parse(m.group(1)!),
                int.parse(m.group(2)!),
              ))
          .toList();

      final valid = points.where((point) => point.$1 * point.$2 == a).toList();
      expect(valid.length, 1, reason: p.question);
      expect(points[int.parse(p.answer) - 1], valid.single,
          reason: p.question);
    }
  });

  test('M-FN-31 도 2문항 고정이 아님', () {
    final ps = gen.generate('M-FN-31', 20);
    final qs = ps.map((p) => p.question).toSet();
    expect(qs.length, greaterThan(2));
  });
}
