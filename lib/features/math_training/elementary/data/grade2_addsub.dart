/// 초2 「덧셈과 뺄셈」(1학기): 받아올림 덧셈 · 받아내림 뺄셈 · 덧셈과 뺄셈의 관계와 □ · 세 수 계산.
///
/// 근거: 경기도교육청 2024 1학기 평가계획 예시 「3. 덧셈과 뺄셈」[2수01-06][2수01-07][2수01-08][2수01-09].
/// 별책 8 해설: 덧셈은 두 자리 수 범위에서 다루되 합이 세 자리 수인 경우도 포함한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

ElemTensOnesFigure _bars(int a, int b, String op) => ElemTensOnesFigure([tensOnes(a), tensOnes(b)], op: op);

/// 두 자리 + 한 자리, 일의 자리 받아올림(합 ≤ 99).
(int, int) carry21(Random r) {
  final a = rnd(r, 12, 89);
  final o = a % 10;
  if (o == 0 || a + (10 - o) > 99) return (28, 6);
  final b = rnd(r, max(10 - o, 2), 9);
  return a + b > 99 ? (a, 10 - o) : (a, b);
}

/// 두 자리 + 두 자리, 일의 자리 받아올림(합 ≤ 99).
(int, int) carry22(Random r) {
  final ao = rnd(r, 2, 9);
  final bo = rnd(r, 10 - ao, 9);
  final at = rnd(r, 1, 7);
  final bt = rnd(r, 1, 8 - at);
  return (at * 10 + ao, bt * 10 + bo);
}

/// 두 자리 + 두 자리, 합이 세 자리(십의 자리 받아올림).
(int, int) carryHundred(Random r) {
  final at = rnd(r, 3, 9);
  final bt = rnd(r, 10 - at, 9);
  final ao = rnd(r, 0, 9);
  final bo = rnd(r, 0, 9 - ao);
  return (at * 10 + ao, bt * 10 + bo);
}

/// 두 자리 − 한 자리, 받아내림.
(int, int) borrow21(Random r) {
  final a = rnd(r, 21, 98);
  final o = a % 10;
  if (o >= 8) return (a - o + 3, rnd(r, 4, 9));
  return (a, rnd(r, o + 1, 9));
}

/// 두 자리 − 두 자리, 받아내림(차 ≥ 1).
(int, int) borrow22(Random r) {
  final ao = rnd(r, 0, 8);
  final bo = rnd(r, ao + 1, 9);
  final at = rnd(r, 3, 9);
  final bt = rnd(r, 1, at - 1);
  return (at * 10 + ao, bt * 10 + bo);
}

String _carryHow(int a, int b) {
  final ones = a % 10 + b % 10;
  return '일의 자리 ${a % 10} + ${b % 10} = $ones, 1을 올리고 ${eulReul(ones - 10)} 써요. 답은 ${yeyo('${a + b}')}.';
}

String _borrowHow(int a, int b) {
  final top = a % 10 + 10;
  return '일의 자리 ${a % 10}에서 ${eulReul(b % 10)} 뺄 수 없어 십의 자리에서 10을 받아내려요. '
      '$top $kMinus ${b % 10} = ${top - b % 10}, 답은 ${yeyo('${a - b}')}.';
}

// ─────────────────────────────────────────────────────────────
// 1) 받아올림이 있는 덧셈
// ─────────────────────────────────────────────────────────────

