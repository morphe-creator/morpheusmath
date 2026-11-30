/// 초1 수 단원: 9까지의 수 · 50까지의 수 · 100까지의 수 (+ 단원별 2순환).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

const List<ElemThing> _countThings = [
  ElemThing.cookie,
  ElemThing.car,
  ElemThing.apple,
  ElemThing.coin,
  ElemThing.flower,
  ElemThing.ball,
  ElemThing.candy,
  ElemThing.book,
];

const List<String> _ordinals = ['첫째', '둘째', '셋째', '넷째', '다섯째', '여섯째', '일곱째', '여덟째', '아홉째'];

/// 1 큰 수 · 1 작은 수 · 바로 다음/앞 수.
ElemProblem _neighbor(Random r, int lo, int hi) {
  final n = rnd(r, lo + 1, hi - 1);
  return switch (r.nextInt(4)) {
    0 => numQ('$n보다 1 큰 수는?', n + 1, '$n 바로 다음 수는 ${yeyo('${n + 1}')}.'),
    1 => numQ('$n보다 1 작은 수는?', n - 1, '$n 바로 앞의 수는 ${yeyo('${n - 1}')}.'),
    2 => numQ('$n 바로 다음 수는?', n + 1, '수를 셀 때 $n 다음은 ${yeyo('${n + 1}')}.'),
    _ => numQ('$n 바로 앞의 수는?', n - 1, '수를 셀 때 $n 앞은 ${yeyo('${n - 1}')}.'),
  };
}

/// 두 수 비교(보기 고르기).
ElemProblem _compareTwo(Random r, int lo, int hi) {
  final a = rnd(r, lo, hi);
  var b = rnd(r, lo, hi);
  while (b == a) {
    b = rnd(r, lo, hi);
  }
  final big = r.nextBool();
  final ans = big ? max(a, b) : min(a, b);
  final other = big ? min(a, b) : max(a, b);
  return choiceQ(
    r,
    '${waGwa(a)} $b 가운데 더 ${big ? '큰' : '작은'} 수는?',
    '$ans',
    ['$other'],
    big ? '${eunNeun(ans)} $other보다 커요.' : '${eunNeun(ans)} $other보다 작아요.',
    count: 2,
  );
}

/// 세 수 가운데 가장 큰/작은 수.
ElemProblem _compareThree(Random r, int lo, int hi) {
  final set = <int>{};
  while (set.length < 3) {
    set.add(rnd(r, lo, hi));
  }
  final l = set.toList();
  final big = r.nextBool();
  final ans = big ? l.reduce(max) : l.reduce(min);
  return choiceQ(
    r,
    '${l[0]}, ${l[1]}, ${l[2]} 가운데 가장 ${big ? '큰' : '작은'} 수는?',
    '$ans',
    [for (final v in l) if (v != ans) '$v'],
    '가장 ${big ? '큰' : '작은'} 수는 ${yeyo('$ans')}.',
  );
}

// ─────────────────────────────────────────────────────────────
// 9까지의 수
// ─────────────────────────────────────────────────────────────

final ElemTree _num9Count = ElemTree(
  id: '초1-수9-01',
  title: '수 세기 (0~9)',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-01'],
  summary: '하나, 둘, 셋… 물건을 세고 수로 써요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '내 신발, 간식, 장난감이 몇 개인지 세어 봐요.')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.shoe, 3)]),
    ),
    ElemScreen(
      title: '세기',
      lines: [
        ElemLine(ElemLineKind.student, '사과가 몇 개예요?'),
        ElemLine(ElemLineKind.teacher, '하나, 둘, 셋, 넷. 4개예요.'),
      ],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.apple, 4)], showCounts: true),
    ),
    ElemScreen(
      title: '0',
      lines: [
        ElemLine(ElemLineKind.student, '접시에 하나도 없으면요?'),
        ElemLine(ElemLineKind.teacher, '아무것도 없으면 0이라고 써요.'),
      ],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.cookie, 0)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '마지막에 센 수가 모두의 개수예요.'),
        ElemLine(ElemLineKind.remember, '하나씩 짚으며 한 번만 세요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '자동차는 몇 대일까요?')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.car, 6)]),
      check: ElemCheck(choices: ['5', '6', '7'], answerIndex: 1, reveal: '하나씩 세면 6대예요.'),
    ),
  ],
  stages: [
    stage('초1-수9-01', 'compute', _c, '세어 보기', 6, 'E1-N9-01-C', (r, i) {
      final t = pick(r, _countThings);
      final n = i == 3 ? 0 : rnd(r, 1, 9);
      return numQ('그림의 ${eunNeun(t.nameKo)} 몇 ${t.counter}일까요?', n,
          n == 0 ? '하나도 없으니 0이에요.' : '하나씩 세면 ${yeyo('$n${t.counter}')}.',
          figure: ElemGroupsFigure([ElemGroup(t, n)]));
    }),
  ],
);

