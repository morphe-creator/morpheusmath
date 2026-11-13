import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_normal_estimation_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_normal_estimation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const ids = <String>[
  'H-ND-01',
  'H-ND-02',
  'H-ND-03',
  'H-EST-01',
  'H-EST-02',
  'H-EST-03',
];

void main() {
  group('H-ND · H-EST 개념 정리 dual', () {
    test('6 IDs hasTheory · 5+ dual · 제목', () {
      for (final id in ids) {
        expect(HighNormalEstimationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighNormalEstimationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: id);
        expect(pages.length, 6, reason: id);
        for (final p in pages) {
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        final title = HighNormalEstimationTheoryPages.headerTitle(id);
        expect(title.trim(), isNotEmpty, reason: id);
        expect(title, isNot(equals('정규분포·추정 — 개념 정리')), reason: id);
      }
      expect(HighNormalEstimationTheoryPages.hasTheory('H-ND-04'), isFalse);
      expect(HighNormalEstimationTheoryPages.hasTheory('H-EST-04'), isFalse);
      expect(HighNormalEstimationTheoryPages.pagesFor('H-ND-04'), isEmpty);
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in ids) {
        final j = HighNormalEstimationTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('EST-01 은 전교·공장·학급 이야기로 모집단/표본', () {
      final j = HighNormalEstimationTheoryPages.pagesFor('H-EST-01').join('\n');
      expect(j.contains('모집단'), isTrue);
      expect(j.contains('표본'), isTrue);
      expect(
        j.contains('전교') || j.contains('공장') || j.contains('학급'),
        isTrue,
      );
      expect(j.contains('대화'), isTrue);
      expect(j.contains('반례') || j.contains('실수'), isTrue);
    });

    test('EST-02 는 n 이야기 먼저, 공식은 나중', () {
      final pages = HighNormalEstimationTheoryPages.pagesFor('H-EST-02');
      final first = pages.first;
      expect(first.contains('5') && first.contains('200'), isTrue);
      final j = pages.join('\n');
      expect(j.contains('σ/√n') || j.contains('√n'), isTrue);
      expect(j.contains('평균의 평균'), isTrue);
    });
  });

  group('H-ND · H-EST 생성기 스모크', () {
    test('ND-01 · ND-03 · EST-01 · EST-03 문제 생성', () {
      final gen = HighNormalEstimationProblemGenerator();
      for (final id in ['H-ND-01', 'H-ND-03', 'H-EST-01', 'H-EST-03']) {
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

    test('EST-01 문항에 전교 또는 공장 또는 학급 이야기', () {
      final gen = HighNormalEstimationProblemGenerator();
      final ps = gen.generate('H-EST-01', 6);
      final all = ps.map((p) => p.question).join('\n');
      expect(
        all.contains('전교') || all.contains('공장') || all.contains('학급'),
        isTrue,
      );
      expect(all.contains('모집단') || all.contains('표본'), isTrue);
    });
  });

  group('기존 H-PD-01', () {
    test('확률변수 생성기가 여전히 문제를 만든다', () {
      final gen = HighDistributionProblemGenerator();
      final ps = gen.generate('H-PD-01', 4);
      expect(ps, isNotEmpty);
      expect(ps.length, greaterThanOrEqualTo(3));
      for (final p in ps) {
        expect(p.answer.trim(), isNotEmpty);
        expect(p.question.contains('^'), isFalse);
      }
    });
  });
}