final ElemTree _carryAdd = ElemTree(
  id: '초2-덧뺄-01',
  title: '받아올림이 있는 덧셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-06'],
  summary: '각 자리에서 받아올린 수까지 더한 합이 10 이상이면 윗자리로 1을 올려요.',
  legacyLevelIds: const ['add_06', 'add_10', 'E-ADD-26', 'E-ADD-27'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '줄넘기를 어제 27번, 오늘 35번 했어요. 모두 몇 번일까요?')],
      figure: ElemTensOnesFigure([(2, 7), (3, 5)], op: '+'),
    ),
    ElemScreen(
      title: '일의 자리부터',
      lines: [
        ElemLine(ElemLineKind.student, '7 + 5 = 12, 일의 자리에 12를 다 써요?'),
        ElemLine(ElemLineKind.teacher, '아니에요. 낱개 10개를 십 모형 1개로 바꿔 십의 자리로 올려요.'),
        ElemLine(ElemLineKind.why, '한 자리에는 숫자를 하나만 쓸 수 있기 때문이에요.'),
      ],
      figure: ElemTenFrameFigure(first: 7, second: 5),
    ),
    ElemScreen(
      title: '27 + 35',
      lines: [
        ElemLine(ElemLineKind.student, '그럼 27 + 35는요?'),
        ElemLine(ElemLineKind.teacher, '일의 자리에 2를 쓰고, 십의 자리는 2 + 3 + 1 = 6, 답은 62예요.'),
      ],
      figure: ElemTableFigure(['', '십', '일'], [
        ['', '1', ''],
        ['', '2', '7'],
        ['+', '3', '5'],
        ['', '6', '2'],
      ]),
    ),
    ElemScreen(
      title: '합이 세 자리',
      lines: [
        ElemLine(ElemLineKind.student, '십의 자리 합이 꼭 10을 넘어야 하나요?'),
        ElemLine(ElemLineKind.teacher, '아니에요. 십의 자리 합이 10이어도 백의 자리로 1을 올려요. 그림의 84 + 52는 136이에요.'),
      ],
      figure: ElemTableFigure(['', '백', '십', '일'], [
        ['', '', '8', '4'],
        ['+', '', '5', '2'],
        ['', '1', '3', '6'],
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '일의 자리부터 더하고, 받아올린 수까지 더한 합이 10 이상이면 윗자리로 1을 올려요.'),
        ElemLine(ElemLineKind.remember, '69 + 21 = 90에서는 일의 자리가, 60 + 40 = 100에서는 십의 자리가 딱 10이어서 받아올려요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '38 + 45 = ?')],
      figure: ElemTensOnesFigure([(3, 8), (4, 5)], op: '+'),
      check: ElemCheck(choices: ['73', '83', '713'], answerIndex: 1, reveal: '8 + 5 = 13, 1을 올려 3 + 4 + 1 = 8, 83이에요.'),
    ),
  ],
  examples: const [
    ElemScreen(
      title: '예제 1 · 두 자리 + 한 자리',
      lines: [
        ElemLine(ElemLineKind.teacher, '46 + 8은?'),
        ElemLine(ElemLineKind.why, '6 + 8 = 14, 1을 올려 4 + 1 = 5'),
      ],
      figure: ElemTensOnesFigure([(4, 6), (0, 8)], op: '+'),
      check: ElemCheck(choices: ['54', '44', '414'], answerIndex: 0, reveal: '46 + 8 = 54예요.'),
    ),
    ElemScreen(
      title: '예제 2 · 생활 장면',
      lines: [ElemLine(ElemLineKind.teacher, '사과 56개와 귤 67개를 모으면 모두 몇 개일까요?')],
      check: ElemCheck(choices: ['113', '123', '1113'], answerIndex: 1, reveal: '6 + 7 = 13, 5 + 6 + 1 = 12, 123개예요.'),
    ),
  ],
  stages: [
    stage('초2-덧뺄-01', 'compute', _c, '받아올림 덧셈', 8, 'E2-AS01-C', (r, i) {
      final (a, b) = switch (i % 3) {
        0 => carry21(r),
        1 => carry22(r),
        _ => carryHundred(r),
      };
      return numQ('${plus(a, b)} = □', a + b, i % 3 == 2 ? '받아올린 수까지 더한 십의 자리 합이 ${a ~/ 10 + b ~/ 10 + (a % 10 + b % 10) ~/ 10}이에요. 10 이상이므로 백의 자리로 1을 올려요. ${plus(a, b)} = ${a + b}' : _carryHow(a, b),
          figure: i < 3 ? _bars(a, b, '+') : null);
    }),
    ...wordStages(
      treeId: '초2-덧뺄-01',
      typePrefix: 'E2-AS01',
      make: (r, i, k) {
        final (a, b) = i.isEven ? carry22(r) : carry21(r);
        return addWordProblem(r, i, k, a, b,
            picture: (s, x, y) => _bars(x, y, '+'), hint: (x, y) => _bars(x, y, '+'), how: _carryHow(a, b));
      },
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 2) 받아내림이 있는 뺄셈
// ─────────────────────────────────────────────────────────────

final ElemTree _borrowSub = ElemTree(
  id: '초2-덧뺄-02',
  title: '받아내림이 있는 뺄셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-06'],
  summary: '일의 자리끼리 뺄 수 없으면 십의 자리에서 10을 받아내려요.',
  legacyLevelIds: const ['sub_06', 'sub_10', 'E-SUB-21', 'E-SUB-22', 'E-SUB-23'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '색종이 42장 가운데 17장을 썼어요. 남은 색종이는 몇 장일까요?')],
      figure: ElemTensOnesFigure([(4, 2)]),
    ),
    ElemScreen(
      title: '일의 자리가 모자라요',
      lines: [
        ElemLine(ElemLineKind.student, '2에서 7을 뺄 수 없어요.'),
        ElemLine(ElemLineKind.teacher, '십 모형 하나를 낱개 10개로 바꿔요. 그러면 12 − 7 = 5예요.'),
        ElemLine(ElemLineKind.why, '10을 받아내리면 일의 자리가 12가 되기 때문이에요.'),
      ],
      figure: ElemTensOnesFigure([(3, 12)], fadedOnes: 7),
    ),
    ElemScreen(
      title: '42 − 17',
      lines: [
        ElemLine(ElemLineKind.student, '십의 자리는요?'),
        ElemLine(ElemLineKind.teacher, '하나를 내려 주었으니 3 − 1 = 2, 답은 25예요.'),
      ],
      figure: ElemTableFigure(['', '십', '일'], [
        ['', '3', '10'],
        ['', '4', '2'],
        ['−', '1', '7'],
        ['', '2', '5'],
      ]),
    ),
    ElemScreen(
      title: '몇십에서 빼기',
      lines: [
        ElemLine(ElemLineKind.student, '50 − 23처럼 일의 자리가 0이면요?'),
        ElemLine(ElemLineKind.teacher, '똑같이 10을 받아내려요. 10 − 3 = 7, 4 − 2 = 2, 27이에요.'),
      ],
      figure: ElemTensOnesFigure([(4, 10)], fadedOnes: 3),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '뺄 수 없으면 십의 자리에서 10을 받아내려요.'),
        ElemLine(ElemLineKind.remember, '받아내린 자리는 1 작아져요!'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '63 − 28 = ?')],
      check: ElemCheck(choices: ['45', '35', '25'], answerIndex: 1, reveal: '13 − 8 = 5, 5 − 2 = 3, 35예요.'),
    ),
  ],
  examples: const [
    ElemScreen(
      title: '예제 1 · 두 자리 − 한 자리',
      lines: [ElemLine(ElemLineKind.teacher, '34 − 9는?')],
      figure: ElemTensOnesFigure([(2, 14)], fadedOnes: 9),
      check: ElemCheck(choices: ['25', '35', '24'], answerIndex: 0, reveal: '14 − 9 = 5, 십의 자리 2, 25예요.'),
    ),
    ElemScreen(
      title: '예제 2 · 생활 장면',
      lines: [ElemLine(ElemLineKind.teacher, '버스에 51명이 있었는데 24명이 내렸어요. 남은 사람은?')],
      check: ElemCheck(choices: ['27', '33', '37'], answerIndex: 0, reveal: '11 − 4 = 7, 4 − 2 = 2, 27명이에요.'),
    ),
  ],
  stages: [
    stage('초2-덧뺄-02', 'compute', _c, '받아내림 뺄셈', 8, 'E2-AS02-C', (r, i) {
      final (a, b) = switch (i % 3) {
        0 => borrow21(r),
        1 => borrow22(r),
        _ => (rnd(r, 3, 9) * 10, 0),
      };
      if (i % 3 == 2) {
        final bb = rnd(r, 11, a - 1);
        final b2 = bb % 10 == 0 ? bb - 1 : bb;
        return numQ('${minus(a, b2)} = □', a - b2, _borrowHow(a, b2));
      }
      return numQ('${minus(a, b)} = □', a - b, _borrowHow(a, b),
          figure: i < 3 ? ElemTensOnesFigure([(a ~/ 10 - 1, a % 10 + 10)], fadedOnes: b % 10) : null);
    }),
    ...wordStages(
      treeId: '초2-덧뺄-02',
      typePrefix: 'E2-AS02',
      make: (r, i, k) {
        final (a, b) = i.isEven ? borrow22(r) : borrow21(r);
        return subWordProblem(r, i, k, a, b,
            picture: (s, x, y) => ElemTensOnesFigure([tensOnes(x), tensOnes(y)], op: kMinus),
            hint: (x, y) => ElemTensOnesFigure([(x ~/ 10 - 1, x % 10 + 10)], fadedOnes: y % 10),
            how: _borrowHow(a, b));
      },
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 3) 덧셈과 뺄셈의 관계 · □가 있는 식
// ─────────────────────────────────────────────────────────────

ElemProblem _relationQ(Random r) {
  final (a, b) = carry22(r);
  final s = a + b;
  final keepA = r.nextBool();
  final ans = keepA ? '${minus(s, b)} = $a' : '${minus(s, a)} = $b';
  return choiceQ(
    r,
    '${plus(a, b)} = ${eulReul(s)} 뺄셈식으로 바르게 나타낸 것은?',
    ans,
    ['${minus(s, b)} = $b', '${minus(a, b)} = $s', '${minus(s, a)} = $a', '${minus(b, a)} = $s'].where((e) => e != ans),
    '전체 $s에서 한 부분을 빼면 다른 부분이 남아요.',
  );
}

ElemProblem _boxQ(Random r, int i) {
  final (a, b) = carry22(r);
  final s = a + b;
  return switch (i % 4) {
    0 => numQ('□ + $b = $s', a, '□ = ${minus(s, b)} = ${yeyo('$a')}.'),
    1 => numQ('$a + □ = $s', b, '□ = ${minus(s, a)} = ${yeyo('$b')}.'),
    2 => numQ('□ $kMinus $b = $a', s, '□ = ${plus(a, b)} = ${yeyo('$s')}.'),
    _ => numQ('$s $kMinus □ = $a', b, '□ = ${minus(s, a)} = ${yeyo('$b')}.'),
  };
}

/// □ 문장제. 「처음 몇 개에 b개를 더 받아 s개」 → □ + b = s.
ElemProblem _boxWord(Random r, int i, ElemStageKind k) {
  final (a, b) = carry22(r);
  final s = a + b;
  final t = pick(r, const [('구슬', '개'), ('딱지', '장'), ('스티커', '장'), ('동화책', '권')]);
  final text = '${iGa(t.$1)} 몇 ${t.$2} 있었어요. ${eulReul('$b${t.$2}')} 더 받았더니 ${iGa('$s${t.$2}')} 되었어요. '
      '처음에 있던 ${eunNeun(t.$1)} 몇 ${t.$2}일까요?';
  final whole = ElemPartWholeFigure(whole: s, right: b);
  final how = '□ + $b = $s 이므로 □ = ${minus(s, b)} = ${yeyo('$a${t.$2}')}.';
  if (k == ElemStageKind.wordPicture) {
    return ElemProblem(prompt: text, answer: '$a', explanation: how, figure: whole);
  }
  final fig = k == ElemStageKind.wordHint ? whole : null;
  if (i.isEven) {
    return ElemProblem(
      prompt: '$text\n□를 구하는 식을 고르세요.',
      answer: minus(s, b),
      choices: choicesWith(r, minus(s, b), [plus(s, b), minus(b, s), plus(a, b)], count: 4),
      explanation: '□ + $b = $s 이니까 □는 ${minus(s, b)}로 구해요.',
      figure: fig,
    );
  }
  return ElemProblem(prompt: text, answer: '$a', explanation: how, figure: fig);
}

final ElemTree _relationBox = ElemTree(
  id: '초2-덧뺄-03',
  title: '덧셈과 뺄셈의 관계, □가 있는 식',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-07', '2수01-09'],
  summary: '덧셈식을 뺄셈식으로 바꾸고, □의 값을 구해요.',
  legacyLevelIds: const ['E-EQ-01', 'E-EQ-02', 'E-EQ-10', 'E-EQ-11', 'E-ADD-24'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '빨간 풍선 15개, 파란 풍선 27개, 모두 42개예요.')],
      figure: ElemPartWholeFigure(whole: 42, left: 15, right: 27),
    ),
    ElemScreen(
      title: '덧셈식 → 뺄셈식',
      lines: [
        ElemLine(ElemLineKind.student, '15 + 27 = 42를 뺄셈식으로 바꿀 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '네. 42 − 27 = 15, 42 − 15 = 27 두 개를 만들 수 있어요.'),
        ElemLine(ElemLineKind.why, '전체에서 한 부분을 빼면 다른 부분이 남기 때문이에요.'),
      ],
      figure: ElemPartWholeFigure(whole: 42, left: 15, right: 27),
    ),
    ElemScreen(
      title: '□가 있는 식',
      lines: [
        ElemLine(ElemLineKind.student, '□ + 8 = 23에서 □는 어떻게 구해요?'),
        ElemLine(ElemLineKind.teacher, '뺄셈식으로 바꿔요. □ = 23 − 8 = 15예요.'),
      ],
      figure: ElemPartWholeFigure(whole: 23, right: 8),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '부분 + 부분 = 전체, 전체 − 부분 = 다른 부분'),
        ElemLine(ElemLineKind.remember, '□를 구할 때는 관계를 이용해 식을 바꿔요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '□ − 16 = 25에서 □는?')],
      check: ElemCheck(choices: ['9', '31', '41'], answerIndex: 2, reveal: '□ = 25 + 16 = 41이에요.'),
    ),
  ],
  stages: [
    stage('초2-덧뺄-03', 'compute', _c, '관계와 □ 구하기', 10, 'E2-AS03-C', (r, i) => i % 3 == 2 ? _relationQ(r) : _boxQ(r, i)),
    ...wordStages(treeId: '초2-덧뺄-03', typePrefix: 'E2-AS03', make: _boxWord),
  ],
);

