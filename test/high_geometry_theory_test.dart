import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_general_angle_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('H-GEO dual 개념 통합', () {
    test('levels 전 레벨 hasTheory + 페이지', () {
      for (final level in highGeometrySkillLevels) {
        final id = level.id;
        expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighGeometryTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
      }
    });

    test('핵심 레벨 dual + 다이어그램', () {
      final p02 = HighGeometryTheoryPages.pagesFor('H-GEO-02');
      expect(p02.any((p) => DualPaneText.tryParse(p) != null), isTrue);
      expect(p02.any((p) => p.startsWith('__DIAGRAM:')), isTrue);

      final p28 = HighGeometryTheoryPages.pagesFor('H-GEO-28');
      expect(p28.any((p) => p.contains('internal_division')), isTrue);
      expect(p28.any((p) => p.contains('coord_lab')), isTrue);

      final p40 = HighGeometryTheoryPages.pagesFor('H-GEO-40');
      expect(p40.any((p) => p.contains('circle') || p.contains('coord_lab')), isTrue);
    });

    test('일반각 dual + ga 마커', () {
      for (final id in [
        'H-GEO-61',
        'H-GEO-62',
        'H-GEO-63',
        'H-GEO-64',
        'H-GEO-65',
      ]) {
        final pages = HighGeometryTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4), reason: id);
        expect(
          pages.any((p) => p.startsWith('__DIAGRAM:ga_')),
          isTrue,
          reason: id,
        );
        expect(
          pages.any((p) => DualPaneText.tryParse(p) != null),
          isTrue,
          reason: id,
        );
      }
    });

    test('HighGeneralAngle 위임 일치', () {
      final a = HighGeneralAngleTheoryPages.pagesFor('H-GEO-61');
      final b = HighGeometryTheoryPages.pagesFor('H-GEO-61');
      expect(a, equals(b));
    });
  });

  group('H-GEO 문제 스모크', () {
    final gen = MathProblemGenerator();

    test('부채꼴·내분·원·일반각 생성', () {
      // H-GEO-01 호도법은 JSON/특수 경로일 수 있어 생성기 스모크에서 제외
      for (final id in [
        'H-GEO-02',
        'H-GEO-28',
        'H-GEO-40',
        'H-GEO-61',
      ]) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });
  });
}
