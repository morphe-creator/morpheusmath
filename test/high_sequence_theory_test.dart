import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_sequence_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  group('고등 수열 개념 dual', () {
    test('모든 SEQ·SIG 레벨 hasTheory + dual 페이지', () {
      for (final level in arithmeticSequenceSkillLevels) {
        final id = level.id;
        expect(HighSequenceTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighSequenceTheoryPages.pagesFor(id);
        expect(pages, isNotEmpty, reason: id);
        expect(
          pages.any((p) => DualPaneText.tryParse(p) != null),
          isTrue,
          reason: id,
        );
        expect(HighSequenceTheoryPages.headerTitle(id), isNotEmpty);
      }
    });

    test('등차·등비·시그마 핵심 키워드', () {
      final s01 = HighSequenceTheoryPages.pagesFor('SEQ-01').join('\n');
      expect(s01.contains('공차') || s01.contains('등차'), isTrue);

      final g16 = HighSequenceTheoryPages.pagesFor('SEQ-16').join('\n');
      expect(g16.contains('S') || g16.contains('합'), isTrue);

      final sig = HighSequenceTheoryPages.pagesFor('SIG-01').join('\n');
      expect(sig.contains('시그마') || sig.contains('Σ') || sig.contains('합'), isTrue);

      final k2 = HighSequenceTheoryPages.pagesFor('SIG-05').join('\n');
      expect(k2.contains('k²') || k2.contains('제곱'), isTrue);
    });

    test('시그마 개념 페이지의 합 기호는 범위를 생략하지 않는다', () {
      final sigmaPages = [
        for (var i = 1; i <= 24; i++)
          ...HighSequenceTheoryPages.pagesFor('SIG-${i.toString().padLeft(2, '0')}'),
      ].join('\n');

      expect(sigmaPages.contains('∑_1^'), isFalse);
      expect(sigmaPages.contains('∑('), isFalse);
    });
  });

  group('수열 문제 스모크', () {
    final gen = ArithmeticSequenceProblemGenerator();

    test('등차·등비·시그마 대표 레벨 생성', () {
      for (final id in [
        'SEQ-01',
        'SEQ-03',
        'SEQ-07',
        'SEQ-14',
        'SEQ-16',
        'SEQ-21',
        'SIG-01',
        'SIG-04',
        'SIG-05',
      ]) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });
  });
}
