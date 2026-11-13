/// 고등한국사 연습 결과의 오답 수·등급·성취 별 계산.
class HistoryQuizGrading {
  HistoryQuizGrading._();

  static String gradeFromWrongs(int wrongs) {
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
