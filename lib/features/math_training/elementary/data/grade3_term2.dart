/// 초3 2학기: 곱셈 · 나눗셈 · 원 · 분수 · 들이와 무게 · 그림그래프.
///
/// 근거: 경기도교육청 2025 초3 2학기 수업·평가계획 예시(단원 순서와 성취기준 연결표),
/// 별책 8 3~4학년군 성취기준. 단원 안 트리 순서는 근거 자료에 없어 성취기준 문장 순서와
/// 기존 연산 레벨(div_adv_01~04, E-DIV-10, E-GEO-12, E-UNIT-02·03·05·06)에 맞춘 앱 설계다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = kCompute;

// ─────────────────────────────────────────────────────────────
// 1. 곱셈 (2학기)
// ─────────────────────────────────────────────────────────────

final ElemTree _g3Mul3x1 = conceptTree(
  id: '초3-곱셈2-01',
  title: '(세 자리 수) × (한 자리 수)',
  codes: const ['4수01-04'],
  summary: '백, 십, 일의 자리를 차례로 곱하고 올림을 더해요.',
  legacy: const ['E-MUL-10'],
  intro: introScreen('한 상자에 구슬이 213개씩 3상자 있어요.', figure: const ElemPlaceValueFigure(hundreds: 6, tens: 3, ones: 9)),
  teach: [
    talk('올림이 없을 때', '213 × 3은요?', '200 × 3 = 600, 10 × 3 = 30, 3 × 3 = 9. 639예요.', figure: const ElemPlaceValueFigure(hundreds: 6, tens: 3, ones: 9)),
    talk('올림이 있을 때', '256 × 4는요?', '6 × 4 = 24 → 4 쓰고 2 올림, 5 × 4 + 2 = 22 → 2 쓰고 2 올림, 2 × 4 + 2 = 10. 1024예요.'),
  ],
  core: coreScreen('일 → 십 → 백 순서로 곱하고 올림을 더해요.', '어림: 256 × 4는 약 250 × 4 = 1000'),
  check: checkScreen('312 × 3 = ?', const ['936', '963', '906'], 0, '900 + 30 + 6 = 936이에요.'),
  stages: [
    stage('초3-곱셈2-01', 'compute', _c, '(세 자리) × (한 자리)', 12, 'E3-MUL-03-C', (r, i) {
      final a = i % 3 == 0 ? rnd(r, 1, 3) * 100 + rnd(r, 1, 3) * 10 + rnd(r, 1, 3) : rnd(r, 101, 999), b = rnd(r, 2, i % 3 == 0 ? 3 : 9);
      return numQ('${times(a, b)} = □', a * b, '${times(a ~/ 100 * 100, b)} + ${times(a % 100 ~/ 10 * 10, b)} + ${times(a % 10, b)} = ${a * b}');
    }),
    ...upperWordStages('초3-곱셈2-01', 'E3-MUL-03', (r, i) => mulWord(r, i, rnd(r, 105, 480), rnd(r, 2, 8))),
  ],
);

final ElemTree _g3Mul2x2 = conceptTree(
  id: '초3-곱셈2-02',
  title: '(두 자리 수) × (두 자리 수)',
  codes: const ['4수01-04', '4수01-08'],
  summary: '(몇십) × (몇십)부터, 일의 자리 곱과 십의 자리 곱을 더해 구해요.',
  legacy: const ['E-MUL-10', 'mul_10'],
  intro: introScreen('한 줄에 24명씩 13줄로 섰어요. 모두 몇 명일까요?', figure: const ElemArrayFigure(4, 6)),
  teach: [
    talk('(몇십) × (몇십)', '30 × 40은요?', '3 × 4 = 12에 0을 두 개 붙여 1200이에요.'),
    talk('(두 자리) × (두 자리)', '24 × 13은요?', '24 × 3 = 72, 24 × 10 = 240. 72 + 240 = 312예요.',
        why: '13을 10과 3으로 나누어 곱한 다음 더했어요.'),
  ],
  core: coreScreen('■ × ▲● = ■ × ● + ■ × ▲0', '어림: 24 × 13은 약 20 × 10 = 200보다 커요.'),
  check: checkScreen('20 × 30 = ?', const ['60', '600', '6000'], 1, '2 × 3 = 6에 0 두 개, 600이에요.'),
  stages: [
    stage('초3-곱셈2-02', 'tens', _c, '(몇십) × (몇십) · (몇십몇) × (몇십)', 7, 'E3-MUL-04-T', (r, i) {
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 11, 99);
      return i.isEven
          ? numQ('${times(a * 10, b * 10)} = □', a * b * 100, '${times(a, b)} = ${a * b}에 0 두 개를 붙여요.')
          : numQ('${times(c, b * 10)} = □', c * b * 10, '${times(c, b)} = ${c * b}에 0 하나를 붙여요.');
    }),
    stage('초3-곱셈2-02', 'compute', _c, '(두 자리) × (두 자리)', 15, 'E3-MUL-04-C', (r, i) {
      final a = rnd(r, 11, 99), b = rnd(r, 11, i.isEven ? 19 : 99);
      return numQ('${times(a, b)} = □', a * b,
          '${times(a, b % 10)} = ${a * (b % 10)}, ${times(a, b ~/ 10 * 10)} = ${a * (b ~/ 10 * 10)}, 더하면 ${a * b}');
    }),
    ...upperWordStages('초3-곱셈2-02', 'E3-MUL-04', (r, i) => mulWord(r, i, rnd(r, 12, 60), rnd(r, 11, 30)), base: 14),
  ],
);

final ElemTree _g3Mul2Applied = appliedTree(
  id: '초3-곱셈2-응용',
  title: '곱셈 응용·심화(2학기)',
  codes: const ['4수01-04', '4수01-08'],
  summary: '큰 수의 곱셈을 어림하고, □와 두 단계 문제를 풀어요.',
  legacy: const ['E-MUL-10'],
  remember: '■ × ▲● = ■ × ● + ■ × ▲0',
  core: '곱하는 두 수를 바꾸어도 곱은 같아요.',
  typePrefix: 'E3-MUL2X',
  titles: const ['□가 있는 곱셈', '거꾸로 생각하기', '곱셈 어림', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 11, 99), b = rnd(r, 2, 9) * 10;
    return i.isEven ? numQ('$a × □ = ${a * b}', b, '${a * b} ÷ $a = $b') : numQ('□ × $b = ${a * b}', a, '${a * b} ÷ $b = $a');
  },
  reverse: (r, i) {
    final a = rnd(r, 12, 60), b = rnd(r, 11, 25);
    return numQ('어떤 수에 ${eulReul(b)} 곱해야 할 것을 잘못하여 더했더니 ${iGa(a + b)} 되었어요. 바르게 계산하면?', a * b,
        '어떤 수는 ${minus(a + b, b)} = $a, 바른 계산은 ${times(a, b)} = ${a * b}');
  },
  mix: (r, i) {
    final t = rnd(r, 2, 9), u = rnd(r, 2, 9);
    final a = t * 10 + pick<int>(r, const [-1, 1]), b = u * 10 + pick<int>(r, const [-1, 1]);
    return choiceQ(r, '${times(a, b)}에 가장 가까운 값은?', '${t * u * 100}', ['${t * u * 10}', '${t * u * 1000}', '${(t + 1) * (u + 1) * 100}'],
        '${eunNeun(a)} 약 ${t * 10}, ${eunNeun(b)} 약 ${u * 10}, ${times(t * 10, u * 10)} = ${t * u * 100}');
  },
  twoStep: (r, i) {
    final a = rnd(r, 120, 450), b = rnd(r, 3, 8), c = rnd(r, 100, 500);
    return i.isEven
        ? numQ('한 개에 $a원인 공책을 $b권 사고 $c원짜리 지우개를 하나 샀어요. 모두 얼마일까요?', a * b + c, '${times(a, b)} + $c = ${a * b + c}')
        : numQ('하루에 $a m씩 $b일 동안 걸었어요. 그중 비 오는 날 하루는 쉬었어요. 걸은 거리는 몇 m일까요?', a * (b - 1), '${times(a, b - 1)} = ${a * (b - 1)}');
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9) * 10, b = rnd(r, 1, 9) * 10;
    return numQ('${times(a, b)} = □', a * b, '${times(a, b)} = ${a * b}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG3Mul2 = ElemUnit(
  id: 'g3-mul2',
  grade: 3,
  term: 2,
  title: '곱셈',
  achievementCodes: const ['4수01-04', '4수01-08'],
  trees: [_g3Mul3x1, _g3Mul2x2],
  applied: _g3Mul2Applied,
);

