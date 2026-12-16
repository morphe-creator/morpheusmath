import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

ElemTwoPassStep _step(
  String question,
  List<String> choices,
  int answer,
  String right,
  String hint,
  String board,
) => ElemTwoPassStep(
  ask: question,
  choices: choices,
  answer: answer,
  ifRight: right,
  ifWrong: hint,
  board: board,
  explain: right,
);

final _lv2 = ElemTwoPass(
  kind: '나머지에서 미정계수 찾기',
  asked: '나머지가 주어지고 계수를 물어요.',
  data: 'x² + kx + 1을 x − 2로 나눈 나머지가 11이에요.',
  firstMove: '숫자로 쓰인 나머지를 P(2)의 값으로 번역해요.',
  workedExample: (
    id: 'remainder.lv2',
    prompt: 'x² + kx + 1을 x − 2로 나눈 나머지가 11일 때 k를 구하시오.',
    summary:
        'P(2) = 4 + 2k + 1 = 11을 풀면 k = 3이에요. 나눗셈으로도 풀 수 있지만, 몫은 묻지 않으므로 대입 한 번이 짧아요.',
  ),
  steps: [
    _step(
      '나머지 11은 무엇과 같을까요?',
      ['P(−2)', 'P(2)', 'Q(2)'],
      1,
      'x − 2가 0이 되는 값 2를 넣으면 P(2) = 11이에요.',
      'x − 2 = 0을 먼저 풀어요.',
      'P(2) = 11',
    ),
    _step(
      'k에 대한 식으로 옮기면?',
      ['5 + k = 11', '3 + 2k = 11', '5 + 2k = 11'],
      2,
      '2² + 2k + 1 = 11이에요. 2k = 6, k = 3으로 정리돼요.',
      'kx에서 x 자리에 2를 넣으면 2k예요.',
      '5 + 2k = 11',
    ),
  ],
);
final _lv3 = ElemTwoPass(
  kind: '두 조건으로 나머지의 다른 값 구하기',
  asked: '원래 다항식 전체가 아니라 나머지의 다른 점 값을 구해요.',
  data: 'P(1) = 8과 P(−1) = 2가 주어져요.',
  firstMove: 'P의 값과 R의 값이 같은 지점만 골라요.',
  workedExample: (
    id: 'remainder.lv3',
    prompt: 'P(1) = 8, P(−1) = 2이다. P(x)를 x² − 1로 나눈 나머지 R에 대하여 R(2)를 구하시오.',
    summary:
        'a + b = 8, −a + b = 2에서 a = 3, b = 5예요. 따라서 R(2) = 11이에요. 두 점을 지나는 직선의 기울기를 구하는 풀이도 같은 생각이에요.',
  ),
  steps: [
    _step(
      '왜 P(2)와 R(2)가 같다고 바로 쓸 수 없을까요?',
      ['2가 나누는 식의 근이 아님', '나머지가 늘 0', '2가 양수라서'],
      0,
      '2² − 1은 0이 아니에요. P와 R이 반드시 같은 두 지점은 x = 1, −1이에요.',
      '2를 x² − 1에 넣어 보세요.',
      'R(1) = 8, R(−1) = 2',
    ),
    _step(
      '두 식을 빼면 무엇이 먼저 정해질까요?',
      ['상수항', 'x의 계수', '몫'],
      1,
      'a + b = 8에서 −a + b = 2를 빼면 2a = 6이에요. 이어서 b = 5를 얻어요.',
      '두 식에서 같은 문자를 눈여겨봐요.',
      'R(x) = 3x + 5',
    ),
  ],
);
final _lv4 = ElemTwoPass(
  kind: '실근 없이도 높은 차수 줄이기',
  asked: '나머지의 2에서의 값을 구해요.',
  data: '나누는 식 x² + x + 1에는 실근이 없어요.',
  firstMove: 'x³ − 1을 인수분해하고 어떤 항의 차이가 나누어떨어지는지 찾아요.',
  workedExample: (
    id: 'remainder.lv4',
    prompt: 'x¹¹ + 3x⁷ + 4를 x² + x + 1로 나눈 나머지 R에 대하여 R(2)를 구하시오.',
    summary:
        '11 = 3×3+2, 7 = 3×2+1이므로 나머지 계산에서는 x¹¹을 x²로, x⁷을 x로 줄여요. x²도 −x − 1로 줄이면 R(x) = 2x + 3, R(2) = 7이에요. 다항식 자체의 값이 같은 것이 아니라 두 식의 차가 나누어떨어진다는 뜻이에요.',
  ),
  steps: [
    _step(
      '실근이 없는 이 식에서 어떤 차이가 나누어떨어질까요?',
      ['x³ − 1', 'x² − 1', 'x + 1'],
      0,
      'x³ − 1 = (x − 1)(x² + x + 1)이므로 x³과 1의 나머지가 같아요.',
      '세제곱의 차를 인수분해해요.',
      'x³ − 1 = (x − 1)(x² + x + 1)',
    ),
    _step(
      'x¹¹은 나머지를 계산할 때 무엇으로 줄일까요?',
      ['1', 'x', 'x²'],
      2,
      '11을 3으로 나눈 나머지가 2라서 x²로 줄여요. 7은 나머지가 1이라 x로 줄이고요.',
      '11을 3×정수 + 남는 수로 나타내요.',
      'x¹¹ + 3x⁷ + 4 → x² + 3x + 4',
    ),
    _step(
      'x²를 한 번 더 줄이면?',
      ['x + 1', '−x − 1', '1 − x'],
      1,
      'x² − (−x − 1)가 나누는 식 그 자체예요. 따라서 최종 나머지는 2x + 3이에요.',
      'x²와 바꿀 식의 차이가 x² + x + 1이 되어야 해요.',
      'R(x) = 2x + 3',
    ),
  ],
);
final _lv5 = ElemTwoPass(
  kind: '원래 식과 몫의 조건을 연결하기',
  asked: 'P의 두 값과 몫 Q의 한 값으로 P의 다른 값을 복원해요.',
  data: 'P는 최고차항 계수가 1인 삼차식, P(1) = 5, P(−1) = 1, Q(2) = 11이에요.',
  firstMove: 'P를 x² − 1로 나눈 나머지부터 두 조건으로 정해요.',
  workedExample: (
    id: 'remainder.lv5',
    prompt:
        '최고차항 계수가 1인 삼차식 P에 대해 P(1) = 5, P(−1) = 1이다. P를 x − 1로 나눈 몫 Q가 Q(2) = 11을 만족할 때 P(3)을 구하시오.',
    summary:
        '나머지는 2x + 3이에요. P = (x² − 1)(x + h) + 2x + 3에서 Q = (x + 1)(x + h) + 2예요. Q(2) = 11이면 h = 1이고 P(3) = 8×4 + 9 = 41이에요. 처음부터 P의 계수를 모두 놓는 풀이도 가능하지만, 두 조건을 먼저 묶으면 남은 문자 하나만 찾으면 돼요.',
  ),
  steps: [
    _step(
      'P(±1)의 두 값으로 먼저 무엇을 확정할 수 있을까요?',
      ['삼차식 P 전체', 'x² − 1로 나눈 나머지', '몫 Q 전체'],
      1,
      'x² − 1의 두 근에서 R(1) = 5, R(−1) = 1이라 R(x) = 2x + 3이에요.',
      '±1에서 함께 0인 식을 찾아요.',
      'P(x) = (x² − 1)(x + h) + 2x + 3',
    ),
    _step(
      'x − 1로 나눌 때 2x + 3은 어떻게 쓸까요?',
      ['2(x − 1) + 5', '2(x + 1) + 5', '2(x − 1) + 3'],
      0,
      '2x + 3 = 2(x − 1) + 5예요. 따라서 Q에는 2가 더해지고 나머지는 5예요.',
      '상수 5는 이미 알고 있는 P(1)과 같아야 해요.',
      'Q(x) = (x + 1)(x + h) + 2',
    ),
    _step(
      'Q(2) = 11이 정해 주는 것은?',
      ['나머지의 기울기', 'P(2) = 11', 'h의 값'],
      2,
      '3(2 + h) + 2 = 11에서 h = 1이에요. P(2)와 Q(2)는 다른 값이라는 점도 확인해요.',
      'Q 식에 2를 넣고 남는 문자를 확인해요.',
      '3(2 + h) + 2 = 11 → h = 1',
    ),
  ],
  handoff: '새 문제도 P의 조건과 Q의 조건을 먼저 구분하고, 나머지에서 몫으로 한 번 연결해 봐요.',
);

