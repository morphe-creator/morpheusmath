import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';

void main() {
  test('중등 도형 레거시 ID는 현행 ID로 연결된다', () {
    expect(resolveMiddleGeometryLevelId('M-GEO-16'), 'M-GEO-35');
    expect(resolveMiddleGeometryLevelId('M-GEO-17'), 'M-GEO-37');
    expect(resolveMiddleGeometryLevelId('M-GEO-33'), 'M-GEO-34');
    expect(resolveMiddleGeometryLevelId('M-GEO-35'), 'M-GEO-35');
  });

  test('레거시 ID도 문항·레벨·개념을 정상적으로 사용할 수 있다', () {
    final generator = MiddleGeometryProblemGenerator();
    for (final entry in const {
      'M-GEO-16': 'M-GEO-35',
      'M-GEO-17': 'M-GEO-37',
      'M-GEO-33': 'M-GEO-34',
    }.entries) {
      final problems = generator.generate(entry.key, 8);
      expect(problems, hasLength(8), reason: entry.key);
      expect(findSkillLevel(entry.key)?.id, entry.value);
      expect(
        MiddleGeometryTheoryPages.pagesFor(entry.key),
        MiddleGeometryTheoryPages.pagesFor(entry.value),
      );
    }
  });
}
