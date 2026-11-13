import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_sequence_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('SEQ-26·27 개념 dual', () {
    test('SEQ-26·27 hasTheory · 5+ dual · 서로 다름', () {
      for (final id in ['SEQ-26', 'SEQ-27']) {
        expect(HighSequenceTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighSequenceTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: id);
        for (var i = 0; i < pages.length; i++) {
          expect(
            DualPaneText.tryParse(pages[i]),
            isNotNull,
            reason: '$id page $i',
          );
        }
        expect(HighSequenceTheoryPages.headerTitle(id), isNotEmpty);
      }
      expect(HighSequenceTheoryPages.headerTitle('SEQ-26'), contains('점화식'));
      expect(HighSequenceTheoryPages.headerTitle('SEQ-27'), contains('수학적 귀납법'));

      final a = HighSequenceTheoryPages.pagesFor('SEQ-26').join('\n');
      final b = HighSequenceTheoryPages.pagesFor('SEQ-27').join('\n');
      expect(a, isNot(equals(b)));
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in ['SEQ-26', 'SEQ-27']) {
        final j = HighSequenceTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('SEQ-25 회귀 — 페이지 유지', () {
      expect(HighSequenceTheoryPages.hasTheory('SEQ-25'), isTrue);
      final pages = HighSequenceTheoryPages.pagesFor('SEQ-25');
      expect(pages, isNotEmpty);
      expect(pages.any((p) => DualPaneText.tryParse(p) != null), isTrue);
    });

    test('SEQ-27 왜 외우지 않는가 — 도미노', () {
      final j = HighSequenceTheoryPages.pagesFor('SEQ-27').join('\n');
      expect(j.contains('도미노'), isTrue);
      expect(j.contains('외울') || j.contains('(i)(ii)'), isTrue);
    });
  });

  group('SEQ-26·27 생성기', () {
    test('점화식·귀납법 문제 생성', () {
      final gen = ArithmeticSequenceProblemGenerator();
      for (final id in ['SEQ-26', 'SEQ-27']) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });
  });
}
