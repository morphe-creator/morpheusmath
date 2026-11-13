import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator(random: null);

  group('합동 M-GEO-58~61 도형·문제 연동', () {
    test('M-GEO-58 합동조건 구분 — SSS/SAS/ASA 패턴·각·변 표기', () {
      final problems = gen.generate('M-GEO-58', 9);
      expect(problems, isNotEmpty);
      final patterns = problems
          .map((p) => p.geometryExtras!.labels.first)
          .toSet();
      expect(patterns, containsAll(['SSS', 'SAS', 'ASA']));
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.triangleCongruence);
        expect(p.geometryExtras!.markedSides, isNotEmpty);
        expect(p.question, contains('그림과 같이'));
      }
    });

    test('M-GEO-61 직각삼각형의 합동 — RHS·RHA 10유형 순환', () {
      final problems = gen.generate('M-GEO-61', 20);
      expect(problems.length, 20);
      final patterns = problems
          .map((p) => p.geometryExtras!.labels.first)
          .toSet();
      expect(patterns, containsAll(['RHS', 'RHA', 'AA']));
      for (final p in problems) {
        final extras = p.geometryExtras!;
        expect(extras.kind, GeometryDiagramKind.rightTriangleCongruence);
        expect(p.question, contains('그림과 같이'));
        expect(extras.markedAngles.first, '90°');

        final pattern = extras.labels.first;
        final notCongruent =
            p.question.contains('다릅') ||
            p.question.contains('아닙') ||
            p.question.contains('아니');
        if (pattern == 'RHS') {
          expect(extras.markedSides[1], isNotEmpty);
          expect(extras.markedSides[4], extras.markedSides[1]);
          if (!notCongruent) {
            expect(extras.markedSides[0], extras.markedSides[3]);
          } else {
            expect(extras.markedSides[0], isNot(equals(extras.markedSides[3])));
          }
        } else if (pattern == 'RHA') {
          expect(extras.markedSides[1], isNotEmpty);
          expect(extras.markedSides[4], extras.markedSides[1]);
          expect(extras.markedAngles[2], isNotEmpty);
          if (!notCongruent) {
            expect(extras.markedAngles[5], extras.markedAngles[2]);
          } else {
            expect(
              extras.markedAngles[5],
              isNot(equals(extras.markedAngles[2])),
            );
          }
        }
      }
    });

    test('M-GEO-15 빗변·밑변·높이 — ∠B=90° 변 터치', () {
      final problems = gen.generate('M-GEO-15', 18);
      expect(problems.length, 18);
      final answers = problems.map((p) => p.answer).toSet();
      expect(answers, containsAll(['7', '8', '9']));
      for (final p in problems) {
        expect(p.geometryExtras, isNull);
        expect(p.question, contains('터치'));
        expect(p.question, isNot(contains('각 A에 대한')));
        expect(p.question, isNot(contains('각 A를 기준')));
        expect(p.question, isNot(contains('각 A에서 보았을')));
        if (p.answer == '7') {
          expect(
            p.question,
            anyOf(contains('빗변'), contains('직각의 대변'), contains('맞은편')),
          );
        } else if (p.answer == '9') {
          expect(p.question, anyOf(contains('높이'), contains('수직')));
        } else {
          expect(p.answer, '8');
          expect(p.question, anyOf(contains('밑변'), contains('밑으로')));
        }
      }
    });

    test('M-GEO-60 합동이 아닌 경우 — 8유형 순환·도형 연동', () {
      final problems = gen.generate('M-GEO-60', 16);
      expect(problems.length, 16);
      final patterns = problems
          .map((p) => p.geometryExtras!.labels.first)
          .toSet();
      expect(patterns, containsAll(['AAA', 'SSA', 'AA', 'SAS', 'ASA']));
      for (final p in problems) {
        expect(p.geometryExtras!.kind, GeometryDiagramKind.triangleCongruence);
        expect(p.question, contains('그림과 같이'));
      }
    });
  });
}