final ElemTree _num9Order = ElemTree(
  id: '초1-수9-02',
  title: '수의 순서와 1 큰 수, 1 작은 수',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-01', '2수01-03'],
  summary: '줄 서기처럼 수의 순서를 알고 1 큰 수, 1 작은 수를 찾아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '급식 줄을 설 때 몇째인지 말할 수 있어요.')],
      figure: ElemNumberLineFigure(min: 0, max: 9),
    ),
    ElemScreen(
      title: '순서',
      lines: [
        ElemLine(ElemLineKind.student, '앞에서 셋째는 누구예요?'),
        ElemLine(ElemLineKind.teacher, '앞에서 하나, 둘, 셋 세어 3번째 친구예요.'),
      ],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.person, 5)], showCounts: true),
    ),
    ElemScreen(
      title: '1 큰 수, 1 작은 수',
      lines: [
        ElemLine(ElemLineKind.student, '5보다 1 큰 수는요?'),
        ElemLine(ElemLineKind.teacher, '바로 다음 수 6이에요. 1 작은 수는 4예요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9, marks: [4, 5, 6]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '1 큰 수는 바로 다음 수, 1 작은 수는 바로 앞의 수예요.'),
        ElemLine(ElemLineKind.remember, '0 1 2 3 4 5 6 7 8 9'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9),
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '7보다 1 작은 수는?')],
      figure: ElemNumberLineFigure(min: 0, max: 9, marks: [7]),
      check: ElemCheck(choices: ['6', '7', '8'], answerIndex: 0, reveal: '7 바로 앞의 수는 6이에요.'),
    ),
  ],
  stages: [
    stage('초1-수9-02', 'compute', _c, '순서 · 1 큰 수 · 1 작은 수', 6, 'E1-N9-02-C', (r, i) {
      if (i % 3 == 2) {
        final k = rnd(r, 1, 7);
        return numQ('급식 줄 앞에서 ${_ordinals[k]}에 선 친구 앞에는 몇 명이 있을까요?', k,
            '${_ordinals[k]}이면 앞에 ${yeyo('$k명')}.',
            figure: ElemGroupsFigure([ElemGroup(ElemThing.person, k + 1)], showCounts: true));
      }
      return _neighbor(r, 0, 9);
    }),
  ],
);

final ElemTree _num9Compare = ElemTree(
  id: '초1-수9-03',
  title: '9까지 수의 크기 비교',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-03'],
  summary: '둘을 나란히 놓고 어느 쪽이 많은지 비교해요.',
  legacyLevelIds: const ['E-INEQ-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '누구 간식이 더 많은지 알아봐요.')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.candy, 7), ElemGroup(ElemThing.candy, 4)]),
    ),
    ElemScreen(
      title: '나란히 놓기',
      lines: [
        ElemLine(ElemLineKind.student, '사탕 7개와 4개, 뭐가 많아요?'),
        ElemLine(ElemLineKind.teacher, '하나씩 짝 지으면 7이 남아요. 7이 더 커요.'),
      ],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.candy, 7), ElemGroup(ElemThing.candy, 4)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '뒤에 세는 수가 더 큰 수예요.'),
        ElemLine(ElemLineKind.remember, '7은 4보다 커요. 4는 7보다 작아요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9, marks: [4, 7]),
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '3과 8 가운데 더 큰 수는?')],
      check: ElemCheck(choices: ['3', '8'], answerIndex: 1, reveal: '8은 3보다 커요.'),
    ),
  ],
  stages: [
    stage('초1-수9-03', 'compute', _c, '크기 비교', 4, 'E1-N9-03-C', (r, i) => _compareTwo(r, 0, 9)),
  ],
);

