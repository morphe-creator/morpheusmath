import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const ids = <String>[
  'M-PR-01',
  'M-PR-02',
  'M-PR-03',
  'M-PR-04',
  'M-PR-05',
  'M-PR-06',
  'M-PR-07',
  'M-PR-08',
  'M-PR-09',
  'M-PR-10',
  'M-PR-11',
  'M-PR-12',
  'M-PR-13',
  'M-PR-14',
  'M-PR-15',
  'M-PR-16',
  'M-PR-17',
];

void main() {
  group('M-PR 개념 정리 dual', () {
    test('01~17 hasTheory · 4+ dual · 제목', () {
      for (final id in ids) {
        expect(MiddleProbabilityTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleProbabilityTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: '$id page count');
        var dual = 0;
        for (final p in pages) {
          expect(p.trim(), isNotEmpty, reason: id);
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          dual++;
        }
        expect(dual, greaterThanOrEqualTo(4), reason: '$id dual count');
        final title = MiddleProbabilityTheoryPages.headerTitle(id);
        expect(title, isNot(equals('경우의 수·확률 — 개념 정리')), reason: id);
      }
      expect(MiddleProbabilityTheoryPages.hasTheory('M-PR-18'), isFalse);
      expect(MiddleProbabilityTheoryPages.hasTheory('M-ST-01'), isFalse);
      expect(MiddleProbabilityTheoryPages.pagesFor('M-PR-18'), isEmpty);
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in ids) {
        final j = MiddleProbabilityTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('01≠03≠04 핵심이 겹치지 않음', () {
      final p01 = MiddleProbabilityTheoryPages.pagesFor('M-PR-01').join();
      final p03 = MiddleProbabilityTheoryPages.pagesFor('M-PR-03').join();
      final p04 = MiddleProbabilityTheoryPages.pagesFor('M-PR-04').join();
      expect(p01.contains('표'), isTrue);
      expect(p01.contains('칸'), isTrue);
      expect(p03.contains('또는'), isTrue);
      expect(p03.contains('더'), isTrue);
      expect(p03.contains('∪'), isFalse);
      expect(p03.contains('합집합'), isFalse);
      expect(p03.contains('교집합'), isFalse);
      expect(p03.contains('|A'), isFalse);
      expect(p04.contains('그리고'), isTrue);
      expect(p04.contains('곱'), isTrue);
      expect(p01, isNot(equals(p03)));
      expect(p03, isNot(equals(p04)));
      expect(p01, isNot(equals(p04)));
    });

    test('비격식 대화체 · 집합 기호 없음', () {
      expect(
        middleProbabilitySkillLevels.every((level) => level.conceptRevised),
        isTrue,
      );
      for (final id in ids) {
        final j = MiddleProbabilityTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('합니다'), isFalse, reason: id);
        expect(j.contains('입니다'), isFalse, reason: id);
        expect(j.contains('습니다'), isFalse, reason: id);
        expect(j.contains('∪'), isFalse, reason: id);
        expect(j.contains('합집합'), isFalse, reason: id);
        expect(j.contains('교집합'), isFalse, reason: id);
        expect(j.contains('|A'), isFalse, reason: id);
        expect(j.contains('예요') || j.contains('해요'), isTrue, reason: id);
      }
    });

    test('05≠06 줄 vs 팀', () {
      final p05 = MiddleProbabilityTheoryPages.pagesFor('M-PR-05').join();
      final p06 = MiddleProbabilityTheoryPages.pagesFor('M-PR-06').join();
      expect(p05.contains('줄'), isTrue);
      expect(p06.contains('팀'), isTrue);
      expect(p05, isNot(equals(p06)));
    });

    test('M-ST-01 회귀: 통계 페이지가 hasTheory', () {
      expect(MiddleStatisticsTheoryPages.hasTheory('M-ST-01'), isTrue);
      expect(MiddleStatisticsTheoryPages.pagesFor('M-ST-01'), isNotEmpty);
      expect(MiddleProbabilityTheoryPages.hasTheory('M-ST-01'), isFalse);
    });
  });

  group('M-PR 생성기 스모크', () {
    test('01 · 07 · 10 · 16 · 17 문제 생성', () {
      final gen = MiddleProbabilityProblemGenerator();
      for (final id in [
        'M-PR-01',
        'M-PR-07',
        'M-PR-10',
        'M-PR-16',
        'M-PR-17',
      ]) {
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
