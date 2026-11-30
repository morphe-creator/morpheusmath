/// 역사·사회 학습소 결과 글자 등급.
///
/// 오답 0개는 S, 1개는 문항 수와 관계없이 A로 둔다.
/// 2개 이상이면 오답 수 기준과 정답률 기준 중 더 높은 등급을 준다.
/// 정답률 기준은 대략 90=A, 80=B, 70=C, 60=D 이다.
abstract final class LessonLetterGrade {
  static const _rank = ['F', 'D', 'C', 'B', 'A', 'S'];

  static String fromScore({required int correct, required int total}) {
    if (total <= 0) return 'F';
    final clamped = correct.clamp(0, total);
    final wrongs = total - clamped;
    if (wrongs <= 0) return 'S';
    if (wrongs == 1) return 'A';
    final percent = ((clamped * 100) / total).round();
    return _higher(_fromWrongs(wrongs), _fromPercent(percent));
  }

  static String _fromWrongs(int wrongs) {
    if (wrongs <= 0) return 'S';
    if (wrongs == 1) return 'A';
    if (wrongs == 2) return 'B';
    if (wrongs == 3) return 'C';
    if (wrongs == 4) return 'D';
    return 'F';
  }

  static String _fromPercent(int percent) {
    if (percent >= 100) return 'S';
    if (percent >= 90) return 'A';
    if (percent >= 80) return 'B';
    if (percent >= 70) return 'C';
    if (percent >= 60) return 'D';
    return 'F';
  }

  static String _higher(String a, String b) {
    return _rank.indexOf(a) >= _rank.indexOf(b) ? a : b;
  }
}
