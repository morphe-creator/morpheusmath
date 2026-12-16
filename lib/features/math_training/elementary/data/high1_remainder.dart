import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart'
    show manuscriptTree, stage;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

const _tree = '고1-나머지정리-01';
const _applied = '고1-나머지정리-응용';
const _compute = ElemStageKind.compute;

final _linear = ElemTwoPass(
  kind: '일차식으로 나눈 나머지',
  asked: '몫은 필요 없고 나머지 하나만 구해요.',
  data: '나누는 식 x − 2를 먼저 봐요.',
  firstMove: 'P(x) = (x − 2)Q(x) + r로 적어요.',
  workedExample: (
    id: 'remainder.linear',
    prompt: 'x³ + 2x + 1을 x − 2로 나눈 나머지는?',
    summary:
        'x = 2에서 x − 2가 0이므로 나머지는 P(2) = 8 + 4 + 1 = 13이에요. 세로 나눗셈으로도 구할 수 있지만, 나머지만 필요할 때는 몫을 건너뛸 수 있어요.',
  ),
  steps: [
    ElemTwoPassStep(
      ask: '무엇을 0으로 만들어야 할까요?',
      choices: ['나누는 식', '몫 자체', '나누어지는 식'],
      answer: 0,
      ifRight: '맞아요. 나누는 식이 0이면 몫을 구하지 않아도 돼요.',
      ifWrong: '곱 (x − 2)Q(x)에서 값을 바로 정할 수 있는 쪽은 어디일까요?',
      board: 'P(x) = (x − 2)Q(x) + r',
      explain: '나누는 식 x − 2가 0이 되게 할 거예요. 몫 Q(2)가 0일 필요는 없어요.',
    ),
    ElemTwoPassStep(
      ask: '어떤 값을 대입할까요?',
      choices: ['−2', '0', '2'],
      answer: 2,
      ifRight: 'x − 2가 0이 되는 값은 2예요.',
      ifWrong: '고른 값을 x − 2에 직접 넣어서 0이 되는지 보세요.',
      board: 'r = P(2)',
      explain: 'x − 2 = 0이 되는 x = 2를 넣으면 P(2) = r이에요.',
    ),
  ],
  handoff: '이제 다른 식에서도 나누는 식이 0이 되는 값을 찾아 직접 계산해 봐요.',
);

final _scaled = ElemTwoPass(
  kind: '나누는 식이 ax + b인 경우',
  asked: '상수인 나머지를 구해요.',
  data: 'x 앞의 계수까지 보고 2x + 1 = 0을 풀어요.',
  firstMove: '나누는 식을 0으로 만드는 수를 찾아요.',
  workedExample: (
    id: 'remainder.scaled',
    prompt: '2x² + 3x + 5를 2x + 1로 나눈 나머지는?',
    summary:
        'P(−1/2) = 1/2 − 3/2 + 5 = 4예요. 계수 비교로도 몫 x + 1, 나머지 4를 한꺼번에 구해요. 차수가 낮고 몫도 필요하면 계수 비교가 유용하고, 나머지만 필요하면 한 번 대입하는 쪽이 짧아요.',
  ),
  steps: [
    ElemTwoPassStep(
      ask: '2x + 1이 0이 되는 값은?',
      choices: ['−1', '−1/2', '1/2'],
      answer: 1,
      ifRight: '2 × (−1/2) + 1 = 0이에요.',
      ifWrong: '상수항의 부호뿐 아니라 x 앞의 2까지 처리해요.',
      board: '2x + 1 = 0 → x = −1/2',
      explain: '2x = −1을 양변 2로 나누면 x = −1/2예요.',
    ),
    ElemTwoPassStep(
      ask: '계수 비교로 몫까지 구할 때, 몫은 어떤 꼴로 놓을까요?',
      choices: ['상수 a', 'ax² + b', 'ax + b'],
      answer: 2,
      ifRight: '2차식을 1차식으로 나누면 몫은 1차식이에요.',
      ifWrong: '몫과 나누는 식을 곱했을 때 2차항이 나와야 해요.',
      board: 'P(x) = (2x + 1)(ax + b) + r',
      explain:
          '몫을 ax + b로 놓고 계수를 비교하면 2a = 2, a + 2b = 3, b + r = 5예요. a = b = 1, r = 4가 나와요.',
    ),
  ],
  handoff: '다음 문제에서는 나누는 식과 x 앞의 계수를 먼저 확인해요.',
);