// ─────────────────────────────────────────────────────────────
// 4) 세 수의 덧셈과 뺄셈
// ─────────────────────────────────────────────────────────────

/// 세 수 (a, b, c, 연산 두 개). 중간값과 답은 0 이상 99 이하.
(int, int, int, bool, bool) threeNums(Random r) {
  while (true) {
    final a = rnd(r, 15, 80);
    final b = rnd(r, 5, 40);
    final c = rnd(r, 5, 40);
    final op1 = r.nextBool();
    final op2 = r.nextBool();
    final m = op1 ? a + b : a - b;
    final e = op2 ? m + c : m - c;
    if (m < 0 || m > 99 || e < 0 || e > 99 || b == c) continue;
    return (a, b, c, op1, op2);
  }
}

String _threeExpr(int a, int b, int c, bool op1, bool op2) =>
    '$a ${op1 ? '+' : kMinus} $b ${op2 ? '+' : kMinus} $c';

int _threeVal(int a, int b, int c, bool op1, bool op2) {
  final m = op1 ? a + b : a - b;
  return op2 ? m + c : m - c;
}

ElemProblem _threeWord(Random r, int i, ElemStageKind k) {
  final (a, b, c, _, _) = threeNums(r);
  // 문장제는 「받고 + , 쓰고 −」 장면으로 만든다.
  final op1 = a + b <= 99 && r.nextBool();
  final op2 = !op1 || _threeVal(a, b, c, op1, true) > 99 ? false : r.nextBool();
  final mid = op1 ? a + b : a - b;
  if (mid < 0 || (op2 ? mid + c : mid - c) < 0) {
    return _threeWord(r, i, k);
  }
  final ans = _threeVal(a, b, c, op1, op2);
  final text = '스티커가 $a장 있었어요. 친구에게 $b장을 ${op1 ? '받았고' : '주었고'}, 동생에게 $c장을 ${op2 ? '받았어요' : '주었어요'}. 지금 스티커는 몇 장일까요?';
  final expr = _threeExpr(a, b, c, op1, op2);
  final line = ElemNumberLineFigure(
    min: [a, mid, ans].reduce(min) ~/ 10 * 10,
    max: ([a, mid, ans].reduce(max) ~/ 10 + 1) * 10,
    start: a,
    jumps: [op1 ? b : -b, op2 ? c : -c],
  );
  final how = '$expr = ${yeyo('$ans')}. 앞에서부터 차례로 계산해요.';
  if (k == ElemStageKind.wordPicture) {
    return ElemProblem(prompt: text, answer: '$ans', explanation: how, figure: line);
  }
  final fig = k == ElemStageKind.wordHint ? line : null;
  if (i.isEven) {
    return ElemProblem(
      prompt: '$text\n알맞은 식을 고르세요.',
      answer: expr,
      choices: choicesWith(r, expr, [
        _threeExpr(a, b, c, !op1, op2),
        _threeExpr(a, b, c, op1, !op2),
        _threeExpr(a, b, c, !op1, !op2),
      ], count: 4),
      explanation: '받으면 더하고, 주면 빼요: $expr',
      figure: fig,
    );
  }
  return ElemProblem(prompt: text, answer: '$ans', explanation: how, figure: fig);
}

