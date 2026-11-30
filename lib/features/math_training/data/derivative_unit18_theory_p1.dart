import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 18단원 「접선의 개수와 기울기 조건 [심화]」 개념 페이지.
abstract final class DerivativeUnit18TheoryP1 {
  static List<String> pages() => [
    _chat('1. 접점 수와 직선 수를 구별해', [
      _s('접점이 세 개면 접선도 세 개야?'),
      _t('항상 그렇지는 않아. 서로 다른 접점에서 같은 직선이 접할 수도 있어. 접점 후보를 모두 찾은 다음 직선식까지 만들어야 해.'),
      _s('같은 직선인지 어떻게 확인해?'),
      _t('y=mx+b에서 기울기 m과 y절편 b가 모두 같은지 비교해. 기울기만 같으면 서로 평행한 다른 직선일 수도 있어.'),
      _s('일차함수는 어떻게 세어?'),
      _t('모든 점이 접점이지만 접선은 함수 자신 하나야. 그래서 접점은 무수히 많고 서로 다른 접선은 1개야.'),
      _fig('__DIAGRAM:der18_line_dedup__', '접점 세 곳에서 나온 수평 접선 중 같은 직선을 한 번만 세어.'),
      _key(['접점 후보를 먼저 모두 찾아.', '후보마다 접선식을 만들어.', '기울기와 y절편이 모두 같으면 한 직선으로 세어.']),
    ]),
    _ox('서로 다른 두 접점에서 접선의 기울기가 같으면 두 접선은 반드시 같은 직선이다.', false, '기울기가 같아도 y절편이 다르면 서로 평행한 다른 직선이야.'),
    _mc('두 접점에서 얻은 접선이 같은 직선이기 위한 조건은?', const ['기울기와 y절편이 모두 같다.', '기울기만 같다.', '접점의 x좌표만 같다.', '접점의 y좌표만 같다.', '도함숫값의 절댓값만 같다.'], 0, '직선 y=mx+b는 m과 b가 모두 같아야 같은 직선이야.'),
    _chat('2. 기울기 조건을 접점 방정식으로 바꿔', [
      _s('기울기가 m인 접선은 어떻게 찾아?'),
      _t('접점을 t라고 두고 f′(t)=m을 풀어. 각 실근에서 y=mx+f(t)−mt를 만든 뒤 같은 직선이 겹치는지 확인해.'),
      _s('경곗값은 왜 조심해야 해?'),
      _t('도함수의 극댓값이나 극솟값에서는 f′(t)=m의 두 근이 하나로 합쳐질 수 있어. 중근은 서로 다른 접점 두 개가 아니야.'),
      _s('점 P(p,q)도 지나야 하면?'),
      _t('f′(t)=m과 q=f′(t)(p−t)+f(t)를 함께 만족하는 t만 남겨.'),
      _fig('__DIAGRAM:der18_slope_range__', '도함수 그래프와 높이 m인 수평선의 교점 수를 비교해.'),
      _key(['기울기 조건은 f′(t)=m이야.', '경곗값에서는 중근인지 확인해.', '통과점 조건까지 있으면 두 조건을 함께 적용해.']),
    ]),
    _ox('f′(t)=m이 중근 하나를 가지면 서로 다른 접점은 두 개이다.', false, '중근은 같은 t가 겹쳐 나온 것이므로 서로 다른 접점은 하나야.'),
    _mc('기울기가 m이고 점 P(p,q)를 지나는 접선의 접점 조건으로 옳은 것은?', const ['f′(t)=m, q=f′(t)(p−t)+f(t)', 'f′(p)=m, q=f′(p)(t−p)+f(p)', 'f(t)=m, q=f′(t)(p−t)', 'f′(t)=p, q=mt+f(t)', 'f′(q)=m, p=f′(q)(t−q)+f(q)'], 0, '접선의 기울기는 접점 t에서의 f′(t)이고 P를 접선식에 대입해야 해.'),
    _chat('3. 움직이는 점은 조건 함수로 세어', [
      _s('P(p,k)처럼 점이 움직이면 매번 삼차방정식을 풀어야 해?'),
      _t('H(t)=f′(t)(p−t)+f(t)를 만들고 H(t)=k의 실근 개수를 그래프로 조사하면 돼.'),
      _s('극값 사이면 항상 접선이 세 개야?'),
      _t('삼차형 H에서 극솟값과 극댓값 사이면 실근이 세 개지만, 끝행동과 극값 순서를 먼저 확인해야 해. 경곗값에서는 보통 두 개가 돼.'),
      _s('도함수만 주어지면 충분해?'),
      _t('아니야. f′가 같아도 f는 상수만큼 위아래로 달라질 수 있어. 통과점 문제에서는 f(0) 같은 정보로 그 상수를 정해야 해.'),
      _fig('__DIAGRAM:der18_point_condition__', '조건 함수 H와 높이 k의 교점 수가 접점 후보 수가 돼.'),
      _key(['H(t)=f′(t)(p−t)+f(t)를 세워.', 'H(t)=k의 서로 다른 실근을 조사해.', '마지막에 직선 중복과 함수의 상수항을 확인해.']),
    ]),
    _ox('도함수가 같은 두 함수는 같은 점에서 그을 수 있는 접선의 개수도 언제나 같다.', false, '두 함수는 상수만큼 세로 이동할 수 있어서 같은 점을 지나는 접선 조건이 달라질 수 있어.'),
    _mc('점 P(p,k)에서 곡선 y=f(x)에 그은 접선의 개수를 조사하는 함수로 알맞은 것은?', const ['H(t)=f′(t)(p−t)+f(t)', 'H(t)=f′(p)(t−p)+f(p)', 'H(t)=f(t)−k', 'H(t)=f′(t)−p', 'H(t)=f(p)−f(t)'], 0, '접점 t에서의 접선에 x=p를 대입한 y값이 H(t)이고, 이것이 k와 같아야 해.'),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) =>
      TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
  static TheoryChatTurn _fig(String ref, String caption) =>
      TheoryChatTurn.figure(ref, caption: caption);
  static String _ox(String stem, bool answer, String explanation) =>
      TheoryMcPage.encode(
        badge: '개념이해 OX',
        stem: stem,
        options: const ['O', 'X'],
        correctIndex: answer ? 0 : 1,
        left: '접점과 서로 다른 직선을 구별해 봐.',
        right: explanation,
        polish: false,
      );
  static String _mc(String stem, List<String> options, int answer, String explanation) =>
      TheoryMcPage.encode(
        badge: '개념이해 객관식',
        stem: stem,
        options: options,
        correctIndex: answer,
        left: '접점 t에서 조건을 세워 봐.',
        right: explanation,
        polish: false,
      );
}