final _quadratic = ElemTwoPass(
  kind: '서로 다른 두 일차인수로 나누기',
  asked: '두 조건으로 나머지 식을 구해요.',
  data: '나누는 식은 (x − 1)(x + 1), 차수는 2예요.',
  firstMove: '나머지를 ax + b로 두고 x = 1, −1을 넣어요.',
  workedExample: (
    id: 'remainder.quadratic',
    prompt: 'x³ + 2x + 1을 (x − 1)(x + 1)로 나눈 나머지 식은?',
    summary:
        'a + b = 4, −a + b = −2를 풀면 a = 3, b = 1이라 나머지는 3x + 1이에요. 식을 x(x² − 1) + 3x + 1로 묶으면 더 빠르고, 두 근이 바로 보이면 대입이 편해요. 서로 다른 두 실근을 못 찾는 식은 같은 방식으로 두 조건을 얻을 수 없어요.',
  ),
  steps: [
    ElemTwoPassStep(
      ask: '나머지로 가능한 가장 일반적인 꼴은?',
      choices: ['상수 r', 'ax² + b', 'ax + b'],
      answer: 2,
      ifRight: '차수가 2 미만인 꼴이에요. a가 0이면 상수도 포함해요.',
      ifWrong: '나머지의 차수는 나누는 식의 차수보다 낮아야 해요.',
      board: 'R(x) = ax + b',
      explain: '이차식으로 나누므로 나머지는 일차 이하예요.',
    ),
    ElemTwoPassStep(
      ask: 'R(1) = 4를 얻었어요. R(x)를 마저 정하려면?',
      choices: ['x = −1도 대입', 'R(x)를 4로 확정', 'x = 0만 대입'],
      answer: 0,
      ifRight: 'x = −1에서도 나누는 식이 0이 되니 두 번째 조건이 생겨요.',
      ifWrong: '한 조건으로 a와 b를 각각 정할 수 없어요. 나누는 식의 다른 근을 찾아요.',
      board: 'a + b = 4,  −a + b = −2',
      explain: 'x = 1, −1을 각각 넣어 a + b = 4와 −a + b = −2를 얻어요.',
    ),
  ],
  handoff: '이번에는 계수가 다르니 같은 원리로 새 나머지 식을 구해 봐요.',
);

ElemProblem _linearProblem(Random r, int i) {
  final a = (2 + r.nextInt(7)) * (r.nextBool() ? 1 : -1);
  final k = 3 + r.nextInt(8), c = 1 + r.nextInt(9);
  final ans = a * a * a + k * a + c;
  return ElemProblem(
    prompt: 'x³ + ${k}x + $c를 x ${a > 0 ? '−' : '+'} ${a.abs()}로 나눈 나머지는?',
    answer: '$ans',
    signed: true,
    explanation: '나누는 식은 x = $a에서 0이에요. P($a) = ($a)³ + $k × ($a) + $c = $ans.',
    twoPass: _linear,
  );
}

ElemProblem _scaledProblem(Random r, int i) {
  final a = 2 + r.nextInt(8), b = 1 + r.nextInt(11), c = 1 + r.nextInt(8);
  // P = (2x+c)(x+a)+b.
  final coeff = 2 * a + c, constant = c * a + b;
  return ElemProblem(
    prompt: '2x² + ${coeff}x + $constant를 2x + $c로 나눈 나머지는?',
    answer: '$b',
    explanation:
        'x = −$c/2를 넣으면 나머지는 $b예요. 계수를 비교하면 (2x + $c)(x + $a) + $b로 확인할 수 있어요.',
    twoPass: _scaled,
  );
}

ElemProblem _quadraticProblem(Random r, int i) {
  final a = 5 + r.nextInt(10), b = 2 + r.nextInt(11);
  final answer = '${a}x + $b';
  return ElemProblem(
    prompt: 'x³ + ${a - 1}x + $b를 (x − 1)(x + 1)로 나눈 나머지 식은?',
    answer: answer,
    choices: [
      answer,
      '${a - 1}x + $b',
      '${a + 1}x + $b',
      '${b}x + ${a + b}',
      '${a}x − $b',
    ],
    explanation:
        'x = ±1에서 R(1) = ${a + b}, R(−1) = ${b - a}예요. 연립하면 $answer. 또는 x(x² − 1) + $answer로 묶으면 바로 보여요.',
    twoPass: _quadratic,
  );
}

