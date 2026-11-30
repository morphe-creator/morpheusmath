/// 초등 학습소 결과 등급(전 학년 공통, 맞힌 비율 기준).
///
/// - S: 다 맞히고 한 문제 평균 시간이 단계 기준(`ElemStage.seconds`) 이하
/// - A: 다 맞힘(시간은 넘김)
/// - B: 80~99%
/// - C: 60~79%
/// - D: 60% 미만
///
/// 통과 판정(`ElemPassPolicy`)·별·진도 기록과는 따로 계산해 화면에만 얹는다.
/// 같은 대단원에서 D가 누적 `ElemGradePolicy.lowerAlertCount`번 이상이면 아랫단계를 권한다.
library;

enum ElemGrade {
  s('S'),
  a('A'),
  b('B'),
  c('C'),
  d('D');

  const ElemGrade(this.label);

  final String label;
}

abstract final class ElemGradePolicy {
  /// 같은 대단원 D 누적이 이 횟수 이상이면 아랫단계(선수 단원)를 권한다.
  static const int lowerAlertCount = 2;

  static ElemGrade judge({
    required int correct,
    required int total,
    required double averageSeconds,
    required double limitSeconds,
  }) {
    if (total <= 0) return ElemGrade.d;
    if (correct >= total) {
      return averageSeconds <= limitSeconds ? ElemGrade.s : ElemGrade.a;
    }
    final percent = correct * 100 / total;
    if (percent >= 80) return ElemGrade.b;
    if (percent >= 60) return ElemGrade.c;
    return ElemGrade.d;
  }

  /// 이번 회가 D이고, 이번 것을 더한 누적 D가 기준 이상이면 아랫단계를 권한다.
  static bool suggestLower({required ElemGrade grade, required int dCountIncludingThis}) =>
      grade == ElemGrade.d && dCountIncludingThis >= lowerAlertCount;
}
