import 'package:morpheusmath/core/services/lesson_letter_grade.dart';

/// 역사 연습 결과의 오답 수·등급·성취 별 계산.
class HistoryQuizGrading {
  HistoryQuizGrading._();

  static String gradeFromResult({required int correct, required int total}) =>
      LessonLetterGrade.fromScore(correct: correct, total: total);

  /// 문항 수를 알면 [gradeFromResult]와 같다. 모르면 오답 수만 본다.
  static String gradeFromWrongs(int wrongs, {int? total}) {
    if (total != null) {
      final clamped = wrongs.clamp(0, total);
      return LessonLetterGrade.fromScore(
        correct: total - clamped,
        total: total,
      );
    }
    if (wrongs <= 0) return 'S';
    if (wrongs == 1) return 'A';
    if (wrongs == 2) return 'B';
    if (wrongs == 3) return 'C';
    if (wrongs == 4) return 'D';
    return 'F';
  }

  static int starsFromWrongs(int wrongs) {
    if (wrongs <= 0) return 3;
    if (wrongs == 1) return 2;
    if (wrongs == 2) return 1;
    return 0;
  }
}