final ElemTree _num9Applied = ElemTree(
  id: '초1-수9-응용',
  title: '9까지의 수 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-01', '2수01-03'],
  summary: '순서와 크기 비교를 엮은 문제를 빠르게 풀어요.',
  legacyLevelIds: const ['E-INEQ-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '1 큰 수는 바로 다음 수, 1 작은 수는 바로 앞의 수예요.'),
        ElemLine(ElemLineKind.core, '뒤에 세는 수가 더 커요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-수9-응용',
    typePrefix: 'E1-N9X',
    titles: const ['가장 큰 수 · 가장 작은 수', '거꾸로 생각하기', '줄 서기 순서', '두 단계 생각', '시간 단축 도전'],
    blank: (r, i) => _compareThree(r, 0, 9),
    reverse: (r, i) {
      final k = rnd(r, 1, 2);
      final n = rnd(r, 0, 9 - k);
      return switch (i % 3) {
        0 => numQ('어떤 수보다 $k 큰 수가 ${iGa(n + k)} 돼요. 어떤 수는?', n, '${n + k}보다 $k 작은 수 ${yeyo('$n')}.'),
        1 => numQ('어떤 수보다 $k 작은 수가 ${iGa(n)} 돼요. 어떤 수는?', n + k, '$n보다 $k 큰 수 ${yeyo('${n + k}')}.'),
        _ => numQ('$k 큰 수가 ${iGa(n + k)} 되는 수는 무엇일까요?', n, '${n + k}에서 $k만큼 거꾸로 세면 ${yeyo('$n')}.'),
      };
    },
    mixThree: (r, i) {
      final total = rnd(r, 5, 9);
      final k = rnd(r, 1, total - 1);
      return i.isEven
          ? numQ('$total명이 한 줄로 섰어요. 나는 앞에서 ${_ordinals[k - 1]}예요. 내 뒤에는 몇 명이 있을까요?', total - k,
              '$total명 가운데 나와 내 앞 ${k - 1}명을 빼면 ${yeyo('${total - k}명')}.',
              figure: ElemGroupsFigure([ElemGroup(ElemThing.person, total)], showCounts: true))
          : numQ('$total명이 한 줄로 섰어요. 나는 앞에서 ${_ordinals[k - 1]}예요. 뒤에서는 몇째일까요? (수로 답해요)', total - k + 1,
              '내 뒤 ${total - k}명 다음이 나니까 뒤에서 ${total - k + 1}째예요.');
    },
    twoStep: (r, i) {
      final steps = [(1, 1), (-1, -1), (2, -1), (-2, 1), (1, 2), (-1, -2), (2, 2), (-2, -2)];
      final (a, b) = steps[i % steps.length];
      final lo = [0, -a, -a - b].reduce(max);
      final hi = [9, 9 - a, 9 - a - b].reduce(min);
      final n = rnd(r, lo, hi);
      String say(int d) => d > 0 ? '$d 큰 수' : '${-d} 작은 수';
      return numQ('$n보다 ${say(a)}보다 ${say(b)}는?', n + a + b, '$n → ${n + a} → ${n + a + b}');
    },
    speed: (r, i) => i.isEven ? _compareTwo(r, 0, 9) : _neighbor(r, 0, 9),
    speedSeconds: 3,
  ),
);

final ElemUnit unitNumbers9 = ElemUnit(
  id: 'g1-num9',
  grade: 1,
  term: 1,
  title: '9까지의 수',
  achievementCodes: const ['2수01-01', '2수01-03'],
  trees: [_num9Count, _num9Order, _num9Compare],
  applied: _num9Applied,
);

