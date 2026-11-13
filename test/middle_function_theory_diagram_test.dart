import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';

void main() {
  group('중등 함수 개념 · 그래프 마커', () {
    test('좌표·일차·이차 핵심 레벨에 그래프 페이지가 있다', () {
      for (final id in [
        'M-FN-01',
        'M-FN-02',
        'M-FN-29',
        'M-FN-30',
        'M-FN-03',
        'M-FN-04',
        'M-FN-06',
        'M-FN-07',
        'M-FN-13',
        'M-FN-16',
        'M-FN-17',
        'M-FN-18',
        'M-FN-21',
        'M-FN-22',
        'M-FN-23',
        'M-FN-27',
        'M-FN-32',
      ]) {
        expect(MiddleFunctionTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleFunctionTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        expect(
          pages.any((p) => p.startsWith('__DIAGRAM:mfn_')),
          isTrue,
          reason: '$id should interleave coordinate graphs',
        );
      }
    });

    test('mfn 마커 종류가 개념과 맞다', () {
      final p01 = MiddleFunctionTheoryPages.pagesFor('M-FN-01');
      expect(p01, contains('__DIAGRAM:mfn_axes__'));
      expect(p01, contains('__DIAGRAM:mfn_quadrants__'));

      final p03 = MiddleFunctionTheoryPages.pagesFor('M-FN-03');
      expect(p03, contains('__DIAGRAM:mfn_inverse__'));

      final p18 = MiddleFunctionTheoryPages.pagesFor('M-FN-18');
      expect(p18, contains('__DIAGRAM:mfn_parabola_vertex__'));

      final p22 = MiddleFunctionTheoryPages.pagesFor('M-FN-22');
      expect(p22, contains('__DIAGRAM:mfn_discriminant__'));
    });
  });

  group('중등 도형 개념 · 도형 마커 재연결', () {
    test('도입·핵심 레벨에 mgeo 다이어그램이 있다', () {
      for (final id in [
        'M-GEO-01',
        'M-GEO-03',
        'M-GEO-22',
        'M-GEO-27',
        'M-GEO-30',
        'M-GEO-41',
        'M-GEO-47',
        'M-GEO-52',
      ]) {
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        expect(
          pages.any((p) => p.startsWith('__DIAGRAM:mgeo_')),
          isTrue,
          reason: id,
        );
        expect(pages.length, greaterThanOrEqualTo(2), reason: id);
      }
    });
  });
}
