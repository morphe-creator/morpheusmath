import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('순열 H-PE dual', () {
    test('01~16 hasTheory · dual · 연결 키워드', () {
      for (final level in highPermutationSkillLevels) {
        final id = level.id;
        expect(HighPermutationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighPermutationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        final j = pages.join('\n');
        expect(
          j.contains('연결') || j.contains('앞에서') || j.contains('지금'),
          isTrue,
          reason: id,
        );
        expect(j.contains('예제'), isTrue, reason: id);
      }
    });
  });

  group('조합 H-CB dual', () {
    test('01~13 hasTheory · dual · 연결 키워드', () {
      for (final level in highCombinationSkillLevels) {
        final id = level.id;
        expect(HighCombinationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighCombinationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        final j = pages.join('\n');
        expect(
          j.contains('연결') || j.contains('앞에서') || j.contains('지금') || j.contains('순열'),
          isTrue,
          reason: id,
        );
      }
    });
  });

  group('합·곱·확률 H-PR dual', () {
    test('01~11 hasTheory · dual', () {
      for (final level in highProbabilitySkillLevels) {
        final id = level.id;
        expect(
          HighCountingProbabilityTheoryPages.hasTheory(id),
          isTrue,
          reason: id,
        );
        final pages = HighCountingProbabilityTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(2), reason: id);
        for (final p in pages) {
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        expect(
          HighCountingProbabilityTheoryPages.headerTitle(id),
          isNot(equals('경우의 수·확률 — 개념 정리')),
          reason: id,
        );
      }
    });

    test('확률 기초 키워드 06~11', () {
      final p6 = HighCountingProbabilityTheoryPages.pagesFor('H-PR-06').join();
      expect(p6.contains('P(A)') || p6.contains('확률'), isTrue);
      expect(p6.contains('반례') || p6.contains('주의'), isTrue);
      expect(
        HighCountingProbabilityTheoryPages.pagesFor('H-PR-06').length,
        greaterThanOrEqualTo(4),
      );
      final p7 = HighCountingProbabilityTheoryPages.pagesFor('H-PR-07').join();
      expect(p7.contains('여사건') || p7.contains('1−'), isTrue);
      final p8 = HighCountingProbabilityTheoryPages.pagesFor('H-PR-08').join();
      expect(p8.contains('배반') || p8.contains('∪'), isTrue);
      final p9 = HighCountingProbabilityTheoryPages.pagesFor('H-PR-09').join();
      expect(p9.contains('조건부') || p9.contains('P(A|B)'), isTrue);
      final p10 = HighCountingProbabilityTheoryPages.pagesFor('H-PR-10').join();
      expect(p10.contains('독립') && p10.contains('종속'), isTrue);
      final p11 = HighCountingProbabilityTheoryPages.pagesFor('H-PR-11').join();
      expect(
        p11.contains('독립시행') || p11.contains('ₙC') || p11.contains('nCr'),
        isTrue,
      );
    });
  });

  group('문제 생성 스모크', () {
    test('H-PR 합·곱 · H-PE · H-CB', () {
      final countGen = HighCountingProblemGenerator();
      for (final id in ['H-PR-01', 'H-PR-03', 'H-PR-04']) {
        final ps = countGen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
      }
      final peGen = HighProbabilityProblemGenerator();
      for (final id in ['H-PE-01', 'H-PE-06', 'H-CB-01', 'H-CB-02', 'H-CB-05']) {
        final ps = peGen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
      }
    });
  });
}
