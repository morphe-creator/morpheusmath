import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';

void main() {
  group('중등 도형 개념정리 커버리지·적합성', () {
    test('주요 줄기 레벨에 이론이 있다', () {
      final ids = <String>{
        ...middleTriangleLevelIds.where((id) {
          final n = int.parse(id.substring(6));
          // 터치 전용·빈 레벨 제외
          // 82·83: 개정 Word만 반영, 앱 이식 전(implemented: false)
          return n != 15 &&
              n != 11 &&
              n != 14 &&
              n != 16 &&
              n != 17 &&
              n != 82 &&
              n != 83;
        }),
        ...middleQuadrilateralLevelIds,
        ...middleCircleLevelIds,
        ...middleSolidLevelIds,
      };
      for (final id in ids) {
        expect(
          MiddleGeometryTheoryPages.hasTheory(id),
          isTrue,
          reason: id,
        );
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        // 01~06은 quiz_screen 쪽 이론
        if (pages.isEmpty) continue;
        expect(pages.length, greaterThanOrEqualTo(2), reason: id);
      }
    });

    test('연계 이론에 예제·풀이 포함', () {
      for (final id in [
        'M-GEO-58',
        'M-GEO-18',
        'M-GEO-22',
        'M-GEO-26',
        'M-GEO-27',
        'M-GEO-34',
        'M-GEO-37',
        'M-GEO-42',
        'M-GEO-47',
        'M-GEO-52',
      ]) {
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        final joined = pages.join('\n');
        expect(joined.contains('예제'), isTrue, reason: id);
        expect(
          joined.contains('풀이') || joined.contains('답'),
          isTrue,
          reason: id,
        );
      }
    });

    test('원주각 이론이 외심 연장임을 명시', () {
      final j = MiddleGeometryTheoryPages.pagesFor('M-GEO-26').join();
      expect(j.contains('외심'), isTrue);
      expect(j.contains('연장'), isTrue);
    });

    test('입체1 겉넓이 이론: 삼각·사각·원기둥 분리·정확한 명칭', () {
      final j = MiddleGeometryTheoryPages.pagesFor('M-GEO-52').join();
      expect(j.contains('삼각기둥'), isTrue);
      expect(j.contains('사각기둥'), isTrue);
      expect(j.contains('원기둥'), isTrue);
      expect(j.contains('2(ab') || j.contains('2(ab+bc+ca)'), isTrue);
      expect(j.contains('가로'), isTrue);
      expect(j.contains('삼각뿔') || j.contains('사각뿔'), isTrue);
      expect(j.contains('겉:'), isFalse);
    });
  });
}