// ─────────────────────────────────────────────────────────────
// 50까지의 수
// ─────────────────────────────────────────────────────────────

ElemProblem _bundleQ(Random r, int lo, int hi, {required String thing}) {
  final n = rnd(r, lo, hi);
  final (t, o) = tensOnes(n);
  if (r.nextBool()) {
    return numQ('$thing 10개씩 묶음 $t개와 낱개 $o개는 몇일까요?', n,
        '10개씩 묶음 $t개는 ${t * 10}, 낱개 $o개를 더하면 ${yeyo('$n')}.',
        figure: ElemTensOnesFigure([(t, o)]));
  }
  return r.nextBool()
      ? numQ('${eunNeun(n)} 10개씩 묶음 몇 개와 낱개 $o개일까요? (묶음 수)', t,
          '$n = ${t * 10} + $o, 10개씩 묶음 ${yeyo('$t개')}.',
          figure: ElemTensOnesFigure([(t, o)]))
      : numQ('${eunNeun(n)} 10개씩 묶음 $t개와 낱개 몇 개일까요? (낱개 수)', o,
          '$n = ${t * 10} + $o, 낱개 ${yeyo('$o개')}.',
          figure: ElemTensOnesFigure([(t, o)]));
}

final ElemTree _num50Teens = ElemTree(
  id: '초1-수50-01',
  title: '10과 십몇',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-01'],
  summary: '9 다음은 10, 10과 낱개로 11~19를 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '달걀 10개 한 판처럼 10을 한 묶음으로 세요.')],
      figure: ElemTenFrameFigure(first: 10),
    ),
    ElemScreen(
      title: '10',
      lines: [
        ElemLine(ElemLineKind.student, '9보다 1 큰 수는요?'),
        ElemLine(ElemLineKind.teacher, '10이에요. 십 또는 열이라고 읽어요.'),
      ],
      figure: ElemTenFrameFigure(first: 9, second: 1),
    ),
    ElemScreen(
      title: '십몇',
      lines: [
        ElemLine(ElemLineKind.student, '10개 묶음 하나와 4개는요?'),
        ElemLine(ElemLineKind.teacher, '14예요. 십사 또는 열넷이라고 읽어요.'),
      ],
      figure: ElemTensOnesFigure([(1, 4)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '10개씩 묶음 1개와 낱개 4개 = 14'),
        ElemLine(ElemLineKind.remember, '앞자리는 묶음, 뒷자리는 낱개예요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '10개씩 묶음 1개와 낱개 7개는?')],
      figure: ElemTensOnesFigure([(1, 7)]),
      check: ElemCheck(choices: ['17', '71', '8'], answerIndex: 0, reveal: '10과 7이면 17이에요.'),
    ),
  ],
  stages: [
    stage('초1-수50-01', 'compute', _c, '10과 십몇', 6, 'E1-N50-01-C', (r, i) {
      if (i % 4 == 3) {
        final a = rnd(r, 1, 9);
        return numQ('${waGwa(a)} 몇을 모으면 10일까요?', 10 - a, '${waGwa(a)} ${eulReul(10 - a)} 모으면 10이에요.',
            figure: ElemTenFrameFigure(first: a));
      }
      return _bundleQ(r, 11, 19, thing: '달걀');
    }),
  ],
);

