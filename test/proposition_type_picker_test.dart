import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';

void main() {
  test('H-PROP-01~09는 유형 목록이 있고 H-PROP-10은 없다', () {
    for (var n = 1; n <= 9; n++) {
      final id = 'H-PROP-${n.toString().padLeft(2, '0')}';
      expect(
        quadraticProblemTypesFor(id).length,
        greaterThan(1),
        reason: id,
      );
    }
    expect(quadraticProblemTypesFor('H-PROP-10'), isEmpty);
    expect(quadraticProblemTypesFor('H-EQ-05').length, 6);
  });

  test('선택한 명제 유형만 출제된다', () {
    final g = MathProblemGenerator();
    for (final levelId in ['H-PROP-01', 'H-PROP-03', 'H-PROP-06', 'H-PROP-08']) {
      for (final type in quadraticProblemTypesFor(levelId)) {
        final problems = g.generate(levelId, 8, typeId: type.id);
        expect(problems, isNotEmpty, reason: '$levelId/${type.id}');
        expect(
          problems.every((p) => p.practiceTypeId == type.id),
          isTrue,
          reason: '$levelId/${type.id} practiceTypeId',
        );
        expect(
          problems.every(
            (p) => quadraticProblemTypeFor(levelId, p) == type.id,
          ),
          isTrue,
          reason: '$levelId/${type.id} classifier',
        );
      }
    }
  });

  test('선택한 H-EQ-05 유형만 출제된다', () {
    final g = MathProblemGenerator();
    for (final type in quadraticProblemTypesFor('H-EQ-05')) {
      final problems = g.generate('H-EQ-05', 12, typeId: type.id);
      expect(problems.length, 12, reason: type.id);
      expect(
        problems.every((p) => p.practiceTypeId == type.id),
        isTrue,
        reason: type.id,
      );
      expect(
        problems.every(
          (p) => quadraticProblemTypeFor('H-EQ-05', p) == type.id,
        ),
        isTrue,
        reason: '${type.id} classifier',
      );
    }
  });

  test('M-FN-46 유형 목록이 유지된다', () {
    expect(
      quadraticProblemTypesFor('M-FN-46').map((t) => t.id).toList(),
      ['point', 'axis', 'tangent', 'range', 'min'],
    );
  });
}