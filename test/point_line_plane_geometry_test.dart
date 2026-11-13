import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator();

  group('새 기본도형 M-GEO-01~02 개념·도형 적합성', () {
    test('M-GEO-01은 성질·그림·기호·OX 네 유형을 반복한다', () {
      final problems = gen.generate('M-GEO-01', 32);
      expect(problems.length, 32);
      final types = <String>{};

      for (final p in problems) {
        expect(p.geometryExtras, isNotNull);
        expect(p.geometryExtras!.kind, GeometryDiagramKind.pointLinePlane);
        if (p.isOxQuiz) {
          types.add('ox');
          expect(['O', 'X'], contains(p.answer));
        } else if (p.question.startsWith('위 그림에서')) {
          types.add('diagram');
          expect([
            'point',
            'line',
            'plane',
          ], contains(p.geometryExtras!.labels.first));
        } else if (p.question.contains('기호와 읽는 방법')) {
          types.add('symbol');
        } else {
          types.add('property');
        }
      }

      expect(types, containsAll(['property', 'diagram', 'symbol', 'ox']));
    });

    test('M-GEO-02는 네 유형 안에서 선분·반직선·직선을 반복한다', () {
      final problems = gen.generate('M-GEO-02', 30);
      expect(problems.length, 30);
      final types = <String>{};
      final modes = <String>{};

      for (final p in problems) {
        expect(p.geometryExtras, isNotNull);
        expect(p.geometryExtras!.kind, GeometryDiagramKind.lineSegment);
        final labels = p.geometryExtras!.labels;
        if (labels.isNotEmpty &&
            ['segment', 'ray', 'line'].contains(labels.first)) {
          modes.add(labels.first);
        }

        if (p.question.startsWith('위 그림에서')) {
          types.add('diagram');
        } else if (p.question.contains('같은 도형')) {
          types.add('same');
        } else if (p.question.startsWith('반직선') && p.question.contains('시작점')) {
          types.add('rayStart');
        } else {
          types.add('property');
        }
      }

      expect(types, containsAll(['diagram', 'same', 'property', 'rayStart']));
      expect(modes, containsAll(['segment', 'ray', 'line']));
    });

    test('개념도 마커가 두 레벨에 맞게 분리된다', () {
      final elements = MiddleGeometryTheoryPages.pagesFor('M-GEO-01');
      final lineTypes = MiddleGeometryTheoryPages.pagesFor('M-GEO-02');

      expect(elements, contains('__DIAGRAM:mgeo_elements__'));
      expect(elements.join(), contains('점 A · 직선 l · 평면 P'));
      expect(lineTypes, contains('__DIAGRAM:mgeo_segment__'));
      expect(lineTypes, contains('__DIAGRAM:mgeo_ray__'));
      expect(lineTypes, contains('__DIAGRAM:mgeo_line__'));
      expect(lineTypes.join(), isNot(contains('선은 점이 이어진 것')));
    });
  });

  group('재번호화된 기본도형 연결', () {
    test('M-GEO-03 거리는 선분 거리 도형을 사용한다', () {
      final problems = gen.generate('M-GEO-03', 30);
      expect(problems.length, 30);
      for (final p in problems) {
        expect(p.geometryExtras, isNotNull);
        expect(p.geometryExtras!.kind, GeometryDiagramKind.segmentDistance);
      }
    });

    test('M-GEO-04~07이 비어 있지 않고 새 순서로 생성된다', () {
      for (final id in ['M-GEO-04', 'M-GEO-05', 'M-GEO-06', 'M-GEO-07']) {
        final problems = gen.generate(id, 12);
        expect(problems.length, 12, reason: id);
        expect(problems.every((p) => p.answer.trim().isNotEmpty), isTrue);
      }
    });
  });
}