final ElemTree _num50Bundles = ElemTree(
  id: '초1-수50-02',
  title: '50까지의 수 (묶음과 낱개)',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-01'],
  summary: '10개씩 묶음과 낱개로 50까지의 수를 세요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '색종이를 10장씩 묶으면 많아도 쉽게 세요.')],
      figure: ElemTensOnesFigure([(3, 2)]),
    ),
    ElemScreen(
      title: '몇십',
      lines: [
        ElemLine(ElemLineKind.student, '10개씩 묶음 3개는요?'),
        ElemLine(ElemLineKind.teacher, '30이에요. 삼십 또는 서른이에요.'),
      ],
      figure: ElemTensOnesFigure([(3, 0)]),
    ),
    ElemScreen(
      title: '몇십몇',
      lines: [
        ElemLine(ElemLineKind.student, '묶음 3개와 낱개 2개는요?'),
        ElemLine(ElemLineKind.teacher, '32예요. 삼십이 또는 서른둘이에요.'),
      ],
      figure: ElemTensOnesFigure([(3, 2)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '10개씩 묶으면 세는 횟수가 줄어요.'),
        ElemLine(ElemLineKind.remember, '32 = 10개씩 묶음 3개 + 낱개 2개'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '10개씩 묶음 4개와 낱개 5개는?')],
      figure: ElemTensOnesFigure([(4, 5)]),
      check: ElemCheck(choices: ['45', '54', '9'], answerIndex: 0, reveal: '40과 5, 45예요.'),
    ),
  ],
  stages: [
    stage('초1-수50-02', 'compute', _c, '묶음과 낱개', 6, 'E1-N50-02-C',
        (r, i) => _bundleQ(r, 20, 50, thing: '색종이')),
  ],
);

final ElemTree _num50Compare = ElemTree(
  id: '초1-수50-03',
  title: '50까지 수의 순서와 크기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-03'],
  summary: '사물함 번호처럼 수의 순서를 알고 크기를 비교해요.',
  legacyLevelIds: const ['E-INEQ-02'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '사물함 번호, 신발장 번호에서 순서를 찾아요.')],
      figure: ElemNumberLineFigure(min: 20, max: 30),
    ),
    ElemScreen(
      title: '사이의 수',
      lines: [
        ElemLine(ElemLineKind.student, '27과 29 사이의 수는요?'),
        ElemLine(ElemLineKind.teacher, '28이에요.'),
      ],
      figure: ElemNumberLineFigure(min: 20, max: 30, marks: [27, 28, 29]),
    ),
    ElemScreen(
      title: '크기 비교',
      lines: [
        ElemLine(ElemLineKind.student, '35와 42는 뭐가 커요?'),
        ElemLine(ElemLineKind.teacher, '묶음이 많은 42가 더 커요.'),
      ],
      figure: ElemRowFigure([
        ElemTensOnesFigure([(3, 5)]),
        ElemTensOnesFigure([(4, 2)]),
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '묶음 수가 같으면 낱개를 비교해요.'),
        ElemLine(ElemLineKind.remember, '먼저 묶음, 다음 낱개!'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '26과 23 가운데 더 큰 수는?')],
      check: ElemCheck(choices: ['26', '23'], answerIndex: 0, reveal: '묶음이 같고 낱개 6이 3보다 커요.'),
    ),
  ],
  stages: [
    stage('초1-수50-03', 'compute', _c, '순서 · 크기 비교', 5, 'E1-N50-03-C', (r, i) {
      if (i % 3 == 2) {
        final n = rnd(r, 11, 49);
        return numQ('${waGwa(n - 1)} ${n + 1} 사이의 수는?', n, '${n - 1} 다음, ${n + 1} 앞은 ${yeyo('$n')}.');
      }
      return i.isEven ? _compareTwo(r, 10, 50) : _neighbor(r, 10, 50);
    }),
  ],
);