ElemAdvancedItem _item(
  ElemTwoPass guide,
  String prompt,
  int answer,
  String solution,
  List<String> facts,
) => ElemAdvancedItem(
  ElemProblem(
    prompt: prompt,
    answer: '$answer',
    signed: true,
    explanation: solution,
    twoPass: guide,
  ),
  facts: facts,
);

ElemAdvancedItem _problem2(Random r, int _) {
  final a = 2 + r.nextInt(4), k = 4 + r.nextInt(11), c = 2 + r.nextInt(11);
  final rem = a * a + k * a + c;
  return _item(
    _lv2,
    'x² + kx + $c를 x − $a로 나눈 나머지가 $rem일 때 k의 값을 구하시오.',
    k,
    'P($a) = ${a * a} + ${a}k + $c = $rem. 양변을 정리하면 k = $k예요.',
    ['${a * a} + $a * $k + $c = $rem'],
  );
}

ElemAdvancedItem _problem3(Random r, int _) {
  final a = 4 + r.nextInt(12), b = 6 + r.nextInt(12), t = 2 + r.nextInt(4);
  final ans = a * t + b;
  return _item(
    _lv3,
    'P(1) = ${a + b}, P(−1) = ${b - a}이다. P(x)를 x² − 1로 나눈 나머지를 R이라 할 때 R($t)를 구하시오.',
    ans,
    'R(1)과 R(−1)로 연립하면 R(x) = ${a}x + $b예요. R($t) = $ans.',
    ['$a + $b = ${a + b}', '$b - $a = ${b - a}', '$a * $t + $b = $ans'],
  );
}

