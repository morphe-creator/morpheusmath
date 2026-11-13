import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_complex_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_matrix_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_levels.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('행렬 H-MAT 개념 dual', () {
    test('01~10 hasTheory + dual 다페이지', () {
      for (final level in highMatrixSkillLevels) {
        final id = level.id;
        expect(HighMatrixTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighMatrixTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(2), reason: id);
        expect(
          pages.any((p) => DualPaneText.tryParse(p) != null),
          isTrue,
          reason: id,
        );
        // dual 페이지 비율: 다이어그램 제외 전부 dual
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
      }
    });

    test('덧셈·곱셈 다이어그램 마커', () {
      expect(
        HighMatrixTheoryPages.pagesFor('H-MAT-02')
            .any((p) => p.contains('mat_add')),
        isTrue,
      );
      expect(
        HighMatrixTheoryPages.pagesFor('H-MAT-03')
            .any((p) => p.contains('mat_mul')),
        isTrue,
      );
    });

    test('헤더 제목', () {
      expect(HighMatrixTheoryPages.headerTitle('H-MAT-01'), contains('정의'));
      expect(HighMatrixTheoryPages.headerTitle('H-MAT-10'), contains('역행렬'));
    });

    test('정의·역행렬 시각 요점', () {
      final m1 = HighMatrixTheoryPages.pagesFor('H-MAT-01').join();
      expect(m1.contains('a₁₁') || m1.contains('위치'), isTrue);
      final m10 = HighMatrixTheoryPages.pagesFor('H-MAT-10').join();
      expect(m10.contains('ad−bc'), isTrue);
      expect(m10.contains('det'), isFalse);
    });
  });

  group('복소수 H-CPX 개념 dual + 트리 보충', () {
    test('기존·신규 레벨 모두 theory 다페이지', () {
      for (final level in highComplexSkillLevels) {
        final id = level.id;
        expect(HighComplexTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighComplexTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(2), reason: id);
        for (final p in pages) {
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
      }
    });

    test('신규 13·14·15 레벨 정의', () {
      final byId = {for (final l in highComplexSkillLevels) l.id: l};
      expect(byId['H-CPX-13']!.titleKo.contains('켤레'), isTrue);
      expect(byId['H-CPX-14']!.titleKo.contains('나눗셈'), isTrue);
      expect(
        byId['H-CPX-15']!.titleKo.contains('절댓값') ||
            byId['H-CPX-15']!.titleKo.contains('|z|'),
        isTrue,
      );
      // 표시 순서: 곱셈(04) 다음 켤레 → 나눗셈 → 절댓값
      expect(
        byId['H-CPX-13']!.levelNumber,
        lessThan(byId['H-CPX-14']!.levelNumber),
      );
      expect(
        byId['H-CPX-14']!.levelNumber,
        lessThan(byId['H-CPX-15']!.levelNumber),
      );
      expect(
        byId['H-CPX-04']!.levelNumber,
        lessThan(byId['H-CPX-13']!.levelNumber),
      );
    });

    test('트리 학습 줄기 (levelNumber 증가)', () {
      final sorted = [...highComplexSkillLevels]
        ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
      // 01 정의 → 02 덧뺄 → 03 방정식1 → 11 방정식2 → 04 곱 → 13 켤레 → 14 나눗 → 15 |z|
      expect(sorted.map((l) => l.id).take(8).toList(), [
        'H-CPX-01',
        'H-CPX-02',
        'H-CPX-03',
        'H-CPX-11',
        'H-CPX-04',
        'H-CPX-13',
        'H-CPX-14',
        'H-CPX-15',
      ]);
    });
  });

  group('문제 생성', () {
    final gen = MathProblemGenerator();

    test('H-MAT 전 레벨 생성·dual 해설', () {
      for (final level in highMatrixSkillLevels) {
        final id = level.id;
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(
            DualPaneText.tryParse(p.explanation),
            isNotNull,
            reason: '$id explanation dual',
          );
        }
      }
    });

    test('H-CPX 기존 + 신규 레벨 생성·dual 해설', () {
      for (final id in [
        'H-CPX-01',
        'H-CPX-02',
        'H-CPX-03',
        'H-CPX-04',
        'H-CPX-11',
        'H-CPX-13',
        'H-CPX-14',
        'H-CPX-15',
        'H-CPX-12',
        'H-CPX-05',
        'H-CPX-10',
      ]) {
        final ps = gen.generate(id, 4);
        expect(ps.length, greaterThanOrEqualTo(2), reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(
            DualPaneText.tryParse(p.explanation),
            isNotNull,
            reason: '$id explanation dual',
          );
        }
      }
    });
  });
}