final ElemTree _num50Applied = ElemTree(
  id: '초1-수50-응용',
  title: '50까지의 수 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-01', '2수01-03'],
  summary: '묶음 바꾸기, 거꾸로 찾기, 두 단계 묶음 문제를 풀어요.',
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '낱개 10개는 묶음 1개와 같아요.'),
        ElemLine(ElemLineKind.core, '비교는 묶음 먼저, 다음 낱개!'),
      ],
      figure: ElemTensOnesFigure([(2, 10)]),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-수50-응용',
    typePrefix: 'E1-N50X',
    titles: const ['낱개가 10개 넘을 때', '거꾸로 생각하기', '가장 큰 수 · 가장 작은 수', '두 단계 묶음 문제', '시간 단축 도전'],
    blank: (r, i) {
      final t = rnd(r, 1, 3);
      final o = rnd(r, 10, 19);
      return numQ('10개씩 묶음 $t개와 낱개 $o개는 몇일까요?', t * 10 + o,
          '낱개 $o개 = 묶음 1개와 ${o - 10}개, 그래서 ${yeyo('${t * 10 + o}')}.',
          figure: ElemTensOnesFigure([(t, o)]));
    },
    reverse: (r, i) {
      final n = rnd(r, 11, 49);
      return i.isEven
          ? numQ('어떤 수보다 1 작은 수가 ${iGa(n - 1)} 돼요. 어떤 수는?', n, '${n - 1}보다 1 큰 수 ${yeyo('$n')}.')
          : numQ('어떤 수보다 1 큰 수가 ${iGa(n + 1)} 돼요. 어떤 수는?', n, '${n + 1}보다 1 작은 수 ${yeyo('$n')}.');
    },
    mixThree: (r, i) => _compareThree(r, 10, 50),
    twoStep: (r, i) {
      final t = rnd(r, 2, 4);
      final o = rnd(r, 1, 9);
      if (i.isOdd) {
        return numQ('사탕이 10개씩 $t봉지와 낱개 $o개 있어요. 1봉지를 더 받으면 모두 몇 개일까요?', (t + 1) * 10 + o,
            '${t * 10 + o}에 10을 더하면 ${yeyo('${(t + 1) * 10 + o}')}.',
            figure: ElemTensOnesFigure([(t, o)]));
      }
      return numQ('사탕이 10개씩 $t봉지와 낱개 $o개 있어요. 친구에게 1봉지를 주면 몇 개가 남을까요?', (t - 1) * 10 + o,
          '${t * 10 + o}에서 10을 빼면 ${yeyo('${(t - 1) * 10 + o}')}.',
          figure: ElemTensOnesFigure([(t, o)]));
    },
    speed: (r, i) => i.isEven ? _compareTwo(r, 10, 50) : _bundleQ(r, 11, 50, thing: '구슬'),
    speedSeconds: 4,
  ),
);

final ElemUnit unitNumbers50 = ElemUnit(
  id: 'g1-num50',
  grade: 1,
  term: 1,
  title: '50까지의 수',
  achievementCodes: const ['2수01-01', '2수01-03'],
  trees: [_num50Teens, _num50Bundles, _num50Compare],
  applied: _num50Applied,
);

// ─────────────────────────────────────────────────────────────
// 100까지의 수
// ─────────────────────────────────────────────────────────────

const _tensSino = ['', '십', '이십', '삼십', '사십', '오십', '육십', '칠십', '팔십', '구십'];
const _tensNative = ['', '열', '스물', '서른', '마흔', '쉰', '예순', '일흔', '여든', '아흔'];

