import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const ids = <String>[
  'M-ST-01',
  'M-ST-02',
  'M-ST-03',
  'M-ST-04',
  'M-ST-05',
  'M-ST-06',
  'M-ST-07',
  'M-ST-08',
  'M-ST-09',
  'M-ST-10',
];

void main() {
  group('M-ST 개념 정리 dual', () {
    test('01~10 hasTheory · 5–6쪽 · 4+ dual · 제목', () {
      for (final id in ids) {
        expect(MiddleStatisticsTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleStatisticsTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: '$id page count');
        expect(pages.length, lessThanOrEqualTo(7), reason: '$id page count');
        var dual = 0;
        for (final p in pages) {
          expect(p.trim(), isNotEmpty, reason: id);
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          dual++;
        }
        expect(dual, greaterThanOrEqualTo(4), reason: '$id dual count');
        final title = MiddleStatisticsTheoryPages.headerTitle(id);
        final isMiddle3 = const {
          'M-ST-05',
          'M-ST-06',
          'M-ST-07',
          'M-ST-08',
          'M-ST-09',
          'M-ST-10',
        }.contains(id);
        if (isMiddle3) {
          expect(title.startsWith('중3 통계'), isTrue, reason: title);
        } else {
          expect(
            title.startsWith('중1 자료의 정리와 해석'),
            isTrue,
            reason: title,
          );
        }
        expect(title.contains('Lv'), isTrue, reason: title);
        expect(title, isNot(equals('자료와 통계 — 개념 정리')), reason: id);
      }
      expect(MiddleStatisticsTheoryPages.hasTheory('M-PR-01'), isFalse);
    });

    test('11·12 줄기와 잎·도수분포다각형', () {
      expect(MiddleStatisticsTheoryPages.hasTheory('M-ST-11'), isTrue);
      expect(MiddleStatisticsTheoryPages.hasTheory('M-ST-12'), isTrue);
      for (final id in ['M-ST-11', 'M-ST-12']) {
        final pages = MiddleStatisticsTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        expect(pages.join('\n').contains('^'), isFalse, reason: id);
        var dual = 0;
        for (final p in pages) {
          expect(p.trim(), isNotEmpty, reason: id);
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          dual++;
        }
        expect(dual, greaterThanOrEqualTo(3), reason: '$id dual count');
        final title = MiddleStatisticsTheoryPages.headerTitle(id);
        expect(title.contains('자료의 정리와 해석'), isTrue, reason: title);
        expect(title.startsWith('중1 '), isTrue, reason: title);
      }
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-11'),
        contains('__DIAGRAM:mstat_stem__'),
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-12'),
        contains('__DIAGRAM:mstat_polygon__'),
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-11').join(),
        contains('3 | 2 5 7'),
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor('M-ST-12').join(),
        contains('도수가 0인 점'),
      );
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in ids) {
        final j = MiddleStatisticsTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('중1 길은 변량·대푯값·계급값으로 이어진다', () {
      final p01 = MiddleStatisticsTheoryPages.pagesFor('M-ST-01').join();
      final p02 = MiddleStatisticsTheoryPages.pagesFor('M-ST-02').join();
      final p05 = MiddleStatisticsTheoryPages.pagesFor('M-ST-05').join();
      final p06 = MiddleStatisticsTheoryPages.pagesFor('M-ST-06').join();
      final p12 = MiddleStatisticsTheoryPages.pagesFor('M-ST-12').join();
      expect(p01.contains('변량'), isTrue);
      expect(p01.contains('대푯값'), isTrue);
      expect(p02.contains('계급값은 한가운데인 15'), isTrue);
      expect(p05.contains('대푯값'), isTrue);
      expect(p06.contains('대푯값'), isTrue);
      expect(p05.contains('대표값'), isFalse);
      expect(p06.contains('대표값'), isFalse);
      final p10 = MiddleStatisticsTheoryPages.pagesFor('M-ST-10').join();
      expect(p10.contains('대푯값'), isTrue);
      expect(p10.contains('대표값'), isFalse);
      expect(p12.contains('15, 25, 35, 45'), isTrue);
      expect(p12.contains('도수 0'), isTrue);
    });

    test('01≠02≠03 핵심이 겹치지 않음', () {
      final p01 = MiddleStatisticsTheoryPages.pagesFor('M-ST-01').join();
      final p02 = MiddleStatisticsTheoryPages.pagesFor('M-ST-02').join();
      final p03 = MiddleStatisticsTheoryPages.pagesFor('M-ST-03').join();
      expect(p01.contains('자료'), isTrue);
      expect(p01.contains('도수'), isTrue);
      expect(p02.contains('계급'), isTrue);
      expect(p03.contains('히스토그램'), isTrue);
      expect(p01, isNot(equals(p02)));
      expect(p02, isNot(equals(p03)));
    });

    test('05·07 모집단·표본 미리보기, 정규분포는 가르치지 않음', () {
      final p05 = MiddleStatisticsTheoryPages.pagesFor('M-ST-05').join();
      final p07 = MiddleStatisticsTheoryPages.pagesFor('M-ST-07').join();
      expect(p05.contains('모집단') || p05.contains('표본'), isTrue);
      expect(p07.contains('모집단') || p07.contains('표본'), isTrue);
      expect(p05.contains('정규분포'), isFalse);
      expect(p07.contains('정규분포'), isFalse);
    });

    test('다이어그램 마커', () {
      expect(
        MiddleStatisticsTheoryPages.pagesFor(
          'M-ST-01',
        ).any((p) => p.contains('__DIAGRAM:mstat_tally__')),
        isTrue,
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor(
          'M-ST-03',
        ).any((p) => p.contains('__DIAGRAM:mstat_hist__')),
        isTrue,
      );
      expect(
        MiddleStatisticsTheoryPages.pagesFor(
          'M-ST-10',
        ).any((p) => p.contains('__DIAGRAM:mstat_scatter__')),
        isTrue,
      );
    });
  });

  group('M-ST 생성기 스모크', () {
    test('01 · 05 · 08 · 10 문제 생성', () {
      final gen = MiddleStatisticsProblemGenerator();
      for (final id in ['M-ST-01', 'M-ST-05', 'M-ST-08', 'M-ST-10']) {
        final ps = gen.generate(id, 4);
        expect(ps, isNotEmpty, reason: id);
        expect(ps.length, greaterThanOrEqualTo(3), reason: id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(p.question.contains('^'), isFalse, reason: id);
          expect(p.explanation.contains('^'), isFalse, reason: id);
        }
      }
    });
  });
}
