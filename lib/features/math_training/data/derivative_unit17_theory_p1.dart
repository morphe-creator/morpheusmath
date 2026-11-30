import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 17단원 「곡선 밖 점에서의 접선」 개념 페이지.
abstract final class DerivativeUnit17TheoryP1 {
  static List<String> pages() => [
    _chat('1. 통과점과 접점을 따로 놓아', [
      _s('곡선 밖 점의 x좌표를 접점으로 놓으면 안 돼?'),
      _t('안 돼. 주어진 점 P(p,q)는 접선이 지나야 하는 점이고 접점은 곡선 위의 미지점 (t,f(t))야. 곡선 밖이라는 말은 q≠f(p)라는 뜻이야.'),
      _s('접선 조건은 어떻게 세워?'),
      _t('접점에서 기울기는 f′(t)이고 접선은 y=f′(t)(x−t)+f(t)야. 여기에 P를 대입하면 q=f′(t)(p−t)+f(t)를 얻어.'),
      _s('기울기를 f′(p)로 두면 왜 안 돼?'),
      _t('p는 통과점의 x좌표일 뿐이야. 실제 접점 t를 찾은 다음 f′(t)를 써야 해.'),
      _fig('__DIAGRAM:der17_external_point__', '통과점 P와 곡선 위 접점을 서로 다른 점으로 표시해.'),
      _key(['P(p,q)는 통과점이고 (t,f(t))는 접점이야.', 'q=f′(t)(p−t)+f(t)로 접점 조건을 세워.', '접선 기울기는 f′(t)야.']),
    ]),
    _ox('곡선 밖 점 P(p,q)를 지나는 접선의 접점을 (t,f(t))라 할 때 t=p일 수 없다.', true, 't=p라면 접선 위의 두 점이 같은 x좌표를 가지므로 q=f(p)가 되어 곡선 밖 조건과 모순이야.'),
    _mc('곡선 밖 점 P(p,q)를 지나는 접선의 접점을 (t,f(t))라 할 때 통과 조건으로 옳은 것은?', const ['q=f′(t)(p−t)+f(t)', 'q=f′(p)(t−p)+f(p)', 'q=f′(t)(t−p)+f(t)', 'f(t)=q이고 f′(t)=p', 'q=f′(t)(p−t)+f(p)'], 0, '접선식 y=f′(t)(x−t)+f(t)에 x=p, y=q를 대입하면 돼.'),
    _chat('2. 나누기 전에 모든 실근을 확인해', [
      _s('접점 조건에 t가 곱해져 있으면 바로 나눠도 돼?'),
      _t('먼저 t=0을 따로 확인해야 해. t로 나누면 실제 접점 후보 하나를 잃을 수 있어.'),
      _s('두 점의 기울기 식을 써도 돼?'),
      _t('(q−f(t))/(p−t)를 쓰려면 p−t≠0을 먼저 설명해야 해. 대입형 조건은 나눗셈 없이 세울 수 있어서 더 안전해.'),
      _s('실근을 구한 뒤에는?'),
      _t('음수나 분수도 모두 남기고 각 후보에서 접점, 기울기, 직선식을 만들어 P를 지나는지 검산해.'),
      _fig('__DIAGRAM:der17_root_check__', '인수로 나누기 전에 0이 되는 후보를 따로 확인해.'),
      _key(['인수로 나누기 전에 그 인수가 0인 경우를 확인해.', '실수 범위의 모든 근을 남겨.', '후보마다 접선식을 만들고 다시 대입해.']),
    ]),
    _ox('곡선 밖 점 P(p,q)를 지나는 접선의 기울기는 접점을 찾지 않아도 언제나 f′(p)로 정할 수 있다.', false, 'p는 통과점의 x좌표이고 접선 기울기는 실제 접점 t에서의 f′(t)야.'),
    _ox('곡선 밖 점을 지나는 접선의 접점 y좌표는 반드시 주어진 점의 y좌표와 같다.', false, '한 직선 위의 서로 다른 두 점은 y좌표가 달라도 돼. 수평 접선일 때 우연히 같을 수 있을 뿐이야.'),
    _chat('3. 후보를 직선으로 바꾸고 조건을 확인해', [
      _s('접점 조건의 실근 개수가 곧 접선 개수야?'),
      _t('항상 그렇다고 외우면 안 돼. 후보마다 기울기와 절편을 구해 같은 직선이 겹치는지도 확인해야 해.'),
      _s('접선이 곡선과 다른 점에서도 만나면 틀린 거야?'),
      _t('아니야. 다른 점은 단순 교점일 수 있어. 접점에서는 곡선의 기울기와 직선 기울기까지 같아야 해.'),
      _s('제3사분면 같은 조건은 언제 써?'),
      _t('모든 실근 후보를 구한 뒤 접점 좌표를 계산해서 두 좌표가 모두 음수인 후보만 남겨. 축 위의 점은 사분면에 들어가지 않아.'),
      _fig('__DIAGRAM:der17_candidate_verify__', '교점과 접점을 기울기로 구별하고 직선 중복도 확인해.'),
      _key(['접점 통과·도함수 기울기·주어진 점 통과를 각각 확인해.', '추가 위치 조건은 접점 좌표로 판단해.', '기울기와 절편이 모두 같으면 같은 직선이야.']),
    ]),
    _mc('접점 조건의 실근 후보를 구한 뒤의 검증 절차로 가장 알맞은 것은?', const ['접점 통과, 도함수 기울기, 주어진 점 통과를 확인하고 직선의 중복도 비교한다.', '양의 실근만 남기고 끝낸다.', '주어진 점을 지나는지만 확인한다.', '접점이 곡선 위인지만 확인한다.', '실근 개수를 그대로 서로 다른 직선 수로 쓴다.'], 0, '후보가 실제 접선을 만드는지 세 조건으로 확인하고, 기울기와 절편이 같은 직선은 한 번만 세어.'),
    _ox('두 접점 후보에서 얻은 직선의 기울기와 y절편이 모두 같다면 서로 다른 직선을 세는 답에서는 한 번만 센다.', true, 'y=mx+b에서 m과 b가 모두 같으면 같은 직선이야.'),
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
        left: '통과점과 접점을 구별해 봐.',
        right: explanation,
        polish: false,
      );
  static String _mc(
    String stem,
    List<String> options,
    int answer,
    String explanation,
  ) => TheoryMcPage.encode(
    badge: '개념이해 객관식',
    stem: stem,
    options: options,
    correctIndex: answer,
    left: '접점 t에서 접선식을 세워 봐.',
    right: explanation,
    polish: false,
  );
}