// ─────────────────────────────────────────────────────────────
// 2. 나눗셈 (2학기)
// ─────────────────────────────────────────────────────────────

String remS(int q, int rem) => rem == 0 ? '$q' : '$q … $rem';

final ElemTree _g3DivTens = conceptTree(
  id: '초3-나눗2-01',
  title: '(몇십) ÷ (몇), (두 자리 수) ÷ (한 자리 수)',
  codes: const ['4수01-05', '4수01-06'],
  summary: '십의 자리부터 나누고, 남은 수를 일의 자리와 함께 나누어요.',
  legacy: const ['div_adv_01'],
  intro: introScreen('색종이 60장을 3명에게 똑같이 나누어 주면 몇 장씩일까요?', figure: const ElemPlaceValueFigure(tens: 6)),
  teach: [
    talk('(몇십) ÷ (몇)', '60 ÷ 3은요?', '6 ÷ 3 = 2니까 60 ÷ 3 = 20이에요.', figure: const ElemPlaceValueFigure(tens: 6)),
    talk('십의 자리부터', '72 ÷ 3은요?', '70을 3으로 나누면 20이고 10이 남아요. 남은 10과 2를 합한 12 ÷ 3 = 4. 몫은 24예요.'),
  ],
  core: coreScreen('십의 자리 → 일의 자리 순서로 나누어요.', '남은 십은 일로 바꾸어 다음 자리와 함께 나누어요.'),
  check: checkScreen('84 ÷ 4 = ?', const ['21', '22', '12'], 0, '8 ÷ 4 = 2, 4 ÷ 4 = 1. 21이에요.'),
  stages: [
    stage('초3-나눗2-01', 'compute', _c, '나머지 없는 나눗셈', 9, 'E3-DIV-04-C', (r, i) {
      final b = rnd(r, 2, 9);
      final q = i % 3 == 0 ? rnd(r, 1, 9) * 10 : rnd(r, max(11, 10 ~/ b + 1), 99 ~/ b);
      return numQ('${divide(b * q, b)} = □', q, '${times(b, q)} = ${b * q}이므로 몫은 ${yeyo('$q')}.');
    }),
  ],
);

WordSpec remWord(Random r, int i) {
  final b = rnd(r, 3, 9), q = rnd(r, 3, 12), rem = rnd(r, 1, b - 1);
  final n = b * q + rem;
  final t = pick(r, const [('사탕', '개', '봉지'), ('공책', '권', '묶음'), ('구슬', '개', '상자'), ('색연필', '자루', '통')]);
  final askRem = i % 4 == 1;
  return WordSpec(
    prompt: '${t.$1} ${eulReul('$n${t.$2}')} 한 ${t.$3}에 $b${t.$2}씩 담으면 ${askRem ? '몇 ${iGa(t.$2)} 남을까요?' : '몇 ${iGa(t.$3)} 될까요? (다 채운 것만 세요)'}',
    answer: askRem ? '$rem' : '$q',
    explanation: '${divide(n, b)} = ${remS(q, rem)}. ${t.$3} $q개를 채우고 ${yeyo('$rem${t.$2}')} 남아요.',
    expr: divide(n, b),
    wrongExprs: [divide(n, q == b ? b + 1 : q), times(n, b), minus(n, b)],
    figure: ElemTableFigure(['전체', '한 ${t.$3}에'], [
      ['$n${t.$2}', '$b${t.$2}'],
    ]),
    hint: '나머지는 나누는 수보다 작아야 해요.',
  );
}

final ElemTree _g3DivRem = conceptTree(
  id: '초3-나눗2-02',
  title: '나머지가 있는 나눗셈',
  codes: const ['4수01-05', '4수01-06'],
  summary: '나누어떨어지지 않으면 몫과 나머지로 나타내고, 검산으로 확인해요.',
  legacy: const ['div_adv_02', 'E-DIV-10'],
  intro: introScreen('사탕 17개를 5개씩 봉지에 담으면 몇 봉지가 되고 몇 개가 남을까요?', figure: const ElemGroupsFigure([
    ElemGroup(ElemThing.candy, 5),
    ElemGroup(ElemThing.candy, 5),
    ElemGroup(ElemThing.candy, 5),
    ElemGroup(ElemThing.candy, 2, faded: 2),
  ])),
  teach: [
    talk('몫과 나머지', '17 ÷ 5는요?', '5씩 3묶음, 2개가 남아요. 몫은 3, 나머지는 2라고 써요. 17 ÷ 5 = 3 … 2'),
    talk('나머지의 크기', '나머지가 5보다 클 수 있어요?', '안 돼요. 나머지는 항상 나누는 수보다 작아요.'),
    talk('검산', '맞게 계산했는지 어떻게 알아요?', '5 × 3 + 2 = 17. 나누는 수 × 몫 + 나머지 = 나누어지는 수예요.'),
  ],
  core: coreScreen('■ ÷ ▲ = ● … ◆ → ▲ × ● + ◆ = ■', '나머지 ◆는 나누는 수 ▲보다 작아요.'),
  check: checkScreen('23 ÷ 4의 나머지는?', const ['3', '5', '1'], 0, '4 × 5 = 20, 23 − 20 = 3이에요.'),
  stages: [
    stage('초3-나눗2-02', 'compute', _c, '몫과 나머지', 12, 'E3-DIV-05-C', (r, i) {
      final b = rnd(r, 2, 9), q = rnd(r, 2, i % 3 == 2 ? 99 ~/ b : 9), rem = rnd(r, 1, b - 1);
      final n = b * q + rem;
      return switch (i % 4) {
        0 || 2 => numQ('${divide(n, b)}의 몫은?', q, '${divide(n, b)} = ${remS(q, rem)}'),
        1 => numQ('${divide(n, b)}의 나머지는?', rem, '${times(b, q)} = ${b * q}, ${minus(n, b * q)} = $rem'),
        _ => numQ('□ ÷ $b = ${remS(q, rem)}', n, '검산: ${times(b, q)} + $rem = $n'),
      };
    }),
    ...upperWordStages('초3-나눗2-02', 'E3-DIV-05', remWord),
  ],
);

