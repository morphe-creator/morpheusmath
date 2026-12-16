/// 학습소 학년 번호 → 짧은 이름 · 학교급(밴드) 한곳 모음.
///
/// 학년 번호: 초1~초6 → 1~6, 중1~중3 → 7~9, 고1~고3 → 10~12
/// (`GradeRewardPolicy.contentGradeOfId`와 같은 규칙).
/// 화면 · 미션함 · 숙제 · 대결 라벨은 모두 이 함수를 쓴다(고1이 「중4」로 보이지 않게).
library;

/// 학습소 학교급.
enum ElemLabBand {
  elementary('초등', 'elem'),
  middle('중등', 'mid'),
  high('고등', 'high');

  const ElemLabBand(this.labelKo, this.keyPart);

  final String labelKo;

  /// 저장 키 · 위젯 키에 쓰는 짧은 영문.
  final String keyPart;

  static ElemLabBand of(int grade) => grade >= 10
      ? ElemLabBand.high
      : grade >= 7
          ? ElemLabBand.middle
          : ElemLabBand.elementary;

  /// 이 학교급의 학년 번호 범위.
  List<int> get grades => switch (this) {
        ElemLabBand.elementary => const [1, 2, 3, 4, 5, 6],
        ElemLabBand.middle => const [7, 8, 9],
        ElemLabBand.high => const [10, 11, 12],
      };
}

/// 그 학교급 안에서의 학년(초5 → 5, 중2 → 2, 고1 → 1).
int elemGradeInBand(int grade) => switch (ElemLabBand.of(grade)) {
      ElemLabBand.elementary => grade,
      ElemLabBand.middle => grade - 6,
      ElemLabBand.high => grade - 9,
    };

/// '초3', '중2', '고1' 같은 짧은 학년 이름.
String elemGradeLabel(int grade) => switch (ElemLabBand.of(grade)) {
      ElemLabBand.elementary => '초$grade',
      ElemLabBand.middle => '중${grade - 6}',
      ElemLabBand.high => '고${grade - 9}',
    };

/// 중등 이상(중1~고3)인지. 문제 틀 · 5지선다 · 음수 보기 같은 「위 학년」 동작에 쓴다.
bool elemIsUpperGrade(int grade) => grade >= 7;
