import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

int _dualCount(List<String> pages) {
  var n = 0;
  for (final p in pages) {
    if (p.startsWith('__DIAGRAM:')) continue;
    n++;
  }
  return n;
}

/// hasTheory 인 M-GEO 중 이번에 두껍게 한 단원.
/// 01·02는 새 기본 요소·선 종류 기본서 5+ dual 이라 별도 회귀 확인.
const thickenedIds = <String>[
  'M-GEO-03',
  'M-GEO-04',
  'M-GEO-05',
  'M-GEO-06',
  'M-GEO-07',
  'M-GEO-08',
  'M-GEO-09',
  'M-GEO-10',
  'M-GEO-11',
  'M-GEO-12',
  'M-GEO-15',
  'M-GEO-18',
  'M-GEO-19',
  'M-GEO-20',
  'M-GEO-21',
  'M-GEO-22',
  'M-GEO-23',
  'M-GEO-24',
  'M-GEO-25',
  'M-GEO-26',
  'M-GEO-27',
  'M-GEO-28',
  'M-GEO-29',
  'M-GEO-30',
  'M-GEO-31',
  'M-GEO-32',
  'M-GEO-34',
  'M-GEO-35',
  'M-GEO-67',
  'M-GEO-36',
  'M-GEO-37',
  'M-GEO-38',
  'M-GEO-39',
  'M-GEO-40',
  'M-GEO-41',
  'M-GEO-42',
  'M-GEO-43',
  'M-GEO-44',
  'M-GEO-45',
  'M-GEO-46',
  'M-GEO-47',
  'M-GEO-48',
  'M-GEO-49',
  'M-GEO-50',
  'M-GEO-51',
  'M-GEO-52',
  'M-GEO-53',
  'M-GEO-54',
  'M-GEO-55',
  'M-GEO-56',
  'M-GEO-57',
  'M-GEO-58',
  'M-GEO-59',
  'M-GEO-60',
  'M-GEO-61',
];

void main() {
  test('hasTheory 인 모든 M-GEO 는 5+ dual (얇은 단원 없음)', () {
    const claimed = {
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      15,
      18,
      19,
      20,
      21,
      22,
      23,
      24,
      25,
      26,
      27,
      28,
      29,
      30,
      31,
      32,
      34,
      35,
      36,
      67,
      37,
      38,
      39,
      40,
      41,
      42,
      43,
      44,
      45,
      46,
      47,
      48,
      49,
      50,
      51,
      52,
      53,
      54,
      55,
      56,
      57,
      58,
      59,
      60,
      61,
    };
    for (final n in claimed) {
      final id = 'M-GEO-${n.toString().padLeft(2, '0')}';
      expect(MiddleGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = MiddleGeometryTheoryPages.pagesFor(id);
      expect(pages, isNotEmpty, reason: id);
      final dual = _dualCount(pages);
      expect(dual, greaterThanOrEqualTo(5), reason: '$id dual=$dual');
      for (final p in pages) {
        if (p.startsWith('__DIAGRAM:')) continue;
        expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
      }
    }
  });

  test('M-GEO-01·02 회귀 5+ dual (분리된 기본서 유지)', () {
    expect(MiddleGeometryTheoryPages.hasTheory('M-GEO-01'), isTrue);
    for (final id in ['M-GEO-01', 'M-GEO-02']) {
      expect(MiddleGeometryTheoryPages.hasTheory(id), isTrue);
      final dual = _dualCount(MiddleGeometryTheoryPages.pagesFor(id));
      expect(dual, greaterThanOrEqualTo(5), reason: '$id dual=$dual');
    }
  });
  test('두껍게 한 단원 본문에 캐럿 ^ 없음', () {
    for (final id in thickenedIds) {
      final j = MiddleGeometryTheoryPages.pagesFor(id).join('\n');
      expect(j.contains('^'), isFalse, reason: id);
    }
  });
}
