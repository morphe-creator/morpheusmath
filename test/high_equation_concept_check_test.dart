import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  test('H-EQ-01~23 이론 마지막에 개념이해 4지선다가 있다', () {
    final answerPositions = <int>{};
    for (var n = 1; n <= 23; n++) {
      final id = 'H-EQ-${n.toString().padLeft(2, '0')}';
      final pages = HighEquationTheoryPages.pagesFor(id);
      final mcPages = pages
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .toList();
      expect(mcPages, isNotEmpty, reason: id);
      final mc = mcPages.last;
      expect(mc.badge, startsWith('개념이해'), reason: id);
      expect(mc.options.length, 4, reason: id);
      expect(mc.correctIndex, inInclusiveRange(0, 3), reason: id);
      expect(mc.splitView, isTrue, reason: id);
      expect(mc.explanation.trim(), isNotEmpty, reason: id);
      answerPositions.add(mc.correctIndex);
    }
    expect(answerPositions, containsAll(<int>[0, 1, 2, 3]));
  });
}