final ElemTree _num100Tens = ElemTree(
  id: '초1-수100-01',
  title: '몇십과 100',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-01'],
  summary: '60, 70, 80, 90, 100을 세고 읽어요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '동전 10개 묶음으로 큰 수를 세어 봐요.')],
      figure: ElemTensOnesFigure([(7, 0)]),
    ),
    ElemScreen(
      title: '몇십',
      lines: [
        ElemLine(ElemLineKind.student, '10개씩 묶음 7개는요?'),
        ElemLine(ElemLineKind.teacher, '70이에요. 칠십 또는 일흔이라고 읽어요.'),
      ],
      figure: ElemTensOnesFigure([(7, 0)]),
    ),
    ElemScreen(
      title: '100',
      lines: [
        ElemLine(ElemLineKind.student, '99보다 1 큰 수는요?'),
        ElemLine(ElemLineKind.teacher, '100이에요. 백이라고 읽어요.'),
      ],
      figure: ElemTensOnesFigure([(10, 0)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '10개씩 묶음 10개는 100이에요.'),
        ElemLine(ElemLineKind.remember, '60 예순, 70 일흔, 80 여든, 90 아흔'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '10개씩 묶음 8개는?')],
      figure: ElemTensOnesFigure([(8, 0)]),
      check: ElemCheck(choices: ['8', '80', '18'], answerIndex: 1, reveal: '묶음 8개는 80, 여든이에요.'),
    ),
  ],
  stages: [
    stage('초1-수100-01', 'compute', _c, '몇십 세기 · 읽기', 6, 'E1-N100-01-C', (r, i) {
      final t = i % 4 == 1 ? rnd(r, 5, 9) : rnd(r, 1, 9);
      return switch (i % 4) {
        3 => numQ('${eunNeun(t * 10)} 10개씩 묶음 몇 개일까요?', t, '${t * 10}은 10이 $t개예요.',
            figure: ElemTensOnesFigure([(t, 0)])),
        0 => numQ('10개씩 묶음 $t개는 몇일까요?', t * 10, '10개씩 묶음 $t개는 ${yeyo('${t * 10}')}.',
            figure: ElemTensOnesFigure([(t, 0)])),
        1 => r.nextBool()
            ? choiceQ(r, '${eulReul(t * 10)} 우리말로 읽으면?', _tensNative[t],
                [_tensNative[t == 9 ? 8 : t + 1], _tensNative[t - 1]], '${eunNeun(t * 10)} ${_tensSino[t]} 또는 ${_tensNative[t]}예요.')
            : choiceQ(r, '${eunNeun(_tensNative[t])} 어떤 수일까요?', '${t * 10}', ['${t == 9 ? 80 : t * 10 + 10}', '${t * 10 - 10}'],
                '${eunNeun(_tensNative[t])} ${t * 10}, ${_tensSino[t]}이라고도 읽어요.'),
        _ => numQ('${t * 10}보다 10 큰 수는?', t * 10 + 10, '묶음이 하나 늘어 ${yeyo('${t * 10 + 10}')}.'),
      };
    }),
  ],
);

final ElemTree _num100Bundles = ElemTree(
  id: '초1-수100-02',
  title: '99까지의 수 (묶음과 낱개)',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-01'],
  summary: '10개씩 묶음과 낱개로 99까지 세요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '줄넘기 횟수처럼 큰 수도 묶음으로 세요.')],
      figure: ElemTensOnesFigure([(6, 8)]),
    ),
    ElemScreen(
      title: '몇십몇',
      lines: [
        ElemLine(ElemLineKind.student, '묶음 6개와 낱개 8개는요?'),
        ElemLine(ElemLineKind.teacher, '68이에요. 육십팔 또는 예순여덟이에요.'),
      ],
      figure: ElemTensOnesFigure([(6, 8)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '앞자리는 묶음, 뒷자리는 낱개예요.'),
        ElemLine(ElemLineKind.remember, '68 = 60 + 8'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '묶음 9개와 낱개 3개는?')],
      figure: ElemTensOnesFigure([(9, 3)]),
      check: ElemCheck(choices: ['39', '93', '12'], answerIndex: 1, reveal: '90과 3, 93이에요.'),
    ),
  ],
  stages: [
    stage('초1-수100-02', 'compute', _c, '묶음과 낱개', 6, 'E1-N100-02-C',
        (r, i) => _bundleQ(r, 51, 99, thing: '동전')),
  ],
);

