import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p2.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 신판 Word(적분 26단원, 2026-11-10) 기준 적분 P1 개념 페이지.
/// 대화·유도·색 상자(핵심 문답/왜 그럴까?/기억할 것)를 Word 그대로 옮겼다.
/// 이식이 끝난 단원만 [handles]에 넣는다.
abstract final class IntegralTheoryP1 {
  static bool handles(String levelId) =>
      levelId == 'H-INT-01' ||
      levelId == 'H-INT-02' ||
      levelId == 'H-INT-03' ||
      IntegralTheoryP2.handles(levelId);

  static List<String> pagesFor(String levelId) => switch (levelId) {
    'H-INT-01' => _unit01(),
    'H-INT-02' => _unit02(),
    'H-INT-03' => _unit03(),
    _ => IntegralTheoryP2.pagesFor(levelId),
  };

  static String? titleFor(String levelId) => switch (levelId) {
    'H-INT-01' => '적분1 (부정적분의 뜻)',
    'H-INT-02' => '적분2 (다항함수의 부정적분)',
    'H-INT-03' => '적분3 (부정적분의 성질)',
    _ => IntegralTheoryP2.titleFor(levelId),
  };

  static String _chat(String title, List<TheoryChatTurn> turns) =>
      TheoryChatPage.encode(title: title, turns: turns);

  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);

  /// 빨간 상자(핵심 문답). ★ 제목이 빨간 강조 카드로 보인다.
  static TheoryChatTurn _core(String title, List<String> lines) =>
      TheoryChatTurn.key(lines, title: '★ $title');

  /// 초록 상자(왜 그럴까?).
  static TheoryChatTurn _why(List<String> lines) =>
      TheoryChatTurn.why('왜 그럴까?', lines);

  /// 노란 상자(기억할 것).
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
  static TheoryChatTurn _fig(String ref, String caption) =>
      TheoryChatTurn.figure(ref, caption: caption);

  static String _ox({
    required String stem,
    required bool answer,
    required String explanation,
  }) => TheoryMcPage.encode(
    badge: '개념이해 OX',
    stem: stem,
    options: const ['O', 'X'],
    correctIndex: answer ? 0 : 1,
    left: '방금 배운 내용을 확인해 봅시다.',
    right: explanation,
    polish: false,
  );

  static String _mc({
    required String stem,
    required List<String> options,
    required int answer,
    required String explanation,
  }) => TheoryMcPage.encode(
    badge: '개념이해 객관식',
    stem: stem,
    options: options,
    correctIndex: answer,
    left: '방금 배운 내용을 확인해 봅시다.',
    right: explanation,
    polish: false,
  );

  // Word 01. 부정적분의 뜻
  static List<String> _unit01() => [
    _chat('개념 1. 미분을 거꾸로 하면?', [
      _s('미분은 배웠잖아요. x²을 미분하면 2x가 되고. 그럼 반대로 2x에서 x²을 되찾을 수는 없어요?'),
      _t('되찾을 수 있어요. 미분을 거꾸로 하는 것을 **부정적분**이라고 불러.'),
      _s('정확히는 뭐가 부정적분이에요?'),
      _t('함수 f(x)에 대하여 F′(x)=f(x)인 함수 F(x)를 f(x)의 **부정적분**이라고 해요. F를 미분했더니 f가 나오면 F가 f의 부정적분인 거예요.'),
      _s('그럼 3x²의 부정적분은? x³을 미분하면 3x²이니까 x³ 이겠네요!'),
      _t('맞아요. 부정적분인지 확인하는 방법은 항상 같아요. **미분해서 f가 나오는지** 보면 돼요.'),
      _core('핵심 문답: 부정적분이란 무엇일까?', ['F′(x)=f(x)인 F(x)를 f(x)의 부정적분이라고 한다.', '부정적분인지 확인할 때는 F를 미분해서 f가 나오는지 본다.']),
      _why(['제곱의 반대가 제곱근인 것처럼, 미분의 반대가 부정적분이에요.', '그래서 F가 f의 부정적분이라는 말은 f가 F의 도함수라는 말과 같아요. 미분하는 쪽이 F→f, 적분하는 쪽이 f→F예요.']),
      _key(['F′(x)=f(x)이면 F(x)는 f(x)의 **부정적분**이에요.', '부정적분은 미분을 거꾸로 하는 거예요.', '확인하는 방법: 부정적분이라고 의심되는 식을 **미분해서** f(x)가 나오면 돼요.']),
    ]),
    _ox(stem: 'F′(x)=f(x)이면 F(x)는 f(x)의 부정적분이다.', answer: true, explanation: '이것이 부정적분의 정의예요.'),
    _mc(stem: '다음 중 f(x)=4x³의 부정적분인 것은?', options: const ['12x²', 'x³', '4x⁴', 'x⁴', '(x⁴)/(4)'], answer: 3, explanation: '(x⁴)′=4x³이므로 x⁴이 부정적분이에요.  오답 분석 — 12x² : f를 미분한 식이에요. 미분과 적분을 혼동한 거예요. / x³ : 미분하면 3x²이에요. / 4x⁴ : 미분하면 16x³이에요. / (x⁴)/(4) : 미분하면 x³이에요.'),
    _chat('개념 2. 부정적분은 하나일까? (+C)', [
      _s('그런데 x²+1을 미분해도 2x 아니에요? 그럼 2x의 부정적분은 x² 만이 아니네요?'),
      _t('맞아요. x²+1도, x²−5도 미분하면 2x예요. 상수를 미분하면 0이라서 상수가 붙어 있어도 도함수는 변하지 않거든요.'),
      _s('그럼 부정적분이 무수히 많다는 거예요?'),
      _t('네요. 그래서 하나를 쓰고 끝내지 않고 x²+C처럼 써요. 이 C를 **적분상수**라고 해요. C에 어떤 상수를 넣어도 다 2x의 부정적분이에요.'),
      _fig('__DIAGRAM:calc_antiderivative__', '부정적분 x²+C 의 그래프는 위아래로 평행이동한 모양이에요. 같은 x 에서 접선의 기울기는 모두 같아요.'),
      _s('그래프가 위아래로 평행이동한 모양이군요. 같은 x에서 접선의 기울기가 같으니까 미분한 값이 같은 거고.'),
      _t('맞아요. 그래서 같은 함수의 두 부정적분은 **상수만큼만** 달라요.'),
      _why(['F와 G가 모두 f의 부정적분이면 (F−G)′=f−f=0이에요.', '도함수가 0인 함수는 상수함수니까 F−G는 상수예요.']),
      _key(['f(x)의 부정적분은 무수히 많아요. 모두 F(x)+C 꼴이에요.', 'C를 적분상수라고 해요. 어떤 상수든 돼요.', '같은 함수의 두 부정적분의 차는 **상수**예요.']),
    ]),
    _ox(stem: '함수 f(x)의 부정적분은 한 개뿐이다.', answer: false, explanation: 'F(x)+C에서 C가 어떤 상수든 부정적분이라서 무수히 많아요.'),
    _ox(stem: 'F(x)와 G(x)가 모두 f(x)의 부정적분이면 F(x)−G(x)는 상수이다.', answer: true, explanation: '(F−G)′=f−f=0이어서 F−G는 상수함수예요.'),
    _mc(stem: 'F(x)가 f(x)의 한 부정적분일 때, 다음 중 f(x)의 부정적분이 아닌 것은?', options: const ['F(x)−7', 'F(x)+3', 'F(x)+(1)/(2)', 'F(x)+100', '2F(x)'], answer: 4, explanation: '상수를 더한 것은 모두 부정적분이에요. (2F(x))′=2f(x)이므로 2F(x)는 f(x)의 부정적분이 아니에요.'),
    _chat('개념 3. 기호 ∫ 읽는 법', [
      _s('부정적분을 쓸 때 ∫ 같은 이상한 기호를 쓰던데, 그게 뭐예요?'),
      _t('∫는 "인테그럴"이라고 읽어요. f(x)의 부정적분 전체를 ∫f(x)dx로 나타내.\n∫f(x)dx=F(x)+C  (F′(x)=f(x), C는 적분상수)'),
      _s('그럼 f(x), x, dx는 각각 뭐라고 불러?'),
      _t('f(x)는 **피적분함수**, x는 **적분변수**예요. dx는 "x에 대하여 적분해라"라는 표시라서 빼먹으면 안 돼요.'),
      _s('적분변수가 중요한 이유가 있어요?'),
      _t('있어요. ∫3t dx 라면 x로 적분하니까 t는 그냥 상수 취급이에요. (3tx)′=3t 니까 ∫3t dx=3tx+C가 돼요.'),
      _why(['미분할 때 "무엇에 대한 미분인지"가 중요했던 것처럼, 적분도 무엇에 대한 적분인지가 중요해요.', 'x로 미분할 때 t는 상수로 보는 것처럼, x로 적분할 때도 t는 상수로 보는 거예요.']),
      _key(['∫f(x)dx : f(x)의 부정적분. f(x)는 피적분함수, x는 적분변수예요.', 'dx에 쓴 문자가 적분변수예요. 그 문자가 **아닌** 문자는 **상수**로 보고 적분해요.', '적분하는 일을 "적분한다"라고 하고, 결과에는 항상 +C를 붙여.']),
    ]),
    _ox(stem: '∫3t dx=(3)/(2)t²+C이다.', answer: false, explanation: 'dx이므로 x가 적분변수이고 t는 상수예요. ∫3t dx=3tx+C예요.'),
    _mc(stem: 't가 상수일 때, 다음 중 ∫3t dx와 같은 것은?', options: const ['(3)/(2)t²+C', '3tx+C', '3t²x+C', '3t+C', '3x+C'], answer: 1, explanation: '(3tx)′=3t이므로 ∫3t dx=3tx+C예요.  오답 분석 — (3)/(2)t²+C : t를 적분변수로 착각한 거예요. / 3t²x+C : x로 미분하면 3t²이에요. / 3t+C : dx를 무시하고 x를 빠뜨린 거예요. / 3x+C : 상수 t를 빠뜨린 거예요.'),
    _chat('개념 4. 정의로 식 확인하고 문자 정하기', [
      _s('부정적분이 주어진 식에서 f(x)를 찾고 싶으면 어떻게 해요?'),
      _t('정의가 "F′=f" 였잖아요. 그러니까 ∫f(x)dx=F(x)+C이면 F(x)**를 미분하면** f(x)예요. 예를 들어 ∫f(x)dx=x³−3x²+5x+C이면 f(x)=3x²−6x+5가 돼요.'),
      _s('그럼 ∫(9x²+ax+4)dx=bx³−3x²+cx+5처럼 문자가 섞여 있으면?'),
      _t('양변을 x로 미분해요. 왼쪽은 안에 있는 식이 되고, 오른쪽은 일반적인 미분이에요.\n9x²+ax+4=3bx²−6x+c'),
      _s('그다음엔 같은 차수끼리 계수를 비교하면 되겠네요. a=−6, b=3, c=4!'),
      _t('맞아요. 상수항 5는 미분하면 사라지니까 계산에 들어가지 않아요.'),
      _why(['F′(x)=f(x)가 정의라서, 양변을 미분하는 것은 정의를 그대로 쓰는 거예요.', '양변이 항등식이면 같은 차수의 계수끼리 같아야 하니까 계수 비교가 가능해요.']),
      _key(['∫f(x)dx=F(x)+C이면 f(x)=F′(x)예요. 정의에서 바로 나와요.', '문자가 섞인 등식은 **양변을 미분**해서 계수를 비교해요.', '상수항은 미분하면 0이라서 계수 비교에 쓰이지 않아요.']),
    ]),
    _ox(stem: '∫f(x)dx=x³+2x+C이면 f(x)=x³+2x이다.', answer: false, explanation: 'f(x)는 부정적분을 미분한 식이에요. f(x)=3x²+2예요.'),
    _mc(stem: '∫f(x)dx=x³−3x²+5x+C일 때, f(1)의 값은?', options: const ['2', '3', '4', '5', '6'], answer: 0, explanation: 'f(x)=(x³−3x²+5x)′=3x²−6x+5이므로 f(1)=3−6+5=2예요.  오답 분석 — 3 : 부정적분의 값 F(1)이에요 (미분하지 않았어요). / 5 : f(0)이에요.'),
  ];

  // Word 02. 다항함수의 부정적분
  static List<String> _unit02() => [
    _chat('개념 1. xⁿ의 부정적분', [
      _s('미분할 땐 x³을 미분하면 3x² 이었잖아요. 거꾸로 x²을 적분하면 뭐가 돼요?'),
      _t('미분하면 x²이 되는 걸 찾는 거지요? x³을 미분하면 3x²이니까, 앞에 (1)/(3)을 곱한 (1)/(3)x³을 미분하면 x²이 돼요. 그래서 ∫x²dx=(1)/(3)x³+C예요.'),
      _s('그럼 x³의 부정적분은 (1)/(4)x⁴ 겠네요. 지수는 1 커지고, 그 커진 지수로 나눈 거예요!'),
      _t('맞아요. 일반적으로 n이 0 또는 양의 정수일 때 이렇게 정리돼요.\n∫xⁿdx=(1)/(n+1)xⁿ⁺¹+C'),
      _s('n=0이면 x⁰=1이니까 ∫1 dx=x+C이고, 이건 보통 ∫dx=x+C로 써도 돼요?'),
      _t('네요. (x)′=1이니까 맞아요.'),
      _core('핵심 문답: xⁿ의 부정적분은 무엇일까?', ['∫xⁿdx=(1)/(n+1)xⁿ⁺¹+C이다.', '지수에 1을 더하고, 그 수로 나눈다.']),
      _why(['((1)/(n+1)xⁿ⁺¹)′=(1)/(n+1)·(n+1)xⁿ=xⁿ 이기 때문이에요.', '미분은 "지수를 앞으로 내리고 지수를 1 줄이는" 일이라서, 적분은 반대로 "지수를 1 올리고 올린 지수로 나누는" 일이 돼요.']),
      _key(['∫xⁿdx=(1)/(n+1)xⁿ⁺¹+C (n은 0 또는 양의 정수)', '**지수를 1 올리고, 올린 지수로 나눈다**고 외워요.', '∫dx=∫1 dx=x+C']),
    ]),
    _ox(stem: '∫x⁴dx=x⁵+C이다.', answer: false, explanation: '지수를 올린 5로 나눠야 해요. ∫x⁴dx=(1)/(5)x⁵+C예요.'),
    _mc(stem: '∫x⁵dx와 같은 것은?', options: const ['x⁶+C', '(1)/(6)x⁶+C', '(1)/(5)x⁵+C', '(1)/(4)x⁴+C', '5x⁴+C'], answer: 1, explanation: '∫x⁵dx=(1)/(5+1)x⁵⁺¹+C=(1)/(6)x⁶+C예요.  오답 분석 — x⁶+C : 올린 지수로 나누지 않았어요. / (1)/(5)x⁵+C : 지수를 올리지 않았어요. / (1)/(4)x⁴+C : 지수를 1 줄였어요. / 5x⁴+C : x⁵을 미분한 식이에요.'),
    _chat('개념 2. 상수와 실수배의 부정적분', [
      _s('∫5 dx는 뭐예요? xⁿ이 아닌데요?'),
      _t('5는 5x⁰이라고 볼 수도 있어요. 하지만 간단히 생각해요. 미분하면 5가 되는 함수는 5x예요. 그래서 ∫5 dx=5x+C예요.'),
      _s('∫5 dx=5+C라고 쓰면 안 되겠네요. 5+C를 미분하면 0 이니까요.'),
      _t('정확해요. 그럼 ∫3x²dx처럼 계수가 있는 건?'),
      _s('3은 그냥 두고 x²만 적분하면 되지 않을까요? 3×(1)/(3)x³=x³이니까 x³+C!'),
      _t('맞아요. (kF(x))′=kF′(x)라서 상수배는 밖으로 빼도 돼요.'),
      _why(['(kx)′=k이므로 kx가 k의 부정적분이에요.', '(kF(x))′=k(F(x))′=kf(x)이므로 kF가 kf의 부정적분이에요.']),
      _key(['∫k dx=kx+C (k는 상수). ∫k dx=k가 **아니에요**.', '∫kxⁿdx=k∫xⁿdx=(k)/(n+1)xⁿ⁺¹+C', '계수는 그대로 두고 xⁿ 부분만 적분해요.']),
    ]),
    _ox(stem: '∫5 dx=5+C이다.', answer: false, explanation: '(5+C)′=0이에요. (5x)′=5이므로 ∫5 dx=5x+C예요.'),
    _ox(stem: '∫3x²dx=3∫x²dx이다.', answer: true, explanation: '상수배는 적분 밖으로 뺄 수 있어요.'),
    _mc(stem: '∫7 dx와 같은 것은?', options: const ['x+C', '7+C', '(7)/(2)x²+C', '7x²+C', '7x+C'], answer: 4, explanation: '(7x)′=7이므로 ∫7 dx=7x+C예요.  오답 분석 — x+C : 미분하면 1이에요. / 7+C : (7+C)′=0이라서 부정적분이 아니에요. / (7)/(2)x²+C : 미분하면 7x예요. / 7x²+C : 미분하면 14x예요.'),
    _chat('개념 3. 항이 여러 개인 다항함수의 적분', [
      _s('항이 여러 개이면 어떻게 해요? ∫(x²+2x)dx 같은 거.'),
      _t('항마다 따로 적분해서 더하면 돼요. (F+G)′=F′+G′라서 합과 차도 항별로 적분할 수 있어요.\n∫(x²+2x)dx=∫x²dx+∫2x dx=((1)/(3)x³+C₁)+(x²+C₂)'),
      _s('그럼 적분상수가 C₁, C₂ 두 개나 생겼네요?'),
      _t('C₁+C₂도 어떤 상수니까 **하나의 C로 합쳐서** 써요. ∫(x²+2x)dx=(1)/(3)x³+x²+C예요.'),
      _why(['C₁+C₂는 임의의 상수의 합이라서 결국 임의의 상수예요. 그래서 C로 합쳐도 같은 집합이에요.', '항별로 미분해서 맞는지 확인하면 틀릴 일이 없어요.']),
      _key(['합·차는 **항별로 적분**해요.', '적분상수는 항마다 쓰지 않고 마지막에 C **하나만** 붙여.', '예: ∫(6x²−4x+1)dx=2x³−2x²+x+C']),
    ]),
    _ox(stem: '항이 세 개인 다항함수를 적분할 때는 적분상수를 세 개 써야 한다.', answer: false, explanation: '적분상수는 하나의 C로 합쳐서 마지막에 한 번만 써요.'),
    _ox(stem: '∫(x²+x)dx=∫x²dx+∫x dx이다.', answer: true, explanation: '합은 항별로 적분할 수 있어요.'),
    _mc(stem: '∫(6x²−4x+1)dx와 같은 것은?', options: const ['2x³−4x²+x+C', '12x−4+C', '2x³−2x²+C', '2x³−2x²+x+C', '2x³−2x²+1+C'], answer: 3, explanation: '항별로 적분하면 2x³−2x²+x+C예요.  오답 분석 — 2x³−4x²+x+C : −4x 항을 −4x²로 계산했어요 (나누기를 빠뜨렸어요). / 12x−4+C : 피적분함수를 미분한 식이에요. / 2x³−2x²+C : 상수항 1의 적분 x를 빠뜨렸어요. / 2x³−2x²+1+C : 상수항 1을 그대로 두었어요.'),
    _chat('개념 4. 적분한 결과를 읽기', [
      _s('적분 결과가 주어졌을 땐 어떻게 해요? 예를 들어 ∫f(x)dx=2x³−x²+C이면 f(x)는?'),
      _t('정의를 떠올려 봐요. F′(x)=f(x) 였지요? 부정적분을 **미분하면** f(x)예요. 그러니까 f(x)=6x²−2x예요.'),
      _s('그럼 계수가 분수나 음수인 경우도 같은 규칙이에요?'),
      _t('당연하지요. 예를 들어 ∫(−6x²+3x)dx는 −6·(1)/(3)x³+3·(1)/(2)x²=−2x³+(3)/(2)x²이니까 −2x³+(3)/(2)x²+C예요. 부호를 꼭 같이 가지고 가.'),
      _why(['적분은 미분의 반대라서, 적분한 결과를 미분하면 처음 식으로 돌아와요.', '계산 실수를 찾을 때 가장 믿을 만한 방법이 미분이에요.']),
      _key(['∫f(x)dx=F(x)+C이면 f(x)=F′(x)예요.', '계수가 음수·분수여도 규칙은 같아요. 부호를 같이 가지고 가.', '계산이 끝나면 미분해서 맞는지 확인하는 습관을 들여요.']),
    ]),
    _ox(stem: '∫f(x)dx=2x³−x²+C이면 f(x)=6x²−2x이다.', answer: true, explanation: '부정적분을 미분하면 f(x)예요. (2x³−x²)′=6x²−2x예요.'),
    _mc(stem: '∫(−6x²+3x)dx와 같은 것은?', options: const ['−6x³+3x²+C', '2x³−(3)/(2)x²+C', '−2x³+(3)/(2)x²+C', '−2x³+3x²+C', '−12x+3+C'], answer: 2, explanation: '−6·(1)/(3)x³+3·(1)/(2)x²=−2x³+(3)/(2)x²이므로 −2x³+(3)/(2)x²+C예요.  오답 분석 — −6x³+3x²+C : 나누기를 모두 빠뜨렸어요. / 2x³−(3)/(2)x²+C : 부호를 잘못 가지고 갔어요. / −2x³+3x²+C : 3x 항을 3x²으로 계산했어요 (나누기를 빠뜨렸어요). / −12x+3+C : 피적분함수를 미분한 식이에요.'),
  ];

  // Word 03. 부정적분의 성질
  static List<String> _unit03() => [
    _chat('개념 1. 실수배·합·차는 쪼갤 수 있고 곱은 쪼갤 수 없다', [
      _s('∫(x²+2x)dx를 항별로 적분했잖아요. 함수가 f(x), g(x)로 주어져도 똑같이 해도 돼요?'),
      _t('돼요. (F+G)′=F′+G′, (kF)′=kF′ 이기 때문이에요. 그래서 부정적분은 다음 성질을 가져요.\n∫kf(x)dx=k∫f(x)dx,    ∫(f(x)±g(x))dx=∫f(x)dx±∫g(x)dx'),
      _s('그럼 곱도 ∫f(x)g(x)dx=∫f(x)dx×∫g(x)dx로 쪼개면 안 될까요?'),
      _t('그건 안 돼요. 직접 확인해봐요. f(x)=g(x)=x이면 ∫x·x dx=(1)/(3)x³+C 인데, ∫x dx×∫x dx=(1)/(2)x²×(1)/(2)x²=(1)/(4)x⁴으로 달라요.'),
      _s('진짜 다르네요. 곱은 나중에 어떻게 하는데요?'),
      _t('곱은 **전개해서 합으로 만든 뒤** 적분하는 방법을 개념 3 에서 배워요.'),
      _core('핵심 문답: 곱도 쪼개서 적분할 수 있을까?', ['아니다. ∫f(x)g(x)dx≠∫f(x)dx×∫g(x)dx이다.', '쪼갤 수 있는 것은 실수배·합·차뿐이다.']),
      _why(['합·상수배는 미분에서도 성립하기 때문에 적분에서도 성립해요.', '곱은 미분에서도 (fg)′≠f′g′예요. 곱의 미분이 복잡했던 만큼 곱의 적분도 쉽게 쪼개지지 않아요.']),
      _key(['∫kf(x)dx=k∫f(x)dx (상수배는 밖으로)', '∫(f(x)±g(x))dx=∫f(x)dx±∫g(x)dx (합·차는 쪼개기)', '**곱·몫은 쪼갤 수 없어요.** ∫f(x)g(x)dx≠∫f(x)dx×∫g(x)dx']),
    ]),
    _ox(stem: '∫f(x)g(x)dx=∫f(x)dx×∫g(x)dx이다.', answer: false, explanation: 'f=g=x이면 왼쪽은 (1)/(3)x³, 오른쪽은 (1)/(4)x⁴이어서 달라요. 곱은 쪼갤 수 없어요.'),
    _ox(stem: '∫(2f(x)−3g(x))dx=2∫f(x)dx−3∫g(x)dx이다.', answer: true, explanation: '상수배는 밖으로 빼고, 차는 쪼갤 수 있어요.'),
    _mc(stem: '∫f(x)dx=x³+2x+C일 때, ∫(2f(x)+1)dx와 같은 것은?', options: const ['2x³+5x+C', '6x²+4+C', 'x³+3x+C', '2x³+4x+1+C', '2x³+4x+C'], answer: 0, explanation: '∫(2f(x)+1)dx=2∫f(x)dx+∫1 dx=2(x³+2x)+x+C=2x³+5x+C예요.  오답 분석 — 6x²+4+C : 미분한 식이에요. / x³+3x+C : 2 배를 빠뜨렸어요. / 2x³+4x+1+C : 상수 1을 그대로 두었어요. / 2x³+4x+C : 상수항 1의 적분 x를 빠뜨렸어요.'),
    _chat('개념 2. 미분과 적분을 이어서 하면', [
      _s('적분하고 미분하는 순서가 바뀌면 결과가 달라지나요?'),
      _t('달라져요. 먼저 적분하고 나서 미분하면 +C가 미분에서 사라지기 때문에 처음 식 그대로예요.\n(d)/(dx)∫f(x)dx=f(x)'),
      _s('그럼 반대로 미분하고 나서 적분하면 처음 식 그대로 돌아와요?'),
      _t('아니에요. 미분하면서 사라졌던 상수가 되살아나지 않아서 +C가 붙어요.\n∫(d)/(dx)f(x) dx=f(x)+C'),
      _s('∫f′(x)dx=f(x)+C라는 거네요. 그럼 ∫f(x)dx=x³+2x²+C일 때 ∫(f(x)+f′(x))dx는 어떻게 구해요?'),
      _t('f(x)=3x²+4x이고, ∫f′(x)dx=f(x)+C=3x²+4x+C예요. 합치면 x³+2x²+3x²+4x+C=x³+5x²+4x+C예요.'),
      _why(['F′=f인 F가 부정적분이니까 ∫f dx를 미분하면 F′=f가 돼요.', 'f′의 부정적분은 "미분하면 f′가 되는 함수"인데 f에 상수를 더한 것은 모두 해당해요.']),
      _key(['(d)/(dx)∫f(x)dx=f(x) (C는 미분에서 사라져요)', '∫f′(x)dx=f(x)+C (C를 꼭 붙여)', '∫f(x)dx=F(x)+C이면 f(x)=F′(x)라는 것을 이용해요.']),
    ]),
    _ox(stem: '(d)/(dx)∫f(x)dx=f(x)이다.', answer: true, explanation: '부정적분을 미분하면 f(x)가 돼요.'),
    _ox(stem: '∫f′(x)dx=f(x)이다.', answer: false, explanation: '적분상수가 필요해서 ∫f′(x)dx=f(x)+C예요.'),
    _mc(stem: 'f(x)=x³−x일 때, ∫f′(x)dx와 같은 것은?', options: const ['6x+C', '3x²−1+C', '(1)/(4)x⁴−(1)/(2)x²+C', 'x³+x²−x+C', 'x³−x+C'], answer: 4, explanation: '∫f′(x)dx=f(x)+C=x³−x+C예요.  오답 분석 — 6x+C : f′를 한 번 더 미분했어요. / 3x²−1+C : f′를 그대로 썼어요 (적분하지 않았어요). / (1)/(4)x⁴−(1)/(2)x²+C : f를 적분했어요 (f′가 아니에요). / x³+x²−x+C : 관계없는 항 x²이 붙었어요.'),
    _chat('개념 3. 식을 정리한 뒤 적분하기', [
      _s('∫(x+1)²(x−2)dx처럼 곱으로 되어 있으면 어떻게 해요? 곱은 쪼갤 수 없다고 했잖아요.'),
      _t('그래서 **전개해서 합 꼴로 만든 뒤** 항별로 적분해요. (x+1)²(x−2)=(x²+2x+1)(x−2)=x³−3x−2예요.\n∫(x+1)²(x−2)dx=∫(x³−3x−2)dx=(1)/(4)x⁴−(3)/(2)x²−2x+C'),
      _s('분수 모양이면? ∫(x²−1)/(x−1)dx 같은 거.'),
      _t('분자를 인수분해해서 약분해요. (x²−1)/(x−1)=((x−1)(x+1))/(x−1)=x+1 (x≠1) 이니까 ∫(x+1)dx=(1)/(2)x²+x+C예요.'),
      _s('문자가 두 개인 것도 있던데, ∫(2x+3t)dt 같은 거?'),
      _t('dt이니까 t로 적분하고 x는 상수예요. ∫(2x+3t)dt=2xt+(3)/(2)t²+C예요.'),
      _why(['곱은 쪼갤 수 없지만 전개하면 합이 되고, 합은 항별로 적분할 수 있기 때문이에요.', '약분은 x≠1인 모든 x에서 두 식이 같기 때문에 문제 없어요.']),
      _key(['곱·거듭제곱은 **전개**해서 합 꼴로 만든 뒤 적분해요.', '분수식은 **인수분해 → 약분**한 뒤 적분해요.', 'dx가 아닌 다른 문자(적분변수가 아닌 문자)는 **상수**로 봐요.']),
    ]),
    _ox(stem: '∫(x²−4)/(x−2)dx=∫(x+2)dx이다. (단, x≠2)', answer: true, explanation: '((x−2)(x+2))/(x−2)=x+2로 약분한 뒤 적분해도 같아요.'),
    _ox(stem: '∫2x dt=x²+C이다.', answer: false, explanation: 'dt이므로 t가 적분변수이고 x는 상수예요. ∫2x dt=2xt+C예요.'),
    _mc(stem: '∫(x+2)(x−1)dx와 같은 것은?', options: const ['x³+x²−2x+C', '(1)/(3)x³+(1)/(2)x²−2x+C', '2x+1+C', '(1)/(3)x³+(1)/(2)x²−2+C', '(1)/(3)x³−2x+C'], answer: 1, explanation: '(x+2)(x−1)=x²+x−2이므로 ∫(x²+x−2)dx=(1)/(3)x³+(1)/(2)x²−2x+C예요.  오답 분석 — x³+x²−2x+C : 나누기를 빠뜨렸어요. / 2x+1+C : 곱 (x+2)(x−1)을 미분했어요. / (1)/(3)x³+(1)/(2)x²−2+C : 상수항 −2의 적분 −2x를 빠뜨렸어요. / (1)/(3)x³−2x+C : (x+2)(x−1)을 x²−2로 전개했어요.'),
  ];

}
