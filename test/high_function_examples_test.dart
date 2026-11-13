import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  test('H-FN-23~30 유형별 예제가 연산 유형과 1:1로 끝에 붙는다', () {
    for (final entry in HighFunctionTheoryPages.exampleTypes.entries) {
      final pages = HighFunctionTheoryPages.pagesFor(entry.key);
      final headerIndex = pages.indexWhere((raw) => raw.contains('【유형별 예제】'));
      expect(headerIndex, greaterThanOrEqualTo(0), reason: entry.key);

      final examples = [
        for (final raw in pages.skip(headerIndex + 1))
          if (TheoryMcPage.tryParse(raw)?.badge.startsWith('유형별 예제 · ') ??
              false)
            TheoryMcPage.tryParse(raw)!,
      ];
      expect(
        examples
            .map((page) => page.badge.substring('유형별 예제 · '.length))
            .toList(),
        entry.value,
        reason: entry.key,
      );

      expect(
        examples.map((page) => page.stem).toSet(),
        hasLength(examples.length),
      );
      var longestCorrect = 0;
      for (final page in examples) {
        expect(page.options, hasLength(5), reason: page.badge);
        expect(page.options.toSet(), hasLength(5), reason: page.badge);
        expect(page.correctIndex, inInclusiveRange(0, 4), reason: page.badge);
        final lengths = [
          for (final option in page.options)
            option.replaceAll(' ', '').runes.length,
        ];
        final maxLength = lengths.reduce((a, b) => a > b ? a : b);
        final correctLength = lengths[page.correctIndex];
        if (correctLength == maxLength &&
            lengths.where((n) => n == maxLength).length == 1) {
          longestCorrect++;
        }
        expect(page.explanation, contains('①'));
        expect(page.explanation, contains('②'));
        expect(page.explanation, contains('③'));
      }
      expect(
        longestCorrect / examples.length,
        lessThanOrEqualTo(0.4),
        reason: entry.key,
      );
    }
  });
}
