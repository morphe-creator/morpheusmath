/// 퀴즈 해설 표시 정책 (헤더 「해설스킬」 버튼으로 순환).
enum ExplanationDisplayMode {
  /// 정답·오답 모두 해설 표시. 정답이어도 자동으로 넘기지 않음.
  all,

  /// 오답일 때만 해설. 정답은 짧게 표시 후 자동 다음 문제.
  wrongOnly,

  /// 해설 전부 생략. 정답은 자동 다음, 오답은 다음 버튼만.
  skipAll,
}

extension ExplanationDisplayModeX on ExplanationDisplayMode {
  String get shortLabel => switch (this) {
        ExplanationDisplayMode.all => '모두',
        ExplanationDisplayMode.wrongOnly => '오답만',
        ExplanationDisplayMode.skipAll => '모두스킵',
      };

  String get buttonLabel => '해설·$shortLabel';

  String get tooltip => switch (this) {
        ExplanationDisplayMode.all => '정답·오답 모두 해설을 봅니다 (자동 넘김 없음)',
        ExplanationDisplayMode.wrongOnly => '오답일 때만 해설 · 정답은 바로 다음',
        ExplanationDisplayMode.skipAll => '해설을 모두 건너뜁니다',
      };

  ExplanationDisplayMode get next => switch (this) {
        ExplanationDisplayMode.all => ExplanationDisplayMode.wrongOnly,
        ExplanationDisplayMode.wrongOnly => ExplanationDisplayMode.skipAll,
        ExplanationDisplayMode.skipAll => ExplanationDisplayMode.all,
      };
}
