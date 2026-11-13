import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator();

  test('M-GEO-03 중점 문제는 A-M-B 중점 전용 도형을 사용한다', () {
    final problems = gen.generate('M-GEO-03', 120);
    final midpoint = problems.where((p) => p.question.contains('중점')).toList();

    expect(midpoint, isNotEmpty);
    for (final problem in midpoint) {
      expect(problem.geometryExtras, isNotNull);
      expect(problem.geometryExtras!.kind, GeometryDiagramKind.segmentDistance);
      expect(problem.geometryExtras!.labels, contains('midpoint'));
      expect(problem.geometryExtras!.labels, isNot(contains('twoSegments')));
    }
  });

  test('주어진 비로 나누는 숫자 문제는 A-M-B 비 도형을 사용한다', () {
    final problems = gen.generate('M-GEO-03', 160);
    final internalRatio = problems
        .where(
          (p) =>
              p.question.contains('AM : MB') &&
              p.geometryExtras?.labels.contains('ratioInternal') == true,
        )
        .toList();

    expect(internalRatio, isNotEmpty);
    for (final problem in internalRatio) {
      expect(problem.answerPrefix, isNull);
      expect(int.parse(problem.answer), greaterThan(0));
      expect(problem.explanation, contains('한 칸의 길이'));
      expect(problem.explanation, contains('AM+MB'));
    }
  });

  test('개념 페이지는 중점 전용 그림과 비 나누기 설명을 제공한다', () {
    final pages = MiddleGeometryTheoryPages.pagesFor('M-GEO-03');
    final text = pages.join('\n');

    expect(pages, contains('__DIAGRAM:mgeo_dist_midpoint__'));
    expect(text, contains('AM은 2칸, MB는 3칸'));
    expect(text, contains('좌표를 이용한 내분점 공식은 사용하지 않아'));
    expect(text, isNot(contains('__DIAGRAM:mgeo_dist_equal__')));
  });
}
