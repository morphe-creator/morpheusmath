import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 19단원 「삼차함수 조건과 그래프 종합 [심화]」 개념 페이지.
abstract final class DerivativeUnit19TheoryP1 {
  static List<String> pages() => [
    _chat('1. 조건을 계수로 옮기되 같은 정보를 두 번 세지 마', [
      _s('삼차함수는 계수가 네 개니까 조건 네 개면 하나로 정해져?'),
      _t('문장 수만 세면 안 돼. 같은 내용을 반복하면 계수가 남고, 서로 모순되면 함수가 없어. f(x)=ax³+bx²+cx+d에서 실제로 독립인 식이 몇 개인지 확인해야 해.'),
      _s('f′(p)=f′(q)=0이면 어디부터 시작해?'),
      _t('p와 q가 다르면 f′(x)=3a(x−p)(x−q)로 놓아. 최고차항 계수 3a를 빼먹으면 안 돼. 전개해서 3ax²+2bx+c와 비교하면 b와 c를 a로 나타낼 수 있어.'),
      _s('도함수의 두 근과 한 함숫값이면 충분해?'),
      _t('대개 최고차항 계수 a가 남을 수 있어. 한 점의 y값은 수직 위치를 정하지만 곡선의 세기까지 정하지 못할 수 있거든.'),
      _fig('__DIAGRAM:der19_condition_family__', '같은 정지 위치와 한 함숫값을 공유해도 서로 다른 삼차함수가 가능해.'),
      _key(['함숫값은 f에, 기울기는 f′에 넣어.', '도함수의 두 근이 다르면 f′=3a(x−p)(x−q)야.', '조건 문장 수가 아니라 연립식의 전체 해를 확인해.']),
    ]),
    _ox('삼차함수 f(x)=ax³+bx²+cx+d의 도함수가 서로 다른 실수 p, q에서 0이면 f′(x)=3a(x−p)(x−q)이다.', true, '도함수는 최고차항 계수가 3a인 이차식이고 서로 다른 두 근이 p, q이므로 이 꼴로 인수분해돼.'),
    _mc('삼차함수가 x=p에서 극댓값 h를 갖는다는 조건을 올바르게 해석한 것은?', const ['f(p)=h, f′(p)=0이고 실제 도함수 부호 변화도 확인한다.', 'f(p)=0, f′(p)=h이다.', 'f′(h)=p만 확인한다.', 'f(p)=h이면 극대 조건은 자동으로 성립한다.', 'f(p)=h이고 f′(h)=0이다.'], 0, '위치 p에서는 f(p)=h와 f′(p)=0이 필요해. 마지막으로 f′가 +에서 −로 바뀌는지 확인해야 충분해.'),
    _chat('2. y값으로 크기를 정하고 실제 극값인지 확인해', [
      _s('남은 최고차항 계수는 어떤 조건으로 정해?'),
      _t('두 점의 함숫값 차를 쓰면 상수항이 없어져서 a를 정하기 좋아. 그다음 한 점의 함숫값으로 수직 위치 d를 정할 수 있어.'),
      _s('f′(p)=f′(q)=0이면 둘 다 극값이야?'),
      _t('p와 q가 서로 다른 단순근이면 부호가 바뀌지만, 중근이면 바뀌지 않을 수 있어. 예를 들어 f(x)=(x−1)³+2는 f′(1)=0이어도 계속 증가해.'),
      _s('계수를 구한 뒤에는 무엇을 확인해?'),
      _t('a≠0인지, 모든 원래 함숫값과 도함수 조건을 만족하는지, 실제 극대·극소 종류가 맞는지 전부 다시 대입해.'),
      _fig('__DIAGRAM:der19_extrema_verify__', '도함수의 영점뿐 아니라 양쪽 부호까지 확인해.'),
      _key(['두 함숫값의 차에서는 상수항이 사라져.', '도함수의 중근은 극값이 아닐 수 있어.', '계수 후보를 모든 원조건과 부호 변화에 재대입해.']),
    ]),
    _ox('삼차함수의 계수에 관한 조건이 네 문장 있으면 내용이 반복되거나 모순되어도 반드시 함수 하나가 결정된다.', false, '반복 조건은 새 정보를 주지 않고 모순된 조건은 해를 없애. 실제 연립식의 해와 a≠0을 확인해야 해.'),
    _mc('삼차함수 조건의 연립식을 풀어 계수 후보를 얻은 뒤의 검토로 가장 알맞은 것은?', const ['a≠0과 모든 원조건, 도함수 부호에 따른 실제 극값을 확인한다.', '답의 계수가 정수인지 확인하고 끝낸다.', '도함수 조건만 다시 확인한다.', '함숫값 조건만 다시 확인한다.', '도함수가 서로 다른 두 실근을 갖는지만 확인한다.'], 0, '연립식에 사용한 필요조건만으로는 충분하지 않을 수 있어. 삼차 조건과 값·기울기·극값 조건을 모두 검산해.'),
    _chat('3. 복원한 함수를 새 조건까지 끝까지 연결해', [
      _s('|f(x)|=A가 나오면 어떻게 세어?'),
      _t('A>0이면 f=A와 f=−A를 따로 보고 실근 수를 더해. A=0이면 두 식이 같으니까 한 번만 세어야 해.'),
      _s('닫힌 구간의 최대·최소는 극점만 보면 돼?'),
      _t('아니야. 구간 안의 정지점과 양 끝점의 함숫값을 모두 비교해. 같은 최댓값이나 최솟값을 여러 x에서 얻으면 그 위치를 전부 써.'),
      _s('기울기가 가장 작은 접선은?'),
      _t('접선 기울기 f′(t)를 이차식의 최솟값 문제로 바꿔. 그때의 t에서 접선식을 세우고, 축과 만든 삼각형은 실제 축 교점의 절댓값 길이로 계산해.'),
      _fig('__DIAGRAM:der19_absolute_tangent__', '수평선 수준과 접선의 축 교점을 조건에 맞게 따로 확인해.'),
      _key(['|f|=A는 A>0일 때 f=A와 f=−A로 나눠.', '닫힌 구간에서는 끝점도 후보야.', '최소 기울기 접선은 f′의 최솟값을 만드는 t에서 세워.']),
    ]),
    _ox('삼차함수에서 f′(r)=0이면 도함수의 중근인 경우에도 r에서 반드시 극대 또는 극소를 갖는다.', false, '도함수의 중근에서는 양쪽 부호가 같을 수 있어. f′(r)=0만으로 극값을 확정하면 안 돼.'),
    _ox('함수 f(x)를 위로 H만큼 옮긴 f(x)+H는 도함수의 영점 위치는 그대로이고 극값은 각각 H만큼 변한다.', true, '상수 H를 더해도 도함수는 같아. 그래프 전체의 y값만 H만큼 올라가므로 극값 위치는 같고 극값만 달라져.'),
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
    left: '조건이 독립인지와 도함수 부호를 확인해 봐.',
    right: explanation,
    polish: false,
  );
  static String _mc(String stem, List<String> options, int answer, String explanation) => TheoryMcPage.encode(
    badge: '개념이해 객관식',
    stem: stem,
    options: options,
    correctIndex: answer,
    left: '함숫값과 기울기 조건을 구별해 봐.',
    right: explanation,
    polish: false,
  );
}
