import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 15단원 「최대·최소와 방정식·부등식 활용」 개념 페이지.
abstract final class DerivativeUnit15TheoryP1 {
  static List<String> pages() => [
    _chat('1. 극값과 최대 최소를 구별해', [
      _s('극댓값을 찾으면 최댓값도 찾은 거야?'),
      _t('극댓값은 그 점 주변과 비교한 값이고, 최댓값은 정한 범위의 모든 함수값과 비교한 실제 값이야. 둘은 같을 수도 있지만 항상 같지는 않아.'),
      _s('닫힌 구간에서는 무엇을 비교해야 해?'),
      _t('연속인 닫힌 유계구간에서는 최대와 최소가 모두 존재해. 다항함수라면 양 끝점과 구간 안의 f′(x)=0인 모든 후보에서 함수값을 비교해.'),
      _s('도함수가 0이면 바로 정답이야?'),
      _t('아니야. 그 점은 후보일 뿐이야. 위치 x와 그때의 함수값도 구별하고, 끝점보다 큰지 작은지 실제 값을 비교해야 해.'),
      _fig('__DIAGRAM:der15_closed_candidates__', '끝점과 내부 후보의 함수값을 모두 비교해.'),
      _key(['극대·극소는 주변 비교이고 최대·최소는 범위 전체의 비교야.', '연속인 닫힌 유계구간에서는 최대와 최소가 존재해.', '다항함수는 끝점과 내부 f′=0 후보의 함수값을 비교해.']),
    ]),
    _ox('연속함수는 닫힌 유계구간 [a,b]에서 내부 극값이 없어도 끝점에서 최댓값이나 최솟값을 가질 수 있다.', true, '예를 들어 f(x)=x는 [0,1]에서 끝점 0과 1에서 최소와 최대를 달성해.'),
    _mc('a<b이고 f는 상수함수가 아닌 다항함수이다. [a,b]에서 최대·최소를 찾을 때 빠짐없이 비교할 대상은?', const ['내부에서 f′=0인 점만', '내부 극댓값 하나만', '도함수의 최댓값', 'f′>0인 구간의 끝점만', '양 끝점과 내부에서 f′=0인 모든 점의 함수값'], 4, '끝점에서 최대·최소를 달성할 수 있으므로 양 끝과 내부 후보의 원함수값을 모두 비교해.'),
    _ox('닫힌 구간의 내부점에서 다항함수의 도함수가 0이면 그 점에서 반드시 구간 전체의 최댓값을 갖는다.', false, 'f(x)=x²의 x=0처럼 도함수가 0이어도 최솟값일 수 있고, 수평으로 지나가는 점일 수도 있어.'),
    _chat('2. 가까워지는 값과 실제 값을 구별해', [
      _s('끝점의 y값이 보여도 최대나 최소가 아닐 수 있어?'),
      _t('끝점이 구간에서 제외되면 그 y값은 실제 함수값이 아니야. 가까워질 수 있다는 사실과 그 값을 실제로 갖는다는 사실은 달라.'),
      _s('아주 가까워지면 최댓값이라고 해도 돼?'),
      _t('안 돼. 그보다 더 끝점에 가까운 x를 고르면 더 큰 함수값을 만들 수 있다면 가장 큰 값 하나가 없어.'),
      _s('열린 구간에서는 항상 최대와 최소가 모두 없어?'),
      _t('그것도 아니야. −x²은 (−1,1)에서도 x=0에서 최댓값 0을 달성해. 존재 정리가 자동으로 보장하지 않을 뿐 실제 달성 여부는 따로 봐야 해.'),
      _fig('__DIAGRAM:der15_open_interval__', '빈점의 y값은 가까워질 뿐 실제로 달성하지 않아.'),
      _key(['제외된 끝점의 y값을 최대·최소로 세지 않아.', '열린 구간에서는 실제 달성 여부를 직접 확인해.', '정리로 보장되지 않는 것과 값이 전혀 없는 것은 다른 말이야.']),
    ]),
    _ox('열린 구간에서 연속인 함수는 언제나 최댓값과 최솟값을 모두 갖는다.', false, 'f(x)=x를 (0,1)에서 보면 0과 1에 가까워질 뿐 달성하지 않아 최대와 최소가 모두 없어.'),
    _chat('3. 모든 x 조건과 해 존재 조건을 나눠', [
      _s('어떤 한 x에서 부등식이 맞으면 모든 x에서도 맞아?'),
      _t('아니야. 어떤 x 하나와 모든 x는 확인 범위가 달라. 한 점의 함수값만으로 다른 점의 함수값까지 제한할 수 없어.'),
      _s('모든 x에서 f(x)≤k는 어떻게 판단해?'),
      _t('정한 범위에서 최댓값 M이 존재한다면 M≤k와 같아. 반대로 모든 x에서 f(x)≥k는 최솟값 m이 k 이상인지 확인해.'),
      _s('f(x)=k가 한 번이라도 맞는 조건은?'),
      _t('연속인 닫힌 구간에서는 최솟값 m부터 최댓값 M까지 모든 y값을 지나가. 따라서 해가 적어도 하나 있을 조건은 m≤k≤M이야.'),
      _fig('__DIAGRAM:der15_range_existence__', '모든 x의 부등식과 한 해의 존재 조건을 구별해.'),
      _key(['모든 x의 상방 부등식은 최댓값으로 확인해.', '모든 x의 하방 부등식은 최솟값으로 확인해.', '방정식의 해 존재 범위는 연속인 닫힌 구간의 치역이야.']),
    ]),
    _mc('f가 [a,b]에서 연속이고 최솟값이 m일 때 모든 x∈[a,b]에서 f(x)≥k와 동치인 조건은?', const ['k≤M', 'k≤m', 'k≥m', 'm≤k≤M', 'k<m'], 1, '가장 낮은 함수값 m까지 k 이상이어야 하므로 k≤m이야.'),
    _ox('f가 [a,b]에서 연속이면 f(x)=k가 [a,b]에서 적어도 하나의 해를 갖는 조건은 최솟값≤k≤최댓값이다.', true, '연속함수는 실제로 달성한 최솟값과 최댓값 사이의 모든 y값을 지나가.'),
    _ox('어떤 x 하나에서 f(x)≤k를 만족하면 그것만으로 같은 범위의 모든 x에서 f(x)≤k라고 결론 내릴 수 있다.', false, '한 점의 조건은 범위 전체의 조건이 아니야. 최댓값이 k 이하인지 확인해야 해.'),
    _chat('4. 상황에서는 변수 범위부터 세워', [
      _s('넓이나 부피를 가장 크게 만드는 문제는 어디서 시작해?'),
      _t('변수가 실제로 뜻하는 길이를 정하고 허용 범위를 먼저 세워. 길이는 양수여야 하고, 잘라 내는 문제라면 남는 길이도 양수여야 해.'),
      _s('그다음에는 f′=0인 해만 구하면 돼?'),
      _t('미분으로 후보를 구한 뒤 원래 허용 범위에 들어오는지 확인해야 해. 필요하면 경계와도 비교하지만, 보조 경계가 실제 모형을 뜻하지 않을 수 있어.'),
      _s('마지막에는 무엇을 확인해?'),
      _t('묻는 것이 변수의 길이인지 목적함수의 최대 넓이·부피인지 확인해. 길이, 넓이, 부피의 단위도 서로 달라.'),
      _fig('__DIAGRAM:der15_box_optimization__', '변수 범위와 목적함수, 단위를 차례로 확인해.'),
      _key(['변수의 허용 범위를 먼저 세워.', '미분 후보가 원래 제약을 만족하는지 다시 확인해.', '변수의 값과 목적함수의 최댓값·단위를 구별해.']),
    ]),
    _ox('상황의 최적화에서는 미분으로 구한 후보가 허용 범위와 원래 제약을 만족하는지 확인하고, 길이·넓이·부피의 단위를 구별해야 한다.', true, '식의 해가 실제 길이 조건을 어기면 사용할 수 없고, 변수와 목적함수는 서로 다른 양이야.'),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) => TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
  static TheoryChatTurn _fig(String ref, String caption) => TheoryChatTurn.figure(ref, caption: caption);

  static String _ox(String stem, bool answer, String explanation) => TheoryMcPage.encode(
    badge: '개념이해 OX',
    stem: stem,
    options: const ['O', 'X'],
    correctIndex: answer ? 0 : 1,
    left: '범위 전체에서 실제로 달성하는 값인지 확인해 봐.',
    right: explanation,
    polish: false,
  );

  static String _mc(String stem, List<String> options, int answer, String explanation) => TheoryMcPage.encode(
    badge: '개념이해 객관식',
    stem: stem,
    options: options,
    correctIndex: answer,
    left: '끝점과 내부 후보, 부등호 방향을 함께 확인해 봐.',
    right: explanation,
    polish: false,
  );
}