final ElemTree _num100Compare = ElemTree(
  id: '초1-수100-03',
  title: '100까지 수의 순서와 크기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-03'],
  summary: '두 자리 수의 순서를 알고 크기를 비교해요.',
  legacyLevelIds: const ['E-INEQ-02', 'E-NUM-06'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '책의 쪽수, 버스 번호를 순서대로 찾아요.')],
      figure: ElemNumberLineFigure(min: 60, max: 70),
    ),
    ElemScreen(
      title: '크기 비교',
      lines: [
        ElemLine(ElemLineKind.student, '67과 76은 뭐가 커요?'),
        ElemLine(ElemLineKind.teacher, '묶음이 7개인 76이 더 커요.'),
      ],
      figure: ElemRowFigure([
        ElemTensOnesFigure([(6, 7)]),
        ElemTensOnesFigure([(7, 6)]),
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '앞자리가 같으면 뒷자리를 봐요.'),
        ElemLine(ElemLineKind.remember, '먼저 묶음, 다음 낱개!'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '58과 85 가운데 더 작은 수는?')],
      check: ElemCheck(choices: ['58', '85'], answerIndex: 0, reveal: '묶음 5개인 58이 더 작아요.'),
    ),
  ],
  stages: [
    stage('초1-수100-03', 'compute', _c, '순서 · 크기 비교', 5, 'E1-N100-03-C', (r, i) {
      if (i % 3 == 2) {
        final n = rnd(r, 51, 98);
        return numQ('${waGwa(n - 1)} ${n + 1} 사이의 수는?', n, '${n - 1} 다음, ${n + 1} 앞은 ${yeyo('$n')}.');
      }
      return i.isEven ? _compareTwo(r, 50, 99) : _neighbor(r, 50, 100);
    }),
  ],
);

final ElemTree _num100Applied = ElemTree(
  id: '초1-수100-응용',
  title: '100까지의 수 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-01', '2수01-03'],
  summary: '10씩 뛰어 세기, 거꾸로 찾기, 묶음 문장제를 풀어요.',
  legacyLevelIds: const ['E-NUM-06'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '10 큰 수는 묶음이 하나 늘어요.'),
        ElemLine(ElemLineKind.core, '비교는 묶음 먼저, 다음 낱개!'),
      ],
      figure: ElemNumberLineFigure(min: 40, max: 80, start: 40, jumps: [10, 10]),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-수100-응용',
    typePrefix: 'E1-N100X',
    titles: const ['10씩 뛰어 세기의 □', '거꾸로 생각하기', '가장 큰 수 · 가장 작은 수', '두 단계 묶음 문제', '시간 단축 도전'],
    blank: (r, i) {
      final s = rnd(r, 1, 5) * 10 + rnd(r, 0, 9);
      final seq = [s, s + 10, s + 20, s + 30];
      final k = rnd(r, 1, 3);
      return numQ('${[for (var j = 0; j < 4; j++) j == k ? '□' : '${seq[j]}'].join(', ')} — □는?', seq[k],
          '10씩 커지니까 □는 ${yeyo('${seq[k]}')}.',
          figure: ElemPatternFigure([for (var j = 0; j < 4; j++) '${seq[j]}'], blank: k));
    },
    reverse: (r, i) {
      final n = rnd(r, 30, 89);
      return i.isEven
          ? numQ('어떤 수보다 10 큰 수가 ${iGa(n + 10)} 돼요. 어떤 수는?', n, '${n + 10}에서 묶음 하나를 빼면 ${yeyo('$n')}.')
          : numQ('어떤 수보다 10 작은 수가 ${iGa(n - 10)} 돼요. 어떤 수는?', n, '${n - 10}에 묶음 하나를 더하면 ${yeyo('$n')}.');
    },
    mixThree: (r, i) => _compareThree(r, 50, 99),
    twoStep: (r, i) {
      final t = rnd(r, 5, 9);
      final o = rnd(r, 1, 9);
      final used = rnd(r, 1, 3);
      return numQ('동전이 10개씩 묶음 $t개와 낱개 $o개 있어요. 묶음 $used개를 저금하면 남은 동전은 몇 개일까요?',
          (t - used) * 10 + o, '${t * 10 + o}에서 ${eulReul(used * 10)} 빼면 ${yeyo('${(t - used) * 10 + o}')}.',
          figure: ElemTensOnesFigure([(t, o)]));
    },
    speed: (r, i) => i.isEven ? _compareTwo(r, 50, 99) : _neighbor(r, 50, 100),
    speedSeconds: 4,
  ),
);

final ElemUnit unitNumbers100 = ElemUnit(
  id: 'g1-num100',
  grade: 1,
  term: 2,
  title: '100까지의 수',
  achievementCodes: const ['2수01-01', '2수01-03'],
  trees: [_num100Tens, _num100Bundles, _num100Compare],
  applied: _num100Applied,
);