final ElemTree _threeCalc = ElemTree(
  id: '초2-덧뺄-04',
  title: '세 수의 덧셈과 뺄셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-08'],
  summary: '세 수의 계산은 앞에서부터 차례로 해요.',
  legacyLevelIds: const ['add_08', 'sub_07', 'sub_08', 'E-ADD-22'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '버스에 25명이 있었어요. 12명이 타고 8명이 내렸어요.')],
      figure: ElemNumberLineFigure(min: 20, max: 40, start: 25, jumps: [12, -8]),
    ),
    ElemScreen(
      title: '앞에서부터',
      lines: [
        ElemLine(ElemLineKind.student, '25 + 12 − 8은 어떻게 계산해요?'),
        ElemLine(ElemLineKind.teacher, '앞에서부터 차례로 해요. 25 + 12 = 37, 37 − 8 = 29예요.'),
        ElemLine(ElemLineKind.why, '덧셈과 뺄셈이 섞이면 순서를 바꾸면 답이 달라질 수 있어요.'),
      ],
      figure: ElemNumberLineFigure(min: 20, max: 40, start: 25, jumps: [12, -8]),
    ),
    ElemScreen(
      title: '10을 먼저 만들기',
      lines: [
        ElemLine(ElemLineKind.student, '덧셈만 있으면요? 17 + 6 + 4'),
        ElemLine(ElemLineKind.teacher, '덧셈만 있으면 6 + 4 = 10을 먼저 더해도 같아요. 17 + 10 = 27이에요.'),
      ],
      figure: ElemDotsFigure([6, 4]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '뺄셈이 있으면 꼭 앞에서부터 차례로!'),
        ElemLine(ElemLineKind.remember, '덧셈만 있으면 합이 10인 두 수를 먼저 더하면 편해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '50 − 20 − 13 = ?')],
      check: ElemCheck(choices: ['17', '43', '7'], answerIndex: 0, reveal: '50 − 20 = 30, 30 − 13 = 17이에요.'),
    ),
  ],
  stages: [
    stage('초2-덧뺄-04', 'compute', _c, '세 수 계산', 12, 'E2-AS04-C', (r, i) {
      final (a, b, c, op1, op2) = threeNums(r);
      final e = _threeExpr(a, b, c, op1, op2);
      final m = op1 ? a + b : a - b;
      final v = _threeVal(a, b, c, op1, op2);
      return numQ('$e = □', v, '앞에서부터: ${op1 ? plus(a, b) : minus(a, b)} = $m, ${op2 ? plus(m, c) : minus(m, c)} = $v');
    }),
    ...wordStages(treeId: '초2-덧뺄-04', typePrefix: 'E2-AS04', make: _threeWord),
  ],
);

