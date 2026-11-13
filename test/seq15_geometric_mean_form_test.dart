import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart";

void main() {
  test("SEQ-15 explanations use a, ar, ar2 style", () {
    final ps = ArithmeticSequenceProblemGenerator().generate("SEQ-15", 30);
    expect(ps.length, 30);
    for (final p in ps) {
      final e = p.explanation;
      final hasForm = e.contains("a, ar, ar") ||
          e.contains("A, AR, AR") ||
          e.contains("【a, ar, ar²】") ||
          e.contains("【A, AR, AR²】");
      expect(hasForm, isTrue, reason: e);
      expect(e.contains("(ar)") || e.contains("(AR)"), isTrue, reason: e);
      // answer is positive integer
      expect(int.tryParse(p.answer), isNotNull);
      expect(int.parse(p.answer), greaterThan(0));
    }
  });
}
