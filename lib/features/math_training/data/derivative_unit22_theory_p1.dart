import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';

/// Word 22단원 「미분 기본 통합 모의」 안내 페이지(H-DER-20).
abstract final class DerivativeUnit22TheoryP1 {
  static List<String> pages() => [
    _chat('통합 모의 안내. 식을 보고 쓸 도구를 먼저 골라', [
      _s('통합 모의는 앞에서 배운 단원이 섞여서 나오는 거야?'),
      _t('맞아. 「미분계수의 뜻」, 「미분가능과 연속」, 「다항함수·곱·합성의 미분법」, 「접선과 평균값 정리」, 「극대·극소와 최대·최소」, 「속도·가속도」에서 고르게 나와. 모든 문항은 5지선다야.'),
      _s('단원 이름이 안 적혀 있으니까 어떤 방법으로 풀지 먼저 정해야겠네.'),
      _t('그래. 극한 꼴이면 미분계수의 정의로 바꾸고, 구간별 함수면 연속부터 확인한 뒤 좌우 미분계수를 비교해. 접선은 접점을 문자로 두고, 극값·최대·최소는 도함수 부호표와 끝점 값을 함께 봐. 운동 문제는 속도와 속력, 변위와 이동거리를 구별해.'),
      _s('풀고 나서는 계산한 값이 질문에서 묻는 양인지 다시 봐야겠어.'),
      _t('맞아. 극값과 극값을 갖는 x, 변위와 이동거리, 서로 다른 실근의 개수와 중근을 헷갈리는 실수가 가장 많아.'),
      _key([
        '출제 범위: 미분1~11·14~16 단원 유형(단원 묶음 14개) · 해금: 「미분16 속도·가속도와 미분 종합」을 마치면 열려',
        '식의 모양 → 도구 고르기 → 계산 → 묻는 양 확인',
        '미분가능하려면 먼저 연속이어야 해',
        '도함수 0인 점은 부호가 바뀌는지까지 확인해',
      ]),
    ]),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) =>
      TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
}
