/// 개념 페이지 효과음 자리. 지금은 소리가 나지 않는다(아무 일도 안 함).
///
/// 템플릿은 소리를 직접 모르고, 순간마다 [ElemPageSfx.play] 만 부른다.
/// 나중에 소리를 붙일 때는 앱 시작 쪽에서 [ElemPageSfx.player] 한 곳만 연결하면
/// 모든 템플릿에 한꺼번에 적용된다. 사용법은 README.md 의 「효과음」 참고.
library;

/// 효과음이 필요한 순간.
enum ElemSfxEvent {
  /// 버튼·칩·키패드·보기 같은 일반 터치.
  tap,

  /// 호롱(또는 학생) 메시지 말풍선이 나타나는 순간.
  messageAppear,

  /// `다음` 으로 넘어갈 때.
  pageNext,

  /// `이전` 으로 돌아갈 때.
  pagePrev,

  /// 인포그래픽을 눌러 크게 열 때.
  infographicOpen,

  /// 크게 보기 창을 닫을 때.
  infographicClose,

  /// 정답을 맞혔을 때.
  correct,

  /// 오답일 때.
  wrong,
}

typedef ElemSfxPlayer = void Function(ElemSfxEvent event);

/// 효과음 중앙 호출구.
abstract final class ElemPageSfx {
  /// 소리를 붙일 때만 값을 넣는다. 기본은 null(무음).
  static ElemSfxPlayer? player;

  static void play(ElemSfxEvent event) {
    final p = player;
    if (p == null) return;
    try {
      p(event);
    } catch (_) {
      // 효과음 때문에 수업 화면이 멈추면 안 된다.
    }
  }
}