final ElemTree _g3Div3x1 = conceptTree(
  id: '초3-나눗2-03',
  title: '(세 자리 수) ÷ (한 자리 수)',
  codes: const ['4수01-05', '4수01-06'],
  summary: '백의 자리부터 차례로 나누고, 몫의 자리를 맞추어 써요.',
  legacy: const ['div_adv_03', 'div_adv_04'],
  intro: introScreen('공 486개를 3상자에 똑같이 나누어 담으면 한 상자에 몇 개씩일까요?'),
  teach: [
    talk('백의 자리부터', '486 ÷ 3은요?', '4 ÷ 3 = 1 남는 1, 18 ÷ 3 = 6, 6 ÷ 3 = 2. 162예요.'),
    talk('몫이 두 자리', '252 ÷ 4는요?', '2는 4로 못 나누니 25 ÷ 4 = 6 … 1, 12 ÷ 4 = 3. 63이에요.'),
  ],
  core: coreScreen('나눌 수 있는 자리부터 나누어요.', '어림: 486 ÷ 3은 약 450 ÷ 3 = 150보다 조금 커요.'),
  check: checkScreen('369 ÷ 3 = ?', const ['123', '132', '113'], 0, '3 ÷ 3 = 1, 6 ÷ 3 = 2, 9 ÷ 3 = 3. 123이에요.'),
  stages: [
    stage('초3-나눗2-03', 'compute', _c, '(세 자리) ÷ (한 자리)', 15, 'E3-DIV-06-C', (r, i) {
      final b = rnd(r, 2, 9);
      final q = rnd(r, max(12, 100 ~/ b + 1), 999 ~/ b);
      final rem = i % 3 == 2 ? rnd(r, 1, b - 1) : 0;
      final n = b * q + rem;
      return rem == 0
          ? numQ('${divide(n, b)} = □', q, '검산: ${times(b, q)} = $n')
          : numQ('${divide(n, b)}의 나머지는?', rem, '${divide(n, b)} = ${remS(q, rem)}. 검산: ${times(b, q)} + $rem = $n');
    }),
  ],
);

