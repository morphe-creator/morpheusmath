/// 종합 유형·실전 시험 — 정답률(점수) 기반 S/A/B/C 등급.
class EnglishAccuracyGrading {
  EnglishAccuracyGrading._();

  /// 이 개수 미만이면 등급을 표시하지 않습니다.
  static const minProblemsForGrade = 10;

  /// S=100, A=90, B=80, C=70 (10점 간격, 정답률 % 기준).
  static String? gradeFromPercent(int percent, {required int totalCount}) {
    if (totalCount < minProblemsForGrade) return null;
    if (percent >= 100) return 'S';
    if (percent >= 90) return 'A';
    if (percent >= 80) return 'B';
    return 'C';
  }

  static bool showsGrade(int totalCount) => totalCount >= minProblemsForGrade;
}