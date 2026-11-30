import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';

/// Word 23단원 「미분 심화 통합 모의」 안내 페이지(H-DER-21).
abstract final class DerivativeUnit23TheoryP1 {
  static List<String> pages() => [
    _chat('심화 통합 모의 안내. 조건을 식으로 옮기는 순서를 정해', [
      _s('심화 통합 모의는 기본 모의와 무엇이 달라?'),
      _t('「곡선 밖 점에서의 접선」, 「접선의 개수와 기울기 조건」, 「삼차함수 조건과 그래프 종합」, 「변화율 비교 종합」의 심화 문제가 섞여 나와. 조건이 두세 개 겹쳐 있어서 어떤 조건부터 식으로 바꿀지 정하는 게 중요해.'),
      _s('접선이 몇 개냐고 물으면 어떻게 시작해?'),
      _t('접점을 t로 두고 통과 조건을 t의 방정식으로 바꿔. 그 방정식의 서로 다른 실근을 모두 구한 뒤, 서로 다른 접점이 같은 직선을 주지 않는지까지 확인해. t²으로 나누어 t=0을 버리는 실수를 조심해.'),
      _s('"반드시 참"을 고르는 문제는?'),
      _t('평균값 정리나 롤의 정리로 보장되는 것과, 반례 하나로 깨지는 것을 나눠. 조건을 모두 만족하면서 주장만 어긋나는 예를 찾으면 보장되지 않는다는 뜻이야.'),
      _key([
        '출제 범위: 미분17~21 단원 + 미분11·15 심화 유형(묶음 7개) · 해금: 「미분22 기본 통합 모의」를 마치면 열려',
        '접점 t → 통과 조건 → 서로 다른 실근 → 직선 중복 확인',
        '제곱·절댓값 조건은 두 경우를 모두 나눠',
        '보장은 정리로, 부정은 반례로',
      ]),
    ]),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) =>
      TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
}
