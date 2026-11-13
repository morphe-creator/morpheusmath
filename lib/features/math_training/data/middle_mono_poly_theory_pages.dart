import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

/// 중등 식의 계산(M-MONO-01~08, M-POLY-01~11) 개념 정리.
///
/// 기존 수와 연산 개념정리와 같은 좌측 요점 / 우측 설명 형식을 사용한다.
/// 각 단원은 ① 출발점 ② 핵심 규칙 ③ 풀이 순서 ④ 예시 ⑤ 실수 ⑥ 정리의
/// 6쪽으로 구성해, 문제 생성기의 설명 문구와도 자연스럽게 이어지도록 했다.
class MiddleMonoPolyTheoryPages {
  MiddleMonoPolyTheoryPages._();

  static String d(String left, String right) =>
      DualPaneText.encode(left, right);

  static bool hasTheory(String levelId) => _topics.containsKey(levelId);

  static String headerTitle(String levelId) =>
      _topics[levelId]?.title ?? '식의 계산 · 개념 정리';

  static List<String> pagesFor(String levelId) {
    final topic = _topics[levelId];
    return topic == null ? const [] : _build(topic);
  }

  static List<String> _build(_TheoryTopic t) => [
    d(
      '【1. ${t.title}】\n'
          '${t.start}\n'
          '한 줄: ${t.oneLine}',
      '${t.startExplain}\n'
          '식은 숫자만 계산할 때와 달리 문자와 부호를 함께 읽어야 합니다. '
          '먼저 ${t.focus}을(를) 확인하면 계산 순서를 놓치지 않습니다.',
    ),
    d(
      '【2. 핵심 규칙】\n'
          '${t.rule}\n'
          '한 줄: 규칙을 식의 모양에 맞춰 적용한다',
      '${t.ruleExplain}\n'
          '문자가 같다는 것은 문자 이름뿐 아니라 각 문자의 지수까지 같다는 뜻입니다. '
          '계수와 문자를 따로 살펴본 뒤 마지막에 한 덩어리로 씁니다.',
    ),
    d(
      '【3. 풀이 순서】\n'
          '① ${t.step1}\n'
          '② ${t.step2}\n'
          '③ ${t.step3}',
      '계산 중간에 부호를 생략하지 말고, 같은 문자를 한 번만 정리하세요. '
          '마지막 결과를 원래 식에 대입하거나 역산하면 계산이 맞는지 확인할 수 있습니다.',
    ),
    d(
      '【4. 예시】\n'
          '${t.example}\n'
          '한 줄: ${t.exampleLine}',
      '예시의 핵심은 답만 외우는 것이 아니라 각 줄에서 어떤 규칙을 썼는지 표시하는 것입니다. '
          '${t.exampleExplain}',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '${t.mistake}\n'
          '한 줄: ${t.mistakeLine}',
      '부호가 있는 식은 괄호를 사용해 묶어 읽으세요. 특히 뺄셈은 뒤의 모든 항의 부호를 바꾸는지, '
          '나눗셈은 계수와 지수를 각각 나누는지 확인해야 합니다.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '${t.summary}\n'
          '다음: ${t.next}\n'
          '한 줄: 규칙을 말한 뒤 계산한다',
      '이 단원은 다음 단원에서 배울 식의 계산을 위한 기본 언어입니다. '
          '문제에서 문자·계수·지수·부호를 차례로 찾아 말해 보면 계산 실수가 줄어듭니다.\n'
          '「문제 시작」으로 연습!',
    ),
  ];

