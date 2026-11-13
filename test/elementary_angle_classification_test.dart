import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_generator.dart';

void main() {
  const common = [30, 45, 60, 90, 120, 135, 150];
  final pattern = RegExp(r'^(\d+)°');
  final generator = ElementaryCurriculumGapGenerator();

  for (final count in [1, 5, 8, 10, 20, 50, 180, 220]) {
    test(
      'angle set of $count has one recall and no repeated common angles',
      () {
        final problems = generator.generate('E-ANG-01', count);
        expect(problems.length, count);
        final recall = problems.where((p) => p.question == '직각은 몇 도인가요?');
        expect(recall.length, 1);
        expect(recall.single.answer, '90');
        final angles = <int>[];
        for (final problem in problems.where(
          (p) => pattern.hasMatch(p.question),
        )) {
          final angle = int.parse(
            pattern.firstMatch(problem.question)!.group(1)!,
          );
          angles.add(angle);
          expect(angle, inInclusiveRange(1, 179));
          expect(
            problem.answer,
            angle < 90
                ? '1'
                : angle == 90
                ? '2'
                : '3',
          );
        }
        expect(angles.length, count - 1);
        for (final angle in common) {
          expect(
            angles.where((a) => a == angle).length,
            count >= 8 ? 1 : lessThanOrEqualTo(1),
          );
        }
        if (count <= 180) expect(angles.toSet().length, angles.length);
        if (count == 180) {
          expect(angles.toSet(), {for (var i = 1; i <= 179; i++) i});
        }
        if (count == 20) {
          expect(angles.where((a) => !common.contains(a)).length, 12);
        }
      },
    );
  }
  test('empty requests stay empty', () {
    expect(generator.generate('E-ANG-01', 0), isEmpty);
    expect(generator.generate('E-ANG-01', -1), isEmpty);
  });
}
