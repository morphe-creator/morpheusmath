import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 21단원 「몫의 미분법 [심화·미적분Ⅰ 선행]」 개념 페이지.
abstract final class DerivativeUnit21TheoryP1 {
  static List<String> pages() => [
    _chat('1. 원래 분모값이 0이 아닌 곳에서 시작해', [
      _s('분모의 미분계수가 0이면 몫을 미분할 수 없어?'),
      _t('아니야. 금지되는 건 원래 분모값 g(a)=0인 경우야. f와 g가 a에서 미분가능하고 g(a)≠0이면 시작할 수 있어. g′(a)=0이어도 괜찮아.'),
      _s('왜 a 근처의 분모까지 확인해?'),
      _t('미분계수는 a와 a+h의 값을 함께 쓰기 때문이야. g는 a에서 연속이고 g(a)≠0이므로 h가 충분히 작으면 g(a+h)도 0이 아니게 할 수 있어. 그래서 가까운 두 점의 몫이 모두 정의돼.'),
      _key(['조건: f, g가 a에서 미분가능', '원래 분모값: g(a)≠0', 'g′(a)=0은 금지 조건이 아님']),
    ]),
    _ox(
      'f와 g는 a에서 미분가능하고 g(a)≠0이다. g′(a)=0이면 f/g의 미분 공식을 적용할 수 없다.',
      false,
      '공식의 분모는 g′(a)가 아니라 g(a)²이야. g(a)≠0이면 g′(a)=0이어도 적용할 수 있어.',
    ),
    _mc(
      'g(a)≠0일 때 a에 충분히 가까운 점에서도 g값이 0이 아니게 할 수 있는 이유는?',
      const [
        'g가 a에서 연속이므로 g값을 g(a)에 충분히 가깝게 유지할 수 있기 때문이다.',
        'g′(a)가 반드시 양수이기 때문이다.',
        'g(a)≠0이면 모든 실수에서 g값이 0이 아니기 때문이다.',
        '몫이 이미 미분가능하다고 가정했기 때문이다.',
        'g(a)≠0이면 g′(a)도 0이 아니기 때문이다.',
      ],
      0,
      '미분가능한 g는 a에서 연속이야. g(a)에서 0까지 거리보다 작게 변하도록 범위를 잡으면 가까운 점의 g값도 0이 아니야.',
    ),
    _chat('2. 통분하면 빼는 순서와 제곱이 보여', [
      _s('곱은 더하는데 몫은 왜 빼?'),
      _t('(q(a+h)−q(a))/h를 통분하면 분자에 f(a+h)g(a)−f(a)g(a+h)가 생겨. 여기에 f(a)g(a)를 빼고 더하면 g(a)[f(a+h)−f(a)]−f(a)[g(a+h)−g(a)]로 묶여.'),
      _s('분모 제곱은 분모를 미분해서 생겨?'),
      _t('아니야. 통분에서 생긴 g(a+h)g(a)가 h→0일 때 g(a)g(a)=g(a)²이 되는 거야. 그래서 q′(a)=(f′(a)g(a)−f(a)g′(a))/g(a)²이 돼.'),
      _key(['분자: f′g−fg′', '분모: 원래 g의 제곱', '순서를 뒤집으면 전체 부호가 바뀜']),
    ]),
    _ox(
      'f와 g는 a에서 미분가능하고 g(a)≠0이다. 몫의 미분계수는 언제나 f′(a)/g′(a)이다.',
      false,
      '도함수끼리 나누는 공식이 아니야. (f′g−fg′)/g²을 써야 해.',
    ),
    _mc(
      '몫의 미분 공식에서 분모에 g(a)²이 남는 까닭은?',
      const [
        '통분에서 생긴 g(a+h)g(a)가 h→0일 때 g(a)g(a)로 가기 때문이다.',
        '분모를 미분하면 항상 그 함수의 제곱이 되기 때문이다.',
        '두 미분계수를 곱해야 하기 때문이다.',
        '분자의 두 항도 각각 제곱하기 때문이다.',
        'g가 이차함수일 때만 제곱이 생기기 때문이다.',
      ],
      0,
      '제곱은 미분 결과가 아니라 통분한 두 분모의 곱에서 나와.',
    ),
    _chat('3. 역수와 약분의 범위를 구별해', [
      _s('분자가 1이면 분모만 미분하면 돼?'),
      _t('분자 1의 미분계수는 0이므로 (1/g)′=−g′/g²이야. 예를 들어 1/(x+2)의 도함수는 −1/(x+2)²이고 x≠−2야.'),
      _s('약분하면 원래 분모가 0인 점도 다시 쓸 수 있어?'),
      _t('아니야. (x²−4)/(x−2)는 x≠2에서만 x+2와 같아. 원래 몫에는 x=2의 값이 없으므로 그 점의 미분계수도 없어. x=2까지 값을 정한 x+2는 별도 함수야.'),
      _key(['역수: (1/g)′=−g′/g²', '약분해도 원래 제외점은 유지', '분모가 0인 점에는 공식을 대입하지 않음']),
    ]),
    _ox(
      'g는 a에서 미분가능하고 g(a)≠0이다. (1/g)의 a에서의 미분계수는 −g′(a)/g(a)²이다.',
      true,
      '분자 1의 미분계수는 0이므로 몫 공식에서 바로 얻을 수 있어.',
    ),
    _ox(
      '원래 몫의 분모가 0인 실수를 제외한 뒤 약분했다. 약분식이 그 실수에서 값을 가져도 원래 몫의 정의역에는 그 실수를 자동으로 포함시키지 않는다.',
      true,
      '약분식은 원래 정의역에서만 같은 식이야. 제외점까지 채운 함수는 별도로 정의한 새 함수야.',
    ),
    _ox(
      '몫의 미분 공식에서 분모가 양수이므로 몫의 미분계수도 반드시 양수이다.',
      false,
      '분모 g(a)²은 양수지만 분자 f′(a)g(a)−f(a)g′(a)의 부호에 따라 전체 부호가 달라져.',
    ),
    _chat('4. 한 점의 네 값만 구하면 계산이 짧아져', [
      _s('도함수 식을 끝까지 정리해야 해?'),
      _t('한 점의 미분계수만 묻는다면 그럴 필요가 없어. 같은 점의 f(a), f′(a), g(a), g′(a)를 구해 공식에 바로 넣으면 돼.'),
      _s('예를 들어 q(x)=(x²+3x)/(x²+1)에서 q′(1)은?'),
      _t('f(1)=4, f′(1)=5, g(1)=2, g′(1)=2야. 따라서 q′(1)=(5·2−4·2)/2²=1/2이야. 복잡한 도함수 식을 전개하지 않아도 돼.'),
      _key(['같은 점의 f, f′, g, g′를 구함', 'g(a)≠0을 확인함', 'f′g−fg′을 g²으로 나눔']),
    ]),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) =>
      TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);

  static String _ox(String stem, bool answer, String explanation) =>
      TheoryMcPage.encode(
        badge: '개념이해 OX',
        stem: stem,
        options: const ['O', 'X'],
        correctIndex: answer ? 0 : 1,
        left: '원래 분모값과 분모의 미분계수를 구별해.',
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
    left: '공식이 나온 통분 과정을 떠올려 봐.',
    right: explanation,
    polish: false,
  );
}
