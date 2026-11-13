import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_distribution_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const ids = <String>[
  'H-PD-01',
  'H-PD-02',
  'H-PD-03',
  'H-PD-04',
  'H-PD-05',
  'H-PD-06',
  'H-PD-07',
  'H-PD-08',
];

void main() {
  group('H-PD 개념 정리 dual', () {
    test('01~08 hasTheory · 5+ dual · 제목', () {
      for (final id in ids) {
        expect(HighDistributionTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighDistributionTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: id);
        for (final p in pages) {
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        final title = HighDistributionTheoryPages.headerTitle(id);
        expect(title.trim(), isNotEmpty, reason: id);
        expect(title, isNot(equals('확률분포 — 개념 정리')), reason: id);
      }
      expect(HighDistributionTheoryPages.hasTheory('H-PD-09'), isFalse);
      expect(HighDistributionTheoryPages.pagesFor('H-PD-09'), isEmpty);
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in ids) {
        final j = HighDistributionTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('PD-01 은 PR-11 성공 횟수에서 이어짐', () {
      final j = HighDistributionTheoryPages.pagesFor('H-PD-01').join('\n');
      expect(j.contains('앞에서'), isTrue);
      expect(j.contains('성공') && j.contains('X'), isTrue);
      expect(j.contains('대화'), isTrue);
      expect(j.contains('반례') || j.contains('실수'), isTrue);
    });

    test('PD-06 은 독립시행 n, p 에서 이항으로', () {
      final j = HighDistributionTheoryPages.pagesFor('H-PD-06').join('\n');
      expect(j.contains('독립'), isTrue);
      expect(j.contains('B(') || j.contains('이항'), isTrue);
    });
  });

  group('H-PD 생성기 스모크', () {
    test('01 · 03 · 07 · 08 문제 생성', () {
      final gen = HighDistributionProblemGenerator();
      for (final id in ['H-PD-01', 'H-PD-03', 'H-PD-07', 'H-PD-08']) {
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

  group('기존 H-PR-11', () {
    test('독립시행 생성기가 여전히 문제를 만든다', () {
      final gen = HighCountingProblemGenerator();
      final ps = gen.generate('H-PR-11', 4);
      expect(ps, isNotEmpty);
      for (final p in ps) {
        expect(p.answer.trim(), isNotEmpty);
      }
    });

    test('앞이 적어도 한 번은 확률의 뜻에만 남는다', () {
      final gen = HighCountingProblemGenerator(random: Random(7));
      final meaning = gen.generate('H-PR-06', 40);
      final complement = gen.generate('H-PR-07', 40);
      final trials = gen.generate('H-PR-11', 40);
      expect(meaning.any((p) => p.question.contains('앞이 적어도 한 번')), isTrue);
      expect(meaning.any((p) => p.question.contains('두 번')), isTrue);
      expect(complement.any((p) => p.question.contains('앞이 적어도 한 번')), isFalse);
      expect(complement.any((p) => p.question.contains('여사건')), isTrue);
      expect(trials.any((p) => p.question.contains('앞이 적어도 한 번')), isFalse);
      expect(trials.any((p) => p.question.contains('모두 앞')), isTrue);
    });
  });
}
