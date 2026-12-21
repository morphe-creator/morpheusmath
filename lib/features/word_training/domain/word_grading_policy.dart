import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';

/// 단어 테스트 등급 기준 — 수학 연산과 동일한 채점 공식, 시간 기준만 별도.
///
/// - **서술형(주관식)**: 문항당 S 8초, 등급 간격 2초 → A≤10, B≤12, C>12
/// - **객관식**: 문항당 S 1.5초, 등급 간격 1초 → A≤2.5, B≤3.5, C>3.5
class WordGradingPolicy {
  WordGradingPolicy._();

  static const _subjectiveEquivalentAnswers = <String, Set<String>>{
    'nevertheless': {'nonetheless'},
    'nonetheless': {'nevertheless'},
  };

  // ── 서술형(주관식) ──
  static const subjectiveSGradeSeconds = 8.0;
  static const subjectiveGradeStepSeconds = 2.0;

  // ── 객관식 ──
  static const multipleChoiceSGradeSeconds = 1.5;
  static const multipleChoiceGradeStepSeconds = 1.0;

  /// 기본값 = 서술형 (기존 API 호환)
  static const sGradeSeconds = subjectiveSGradeSeconds;
  static const gradeStepSeconds = subjectiveGradeStepSeconds;

  static double sGradeSecondsFor(WordTestFormat format) => switch (format) {
        WordTestFormat.subjective || WordTestFormat.speaking => subjectiveSGradeSeconds,
        WordTestFormat.multipleChoice => multipleChoiceSGradeSeconds,
      };

  static double gradeStepSecondsFor(WordTestFormat format) =>
      switch (format) {
        WordTestFormat.subjective || WordTestFormat.speaking => subjectiveGradeStepSeconds,
        WordTestFormat.multipleChoice => multipleChoiceGradeStepSeconds,
      };

  static double aGradeThresholdFor(WordTestFormat format) =>
      sGradeSecondsFor(format) + gradeStepSecondsFor(format);

  static double cGradeThresholdFor(WordTestFormat format) =>
      sGradeSecondsFor(format) + gradeStepSecondsFor(format) * 2;

  static double get aGradeThreshold =>
      aGradeThresholdFor(WordTestFormat.subjective);

  static double get cGradeThreshold =>
      cGradeThresholdFor(WordTestFormat.subjective);

  /// 뜻과 쓰임이 같은 것으로 검수된 단어만 주관식 대체 정답으로 허용한다.
  /// 객관식 보기 구성이나 일반 동의어 채점에는 적용하지 않는다.
  static Set<String> subjectiveAlternativesFor(String expected) {
    final normalized = expected.trim().toLowerCase();
    return _subjectiveEquivalentAnswers[normalized] ?? const <String>{};
  }
}