  static const _topics = <String, _TheoryTopic>{
    'M-MONO-01': _TheoryTopic(
      title: '문자의 곱셈',
      start: '숫자 대신 문자를 곱해도 같은 곱셈이다',
      startExplain: '문자 a, b는 아직 값이 정해지지 않은 수를 나타냅니다.',
      oneLine: '문자는 곱셈 기호를 생략해 붙여 쓴다',
      focus: '계수와 문자의 곱',
      rule: 'a×b=ab, 3×x=3x, x×x=x²',
      ruleExplain: '문자끼리 곱할 때 ×를 생략하고, 같은 문자가 두 번 곱해지면 지수 2로 씁니다.',
      step1: '계수와 문자를 구분한다',
      step2: '곱셈 기호를 생략해 문자를 붙인다',
      step3: '같은 문자는 지수로 간단히 쓴다',
      example: '2×a×b=2ab\n x×x×y=x²y',
      exampleLine: '곱한 횟수는 지수로 나타낸다',
      exampleExplain: 'x는 두 번, y는 한 번 나타나므로 x²y가 됩니다.',
      mistake: 'a+b를 ab로 바꾸기\n x×x를 2x로 쓰기',
      mistakeLine: '덧셈과 곱셈은 다른 연산이다',
      summary: '×는 생략하고 같은 문자는 지수로 묶는다',
      next: '단항식의 계수·차수',
    ),
    'M-MONO-02': _TheoryTopic(
      title: '단항식의 계수·차수',
      start: '항 하나로 이루어진 식을 단항식이라고 한다',
      startExplain: '3x², -5ab, 7처럼 더하기나 빼기로 나뉘지 않은 식이 단항식입니다.',
      oneLine: '계수는 숫자, 차수는 지수의 합',
      focus: '숫자 부분과 문자 부분',
      rule: '단항식 -4x²y의 계수는 -4, 차수는 2+1=3',
      ruleExplain: '계수는 문자 앞의 수이고, 차수는 모든 문자의 지수를 더한 값입니다. 문자가 없으면 차수는 0입니다.',
      step1: '문자 앞의 부호까지 계수로 읽는다',
      step2: '각 문자에 붙은 지수를 찾는다',
      step3: '지수를 더해 차수를 구한다',
      example: '-3a²b³의 계수=-3\n 차수=2+3=5',
      exampleLine: '계수는 부호 포함, 차수는 지수 합',
      exampleExplain: '앞의 -는 계수에 포함되고, a와 b의 지수는 2와 3이므로 전체 차수는 5입니다.',
      mistake: '계수를 3으로만 읽기\n 차수를 가장 큰 지수 하나로 읽기',
      mistakeLine: '부호를 빼지 말고 지수는 모두 더한다',
      summary: '계수=문자 앞 수, 차수=문자 지수의 합',
      next: '단항식의 곱셈',
    ),
    'M-MONO-03': _TheoryTopic(
      title: '단항식 곱셈 · 부호와 다변수',
      start: '계수는 계수끼리, 같은 문자는 같은 문자끼리 곱한다',
      startExplain: '단항식의 곱셈은 숫자 계산과 문자 계산을 나누어 처리하면 복잡하지 않습니다.',
      oneLine: '계수는 곱하고 지수는 더한다',
      focus: '계수의 부호와 문자별 지수',
      rule: 'axᵐ×bxⁿ=abxᵐ⁺ⁿ',
      ruleExplain: '같은 밑의 거듭제곱을 곱하면 지수를 더합니다. 서로 다른 문자는 각각 그대로 붙입니다.',
      step1: '계수의 부호와 절댓값을 곱한다',
      step2: '같은 문자끼리 지수를 더한다',
      step3: '서로 다른 문자를 빠짐없이 붙인다',
      example: '(-2x²y)×(3xy³)=-6x³y⁴',
      exampleLine: '(-2)×3=-6, x²×x=x³, y×y³=y⁴',
      exampleExplain: '계수는 -6이고, x의 지수는 2+1, y의 지수는 1+3입니다.',
      mistake: '지수를 곱하거나 계수처럼 더하기\n 음수×양수를 양수로 쓰기',
      mistakeLine: '곱셈에서는 지수를 더하고 부호를 먼저 정한다',
      summary: '계수끼리 곱하고 같은 문자의 지수를 더한다',
      next: '단항식의 나눗셈',
    ),
    'M-MONO-04': _TheoryTopic(
      title: '단항식 나눗셈 · 부호와 다변수',
      start: '나눗셈은 분자와 분모의 같은 인자를 약분하는 일이다',
      startExplain: '곱셈의 반대이므로 계수는 나누고 같은 문자끼리 지수를 뺍니다.',
      oneLine: '계수는 나누고 지수는 뺀다',
      focus: '분자·분모의 계수와 같은 문자',
      rule: 'axᵐ÷bxⁿ=(a÷b)xᵐ⁻ⁿ',
      ruleExplain: '분자의 지수에서 분모의 지수를 빼며, 음수 지수가 나오면 분모로 옮겨 표현합니다.',
      step1: '부호를 포함해 계수를 나눈다',
      step2: '같은 문자의 지수를 분자-분모 순서로 뺀다',
      step3: '지수가 0이면 그 문자는 지운다',
      example: '12x⁵y² ÷ (-3x²y)=-4x³y',
      exampleLine: '12÷(-3)=-4, x⁵⁻²=x³, y²⁻¹=y',
      exampleExplain: '약분할 수 있는 문자만 비교하고, 서로 다른 문자는 나눗셈의 위치를 유지합니다.',
      mistake: '지수를 더하기\n 분모의 음수 부호를 잊기',
      mistakeLine: '나눗셈에서는 위 지수에서 아래 지수를 뺀다',
      summary: '계수는 나누고 같은 문자의 지수는 뺀다',
      next: '단항식의 거듭제곱',
    ),
    'M-MONO-05': _TheoryTopic(
      title: '단항식 거듭제곱 · 괄호와 다변수',
      start: '거듭제곱은 같은 단항식을 여러 번 곱하는 것이다',
      startExplain: '(2x²y)³은 2x²y를 세 번 곱한다는 뜻입니다.',
      oneLine: '계수도 지수, 문자 지수도 지수와 곱한다',
      focus: '괄호 안 전체와 바깥 지수',
      rule: '(axᵐyⁿ)ᵖ=aᵖxᵐᵖyⁿᵖ',
      ruleExplain: '괄호 밖의 지수는 계수와 괄호 안 모든 문자에 각각 곱합니다.',
      step1: '괄호 안 전체에 바깥 지수가 적용됨을 확인한다',
      step2: '계수와 각 문자의 지수를 계산한다',
      step3: '음수 계수라면 바깥 지수의 홀짝을 확인한다',
      example: '(-2x²y)³=-8x⁶y³',
      exampleLine: '(-2)³=-8, x²·³=x⁶, y¹·³=y³',
      exampleExplain: '음수는 홀수 번 곱해져 음수로 남고, 각 문자 지수는 3배가 됩니다.',
      mistake: '괄호 밖 지수를 문자에만 적용\n (a+b)²를 a²+b²로 쓰기',
      mistakeLine: '괄호 안 전체가 지수의 대상이다',
      summary: '거듭제곱의 거듭제곱은 지수를 곱한다',
      next: '곱셈·나눗셈 혼합',
    ),
    'M-MONO-06': _TheoryTopic(
      title: '곱셈·나눗셈 혼합 · 부호와 괄호',
      start: '혼합 계산은 곱셈과 나눗셈을 왼쪽부터 처리한다',
      startExplain: '단항식이 여러 개 이어져도 계수와 문자 부분을 나누어 보면 순서가 보입니다.',
      oneLine: '괄호를 먼저 읽고 곱셈·나눗셈을 왼쪽부터',
      focus: '연산 순서와 부호',
      rule: '곱셈·나눗셈은 같은 우선순위이므로 왼쪽에서 오른쪽',
      ruleExplain: '괄호가 있으면 괄호 안을 먼저 계산하고, 그다음 곱셈과 나눗셈을 왼쪽부터 계산합니다.',
      step1: '괄호와 분수의 분자·분모를 확인한다',
      step2: '계수의 부호를 정한다',
      step3: '문자별 지수를 더하거나 뺀다',
      example: '(6x³y ÷ 2xy) × (-y²)=-3x²y²',
      exampleLine: '먼저 6x³y÷2xy=3x², 이후 -y²를 곱한다',
      exampleExplain: '왼쪽 계산을 먼저 끝내면 계수와 지수의 흐름을 한 줄로 확인할 수 있습니다.',
      mistake: '나눗셈을 먼저 모두 처리한다고 생각하기\n 부호를 마지막에 추측하기',
      mistakeLine: '순서와 부호를 계산 전에 표시한다',
      summary: '괄호 확인 → 왼쪽부터 곱셈·나눗셈 → 지수 정리',
      next: '식의 값',
    ),
    'M-MONO-07': _TheoryTopic(
      title: '식의 값 · 단항식 대입',
      start: '문자에 수를 넣어 식이 나타내는 값을 구한다',
      startExplain: '문자를 주어진 수로 바꾸는 것을 대입이라고 합니다. 음수는 반드시 괄호로 묶습니다.',
      oneLine: '대입하고, 괄호를 유지한 채 계산한다',
      focus: '문자에 넣을 값과 지수',
      rule: '3x²에 x=-2를 대입하면 3×(-2)²=12',
      ruleExplain: '대입한 수가 음수이면 원래 지수와 부호의 관계가 드러나도록 괄호를 씁니다.',
      step1: '문자마다 주어진 값을 확인한다',
      step2: '값을 괄호로 대입한다',
      step3: '거듭제곱부터 계산한 뒤 곱한다',
      example: '-2a²b, a=-3, b=2\n= -2×(-3)²×2=-36',
      exampleLine: '(-3)²=9이므로 -2×9×2=-36',
      exampleExplain: '식 앞의 -2와 제곱된 (-3)²의 양수 여부를 분리해서 계산합니다.',
      mistake: '-3²를 (-3)²로 착각\n 대입한 음수의 괄호를 생략',
      mistakeLine: '대입한 음수는 항상 괄호로 묶는다',
      summary: '대입 → 괄호 유지 → 거듭제곱 → 곱셈·나눗셈',
      next: '단항식 활용',
    ),
    'M-MONO-08': _TheoryTopic(
      title: '단항식 활용',
      start: '문자식은 넓이·속력·가격처럼 반복되는 양을 나타낸다',
      startExplain: '상황의 규칙을 먼저 단항식으로 만들면 여러 값을 같은 방법으로 계산할 수 있습니다.',
      oneLine: '단위와 의미를 정한 뒤 문자식으로 나타낸다',
      focus: '문제의 양과 단위',
      rule: '직사각형 넓이=가로×세로, 총량=1개당 양×개수',
      ruleExplain: '문자가 무엇을 뜻하는지 정하고, 상황에 맞는 기본 공식을 골라 곱셈식으로 표현합니다.',
      step1: '구하려는 양과 문자의 뜻을 찾는다',
      step2: '기본 관계를 단항식으로 세운다',
      step3: '값을 대입하고 단위를 붙여 확인한다',
      example: '한 변이 3x인 정사각형의 넓이=(3x)²=9x²',
      exampleLine: '넓이=가로×세로이므로 (3x)×(3x)',
      exampleExplain: '길이의 단위가 두 번 곱해지므로 넓이의 단위도 제곱이 됩니다.',
      mistake: '길이와 넓이의 공식을 섞기\n 단위를 빼먹기',
      mistakeLine: '식의 계산과 단위의 의미를 함께 확인한다',
      summary: '상황의 관계를 단항식으로 만들고 대입한다',
      next: '동류항 찾기',
    ),
    'M-POLY-01': _TheoryTopic(
      title: '동류항 찾기',
      start: '문자 부분이 완전히 같은 항끼리 동류항이다',
      startExplain: '2x²와 -5x²는 계수는 다르지만 문자 부분 x²가 같아 합칠 수 있습니다.',
      oneLine: '문자와 지수가 모두 같은지 확인한다',
      focus: '항의 문자 부분과 지수',
      rule: '3x²y와 -x²y는 동류항, x²와 x는 동류항이 아니다',
      ruleExplain: '계수는 달라도 되지만 문자 이름과 각각의 지수가 모두 같아야 합니다.',
      step1: '항을 계수와 문자 부분으로 나눈다',
      step2: '문자 이름을 비교한다',
      step3: '각 문자의 지수까지 비교한다',
      example: '2x²y, -3yx², 5xy² 중 동류항은 2x²y와 -3yx²',
      exampleLine: '곱셈 순서가 달라도 문자 부분은 x²y로 같다',
      exampleExplain: 'xy²는 x의 지수와 y의 지수가 달라 동류항이 아닙니다.',
      mistake: '문자가 하나라도 같으면 동류항이라고 하기\n 지수를 무시하기',
      mistakeLine: '문자 이름과 지수를 모두 본다',
      summary: '동류항은 문자 부분이 같은 항이다',
      next: '동류항 정리',
    ),
    'M-POLY-02': _TheoryTopic(
      title: '동류항 정리',
      start: '동류항은 계수만 계산해 하나의 항으로 합친다',
      startExplain: '사과 2개와 사과 3개를 합치듯, 같은 문자 부분의 계수만 계산합니다.',
      oneLine: '문자 부분은 그대로, 계수만 더하고 뺀다',
      focus: '같은 문자 부분의 계수',
      rule: '3x²-5x²=-2x², 4ab+ab=5ab',
      ruleExplain: '동류항의 문자 부분을 공통으로 두고 계수끼리 계산합니다.',
      step1: '동류항끼리 묶는다',
      step2: '문자 부분을 공통으로 둔다',
      step3: '계수를 계산해 한 항으로 쓴다',
      example: '2x²+3x-5x²+x=-3x²+4x',
      exampleLine: '(2-5)x²+(3+1)x로 묶는다',
      exampleExplain: '차수가 다른 x²와 x는 서로 합치지 않고 각각 남겨 둡니다.',
      mistake: '문자와 계수를 함께 더하기\n x²와 x를 합치기',
      mistakeLine: '계수만 계산하고 문자 부분은 보존한다',
      summary: '동류항끼리 묶어 계수만 계산한다',
      next: '다항식의 덧셈',
    ),
    'M-POLY-03': _TheoryTopic(
      title: '다항식 덧셈',
      start: '다항식의 덧셈은 괄호를 없애고 동류항을 정리하는 일이다',
      startExplain: '다항식은 여러 항의 합으로 이루어져 있으므로 항을 빠짐없이 옮기는 것이 먼저입니다.',
      oneLine: '괄호를 열고 동류항끼리 더한다',
      focus: '각 항의 부호와 동류항',
      rule: '(2x²+3x)+(x²-5x)=3x²-2x',
      ruleExplain: '덧셈 괄호 앞에는 부호 변화가 없으므로 항을 그대로 내려 적습니다.',
      step1: '두 다항식의 괄호를 연다',
      step2: '같은 차수의 항끼리 세로 또는 가로로 맞춘다',
      step3: '계수를 더해 정리한다',
      example: '(3a²-2a+1)+(a²+5a-4)=4a²+3a-3',
      exampleLine: '3a²+a², -2a+5a, 1-4를 각각 계산',
      exampleExplain: '차수가 같은 항끼리만 한 줄씩 묶으면 누락을 줄일 수 있습니다.',
      mistake: '두 번째 괄호의 부호를 임의로 바꾸기\n 차수가 다른 항을 합치기',
      mistakeLine: '덧셈 괄호는 부호를 그대로 내려 적는다',
      summary: '덧셈은 괄호 제거 후 동류항 정리',
      next: '다항식의 뺄셈',
    ),
    'M-POLY-04': _TheoryTopic(
      title: '다항식 뺄셈',
      start: '다항식의 뺄셈은 뒤 괄호 안 모든 항의 부호를 바꾸는 일이다',
      startExplain: 'A-B는 A+(-B)와 같으므로 두 번째 다항식 전체의 반대 부호를 취합니다.',
      oneLine: '뺄셈 괄호를 열 때 모든 부호를 바꾼다',
      focus: '두 번째 괄호의 각 항 부호',
      rule: '(2x²+3x)-(x²-5x)=x²+8x',
      ruleExplain: '-(x²-5x)는 -x²+5x가 됩니다. 괄호 안 항이 여러 개라면 모두 바뀝니다.',
      step1: '뺄셈 뒤 다항식을 괄호로 확인한다',
      step2: '괄호 앞 -를 모든 항에 분배한다',
      step3: '동류항을 정리한다',
      example: '(4a²-a+2)-(a²+3a-5)=3a²-4a+7',
      exampleLine: '4a²-a+2-a²-3a+5로 바꾼다',
      exampleExplain: '두 번째 괄호의 +3a와 -5도 각각 -3a, +5로 바뀝니다.',
      mistake: '첫 항의 부호만 바꾸기\n -(-5)를 -5로 두기',
      mistakeLine: '괄호 앞 마이너스는 모든 항에 적용한다',
      summary: '뺄셈=반대 다항식의 덧셈',
      next: '괄호 풀기',
    ),
    'M-POLY-05': _TheoryTopic(
      title: '괄호 풀기',
      start: '괄호는 앞의 부호나 수가 안쪽 항에 미치는 영향을 보여준다',
      startExplain: '괄호를 없애기 전에 괄호 앞이 +인지 -, 또는 어떤 수인지 확인합니다.',
      oneLine: '+는 그대로, -는 모두 반대로',
      focus: '괄호 앞의 부호와 계수',
      rule: '+(a-b)=a-b, -(a-b)=-a+b',
      ruleExplain: '괄호 앞의 +1은 그대로, -1은 안의 모든 항에 곱해집니다.',
      step1: '괄호 앞의 수와 부호를 찾는다',
      step2: '분배법칙으로 안쪽 각 항에 곱한다',
      step3: '괄호를 없앤 뒤 동류항을 정리한다',
      example: '3x-(2x-5)=3x-2x+5=x+5',
      exampleLine: '-가 2x와 -5 모두에 작용한다',
      exampleExplain: '마지막 항은 -(-5)=+5가 되어 부호가 바뀝니다.',
      mistake: '-를 첫 항에만 적용\n 괄호를 없애면서 항을 빠뜨리기',
      mistakeLine: '괄호 안 항 수만큼 결과에도 항이 남는다',
      summary: '괄호 앞 인수를 모든 항에 분배한다',
      next: '분배법칙',
    ),
    'M-POLY-06': _TheoryTopic(
      title: '분배법칙',
      start: '분배법칙은 하나의 수를 괄호 안 모든 항에 곱하는 규칙이다',
      startExplain: 'a(b+c)는 ab+ac와 같습니다. 바깥 인수가 안쪽 항마다 한 번씩 갑니다.',
      oneLine: '밖의 수를 안의 모든 항에 곱한다',
      focus: '바깥 인수와 안쪽 각 항',
      rule: 'k(a+b)=ka+kb',
      ruleExplain: '분배법칙은 괄호를 푸는 가장 기본적인 방법이며, 부호도 인수의 일부로 함께 분배됩니다.',
      step1: '바깥 인수를 확인한다',
      step2: '첫 항과 둘째 항에 각각 곱한다',
      step3: '동류항이 있으면 정리한다',
      example: '-3(2x-4)=-6x+12',
      exampleLine: '-3×2x=-6x, -3×(-4)=+12',
      exampleExplain: '음수×음수는 양수이므로 상수항의 부호를 특히 확인합니다.',
      mistake: '바깥 수를 한 항에만 곱하기\n -3×(-4)를 -12로 쓰기',
      mistakeLine: '항마다 선을 그어 분배하면 안전하다',
      summary: '분배법칙=괄호 안 모든 항에 같은 인수를 곱하기',
      next: '괄호가 두 개인 분배법칙',
    ),
    'M-POLY-07': _TheoryTopic(
      title: '분배법칙 · 괄호 2개',
      start: '괄호가 두 개면 한 괄호의 각 항을 다른 괄호 전체에 분배한다',
      startExplain: '(x+a)(x+b)는 x와 a를 각각 x+b에 곱하는 구조입니다.',
      oneLine: '첫 괄호의 모든 항과 둘째 괄호의 모든 항을 빠짐없이 곱한다',
      focus: '두 괄호의 항 조합',
      rule: '(a+b)(c+d)=ac+ad+bc+bd',
      ruleExplain: '첫 괄호의 두 항이 둘째 괄호의 두 항과 각각 만나므로 네 곱이 생깁니다.',
      step1: '첫 괄호의 첫 항을 둘째 괄호에 분배한다',
      step2: '첫 괄호의 다음 항도 둘째 괄호에 분배한다',
      step3: '네 항을 동류항 정리한다',
      example: '(x+2)(x+3)=x²+3x+2x+6=x²+5x+6',
      exampleLine: 'x×x, x×3, 2×x, 2×3의 네 칸',
      exampleExplain: '가운데 두 항이 동류항이 되어 5x로 합쳐집니다.',
      mistake: 'x×3 또는 2×x를 빠뜨리기\n 상수항을 누락하기',
      mistakeLine: '2×2라면 4개의 곱을 만든다',
      summary: '두 괄호의 모든 항 조합을 곱한 뒤 정리한다',
      next: '음의 상수가 있는 분배법칙',
    ),
    'M-POLY-08': _TheoryTopic(
      title: '분배법칙 · 음의 상수',
      start: '음의 상수는 괄호 안 모든 항의 부호를 바꾸며 곱해진다',
      startExplain: '-k(x+m)은 -k를 x와 m에 각각 곱한 식입니다.',
      oneLine: '음수 인수의 부호까지 모든 항에 분배한다',
      focus: '음의 바깥 계수와 괄호 안 부호',
      rule: '-k(x+m)=-kx-km',
      ruleExplain: '음의 상수와 양의 항은 음수가 되고, 괄호 안 항이 음수면 음수×음수로 양수가 됩니다.',
      step1: '바깥 음수의 절댓값과 부호를 나눈다',
      step2: '각 항에 절댓값을 곱한다',
      step3: '부호 규칙으로 결과를 결정한다',
      example: '-4(2x-3)=-8x+12',
      exampleLine: '-4×2x=-8x, -4×(-3)=+12',
      exampleExplain: '두 번째 항은 괄호 안에서도 음수이므로 결과가 양수가 됩니다.',
      mistake: '-를 한 항에만 적용\n -4×(-3)을 음수로 쓰기',
      mistakeLine: '부호와 절댓값을 분리해 계산한다',
      summary: '음의 상수도 괄호 안 모든 항에 분배한다',
      next: '음의 상수가 포함된 다양한 괄호',
    ),
    'M-POLY-09': _TheoryTopic(
      title: '분배법칙 · 음의 상수 심화',
      start: '음의 상수와 여러 항·계수가 만나도 분배 원리는 같다',
      startExplain: '-(ax+b), -k(ax-b)처럼 모양이 복잡해 보여도 바깥 인수를 항마다 곱하면 됩니다.',
      oneLine: '부호를 먼저, 계수를 다음, 동류항을 마지막에',
      focus: '음수·계수·괄호의 연쇄',
      rule: '-k(ax+b)=-kax-kb, -k(ax-b)=-kax+kb',
      ruleExplain: '바깥 인수 -k가 a·x와 b에 각각 작용합니다. 안쪽의 -는 두 번째 항의 부호를 바꿉니다.',
      step1: '가장 바깥 인수를 확인한다',
      step2: '안쪽 항의 부호를 포함해 분배한다',
      step3: '필요하면 동류항까지 정리한다',
      example: '-2(3x-4y+5)=-6x+8y-10',
      exampleLine: '-2를 세 항에 각각 곱한다',
      exampleExplain: '항이 세 개이면 곱도 세 개입니다. y항과 상수항의 부호를 각각 확인합니다.',
      mistake: '괄호 안 -를 보고 전체 부호를 한 번 더 바꾸기\n 항 누락',
      mistakeLine: '각 항에 연결선을 그어 한 번씩만 분배한다',
      summary: '복잡한 괄호도 바깥 인수를 항마다 분배한다',
      next: '일차식의 곱셈',
    ),
    'M-POLY-10': _TheoryTopic(
      title: '일차식의 곱셈',
      start: '일차식 두 개의 곱은 네 번의 곱과 동류항 정리로 계산한다',
      startExplain: '일차식은 최고차항이 1차인 식입니다. 두 일차식을 곱하면 보통 이차식이 됩니다.',
      oneLine: '앞 항끼리·바깥·안·끝을 모두 곱한다',
      focus: '두 일차식의 네 곱',
      rule: '(ax+b)(cx+d)=acx²+(ad+bc)x+bd',
      ruleExplain: 'x²항은 앞 항끼리, x항은 가운데 두 곱, 상수항은 끝 항끼리 만들어집니다.',
      step1: '첫 괄호의 각 항을 둘째 괄호에 분배한다',
      step2: 'x²·x·상수항별로 모은다',
      step3: '동류항의 계수를 계산한다',
      example: '(2x+3)(x-4)=2x²-8x+3x-12=2x²-5x-12',
      exampleLine: '가운데 -8x와 +3x를 합쳐 -5x',
      exampleExplain: '부호가 다른 가운데 항은 계수의 덧셈으로 처리합니다.',
      mistake: '가운데 한 항을 빠뜨리기\n 상수항 부호를 빼먹기',
      mistakeLine: 'FOIL 네 칸을 모두 채운 뒤 정리한다',
      summary: '네 곱을 만든 뒤 같은 차수끼리 정리한다',
      next: '다항식의 식의 값',
    ),
    'M-POLY-11': _TheoryTopic(
      title: '다항식의 식의 값',
      start: '다항식의 문자에 값을 대입해 하나의 수로 계산한다',
      startExplain: '단항식 대입과 같지만 항이 여러 개이므로 괄호와 부호를 더 꼼꼼히 봅니다.',
      oneLine: '모든 문자에 대입하고 항별로 계산한 뒤 더한다',
      focus: '각 항의 대입값과 부호',
      rule: 'P(x)=x²-3x+2에서 x=-1이면 P(-1)=1+3+2=6',
      ruleExplain: '함수 이름이나 다항식 기호는 결과를 구할 때 대입한 식 전체를 뜻합니다.',
      step1: '문자에 넣을 값을 괄호로 표시한다',
      step2: '각 항의 거듭제곱과 곱셈을 계산한다',
      step3: '계산된 항을 부호에 맞게 더한다',
      example: '2x²-3x+1, x=-2\n=2×(-2)²-3×(-2)+1=15',
      exampleLine: '8+6+1=15',
      exampleExplain: '-3×(-2)는 +6입니다. 항마다 계산 결과를 따로 적으면 안전합니다.',
      mistake: 'x=-2를 -2로만 대입해 부호를 놓치기\n -3×(-2)를 -6으로 쓰기',
      mistakeLine: '대입값은 괄호, 항별 계산은 한 줄씩',
      summary: '대입한 뒤 항별 계산과 부호를 확인한다',
      next: '곱셈공식·인수분해',
    ),
  };
}

class _TheoryTopic {
  const _TheoryTopic({
    required this.title,
    required this.start,
    required this.startExplain,
    required this.oneLine,
    required this.focus,
    required this.rule,
    required this.ruleExplain,
    required this.step1,
    required this.step2,
    required this.step3,
    required this.example,
    required this.exampleLine,
    required this.exampleExplain,
    required this.mistake,
    required this.mistakeLine,
    required this.summary,
    required this.next,
  });

  final String title;
  final String start;
  final String startExplain;
  final String oneLine;
  final String focus;
  final String rule;
  final String ruleExplain;
  final String step1;
  final String step2;
  final String step3;
  final String example;
  final String exampleLine;
  final String exampleExplain;
  final String mistake;
  final String mistakeLine;
  final String summary;
  final String next;
}
