import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_export_policy.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  final gen = MiddleGeometryProblemGenerator(random: null);

  group('1단계 도형 kind 정합', () {
    test('내심 M-GEO-27~29 는 incenter', () {
      for (final id in ['M-GEO-27', 'M-GEO-28', 'M-GEO-29']) {
        final ps = gen.generate(id, 6);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.geometryExtras?.kind, GeometryDiagramKind.incenter, reason: id);
        }
      }
    });

    test('외심 M-GEO-22~25 는 circumcenterProof', () {
      for (final id in ['M-GEO-22', 'M-GEO-23', 'M-GEO-24', 'M-GEO-25']) {
        final ps = gen.generate(id, 4);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(
            p.geometryExtras?.kind,
            GeometryDiagramKind.circumcenterProof,
            reason: id,
          );
        }
      }
    });

    test('사각형 41~46 는 middleQuadrilateral', () {
      for (var n = 41; n <= 46; n++) {
        final id = 'M-GEO-${n.toString().padLeft(2, '0')}';
        final ps = gen.generate(id, 8);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(
            p.geometryExtras?.kind,
            GeometryDiagramKind.middleQuadrilateral,
            reason: '${id}: ${p.question.split('\n').first}',
          );
        }
      }
    });

    test('원 47~51 는 middleCircleProperty', () {
      for (var n = 47; n <= 51; n++) {
        final id = 'M-GEO-${n.toString().padLeft(2, '0')}';
        final ps = gen.generate(id, 8);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(
            p.geometryExtras?.kind,
            GeometryDiagramKind.middleCircleProperty,
            reason: id,
          );
          expect(p.geometryExtras!.labels, isNotEmpty, reason: id);
        }
      }
    });

    test('입체 52~56 는 middleSolid', () {
      for (var n = 52; n <= 56; n++) {
        final id = 'M-GEO-${n.toString().padLeft(2, '0')}';
        final ps = gen.generate(id, 8);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(
            p.geometryExtras?.kind,
            GeometryDiagramKind.middleSolid,
            reason: id,
          );
        }
      }
    });

    test('특수 사각형 라벨이 유형과 맞음', () {
      final ps = gen.generate('M-GEO-44', 20);
      final modes = ps.map((p) => p.geometryExtras!.labels.first).toSet();
      expect(
        modes.intersection({'rectangle', 'rhombus', 'square', 'trapezoid'}),
        isNotEmpty,
      );
    });
  });

  group('1단계 이론 페이지', () {
    test('도입 레벨 이론 존재·다이어그램 마커', () {
      for (final id in [
        'M-GEO-22',
        'M-GEO-27',
        'M-GEO-41',
        'M-GEO-47',
        'M-GEO-52',
      ]) {
        expect(MiddleGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        expect(pages.any((p) => p.startsWith('__DIAGRAM:')), isTrue, reason: id);
        expect(
          pages.first,
          contains('이미 배운'),
          reason: '$id should bridge previous',
        );
      }
    });
  });

  group('Word 정책', () {
    test('M-GEO-15 터치 레벨은 내보내기 비활성', () {
      const level = SkillLevelDefinition(
        id: 'M-GEO-15',
        tab: MathSkillTab.geometry,
        category: OperationCategory.rightTriangleCongruence,
        levelNumber: 5,
        titleKo: '삼각형5',
        titleEn: 'Tri 5',
        gradeBand: GradeBand.middle,
        sGradeSeconds: 8,
      );
      expect(supportsWordWorksheetExport(level), isFalse);
    });
  });
}