final ElemTree _g3Div2Applied = appliedTree(
  id: '초3-나눗2-응용',
  title: '나눗셈 응용·심화(2학기)',
  codes: const ['4수01-05', '4수01-06'],
  summary: '나머지를 생각해야 하는 생활 문제, 어떤 수 구하기를 풀어요.',
  legacy: const ['E-DIV-10', 'div_10'],
  remember: '나누는 수 × 몫 + 나머지 = 나누어지는 수',
  core: '남는 것도 모두 담으려면 몫에 1을 더해요.',
  typePrefix: 'E3-DIV2X',
  titles: const ['□가 있는 나눗셈', '어떤 수 구하기', '나머지를 생각하는 문제', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final b = rnd(r, 3, 9), q = rnd(r, 11, 30), rem = rnd(r, 1, b - 1);
    return i.isEven
        ? numQ('□ ÷ $b = ${remS(q, rem)}', b * q + rem, '${times(b, q)} + $rem = ${b * q + rem}')
        : numQ('${b * q} ÷ □ = $q', b, '${divide(b * q, q)} = $b');
  },
  reverse: (r, i) {
    final b = rnd(r, 3, 9), q = rnd(r, 11, 40), rem = rnd(r, 1, b - 1);
    return numQ('어떤 수를 ${euro(b)} 나누었더니 몫이 $q, 나머지가 ${iGa(rem)} 되었어요. 어떤 수는?', b * q + rem,
        '${times(b, q)} + $rem = ${b * q + rem}');
  },
  mix: (r, i) {
    final b = rnd(r, 3, 9), q = rnd(r, 3, 15), rem = rnd(r, 1, b - 1);
    final n = b * q + rem;
    return i.isEven
        ? numQ('학생 $n명이 한 대에 $b명씩 보트를 타요. 모두 타려면 보트는 적어도 몇 대 필요할까요?', q + 1,
            '${divide(n, b)} = ${remS(q, rem)}, 남은 $rem명도 타야 하니 ${q + 1}대')
        : numQ('리본 ${n}cm로 한 개에 ${b}cm씩 꽃을 만들어요. 꽃은 몇 개까지 만들 수 있을까요?', q, '${divide(n, b)} = ${remS(q, rem)}, ${yeyo('$q개')}.');
  },
  twoStep: (r, i) {
    final b = rnd(r, 3, 9), k = rnd(r, 2, 5), q = rnd(r, 2, 9);
    final boxes = q * k;
    return i.isEven
        ? numQ('한 상자에 $b개씩 든 귤이 $boxes상자 있어요. 이 귤을 $k명이 똑같이 나누면 한 명이 몇 개씩 가질까요?', b * q,
            '${times(b, boxes)} = ${b * boxes}, ${divide(b * boxes, k)} = ${b * q}')
        : numQ('사탕 ${b * boxes}개를 $k모둠이 똑같이 나눈 다음, 모둠마다 $q명이 다시 똑같이 나누었어요. 한 명이 몇 개씩 가질까요?', b,
            '${divide(b * boxes, k)} = ${b * q}, ${divide(b * q, q)} = $b');
  },
  speed: (r, i) {
    final b = rnd(r, 2, 9), q = rnd(r, 2, 9) * 10;
    return numQ('${divide(b * q, b)} = □', q, '${times(b, q)} = ${b * q}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG3Div2 = ElemUnit(
  id: 'g3-div2',
  grade: 3,
  term: 2,
  title: '나눗셈',
  achievementCodes: const ['4수01-05', '4수01-06'],
  trees: [_g3DivTens, _g3DivRem, _g3Div3x1],
  applied: _g3Div2Applied,
);

// ─────────────────────────────────────────────────────────────
// 3. 원
// ─────────────────────────────────────────────────────────────

final ElemTree _g3Circle = conceptTree(
  id: '초3-원-01',
  title: '원의 중심, 반지름, 지름',
  codes: const ['4수03-06', '4수03-07'],
  summary: '원의 중심·반지름·지름을 알고, 지름은 반지름의 2배임을 알아요.',
  legacy: const ['E-GEO-12'],
  intro: introScreen('누름 못과 띠 종이로 원을 그려 봐요. 누름 못이 꽂힌 점이 원의 중심이에요.',
      figure: const ElemCircleFigure()),
  teach: [
    talk('반지름', '원의 중심과 원 위의 한 점을 이은 선분은요?', '반지름이에요. 한 원에서 반지름은 모두 길이가 같아요.',
        figure: const ElemCircleFigure(radiusLabel: '반지름')),
    talk('지름', '원의 중심을 지나 원 위의 두 점을 이은 선분은요?', '지름이에요. 원 안에 그을 수 있는 가장 긴 선분이에요.',
        figure: const ElemCircleFigure(diameterLabel: '지름')),
    talk('지름과 반지름', '지름은 반지름의 몇 배예요?', '2배예요. 반지름이 4 cm면 지름은 8 cm예요.'),
  ],
  core: coreScreen('지름 = 반지름 × 2, 반지름 = 지름 ÷ 2', '한 원에서 반지름(지름)은 모두 같아요.'),
  check: checkScreen('반지름이 6 cm인 원의 지름은?', const ['3 cm', '6 cm', '12 cm'], 2, '6 × 2 = 12 cm예요.'),
  stages: [
    stage('초3-원-01', 'compute', _c, '반지름과 지름', 7, 'E3-CIR-01-C', (r, i) {
      final rad = rnd(r, 2, 40);
      return switch (i % 4) {
        0 => numQ('반지름이 ${rad}cm인 원의 지름은 몇 cm일까요?', rad * 2, '${times(rad, 2)} = ${rad * 2}',
            figure: ElemCircleFigure(radiusLabel: '${rad}cm')),
        1 => numQ('지름이 ${rad * 2}cm인 원의 반지름은 몇 cm일까요?', rad, '${divide(rad * 2, 2)} = $rad',
            figure: ElemCircleFigure(diameterLabel: '${rad * 2}cm')),
        2 => pickWord(r, '원의 중심을 지나도록 원 위의 두 점을 이은 선분은?', '지름', const ['지름', '반지름', '중심'], '지름이에요.'),
        _ => pickWord(r, '한 원에서 반지름이 ${rad}cm이면 다른 반지름의 길이는?', '${rad}cm', ['${rad}cm', '${rad * 2}cm', '${rad + 1}cm'],
            '한 원의 반지름은 모두 같아요.'),
      };
    }),
  ],
);

final ElemTree _g3CircleUse = conceptTree(
  id: '초3-원-02',
  title: '원을 이용한 길이 구하기',
  codes: const ['4수03-06', '4수03-07'],
  summary: '맞닿은 원, 상자 속 원에서 반지름과 지름으로 길이를 구해요.',
  legacy: const ['E-GEO-12'],
  intro: introScreen('똑같은 동전 3개를 일렬로 붙여 놓았어요. 전체 길이는 얼마일까요?', figure: const ElemCircleFigure(diameterLabel: '2cm')),
  teach: [
    talk('일렬로 놓인 원', '지름 2 cm 원 3개를 붙이면요?', '지름 3개 길이, 6 cm예요.'),
    talk('상자 속 원', '정사각형 안에 꼭 맞는 원의 지름은요?', '정사각형 한 변의 길이와 같아요.'),
  ],
  core: coreScreen('원 ■개를 일렬로 붙인 길이 = 지름 × ■', '꼭 맞는 원: 지름 = 상자의 한 변'),
  check: checkScreen('반지름 3 cm 원 2개를 붙인 길이는?', const ['6 cm', '12 cm', '9 cm'], 1, '지름 6 cm × 2 = 12 cm예요.'),
  stages: [
    stage('초3-원-02', 'compute', _c, '원으로 길이 구하기', 10, 'E3-CIR-02-C', (r, i) {
      final rad = rnd(r, 2, 15), n = rnd(r, 2, 6);
      return switch (i % 4) {
        0 => numQ('반지름이 ${rad}cm인 원 $n개를 일렬로 맞닿게 놓았어요. 양 끝 사이의 길이는 몇 cm일까요?', rad * 2 * n,
            '지름 ${rad * 2}cm가 $n개, ${times(rad * 2, n)} = ${rad * 2 * n}', figure: ElemCircleFigure(radiusLabel: '${rad}cm')),
        1 => numQ('한 변이 ${rad * 2}cm인 정사각형 안에 꼭 맞게 그린 원의 반지름은 몇 cm일까요?', rad, '지름 ${rad * 2}cm, 반지름은 ${yeyo('${rad}cm')}.',
            figure: ElemPolyFigure(kSquarePts, sideLabels: ['${rad * 2}cm', '', '', ''])),
        2 => numQ('같은 원 $n개를 일렬로 맞닿게 놓았더니 길이가 ${rad * 2 * n}cm예요. 원의 반지름은 몇 cm일까요?', rad,
            '지름은 ${divide(rad * 2 * n, n)} = ${rad * 2}, 반지름은 ${yeyo('${rad}cm')}.'),
        _ => numQ('반지름이 ${rad}cm인 원 $n개가 꼭 들어가는 직사각형 상자의 가로는 몇 cm일까요? (원은 옆으로 한 줄)', rad * 2 * n,
            '${times(rad * 2, n)} = ${rad * 2 * n}'),
      };
    }),
  ],
);

final ElemTree _g3CircleApplied = appliedTree(
  id: '초3-원-응용',
  title: '원 응용·심화',
  codes: const ['4수03-06', '4수03-07'],
  summary: '지름과 반지름의 관계로 여러 원이 겹치거나 맞닿은 문제를 풀어요.',
  legacy: const ['E-GEO-12'],
  remember: '지름 = 반지름 × 2',
  core: '한 원의 반지름은 모두 같아요.',
  figure: const ElemCircleFigure(radiusLabel: '반지름', diameterLabel: '지름'),
  typePrefix: 'E3-CIRX',
  titles: const ['□ 안의 길이', '거꾸로 생각하기', '큰 원과 작은 원', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final rad = rnd(r, 2, 50);
    return i.isEven ? numQ('반지름 ${rad}cm → 지름 □cm', rad * 2, '${times(rad, 2)} = ${rad * 2}') : numQ('지름 ${rad * 2}cm → 반지름 □cm', rad, '${divide(rad * 2, 2)} = $rad');
  },
  reverse: (r, i) {
    final rad = rnd(r, 2, 20), n = rnd(r, 3, 6);
    return numQ('원의 반지름 $n개의 길이를 더했더니 ${rad * n}cm예요. 이 원의 지름은 몇 cm일까요?', rad * 2,
        '반지름 ${divide(rad * n, n)} = $rad, 지름 ${rad * 2}');
  },
  mix: (r, i) {
    final rad = rnd(r, 2, 30);
    return i.isEven
        ? numQ('큰 원 안에 같은 작은 원 2개가 큰 원의 지름에 꼭 맞게 들어 있어요. 작은 원의 반지름이 ${rad}cm이면 큰 원의 반지름은 몇 cm일까요?', rad * 2,
            '큰 원의 지름 = 작은 원 지름 2개 = ${rad * 4}, 반지름 ${rad * 2}')
        : numQ('큰 원의 반지름이 ${rad * 2}cm이고, 그 안에 작은 원 2개가 지름에 꼭 맞게 들어 있어요. 작은 원의 지름은 몇 cm일까요?', rad * 2,
            '큰 원의 지름 ${rad * 4} = 작은 원 지름 2개, 작은 원 지름 ${rad * 2}');
  },
  twoStep: (r, i) {
    final rad = rnd(r, 2, 10), n = rnd(r, 2, 5), m = rnd(r, 2, 4);
    return numQ('반지름 ${rad}cm인 원을 가로로 $n개, 세로로 $m줄 꼭 맞게 넣은 직사각형의 네 변의 길이의 합은 몇 cm일까요?', 2 * (rad * 2 * n + rad * 2 * m),
        '가로 ${rad * 2 * n}, 세로 ${rad * 2 * m}, 합 ${2 * (rad * 2 * n + rad * 2 * m)}');
  },
  speed: (r, i) {
    final rad = rnd(r, 2, 50);
    return numQ('반지름 ${rad}cm인 원의 지름은 몇 cm?', rad * 2, '${rad * 2}cm');
  },
  speedSeconds: 4,
);

final ElemUnit unitG3Circle = ElemUnit(
  id: 'g3-circle',
  grade: 3,
  term: 2,
  title: '원',
  achievementCodes: const ['4수03-06', '4수03-07'],
  trees: [_g3Circle, _g3CircleUse],
  applied: _g3CircleApplied,
);

// ─────────────────────────────────────────────────────────────
// 4. 분수
// ─────────────────────────────────────────────────────────────

final ElemTree _g3FracOfSet = conceptTree(
  id: '초3-분수-01',
  title: '분수로 나타내기와 전체의 분수만큼',
  codes: const ['4수01-09', '4수01-10'],
  summary: '묶음으로 나눈 것을 분수로 나타내고, 전체의 ▲/■가 얼마인지 구해요.',
  intro: introScreen('사과 12개를 4개씩 묶으면 8개는 전체의 몇 분의 몇일까요?', figure: const ElemGroupsFigure([
    ElemGroup(ElemThing.apple, 4),
    ElemGroup(ElemThing.apple, 4),
    ElemGroup(ElemThing.apple, 4, faded: 4),
  ])),
  teach: [
    talk('묶음의 분수', '12를 4씩 묶으면 몇 묶음이에요?', '3묶음이에요. 8은 3묶음 중 2묶음이라 전체의 2/3이에요.'),
    talk('전체의 분수만큼', '12의 1/3은요?', '12를 3묶음으로 나눈 1묶음, 4예요. 12의 2/3은 8이에요.',
        why: '1/3이 얼마인지 먼저 구하고, 분자만큼 곱하면 돼요.'),
  ],
  core: coreScreen('■의 ▲/● = (■ ÷ ●) × ▲', '먼저 똑같이 묶은 다음 세요.'),
  check: checkScreen('15의 2/5는?', const ['3', '6', '10'], 1, '15 ÷ 5 = 3, 3 × 2 = 6이에요.'),
  stages: [
    stage('초3-분수-01', 'compute', _c, '전체의 분수만큼', 10, 'E3-FR-03-C', (r, i) {
      final d = rnd(r, 2, 9), each = rnd(r, 2, 9), n = rnd(r, 1, d - 1);
      final total = d * each;
      return switch (i % 3) {
        0 => numQ('$total의 ${eunNeun(fr(n, d))}?', each * n, '${divide(total, d)} = $each, ${times(each, n)} = ${each * n}'),
        1 => strQ('${eulReul(total)} $each씩 묶으면 ${eunNeun(each * n)} $total의 얼마일까요?', fr(n, d),
            '$d묶음 중 $n묶음이라 ${yeyo(fr(n, d))}.', figure: ElemGroupsFigure([
              for (var k = 0; k < d; k++) ElemGroup(ElemThing.apple, each, faded: k < n ? 0 : each),
            ])),
        _ => numQ('어떤 수의 ${iGa(fr(1, d))} ${yeyo('$each')}. 어떤 수는?', total, '${times(each, d)} = $total'),
      };
    }),
  ],
);

final ElemTree _g3FracKinds = conceptTree(
  id: '초3-분수-02',
  title: '진분수, 가분수, 대분수',
  codes: const ['4수01-10', '4수01-11'],
  summary: '진분수·가분수·대분수를 구별하고, 가분수와 대분수를 서로 바꾸어요.',
  intro: introScreen('1/4이 5개이면 5/4예요. 1보다 큰 분수도 있어요.', figure: const ElemFractionFigure(5, 4, wholes: 2)),
  teach: [
    talk('진분수와 가분수', '3/4과 5/4은 무엇이 달라요?', '분자가 분모보다 작으면 진분수, 분자가 분모와 같거나 크면 가분수예요.'),
    talk('대분수', '1과 1/4은요?', '자연수와 진분수로 이루어진 분수, 대분수예요. 5/4 = 1과 1/4이에요.',
        figure: const ElemFractionFigure(5, 4, wholes: 2)),
    talk('바꾸기', '2와 3/5을 가분수로 바꾸면요?', '2 = 10/5이라 10/5 + 3/5 = 13/5이에요.'),
  ],
  core: coreScreen('가분수 → 대분수: 분자 ÷ 분모의 몫이 자연수, 나머지가 분자', '대분수 → 가분수: 자연수 × 분모 + 분자'),
  check: checkScreen('7/3을 대분수로 나타내면?', const ['2와 1/3', '1과 4/3', '3과 1/7'], 0, '7 ÷ 3 = 2 … 1, 2와 1/3이에요.'),
  stages: [
    stage('초3-분수-02', 'compute', _c, '분수의 종류 · 바꾸기', 10, 'E3-FR-04-C', (r, i) {
      final d = rnd(r, 2, 9), w = rnd(r, 1, 5), n = rnd(r, 1, d - 1);
      final imp = w * d + n;
      return switch (i % 4) {
        0 => () {
            final kind = r.nextInt(3);
            final shown = switch (kind) { 0 => fr(n, d), 1 => fr(imp, d), _ => mixed(w, n, d) };
            const names = ['진분수', '가분수', '대분수'];
            return pickWord(r, '${eunNeun(shown)} 어떤 분수일까요?', names[kind], names, '${eunNeun(shown)} ${yeyo(names[kind])}.');
          }(),
        1 => strQ('${eulReul(mixed(w, n, d))} 가분수로 나타내면?', fr(imp, d), '${times(w, d)} + $n = $imp, ${yeyo(fr(imp, d))}.'),
        2 => choiceQ(r, '${eulReul(fr(imp, d))} 대분수로 나타내면?', mixed(w, n, d),
            [mixed(w + 1, n, d), mixed(w, d - n == n ? n + 1 : d - n, d), mixed(n, w < d ? w : 1, d)], '$imp ÷ $d = $w … $n'),
        _ => numQ('${eunNeun(mixed(w, n, d))} ${iGa(fr(1, d))} 몇 개일까요?', imp, '${times(w, d)} + $n = $imp'),
      };
    }),
  ],
);

final ElemTree _g3FracCompare = conceptTree(
  id: '초3-분수-03',
  title: '분모가 같은 분수의 크기 비교',
  codes: const ['4수01-11'],
  summary: '가분수와 대분수를 같은 꼴로 바꾸어 크기를 비교해요.',
  intro: introScreen('11/4과 2와 1/4 중 어느 것이 더 클까요?'),
  teach: [
    talk('같은 꼴로', '11/4과 2와 1/4은요?', '2와 1/4 = 9/4이에요. 11/4이 더 커요.'),
    talk('대분수끼리', '3과 2/5과 2와 4/5은요?', '자연수가 큰 3과 2/5이 더 커요.', why: '자연수 부분이 크면 분수 부분과 상관없이 더 커요.'),
  ],
  core: coreScreen('자연수 부분 → 분자 순서로 비교해요.', '분모가 같으면 가분수끼리 분자를 비교해도 돼요.'),
  check: checkScreen('더 큰 수는?', const ['8/3', '2와 1/3'], 0, '2와 1/3 = 7/3이라 8/3이 커요.'),
  stages: [
    stage('초3-분수-03', 'compute', _c, '크기 비교', 9, 'E3-FR-05-C', (r, i) {
      final d = rnd(r, 2, 9), w = rnd(r, 1, 4), n = rnd(r, 1, d - 1);
      final a = w * d + n;
      final b = a + pick<int>(r, [-2, -1, 1, 2, d]);
      final bs = b % d == 0 ? '${b ~/ d}' : (b > d ? toMixed(b, d) : fr(b, d));
      return choiceQ(r, '더 큰 수는?', a > b ? fr(a, d) : bs, [a > b ? bs : fr(a, d)],
          '${mixed(w, n, d)} = ${fr(a, d)}처럼 같은 꼴로 바꾸어 비교해요.', count: 2);
    }),
  ],
);

final ElemTree _g3Frac2Applied = appliedTree(
  id: '초3-분수-응용',
  title: '분수 응용·심화',
  codes: const ['4수01-09', '4수01-10', '4수01-11'],
  summary: '전체의 분수만큼, 가분수·대분수 바꾸기를 생활 장면에 써요.',
  remember: '■의 ▲/● = (■ ÷ ●) × ▲',
  core: '대분수 ↔ 가분수: 자연수 × 분모 + 분자',
  typePrefix: 'E3-FR2X',
  titles: const ['□ 안의 수', '전체 구하기', '가장 큰 분수 만들기', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final d = rnd(r, 2, 9), w = rnd(r, 1, 5), n = rnd(r, 1, d - 1);
    return i.isEven
        ? numQ('${mixed(w, n, d)} = □/$d', w * d + n, '${times(w, d)} + $n = ${w * d + n}')
        : numQ('${eulReul(fr(w * d + n, d))} 대분수로 나타내면 자연수 부분은?', w, '${w * d + n} ÷ $d = $w … $n, ${mixed(w, n, d)}');
  },
  reverse: (r, i) {
    final d = rnd(r, 2, 8), each = rnd(r, 2, 12), n = rnd(r, 1, d - 1);
    return numQ('구슬의 ${eunNeun(fr(n, d))} ${each * n}개예요. 구슬은 모두 몇 개일까요?', each * d,
        '${fr(1, d)}은 ${divide(each * n, n)} = $each, 전체는 ${times(each, d)} = ${each * d}');
  },
  mix: (r, i) {
    final digits = <int>{};
    while (digits.length < 3) {
      digits.add(rnd(r, 2, 9));
    }
    final s = digits.toList()..sort();
    return i.isEven
        ? strQ('수 카드 ${s.join(', ')} 중 2장으로 만들 수 있는 가장 큰 가분수는?', fr(s[2], s[0]), '분자는 가장 크게, 분모는 가장 작게: ${fr(s[2], s[0])}')
        : strQ('수 카드 ${s.join(', ')} 중 2장으로 만들 수 있는 가장 작은 진분수는?', fr(s[0], s[2]), '분자는 가장 작게, 분모는 가장 크게: ${fr(s[0], s[2])}');
  },
  twoStep: (r, i) {
    final d = rnd(r, 3, 6), each = rnd(r, 3, 10), n = rnd(r, 1, d - 1);
    final total = d * each;
    return numQ('색종이 $total장 중 ${eulReul(fr(n, d))} 동생에게 주고, 남은 것에서 2장을 썼어요. 남은 색종이는 몇 장일까요?',
        total - each * n - 2, '동생에게 ${each * n}장, 남은 ${total - each * n}장에서 2장을 쓰면 ${total - each * n - 2}장');
  },
  speed: (r, i) {
    final d = rnd(r, 2, 9), each = rnd(r, 2, 9), n = rnd(r, 1, d - 1);
    return numQ('${d * each}의 ${eunNeun(fr(n, d))}?', each * n, '${each * n}');
  },
  speedSeconds: 6,
);

final ElemUnit unitG3Frac2 = ElemUnit(
  id: 'g3-frac2',
  grade: 3,
  term: 2,
  title: '분수',
  achievementCodes: const ['4수01-09', '4수01-10', '4수01-11'],
  trees: [_g3FracOfSet, _g3FracKinds, _g3FracCompare],
  applied: _g3Frac2Applied,
);

// ─────────────────────────────────────────────────────────────
// 5. 들이와 무게
// ─────────────────────────────────────────────────────────────

String lml(int ml) => ml % 1000 == 0 ? '${ml ~/ 1000} L' : (ml < 1000 ? '$ml mL' : '${ml ~/ 1000} L ${ml % 1000} mL');
String kgg(int g) => g % 1000 == 0 ? '${g ~/ 1000} kg' : (g < 1000 ? '$g g' : '${g ~/ 1000} kg ${g % 1000} g');

final ElemTree _g3Volume = conceptTree(
  id: '초3-들이무게-01',
  title: '들이: L와 mL',
  codes: const ['4수03-17', '4수03-18', '4수03-19', '4수03-23'],
  summary: '1 L = 1000 mL를 알고, 들이를 어림하고 더하고 빼요.',
  legacy: const ['E-UNIT-02', 'E-UNIT-05'],
  intro: introScreen('우유갑과 물병 중 어느 것에 물이 더 많이 들어갈까요?', figure: const ElemGaugeFigure('beaker', 600, 1000)),
  teach: [
    talk('L와 mL', '들이의 단위는요?', '1 리터(1 L)와 1 밀리리터(1 mL)가 있어요. 1 L = 1000 mL예요.', figure: const ElemGaugeFigure('beaker', 600, 1000)),
    talk('몇 L 몇 mL', '1 L 300 mL는 몇 mL예요?', '1000 mL + 300 mL = 1300 mL예요.'),
    talk('계산', '1 L 600 mL + 2 L 700 mL는요?', 'mL끼리 1300 mL = 1 L 300 mL, L끼리 3 L. 모두 4 L 300 mL예요.'),
  ],
  core: coreScreen('1 L = 1000 mL', 'mL끼리 더해 1000이 넘으면 1 L로 받아올려요.'),
  check: checkScreen('2 L 50 mL = □ mL', const ['250', '2050', '2500'], 1, '2000 + 50 = 2050 mL예요.'),
  stages: [
    stage('초3-들이무게-01', 'compute', _c, '들이 바꾸기 · 계산', 10, 'E3-VOL-01-C', (r, i) {
      final l = rnd(r, 1, 9), ml = rnd(r, 1, 19) * 50, l2 = rnd(r, 1, 5), ml2 = rnd(r, 1, 19) * 50;
      final a = l * 1000 + ml, b = l2 * 1000 + ml2;
      return switch (i % 5) {
        0 => numQ('${lml(a)} = □ mL', a, '${l * 1000} mL + $ml mL = $a mL'),
        1 => numQ('$a mL = $l L □ mL', ml, '$a mL = ${l * 1000} mL + $ml mL'),
        2 => numQ('${lml(a)} + ${lml(b)} = □ mL', a + b, '$a mL + $b mL = ${a + b} mL'),
        3 => numQ('${lml(max(a, b))} − ${lml(min(a, b))} = □ mL', (a - b).abs(), '${max(a, b)} mL − ${min(a, b)} mL = ${(a - b).abs()} mL'),
        _ => numQ('비커에 담긴 물은 몇 mL일까요?', ml2 ~/ 100 * 100 == 0 ? 100 : ml2 ~/ 100 * 100, '눈금을 읽어요.',
            figure: ElemGaugeFigure('beaker', ml2 ~/ 100 * 100 == 0 ? 100 : ml2 ~/ 100 * 100, 1000)),
      };
    }),
  ],
);

final ElemTree _g3Weight = conceptTree(
  id: '초3-들이무게-02',
  title: '무게: kg과 g, t',
  codes: const ['4수03-20', '4수03-21', '4수03-22', '4수03-23'],
  summary: '1 kg = 1000 g, 1 t = 1000 kg을 알고, 저울을 읽고 무게를 계산해요.',
  legacy: const ['E-UNIT-03', 'E-UNIT-06'],
  intro: introScreen('사과와 귤 중 어느 것이 더 무거울까요? 저울로 재어 봐요.', figure: const ElemGaugeFigure('scale', 350, 1000)),
  teach: [
    talk('kg과 g', '무게의 단위는요?', '1 킬로그램(1 kg)과 1 그램(1 g)이 있어요. 1 kg = 1000 g이에요.', figure: const ElemGaugeFigure('scale', 350, 1000)),
    talk('1 t', '아주 무거운 트럭은요?', '1 톤(1 t)을 써요. 1 t = 1000 kg이에요.'),
    talk('계산', '2 kg 400 g − 1 kg 700 g은요?', '400 g에서 700 g을 못 빼니 1 kg을 1000 g으로 바꿔요. 1400 − 700 = 700 g, 1 − 1 = 0 kg. 700 g이에요.'),
  ],
  core: coreScreen('1 kg = 1000 g, 1 t = 1000 kg', 'g끼리 뺄 수 없으면 1 kg을 1000 g으로 바꿔요.'),
  check: checkScreen('3 kg 200 g = □ g', const ['3200', '320', '3020'], 0, '3000 + 200 = 3200 g이에요.'),
  stages: [
    stage('초3-들이무게-02', 'compute', _c, '무게 바꾸기 · 계산', 10, 'E3-WT-01-C', (r, i) {
      final k = rnd(r, 1, 9), g = rnd(r, 1, 99) * 10, k2 = rnd(r, 1, 5), g2 = rnd(r, 1, 99) * 10;
      final a = k * 1000 + g, b = k2 * 1000 + g2;
      return switch (i % 5) {
        0 => numQ('${kgg(a)} = □ g', a, '${k * 1000} g + $g g = $a g'),
        1 => numQ('$a g = $k kg □ g', g, '$a g = ${k * 1000} g + $g g'),
        2 => numQ('${kgg(a)} + ${kgg(b)} = □ g', a + b, '$a g + $b g = ${a + b} g'),
        3 => numQ('$k t = □ kg', k * 1000, '1 t = 1000 kg, ${times(k, 1000)} = ${k * 1000}'),
        _ => numQ('저울의 바늘이 가리키는 무게는 몇 g일까요?', g2 ~/ 50 * 50 == 0 ? 50 : g2 ~/ 50 * 50, '큰 눈금 한 칸이 250 g, 작은 눈금 한 칸이 50 g이에요.',
            figure: ElemGaugeFigure('scale', g2 ~/ 50 * 50 == 0 ? 50 : g2 ~/ 50 * 50, 1000)),
      };
    }),
  ],
);

final ElemTree _g3VolWtApplied = appliedTree(
  id: '초3-들이무게-응용',
  title: '들이와 무게 응용·심화',
  codes: const ['4수03-17', '4수03-19', '4수03-20', '4수03-22', '4수03-23'],
  summary: '들이와 무게를 어림하고, 받아올림·받아내림이 있는 생활 문제를 풀어요.',
  legacy: const ['E-UNIT-05', 'E-UNIT-06'],
  remember: '1 L = 1000 mL, 1 kg = 1000 g',
  core: '같은 단위끼리 계산하고, 1000이 넘거나 모자라면 바꾸어요.',
  typePrefix: 'E3-VWX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '알맞은 단위 고르기', '두 단계 문장제', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 11, 49) * 100, b = rnd(r, 3, 19) * 100;
    return i.isEven
        ? numQ('${lml(a)} + □ mL = ${lml(a + b)}', b, '${a + b} − $a = $b')
        : numQ('${kgg(a + b)} − □ g = ${kgg(a)}', b, '${a + b} − $a = $b');
  },
  reverse: (r, i) {
    final box = rnd(r, 2, 9) * 100, each = rnd(r, 2, 9) * 50, n = rnd(r, 2, 6);
    return numQ('빈 상자의 무게는 $box g이에요. 한 개에 $each g인 책을 $n권 넣으면 모두 몇 g일까요?', box + each * n,
        '${times(each, n)} = ${each * n}, ${plus(box, each * n)} = ${box + each * n}');
  },
  mix: (r, i) {
    final items = [
      ('물컵의 들이', '200 mL', ['2 L', '20 L']),
      ('욕조의 들이', '200 L', ['200 mL', '2 L']),
      ('주사기의 들이', '5 mL', ['5 L', '50 L']),
      ('우유 한 팩의 들이', '1 L', ['1 mL', '100 L']),
      ('수박 한 통의 무게', '5 kg', ['5 g', '500 kg']),
      ('클립 한 개의 무게', '1 g', ['1 kg', '1 t']),
      ('트럭의 무게', '5 t', ['5 kg', '5 g']),
      ('책가방의 무게', '3 kg', ['3 g', '3 t']),
      ('달걀 한 개의 무게', '60 g', ['60 kg', '6 kg']),
      ('어항의 들이', '30 L', ['30 mL', '3 mL']),
      ('숟가락의 들이', '10 mL', ['10 L', '1 L']),
      ('양동이의 들이', '10 L', ['10 mL', '1 mL']),
      ('요구르트 병의 들이', '65 mL', ['65 L', '6 L']),
      ('주스 병의 들이', '1500 mL', ['15 mL', '150 L']),
      ('냉장고 물통의 들이', '2 L', ['2 mL', '200 L']),
      ('연필 한 자루의 무게', '5 g', ['5 kg', '50 kg']),
      ('강아지의 무게', '8 kg', ['8 g', '8 t']),
      ('코끼리의 무게', '4 t', ['4 kg', '40 g']),
      ('동화책 한 권의 무게', '300 g', ['300 kg', '3 t']),
      ('자전거의 무게', '12 kg', ['12 g', '12 t']),
      ('사과 한 개의 무게', '250 g', ['250 kg', '25 kg']),
      ('버스의 무게', '10 t', ['10 kg', '100 g']),
    ];
    if (i.isOdd) {
      final a = rnd(r, 11, 49) * 100, b = rnd(r, 2, 10) * 100;
      return r.nextBool()
          ? numQ('물병에 ${lml(a)}, 주전자에 ${iGa(lml(b))} 들어가요. 물병에는 주전자보다 몇 mL 더 들어갈까요?', a - b, '$a − $b = ${a - b}')
          : numQ('수박은 ${kgg(a)}, 멜론은 ${yeyo(kgg(b))}. 수박은 멜론보다 몇 g 더 무거울까요?', a - b, '$a − $b = ${a - b}');
    }
    final (what, ans, wrong) = items[r.nextInt(items.length)];
    return choiceQ(r, '$what로 알맞은 것은?', ans, wrong, '생활 속 물건의 크기를 떠올려 어림해요.');
  },
  twoStep: (r, i) {
    final a = rnd(r, 12, 29) * 100, b = rnd(r, 5, 11) * 100, c = rnd(r, 2, 9) * 100;
    return i.isEven
        ? numQ('물통에 ${lml(a)}의 물이 있었어요. ${eulReul(lml(b))} 마시고 ${eulReul(lml(c))} 더 부었어요. 물은 몇 mL일까요?', a - b + c,
            '$a − $b + $c = ${a - b + c}')
        : numQ('감자 ${waGwa(kgg(a))} 고구마 ${eulReul(kgg(b))} 바구니에 담았더니 ${iGa(kgg(a + b + c))} 되었어요. 빈 바구니는 몇 g일까요?', c,
            '${a + b + c} − $a − $b = $c');
  },
  speed: (r, i) {
    final k = rnd(r, 1, 9), g = rnd(r, 1, 9) * 100;
    return i.isEven ? numQ('$k L $g mL = □ mL', k * 1000 + g, '${k * 1000 + g} mL') : numQ('$k kg $g g = □ g', k * 1000 + g, '${k * 1000 + g} g');
  },
  speedSeconds: 5,
);

final ElemUnit unitG3VolWt = ElemUnit(
  id: 'g3-volwt',
  grade: 3,
  term: 2,
  title: '들이와 무게',
  achievementCodes: const ['4수03-17', '4수03-18', '4수03-19', '4수03-20', '4수03-21', '4수03-22', '4수03-23'],
  trees: [_g3Volume, _g3Weight],
  applied: _g3VolWtApplied,
);

// ─────────────────────────────────────────────────────────────
// 6. 그림그래프
// ─────────────────────────────────────────────────────────────

const List<List<String>> _pgLabels = [
  ['가 마을', '나 마을', '다 마을', '라 마을'],
  ['봄', '여름', '가을', '겨울'],
  ['사과', '배', '귤', '포도'],
  ['1반', '2반', '3반', '4반'],
];

ElemPictureGraphFigure _pg(Random r, {int big = 10}) {
  final labels = pick(r, _pgLabels);
  return ElemPictureGraphFigure(labels, [for (var k = 0; k < 4; k++) rnd(r, 1, 5) * big + rnd(r, 0, 4) * (big ~/ 10)], big: big, small: big ~/ 10);
}

final ElemTree _g3PicGraph = conceptTree(
  id: '초3-그림그래프-01',
  title: '그림그래프 읽고 나타내기',
  codes: const ['4수04-01'],
  summary: '큰 그림과 작은 그림이 나타내는 수를 알고 그림그래프를 읽어요.',
  intro: introScreen('마을별로 기르는 소의 수를 그림으로 나타냈어요.', figure: const ElemPictureGraphFigure(['가 마을', '나 마을', '다 마을'], [32, 25, 41])),
  teach: [
    talk('그림의 뜻', '큰 그림과 작은 그림은요?', '큰 그림 하나는 10, 작은 그림 하나는 1이에요. 큰 그림 3개, 작은 그림 2개면 32예요.'),
    talk('비교하기', '가장 많은 곳은요?', '범례를 먼저 봐요. 큰 그림 수에 큰 그림 하나의 값을 곱하고, 작은 그림도 같은 방법으로 계산해 더한 다음 비교해요.'),
    talk('표와 그림그래프', '표보다 좋은 점은요?', '그림만 보고도 많고 적음을 한눈에 비교할 수 있어요.'),
  ],
  core: coreScreen('큰 그림 수 × 큰 그림 값 + 작은 그림 수 × 작은 그림 값', '그림그래프는 많고 적음을 한눈에 보여 줘요.'),
  check: checkScreen('큰 그림 10, 작은 그림 1일 때 큰 그림 2개와 작은 그림 4개는?', const ['24', '42', '6'], 0, '20 + 4 = 24예요.'),
  stages: [
    stage('초3-그림그래프-01', 'compute', _c, '그림그래프 읽기', 10, 'E3-PG-01-C', (r, i) {
      final big = pick(r, const [10, 100]);
      final f = _pg(r, big: big);
      final k = r.nextInt(4);
      final total = f.values.reduce((a, b) => a + b);
      final hi = f.values.reduce(max), lo = f.values.reduce(min);
      return switch (i % 4) {
        0 => numQ('${f.labels[k]}의 수는 얼마일까요?', f.values[k], '큰 그림 ${f.values[k] ~/ big}개, 작은 그림 ${(f.values[k] % big) ~/ (big ~/ 10)}개예요.', figure: f),
        1 => numQ('네 곳을 모두 더하면 얼마일까요?', total, '${f.values.join(' + ')} = $total', figure: f),
        2 => numQ('가장 많은 곳과 가장 적은 곳의 차는 얼마일까요?', hi - lo, '${minus(hi, lo)} = ${hi - lo}', figure: f),
        _ => pickWord(r, '가장 많은 곳은 어디일까요?', f.labels[f.values.indexOf(hi)], f.labels, '큰 그림이 가장 많은 곳을 찾아요.', figure: f, count: 4),
      };
    }),
    stage('초3-그림그래프-01', 'story', _c, '그림그래프로 계획 세우기', 27, 'E3-PG-01-W', (r, i) {
      final a = rnd(r, 2, 6) * 10 + rnd(r, 1, 8);
      final b = rnd(r, 1, 5) * 10 + rnd(r, 1, 8);
      final c = rnd(r, 1, 4) * 10 + rnd(r, 1, 8);
      final f = ElemPictureGraphFigure(const ['가 반', '나 반', '다 반'], [a, b, c]);
      if (i % 3 == 0) {
        final expected = a + b + rnd(r, 2, 17);
        return numQ('세 반이 모은 우유 곽 수를 그린 그림그래프예요. 가 반과 나 반 것을 모아 $expected개를 전시하려면 몇 개가 더 필요할까요?',
            expected - a - b, '가 반 $a개와 나 반 $b개를 더한 뒤 목표 $expected개에서 빼요. 전시하지 않는 다 반의 수는 더하지 않아요.', figure: f);
      }
      if (i % 3 == 1) {
        final taken = rnd(r, 3, 19);
        return numQ('세 반이 모은 우유 곽 수예요. 가 반은 모은 것 중 $taken개를 공예에 썼어요. 가 반에 남은 수를 같은 그림으로 다시 그리면 큰 그림은 몇 개일까요?',
            (a - taken) ~/ 10, '가 반은 $a개를 모았으니 남은 것은 ${a - taken}개예요. 큰 그림은 10개씩 묶고 나머지는 작은 그림으로 나타내요.', figure: f);
      }
      final taken = rnd(r, 3, 18);
      return numQ('세 반이 모은 우유 곽 수예요. 나 반과 다 반의 곽만 합친 뒤 $taken개를 먼저 보냈어요. 아직 보내지 않은 것은 몇 개일까요?',
          b + c - taken, '나 반 $b개와 다 반 $c개를 합쳐 ${b + c}개예요. 이미 보낸 $taken개만 한 번 빼요.', figure: f);
    }),
  ],
);

final ElemTree _g3PicGraphApplied = appliedTree(
  id: '초3-그림그래프-응용',
  title: '그림그래프 응용·심화',
  codes: const ['4수04-01'],
  summary: '그림그래프로 모르는 값을 구하고, 자료를 해석해요.',
  remember: '큰 그림·작은 그림의 값을 먼저 확인해요.',
  core: '전체 합에서 아는 값을 빼면 모르는 값이 나와요.',
  typePrefix: 'E3-PGX',
  titles: const ['빈 곳의 값', '거꾸로 생각하기', '그림 수 세기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    final f = _pg(r);
    final total = f.values.reduce((a, b) => a + b);
    final k = r.nextInt(4);
    return numQ('네 곳의 합이 ${yeyo('$total')}. ${f.labels[k]}의 수는 얼마일까요? (나머지는 그래프에서 읽어요)', f.values[k],
        '$total에서 나머지 세 곳을 빼요.',
        figure: ElemPictureGraphFigure(f.labels, [for (var j = 0; j < 4; j++) j == k ? 0 : f.values[j]]));
  },
  reverse: (r, i) {
    final n = rnd(r, 11, 59);
    return numQ('큰 그림이 10, 작은 그림이 1을 나타내요. ${eulReul(n)} 나타내려면 작은 그림은 몇 개 필요할까요?', n % 10, '$n = ${n ~/ 10 * 10} + ${n % 10}');
  },
  mix: (r, i) {
    final n = rnd(r, 11, 99);
    return numQ('큰 그림이 10, 작은 그림이 1을 나타내요. ${eulReul(n)} 나타내려면 그림은 모두 몇 개 필요할까요?', n ~/ 10 + n % 10,
        '큰 그림 ${n ~/ 10}개, 작은 그림 ${n % 10}개');
  },
  twoStep: (r, i) {
    final f = _pg(r);
    final k = r.nextInt(4);
    final price = rnd(r, 2, 9) * 100;
    return numQ('${f.labels[k]}의 수만큼 한 개에 $price원인 물건을 사면 모두 몇 원일까요?', f.values[k] * price,
        '${times(f.values[k], price)} = ${f.values[k] * price}', figure: f);
  },
  speed: (r, i) {
    final a = rnd(r, 1, 9), b = rnd(r, 0, 9);
    return numQ('큰 그림(10) $a개, 작은 그림(1) $b개 → □', a * 10 + b, '${a * 10 + b}');
  },
  speedSeconds: 5,
);

final ElemUnit unitG3PicGraph = ElemUnit(
  id: 'g3-picgraph',
  grade: 3,
  term: 2,
  title: '그림그래프',
  achievementCodes: const ['4수04-01'],
  trees: [_g3PicGraph],
  applied: _g3PicGraphApplied,
);
