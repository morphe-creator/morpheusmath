/// 과학 연습 정답률 → S/A/B/C/D, 개념 예제 맞춘 수 → 별.
class ScienceAccuracyGrading {
  ScienceAccuracyGrading._();

  /// 100=S, 90=A, 80=B, 70=C, 그 아래 D.
  static String gradeFromPercent(int percent) {
    if (percent >= 100) return 'S';
    if (percent >= 90) return 'A';
    if (percent >= 80) return 'B';
    if (percent >= 70) return 'C';
    return 'D';
  }

  /// S·A=3, B=2, C=1, D=0.
  static int starsFromGrade(String grade) {
    return switch (grade) {
      'S' || 'A' => 3,
      'B' => 2,
      'C' => 1,
      _ => 0,
    };
  }

  static int starsFromPercent(int percent) =>
      starsFromGrade(gradeFromPercent(percent));

  /// 개념 암기 퀴즈: 맞춘 개수만큼 별. 칸은 3개.
  static int starsFromQuizCorrect(int correct) => correct.clamp(0, 3);
}
