import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart";

void main() {
  test("원리합계 SEQ-23: S등급 60초, 간격 20초, 근사값 제시", () {
    final level = arithmeticSequenceSkillLevels.firstWhere((e) => e.id == "SEQ-23");
    expect(level.titleKo, "원리합계");
    expect(level.sGradeSeconds, 60.0);
    expect(level.gradeStepSeconds, 20.0);

    final ps = ArithmeticSequenceProblemGenerator().generate("SEQ-23", 12);
    expect(ps.length, 12);
    var withHint = 0;
    for (final p in ps) {
      expect(p.question.contains("원리합계") || p.question.contains("복리"), isTrue);
      if (p.question.contains("근사") || p.question.contains("참고")) withHint++;
      expect(int.tryParse(p.answer), isNotNull, reason: p.answer);
    }
    expect(withHint, greaterThan(0));
  });

  test("원리합계2 SEQ-25: 물가 vs 저축 최소 연수", () {
    final level = arithmeticSequenceSkillLevels.firstWhere((e) => e.id == "SEQ-25");
    expect(level.titleKo, "원리합계2");
    expect(level.sGradeSeconds, 60.0);
    expect(level.gradeStepSeconds, 20.0);

    final ps = ArithmeticSequenceProblemGenerator().generate("SEQ-25", 16);
    expect(ps.length, 16);
    for (final p in ps) {
      expect(
        p.question.contains("물가") || p.question.contains("가격"),
        isTrue,
        reason: p.question,
      );
      expect(p.question.contains("근사"), isTrue, reason: "근사값 표 필요");
      final years = int.tryParse(p.answer);
      expect(years, isNotNull);
      expect(years!, greaterThan(0));
      expect(years, lessThanOrEqualTo(6));
      expect(p.explanation.contains("최소"), isTrue);
    }
  });

  test("원리합계 레벨 순서: SEQ-23 다음 SEQ-25", () {
    final ids = arithmeticSequenceSkillLevels.map((e) => e.id).toList();
    final i23 = ids.indexOf("SEQ-23");
    final i25 = ids.indexOf("SEQ-25");
    expect(i23, greaterThanOrEqualTo(0));
    expect(i25, i23 + 1);
  });
}
