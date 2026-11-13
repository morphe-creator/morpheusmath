import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

void main() {
  group('parseNumberLineDistanceCoords', () {
    test('parses A의 좌표 / B의 좌표 pattern', () {
      final r = parseNumberLineDistanceCoords(
        '수직선상에서 점 A의 좌표가 9이고 점 B의 좌표가 5일 때, 선분 AB의 길이는?',
        '',
      );
      expect(r, (9, 5));
    });

    test('parses 좌표 n인 점 A pattern', () {
      final r = parseNumberLineDistanceCoords(
        '수직선에서 좌표 -3인 점 A와 좌표 -7인 점 B 사이의 거리 AB는?',
        '',
      );
      expect(r, (-3, -7));
    });

    test('parses A(n), B(m) from explanation', () {
      final r = parseNumberLineDistanceCoords(
        '거리 문제는?',
        '수직선 위 두 점 A(2), B(-4) 사이 거리',
      );
      expect(r, (2, -4));
    });
  });

  group('enrichNumberLineDistanceProblem', () {
    test('attaches numberLineDistance geometryExtras', () {
      final p = MathProblem(
        question: '수직선 위에 점 A, B가 있다. A의 좌표는 1, B의 좌표는 9일 때, 두 점 A, B 사이의 거리는?\n1. 8\n2. 9\n3. 10\n4. 7',
        answer: '1',
        explanation: 'A(1), B(9) 거리 |9-1|=8',
      );
      final enriched = enrichNumberLineDistanceProblem(p);
      expect(enriched.geometryExtras, isNotNull);
      expect(
        enriched.geometryExtras!.kind,
        GeometryDiagramKind.numberLineDistance,
      );
      expect(enriched.geometryExtras!.labels, ['1', '9']);
    });
  });
}