ElemAdvancedItem _problem4(Random r, int _) {
  final n = 3 * (4 + r.nextInt(10)) + 2, m = 3 * (2 + r.nextInt(10)) + 1;
  final k = 4 + r.nextInt(9), c = 5 + r.nextInt(10), t = 2 + r.nextInt(4);
  final ans = (k - 1) * t + c - 1;
  return _item(
    _lv4,
    'x^{$n} + ${k}x^{$m} + $c를 x² + x + 1로 나눈 나머지를 R이라 할 때 R($t)를 구하시오.',
    ans,
    'x³ − 1은 나누어떨어져요. 지수를 3으로 나눈 나머지만 남기면 x² + ${k}x + $c. x²를 −x − 1로 바꾸어 R(x) = ${k - 1}x + ${c - 1}, R($t) = $ans예요.',
    ['(${k - 1}) * $t + ${c - 1} = $ans'],
  );
}

ElemAdvancedItem _problem5(Random r, int _) {
  final u = 3 + r.nextInt(9), v = 4 + r.nextInt(10), h = 2 + r.nextInt(9);
  final t = 2 + r.nextInt(3), d = t + 1 + r.nextInt(3);
  final q = (t + 1) * (t + h) + u;
  final ans = (d * d - 1) * (d + h) + u * d + v;
  return _item(
    _lv5,
    '최고차항 계수가 1인 삼차식 P에 대해 P(1) = ${u + v}, P(−1) = ${v - u}이다. '
        'P를 x − 1로 나눈 몫 Q가 Q($t) = $q를 만족할 때 P($d)를 구하시오.',
    ans,
    'x² − 1로 나눈 나머지는 ${u}x + $v예요. P = (x² − 1)(x + h) + ${u}x + $v, '
        'Q = (x + 1)(x + h) + $u로 연결돼요. Q($t) = $q를 넣으면 h = $h, P($d) = $ans.',
    [
      '($t + 1) * ($t + $h) + $u = $q',
      '($d * $d - 1) * ($d + $h) + $u * $d + $v = $ans',
    ],
  );
}

ElemAdvancedStep _level(
  ElemAdvancedLevel level,
  String title,
  double seconds,
  ElemTwoPass guide,
  ElemAdvancedGen gen,
) => ElemAdvancedStep(
  level: level,
  title: title,
  summary: guide.firstMove,
  typeTitles: [guide.kind],
  seconds: seconds,
  gen: gen,
  guideSource:
      '## $title\n문제: ${guide.workedExample!.prompt}\n호롱: ${guide.firstMove}\n'
      '${guide.steps.map((step) => '호롱: ${step.ask}\n호롱: ${step.ifRight}').join('\n')}\n'
      '기억: ${guide.workedExample!.summary}',
);

final h1RemainderLadder = ElemAdvancedLadder(
  unitId: 'h1-remainder',
  treeId: '고1-나머지정리-01',
  steps: [
    _level(
      ElemAdvancedLevel.applied,
      '응용 · 나머지 조건에서 계수 찾기',
      60,
      _lv2,
      _problem2,
    ),
    _level(
      ElemAdvancedLevel.deep,
      '심화 Lv1 · 두 값에서 나머지 식 복원',
      85,
      _lv3,
      _problem3,
    ),
    _level(
      ElemAdvancedLevel.top,
      '심화 Lv2 · 높은 차수에서 반복 구조 찾기',
      115,
      _lv4,
      _problem4,
    ),
    _level(
      ElemAdvancedLevel.challenge,
      '심화 Lv3 · 원래 식과 몫의 조건 연결',
      150,
      _lv5,
      _problem5,
    ),
  ],
);
