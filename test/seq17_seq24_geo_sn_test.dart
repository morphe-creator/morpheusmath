import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart";

void main() {
  test("SEQ-17 mentions k structure in explanations", () {
    final ps = ArithmeticSequenceProblemGenerator().generate("SEQ-17", 15);
    expect(ps.length, 15);
    for (final p in ps) {
      final e = p.explanation;
      final ok = e.contains("k") || e.contains("a₁/(r") || e.contains("k(r");
      expect(ok, isTrue, reason: e);
      expect(int.tryParse(p.answer), isNotNull);
    }
  });

  test("SEQ-24 ar^n - b problems", () {
    final ps = ArithmeticSequenceProblemGenerator().generate("SEQ-24", 24);
    expect(ps.length, 24);
    for (final p in ps) {
      expect(p.question.contains("S"), isTrue, reason: p.question);
      expect(p.explanation.contains("a") || p.explanation.contains("C"), isTrue);
      // a != b structure called out when explaining
      final e = p.explanation;
      final mentions =
          e.contains("a≠b") || e.contains("C") || e.contains("상수") || e.contains("a=");
      expect(mentions, isTrue, reason: e);
      expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
    }
  });

  test("SEQ-24 level exists after SEQ-17 in skill list", () {
    final ids = arithmeticSequenceSkillLevels.map((e) => e.id).toList();
    final i17 = ids.indexOf("SEQ-17");
    final i24 = ids.indexOf("SEQ-24");
    expect(i17, greaterThanOrEqualTo(0));
    expect(i24, greaterThan(i17));
    expect(ids.indexOf("SEQ-20"), greaterThan(i24));
  });
}