ElemProblem _mixed(Random r, int i) => switch (i % 3) {
  0 => _linearProblem(r, i),
  1 => _scaledProblem(r, i),
  _ => _quadraticProblem(r, i),
};

ElemProblem _check(Random r, int i) {
  final a = 1 + r.nextInt(12);
  final (question, value, why) = switch (i % 4) {
    0 => (
      'P(x)를 x − $a로 나눈 나머지는 P($a)이다.',
      true,
      'x = $a에서 (x − $a)Q(x)가 0이 돼요.',
    ),
    1 => (
      'P(x)를 x + $a로 나눌 때 몫 Q(−$a)는 반드시 0이다.',
      false,
      '0이 되는 건 x + $a예요. Q(−$a)는 0일 필요가 없어요.',
    ),
    2 => (
      'P(x)를 (x − $a)(x + $a)로 나눈 나머지는 0이거나 차수가 2보다 낮다.',
      true,
      '나누는 식이 2차이므로 나머지는 일차 이하예요.',
    ),
    _ => (
      '(x − $a)(x + $a)로 나눈 나머지 식은 R($a) 한 값만 알면 항상 정해진다.',
      false,
      '일차 나머지라면 서로 다른 두 점에서의 값이 필요해요.',
    ),
  };
  return ElemProblem(
    prompt: question,
    answer: value ? 'O' : 'X',
    explanation: why,
    ox: true,
    choices: ElemProblem.oxChoices,
  );
}

final unitH1Remainder = ElemUnit(
  id: 'h1-remainder',
  grade: 10,
  term: 1,
  // 2026-12-11: 1단원 다항식 4차시(항등식과 나머지정리)와 이름이 겹쳐 보여 보충 단원임을 제목에 밝힌다.
  // id · 트리 · 진행 기록 · 심화 사다리(h1_remainder_advanced)는 그대로 둔다.
  title: '나머지정리 심화 사다리(다항식 보충)',
  achievementCodes: const [],
  trees: [
    manuscriptTree(
      id: _tree,
      title: '나머지정리의 뜻과 풀이 선택',
      codes: const [],
      summary: '호롱이 풀이를 먼저 보고, 어떤 방법이 맞는지 판단한 뒤 새 문제를 풀어요.',
      legacy: const ['H-POLY-14', 'H-POLY-15'],
      stages: [
        stage(
          _tree,
          'check',
          ElemStageKind.conceptCheck,
          '개념 이해',
          25,
          'H1-REM-01-K',
          _check,
        ),
        stage(
          _tree,
          'compute',
          _compute,
          '일차식 나머지',
          40,
          'H1-REM-01-C',
          _linearProblem,
        ),
        stage(
          _tree,
          'compute2',
          _compute,
          '일차식 ax + b',
          50,
          'H1-REM-01-D',
          _scaledProblem,
        ),
        stage(
          _tree,
          'compute3',
          _compute,
          '이차식 나머지',
          65,
          'H1-REM-01-E',
          _quadraticProblem,
        ),
      ],
    ),
  ],
  applied: ElemTree(
    id: _applied,
    title: '나머지정리 유형 섞어 풀기',
    cycle: ElemCycle.applied,
    achievementCodes: const [],
    summary: '나누는 식을 보고 먼저 풀이를 골라요.',
    screens: [
      ElemScreen(
        title: '어느 방법이 편할까?',
        lines: [
          tea(
            '일차식이면 나누는 식을 0으로 하는 값을 넣어요. 두 근이 뚜렷한 이차식은 두 값을 써요. 몫까지 필요하거나 대입이 잘 안 되면 식 정리나 나눗셈으로 가요.',
          ),
        ],
      ),
    ],
    stages: [
      stage(
        _applied,
        'mixed',
        ElemStageKind.applied,
        '유형 종합',
        60,
        'H1-REM-MIX',
        _mixed,
      ),
    ],
  ),
);
