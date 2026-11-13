import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';

void main() {
  test('중등 도형 개념 설명은 비격식 대화체로 표시된다', () {
    final formalEnding = RegExp(r'(습니다|ㅂ니다|입니다|합니다|됩니다|세요)');
    for (final level in middleGeometrySkillLevels) {
      final pages = MiddleGeometryTheoryPages.pagesFor(level.id);
      if (pages.isEmpty) continue;
      expect(
        formalEnding.hasMatch(pages.join('\n')),
        isFalse,
        reason: level.id,
      );
    }
  });
}