// ─────────────────────────────────────────────────────────────
// 2순환
// ─────────────────────────────────────────────────────────────

final ElemTree _addSubApplied = ElemTree(
  id: '초2-덧뺄-응용',
  title: '덧셈과 뺄셈 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-06', '2수01-07', '2수01-08', '2수01-09'],
  summary: '받아올림·받아내림, □, 세 수 계산을 엮은 문제를 빠르게 풀어요.',
  legacyLevelIds: const ['E-EQ-13', 'E-EQ-14', 'E-INEQ-04', 'E-INEQ-05'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '10 이상이면 올리고, 뺄 때 모자라면 10을 내려요.'),
        ElemLine(ElemLineKind.core, '□ + 27 = 61 이면 □ = 61 − 27'),
      ],
      figure: ElemPartWholeFigure(whole: 61, right: 27),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-덧뺄-응용',
    typePrefix: 'E2-AS1X',
    blank: (r, i) => _boxQ(r, i + 1),
    reverse: (r, i) {
      final (a, b) = borrow22(r);
      return i.isEven
          ? numQ('어떤 수에 ${eulReul(b)} 더해야 할 것을 잘못하여 뺐더니 ${iGa(a - b)} 되었어요. 바르게 계산하면?', a + b,
              '어떤 수는 ${plus(a - b, b)} = $a, 바른 계산은 ${plus(a, b)} = ${yeyo('${a + b}')}.')
          : numQ('어떤 수에서 ${eulReul(b)} 빼야 할 것을 잘못하여 더했더니 ${iGa(a + b)} 되었어요. 바르게 계산하면?', a - b,
              '어떤 수는 ${minus(a + b, b)} = $a, 바른 계산은 ${minus(a, b)} = ${yeyo('${a - b}')}.');
    },
    mixThree: (r, i) {
      final (a, b, c, op1, op2) = threeNums(r);
      final v = _threeVal(a, b, c, op1, op2);
      return numQ('${_threeExpr(a, b, c, op1, op2)} = □', v, '앞에서부터 차례로 계산하면 ${yeyo('$v')}.');
    },
    twoStep: (r, i) {
      final (a, b) = carry22(r);
      final c = rnd(r, 11, a + b - 10);
      return i.isEven
          ? numQ('줄넘기를 오전에 $a번, 오후에 $b번 했어요. 형은 모두 합한 것보다 $c번 적게 했어요. 형은 몇 번 했을까요?', a + b - c,
              '${plus(a, b)} = ${a + b}, ${minus(a + b, c)} = ${a + b - c}')
          : numQ('도서관에 동화책이 $a권, 위인전이 $b권 있어요. 그중 $c권을 빌려 갔어요. 남은 책은 몇 권일까요?', a + b - c,
              '${plus(a, b)} = ${a + b}, ${minus(a + b, c)} = ${a + b - c}');
    },
    speed: (r, i) {
      final (a, b) = i.isEven ? carry22(r) : borrow22(r);
      return i.isEven ? numQ('${plus(a, b)} = □', a + b, '${plus(a, b)} = ${a + b}') : numQ('${minus(a, b)} = □', a - b, '${minus(a, b)} = ${a - b}');
    },
    speedSeconds: 6,
  ),
);

final ElemUnit unitAddSubG2 = ElemUnit(
  id: 'g2-addsub',
  grade: 2,
  term: 1,
  title: '덧셈과 뺄셈',
  achievementCodes: const ['2수01-06', '2수01-07', '2수01-08', '2수01-09'],
  trees: [_carryAdd, _borrowSub, _relationBox, _threeCalc],
  applied: _addSubApplied,
);
