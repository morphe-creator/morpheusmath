/// 초1 덧셈과 뺄셈 8트리(권장순)와 대단원별 2순환(응용·심화).
///
/// 1학기 「덧셈과 뺄셈」: 모으기와 가르기 · 한 자리 덧셈 · 한 자리 뺄셈
/// 2학기 「덧셈과 뺄셈(1)」: 10 만들기와 10 가르기 · 세 수 계산과 □ 찾기
/// 2학기 「덧셈과 뺄셈(2)」: 받아올림 없는 두 자리 덧셈과 뺄셈
/// 2학기 「덧셈과 뺄셈(3)」: 받아올림 있는 덧셈 · 받아내림 있는 뺄셈
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;
const _ap = ElemStageKind.applied;

// ─────────────────────────────────────────────────────────────
// 트리 1. 모으기와 가르기 (9까지) — 사양서 그대로(파일럿)
// ─────────────────────────────────────────────────────────────

const _cookies32 = ElemRowFigure([
  ElemGroupsFigure([
    ElemGroup(ElemThing.cookie, 3),
    ElemGroup(ElemThing.cookie, 2),
  ], joiner: '+'),
  ElemGroupsFigure([
    ElemGroup(ElemThing.cookie, 3),
    ElemGroup(ElemThing.cookie, 2),
  ], merged: true, showCounts: true),
], joiner: '→', caption: '3 + 2 → 5');

const String kTree1Id = '초1-덧뺄-01';

ElemProblem _gatherSplitCompute(Random r, int i) {
  final n = rnd(r, 2, 9);
  final a = rnd(r, 1, n - 1);
  final b = n - a;
  if (i.isEven) {
    return numQ(
      '${waGwa(a)} ${eulReul(b)} 모으면 얼마일까요?',
      n,
      '${waGwa(a)} ${eulReul(b)} 모으면 ${yeyo('$n')}.',
      figure: ElemPartWholeFigure(left: a, right: b),
    );
  }
  return numQ(
    '${eunNeun(n)} ${waGwa(a)} □로 가를 수 있어요. □는?',
    b,
    '${eunNeun(n)} ${waGwa(a)} ${euro(b)} 가를 수 있어요.',
    figure: ElemPartWholeFigure(whole: n, left: a),
  );
}

ElemProblem _gatherSplitWord(Random r, int i, ElemStageKind kind) {
  final n = rnd(r, 3, 9);
  final a = rnd(r, 1, n - 1);
  final b = n - a;
  final how = '$n = ${plus(a, b)}이므로 ${yeyo('$b개')}.';
  switch (kind) {
    case ElemStageKind.wordPicture:
      return numQ(
        '그림처럼 블록 $n개를 두 상자로 갈랐어요. ${waGwa(a)} 몇일까요?',
        b,
        '${eunNeun(n)} ${waGwa(a)} ${euro(b)} 가를 수 있어요.',
        figure: ElemGroupsFigure([
          ElemGroup(ElemThing.block, a),
          ElemGroup(ElemThing.block, b),
        ]),
      );
    case ElemStageKind.wordHint:
      if (i.isEven) {
        return _gatherSplitChoose(r, i, n, a, b,
            figure: ElemGroupsFigure([ElemGroup(ElemThing.tangerine, n, faded: b)]));
      }
      return numQ(
        '블록 $n개를 두 상자에 나누었어요. 한 상자에 $a개가 있어요. 다른 상자는 몇 개일까요?',
        b,
        how,
        figure: ElemGroupsFigure([ElemGroup(ElemThing.block, n, hidden: b)]),
      );
    default:
      if (i.isEven) return _gatherSplitChoose(r, i, n, a, b);
      final t = pick(r, const [
        ('급식 귤', '개', '두 접시에 담았어요. 한 접시에', '다른 접시는'),
        ('과자', '개', '나와 친구가 나누었어요. 내가', '친구는'),
        ('동전', '개', '두 주머니에 넣었어요. 한 주머니에', '다른 주머니는'),
        ('크레용', '자루', '두 필통에 나누어 담았어요. 한 필통에', '다른 필통은'),
      ]);
      return numQ(
        '${t.$1} $n${t.$2}를 ${t.$3} $a${t.$2}면 ${t.$4} 몇 ${t.$2}일까요?',
        b,
        '$n = ${plus(a, b)}이므로 ${yeyo('$b${t.$2}')}.',
      );
  }
}

ElemProblem _gatherSplitChoose(Random r, int i, int n, int a, int b,
    {ElemFigure? figure}) {
  if ((i ~/ 2).isEven) {
    return ElemProblem(
      prompt: '급식 귤 $n개 가운데 $b개를 친구에게 주었어요. 남은 귤을 나타내는 식을 고르세요.',
      answer: minus(n, b),
      choices: exprChoices(r, n, b, add: false),
      explanation: '$n개에서 $b개를 덜어 내니까 ${minus(n, b)}예요.',
      figure: figure,
    );
  }
  return ElemProblem(
    prompt: '버스에 친구 $a명이 타고 있었고, $b명이 더 탔어요. 모두 몇 명인지 나타내는 식을 고르세요.',
    answer: plus(a, b),
    choices: exprChoices(r, a, b, add: true),
    explanation: '더 탔으니 모으는 식 ${plus(a, b)}예요.',
    figure: figure == null ? null : ElemDotsFigure([a, b]),
  );
}

final ElemTree tree1GatherSplit = ElemTree(
  id: kTree1Id,
  title: '모으기와 가르기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-04'],
  summary: '9까지의 수를 두 수로 모으고 갈라요.',
  legacyLevelIds: const [],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '간식을 모으고 나눌 때 쓰는 배움이에요.')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.cookie, 3),
        ElemGroup(ElemThing.cookie, 2),
      ]),
    ),
    ElemScreen(
      title: '모으기',
      lines: [
        ElemLine(ElemLineKind.student, '과자 3개와 2개를 모으면요?'),
        ElemLine(ElemLineKind.teacher, '모두 5개가 돼요.'),
      ],
      figure: _cookies32,
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.student, '왜 5개예요?'),
        ElemLine(ElemLineKind.teacher, '3하고 2를 합치면 5예요.'),
        ElemLine(ElemLineKind.why, '모으면 수가 커져요.'),
      ],
      figure: _cookies32,
    ),
    ElemScreen(
      title: '가르기',
      lines: [
        ElemLine(ElemLineKind.student, '과자 5개를 친구와 나누면요?'),
        ElemLine(ElemLineKind.teacher, '3개와 2개로 가를 수 있어요.'),
      ],
      figure: ElemPartWholeFigure(whole: 5, left: 3, right: 2),
    ),
    ElemScreen(
      title: '여러 가지로 가르기',
      lines: [
        ElemLine(ElemLineKind.student, '다른 수로도 가를 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '1하고 4로도 가를 수 있어요.'),
      ],
      figure: ElemRowFigure([
        ElemPartWholeFigure(whole: 5, left: 3, right: 2),
        ElemPartWholeFigure(whole: 5, left: 1, right: 4),
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '3하고 2를 모으면 5예요.'),
        ElemLine(ElemLineKind.remember, '모으기는 두 수를 한 수로 합치기, 가르기는 한 수를 두 수로 쪼개기예요.'),
      ],
      figure: _cookies32,
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [
        ElemLine(ElemLineKind.teacher, '자동차 4대와 3대를 한 상자에 담으면 모두 몇 대일까요?'),
      ],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.car, 4),
        ElemGroup(ElemThing.car, 3),
      ], joiner: '+'),
      check: ElemCheck(
        choices: ['6', '7', '8'],
        answerIndex: 1,
        reveal: '4하고 3을 모으면 7대예요.',
      ),
    ),
  ],
  examples: const [
    ElemScreen(
      title: '예제 1 · 그림 보고 모으기',
      lines: [ElemLine(ElemLineKind.teacher, '그림의 신발을 모두 몇 개인지 식으로 나타내 보세요.')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.shoe, 4),
        ElemGroup(ElemThing.shoe, 3),
      ]),
      check: ElemCheck(
        choices: ['4 + 3 = 7', '4 − 3 = 1', '4 + 3 = 8'],
        answerIndex: 0,
        reveal: '4하고 3을 모으면 7이에요.',
      ),
    ),
    ElemScreen(
      title: '예제 2 · 가르기 빈칸',
      lines: [
        ElemLine(ElemLineKind.teacher, '급식 귤 6개를 나와 친구가 나누어 먹어요. 내가 2개면 친구는 몇 개일까요?'),
        ElemLine(ElemLineKind.intro, '6 = 2 + □'),
      ],
      figure: ElemPartWholeFigure(whole: 6, left: 2),
      check: ElemCheck(
        choices: ['3', '4', '8'],
        answerIndex: 1,
        reveal: '6은 2와 4로 가를 수 있어요.',
      ),
    ),
    ElemScreen(
      title: '예제 3 · 여러 가지로 가르기',
      lines: [
        ElemLine(ElemLineKind.teacher, '크레용 8자루를 두 필통에 나누어 담아요. 한 가지 방법으로 가르면 몇과 몇일까요?'),
      ],
      figure: ElemPartWholeFigure(whole: 8),
      check: ElemCheck(
        choices: ['3과 5', '3과 4', '2와 5'],
        answerIndex: 0,
        reveal: '8은 3과 5로 가를 수 있어요. 4와 4, 2와 6, 1과 7도 맞아요.',
      ),
    ),
    ElemScreen(
      title: '예제 4 · 올바른 식 찾기',
      lines: [
        ElemLine(ElemLineKind.teacher, '급식 귤 6개 가운데 2개를 친구에게 주었어요. 남은 귤을 나타내는 식은 어느 것일까요?'),
      ],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.tangerine, 6, faded: 2)]),
      check: ElemCheck(
        choices: ['6 − 2', '6 + 2', '2 − 6', '2 + 6'],
        answerIndex: 0,
        reveal: '6개에서 2개를 덜므로 6 − 2예요.',
      ),
    ),
  ],
  stages: [
    stage(kTree1Id, 'compute', _c, '모으기 · 가르기 연산', 6, 'E1-AS01-C',
        _gatherSplitCompute),
    ...wordStages(
      treeId: kTree1Id,
      typePrefix: 'E1-AS01',
      make: _gatherSplitWord,
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 2. 한 자리 덧셈 (합 9까지)
// ─────────────────────────────────────────────────────────────

const String kTree2Id = '초1-덧뺄-02';

final ElemTree tree2AddOneDigit = ElemTree(
  id: kTree2Id,
  title: '한 자리 덧셈 (9까지)',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-04', '2수01-05'],
  summary: '3 + 4처럼 두 묶음을 모아 더해요.',
  legacyLevelIds: const ['add_01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '버스에 친구가 더 타면 모두 몇 명인지 셀 때 써요.')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.person, 4),
        ElemGroup(ElemThing.person, 2),
      ], joiner: '+'),
    ),
    ElemScreen(
      title: '덧셈식',
      lines: [
        ElemLine(ElemLineKind.student, '4명에 2명이 더 타면요?'),
        ElemLine(ElemLineKind.teacher, '4 + 2 = 6, 모두 6명이에요.'),
      ],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.person, 4),
        ElemGroup(ElemThing.person, 2),
      ], joiner: '+'),
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.student, '빨리 세는 방법이 있어요?'),
        ElemLine(ElemLineKind.teacher, '4에서 5, 6 하고 이어 세면 돼요.'),
        ElemLine(ElemLineKind.why, '큰 수에서 작은 수만큼 이어 세요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9, start: 4, jumps: [2]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '"모두", "더"가 나오면 더해요.'),
        ElemLine(ElemLineKind.remember, '3 + 4와 4 + 3은 답이 같아요.'),
      ],
      figure: ElemDotsFigure([3, 4]),
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '사탕 5개에 3개를 더 받으면 모두 몇 개일까요?')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.candy, 5),
        ElemGroup(ElemThing.candy, 3),
      ], joiner: '+'),
      check: ElemCheck(choices: ['7', '8', '9'], answerIndex: 1, reveal: '5 + 3 = 8, 8개예요.'),
    ),
  ],
  examples: const [
    ElemScreen(
      title: '예제 · 그림 보고 덧셈식',
      lines: [ElemLine(ElemLineKind.teacher, '꽃 2송이와 5송이를 나타내는 식은?')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.flower, 2),
        ElemGroup(ElemThing.flower, 5),
      ]),
      check: ElemCheck(
        choices: ['2 + 5 = 7', '5 − 2 = 3', '2 + 5 = 6'],
        answerIndex: 0,
        reveal: '2와 5를 모으면 7이에요.',
      ),
    ),
  ],
  stages: [
    stage(kTree2Id, 'compute', _c, '한 자리 덧셈 연산', 5, 'E1-AS02-C', (r, i) {
      final a = rnd(r, 1, 8);
      final b = rnd(r, 1, 9 - a);
      return numQ('${plus(a, b)} = □', a + b, '$a에서 $b만큼 이어 세면 ${yeyo('${a + b}')}.');
    }),
    ...wordStages(
      treeId: kTree2Id,
      typePrefix: 'E1-AS02',
      make: (r, i, k) {
        final a = rnd(r, 1, 8);
        final b = rnd(r, 1, 9 - a);
        return addWordProblem(r, i, k, a, b);
      },
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 3. 한 자리 뺄셈
// ─────────────────────────────────────────────────────────────

const String kTree3Id = '초1-덧뺄-03';

final ElemTree tree3SubOneDigit = ElemTree(
  id: kTree3Id,
  title: '한 자리 뺄셈 (9까지)',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-04', '2수01-05'],
  summary: '7 − 2처럼 덜어 내거나 비교해요.',
  legacyLevelIds: const ['sub_01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '먹고 남은 간식이 몇 개인지 셀 때 써요.')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.cookie, 7, faded: 2)]),
    ),
    ElemScreen(
      title: '덜어 내기',
      lines: [
        ElemLine(ElemLineKind.student, '과자 7개 중 2개를 먹으면요?'),
        ElemLine(ElemLineKind.teacher, '7 − 2 = 5, 5개가 남아요.'),
      ],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.cookie, 7, faded: 2)]),
    ),
    ElemScreen(
      title: '비교하기',
      lines: [
        ElemLine(ElemLineKind.student, '사과 6개, 귤 4개면 뭐가 많아요?'),
        ElemLine(ElemLineKind.teacher, '사과가 6 − 4 = 2, 2개 더 많아요.'),
      ],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.apple, 6),
        ElemGroup(ElemThing.tangerine, 4),
      ]),
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.student, '빼면 왜 작아져요?'),
        ElemLine(ElemLineKind.teacher, '있던 것에서 덜어 냈으니까요.'),
        ElemLine(ElemLineKind.why, '빼면 수가 작아져요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9, start: 7, jumps: [-2]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '"남은", "더 많은"이 나오면 빼요.'),
        ElemLine(ElemLineKind.remember, '뺄셈은 큰 수를 앞에 써요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '버스에 8명이 있었는데 3명이 내렸어요. 남은 사람은?')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.person, 8, faded: 3)]),
      check: ElemCheck(choices: ['4', '5', '11'], answerIndex: 1, reveal: '8 − 3 = 5, 5명이에요.'),
    ),
  ],
  examples: const [
    ElemScreen(
      title: '예제 · 올바른 식 찾기',
      lines: [ElemLine(ElemLineKind.teacher, '풍선 9개 가운데 4개가 날아갔어요. 남은 풍선을 나타내는 식은?')],
      figure: ElemGroupsFigure([ElemGroup(ElemThing.balloon, 9, faded: 4)]),
      check: ElemCheck(
        choices: ['9 − 4', '9 + 4', '4 − 9'],
        answerIndex: 0,
        reveal: '9개에서 4개를 덜어 내니까 9 − 4예요.',
      ),
    ),
  ],
  stages: [
    stage(kTree3Id, 'compute', _c, '한 자리 뺄셈 연산', 5, 'E1-AS03-C', (r, i) {
      final a = rnd(r, 2, 9);
      final b = rnd(r, 1, a - 1);
      return numQ('${minus(a, b)} = □', a - b, '$a에서 $b만큼 거꾸로 세면 ${yeyo('${a - b}')}.');
    }),
    ...wordStages(
      treeId: kTree3Id,
      typePrefix: 'E1-AS03',
      make: (r, i, k) {
        final a = rnd(r, 3, 9);
        final b = rnd(r, 1, a - 1);
        return subWordProblem(r, i, k, a, b);
      },
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 4. 10 만들기와 10 가르기
// ─────────────────────────────────────────────────────────────

const String kTree4Id = '초1-덧뺄-04';

ElemProblem _tenWord(Random r, int i, ElemStageKind k) {
  final a = rnd(r, 1, 9);
  final b = 10 - a;
  if (i % 3 == 1) {
    return subWordProblem(r, i, k, 10, a,
        picture: (s, x, y) => ElemTenFrameFigure(first: 10, faded: y),
        hint: (x, y) => ElemTenFrameFigure(first: 10, faded: y));
  }
  if (k == ElemStageKind.wordPicture) {
    return numQ(
      '저금통 10칸에 동전 $a개를 넣었어요. 10개가 되려면 몇 개가 더 있어야 할까요?',
      b,
      '${waGwa(a)} ${eulReul(b)} 모으면 10이에요.',
      figure: ElemTenFrameFigure(first: a),
    );
  }
  if (i.isEven) {
    return ElemProblem(
      prompt: '구슬 $a개가 있어요. 10개가 되려면 몇 개가 더 있어야 하는지 나타내는 식을 고르세요.',
      answer: minus(10, a),
      choices: choicesWith(r, minus(10, a), [plus(10, a), minus(a, 10), plus(a, 10)], count: 4),
      explanation: '10에서 가진 $a개를 빼면 더 있어야 하는 수예요.',
      figure: k == ElemStageKind.wordHint ? ElemTenFrameFigure(first: a) : null,
    );
  }
  return numQ(
    '급식 우유 10개를 나누어요. 우리 모둠이 $a개를 가져가면 남은 우유는 몇 개일까요?',
    b,
    '${minus(10, a)} = $b이므로 ${yeyo('$b개')}.',
    figure: k == ElemStageKind.wordHint ? ElemTenFrameFigure(first: 10, faded: a) : null,
  );
}

final ElemTree tree4MakeTen = ElemTree(
  id: kTree4Id,
  title: '10 만들기와 10 가르기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-05', '2수01-06'],
  summary: '7과 3처럼 10이 되는 짝을 찾아요.',
  legacyLevelIds: const ['add_02'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '10개를 꽉 채울 때 몇 개가 더 필요한지 알아봐요.')],
      figure: ElemTenFrameFigure(first: 7),
    ),
    ElemScreen(
      title: '10 만들기',
      lines: [
        ElemLine(ElemLineKind.student, '동전 7개면 10칸이 다 차요?'),
        ElemLine(ElemLineKind.teacher, '3개가 더 있어야 10이 돼요.'),
      ],
      figure: ElemTenFrameFigure(first: 7, second: 3),
    ),
    ElemScreen(
      title: '10 가르기',
      lines: [
        ElemLine(ElemLineKind.student, '10은 어떻게 가를 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '6과 4, 8과 2처럼 가를 수 있어요.'),
      ],
      figure: ElemRowFigure([
        ElemPartWholeFigure(whole: 10, left: 6, right: 4),
        ElemPartWholeFigure(whole: 10, left: 8, right: 2),
      ]),
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.teacher, '10칸 틀의 빈칸을 세면 짝이 보여요.'),
        ElemLine(ElemLineKind.why, '채운 칸 + 빈칸 = 10이에요.'),
      ],
      figure: ElemTenFrameFigure(first: 6),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '10이 되는 짝: 1과 9, 2와 8, 3과 7, 4와 6, 5와 5'),
        ElemLine(ElemLineKind.remember, '10 − 3 = 7, 짝을 알면 빼기도 쉬워요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '연필 4자루가 있어요. 10자루가 되려면 몇 자루가 더 필요할까요?')],
      figure: ElemTenFrameFigure(first: 4),
      check: ElemCheck(choices: ['5', '6', '14'], answerIndex: 1, reveal: '4와 6을 모으면 10이에요.'),
    ),
  ],
  stages: [
    stage(kTree4Id, 'compute', _c, '10 만들기 · 10 가르기 연산', 5, 'E1-AS04-C', (r, i) {
      final a = rnd(r, 1, 9);
      return switch (i % 5) {
        0 => numQ('$a + □ = 10', 10 - a, '${waGwa(a)} ${eulReul(10 - a)} 모으면 10이에요.'),
        1 => numQ('${minus(10, a)} = □', 10 - a, '10은 ${waGwa(a)} ${euro(10 - a)} 가를 수 있어요.'),
        2 => numQ('${plus(a, 10 - a)} = □', 10, '${waGwa(a)} ${eulReul(10 - a)} 모으면 10이에요.'),
        3 => numQ('□ + $a = 10', 10 - a, '${eulReul(10 - a)} ${waGwa(a)} 모으면 10이에요.'),
        _ => numQ('10 $kMinus □ = $a', 10 - a, '10은 ${waGwa(a)} ${euro(10 - a)} 가를 수 있어요.'),
      };
    }),
    ...wordStages(treeId: kTree4Id, typePrefix: 'E1-AS04', make: _tenWord),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 5. 세 수 계산과 □ 찾기
// ─────────────────────────────────────────────────────────────

const String kTree5Id = '초1-덧뺄-05';

String _three(int a, String o1, int b, String o2, int c) => '$a $o1 $b $o2 $c';

ElemProblem _threeCompute(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 7);
      final b = rnd(r, 1, 8 - a);
      final c = rnd(r, 1, 9 - a - b);
      return numQ('${_three(a, '+', b, '+', c)} = □', a + b + c,
          '앞에서부터: $a + $b = ${a + b}, ${a + b} + $c = ${a + b + c}');
    case 1:
      final a = rnd(r, 5, 9);
      final b = rnd(r, 1, a - 3);
      final c = rnd(r, 1, a - b - 1);
      return numQ('${_three(a, kMinus, b, kMinus, c)} = □', a - b - c,
          '앞에서부터: ${minus(a, b)} = ${a - b}, ${minus(a - b, c)} = ${a - b - c}');
    case 2:
      final a = rnd(r, 1, 8);
      final b = rnd(r, 1, 9 - a);
      final c = rnd(r, 1, a + b - 1);
      return numQ('${_three(a, '+', b, kMinus, c)} = □', a + b - c,
          '앞에서부터: $a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}');
    case 3:
      final a = rnd(r, 1, 9);
      final c = rnd(r, 1, 9);
      return numQ('${_three(a, '+', 10 - a, '+', c)} = □', 10 + c,
          '$a + ${10 - a} = 10을 먼저 하면 10 + $c = ${10 + c}');
    default:
      final n = rnd(r, 3, 9);
      final a = rnd(r, 1, n - 1);
      return r.nextBool()
          ? numQ('$a + □ = $n', n - a, '${minus(n, a)} = ${n - a}이므로 □는 ${yeyo('${n - a}')}.')
          : numQ('$n $kMinus □ = $a', n - a, '${minus(n, a)} = ${n - a}이므로 □는 ${yeyo('${n - a}')}.');
  }
}

ElemProblem _threeWord(Random r, int i, ElemStageKind k) {
  final a = rnd(r, 3, 7);
  final b = rnd(r, 1, 9 - a);
  final c = rnd(r, 1, a + b - 1);
  final total = a + b - c;
  final expr = _three(a, '+', b, kMinus, c);
  final how = '$expr = $total이므로 ${yeyo('$total명')}.';
  if (k == ElemStageKind.wordPicture) {
    return numQ(
      '버스에 $a명, 더 탄 사람 $b명, 내린 사람 $c명. 남은 사람은?',
      total,
      how,
      figure: ElemGroupsFigure(
        [ElemGroup(ElemThing.person, a + b, faded: c)],
        caption: '$a명 + $b명, 흐린 $c명은 내린 사람',
      ),
    );
  }
  final text = '버스에 $a명이 타고 있었어요. 정류장에서 $b명이 타고 $c명이 내렸어요. 지금 버스에 탄 사람은 몇 명일까요?';
  final fig = k == ElemStageKind.wordHint ? ElemDotsFigure([a, b]) : null;
  if (i.isEven) {
    return ElemProblem(
      prompt: '$text\n알맞은 식을 고르세요.',
      answer: expr,
      choices: choicesWith(r, expr, [
        _three(a, kMinus, b, '+', c),
        _three(a, '+', b, '+', c),
        _three(a, kMinus, b, kMinus, c),
      ], count: 4),
      explanation: '탄 사람은 더하고 내린 사람은 빼요: $expr',
      figure: fig,
    );
  }
  return numQ(text, total, how, figure: fig);
}

final ElemTree tree5ThreeNumbers = ElemTree(
  id: kTree5Id,
  title: '세 수 계산과 □ 찾기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-08', '2수01-09'],
  summary: '2 + 3 + 4처럼 앞에서부터 차례로 계산해요.',
  legacyLevelIds: const ['add_04', 'sub_03', 'sub_04'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '급식 과일을 세 번 받아도 모두 셀 수 있어요.')],
      figure: ElemGroupsFigure([
        ElemGroup(ElemThing.apple, 3),
        ElemGroup(ElemThing.tangerine, 5),
        ElemGroup(ElemThing.bread, 2),
      ], joiner: '+'),
    ),
    ElemScreen(
      title: '세 수의 덧셈',
      lines: [
        ElemLine(ElemLineKind.student, '3 + 5 + 2는 어떻게 해요?'),
        ElemLine(ElemLineKind.teacher, '앞에서부터 3 + 5 = 8, 8 + 2 = 10이에요.'),
      ],
      figure: ElemTenFrameFigure(first: 8, second: 2),
    ),
    ElemScreen(
      title: '세 수의 뺄셈',
      lines: [
        ElemLine(ElemLineKind.student, '9 − 3 − 2는요?'),
        ElemLine(ElemLineKind.teacher, '9 − 3 = 6, 6 − 2 = 4예요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 9, start: 9, jumps: [-3, -2]),
    ),
    ElemScreen(
      title: '□ 찾기',
      lines: [
        ElemLine(ElemLineKind.student, '4 + □ = 7에서 □는요?'),
        ElemLine(ElemLineKind.teacher, '7을 4와 3으로 가르면 □는 3이에요.'),
        ElemLine(ElemLineKind.why, '□는 가르기로 찾을 수 있어요.'),
      ],
      figure: ElemPartWholeFigure(whole: 7, left: 4),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '세 수는 앞에서부터 차례로 계산해요.'),
        ElemLine(ElemLineKind.remember, '10이 되는 두 수를 먼저 더하면 쉬워요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '6 + 4 + 3은 얼마일까요?')],
      figure: ElemTenFrameFigure(first: 6, second: 4),
      check: ElemCheck(choices: ['12', '13', '14'], answerIndex: 1, reveal: '6 + 4 = 10, 10 + 3 = 13이에요.'),
    ),
  ],
  stages: [
    stage(kTree5Id, 'compute', _c, '세 수 · □ 연산', 7, 'E1-AS05-C', _threeCompute),
    ...wordStages(treeId: kTree5Id, typePrefix: 'E1-AS05', make: _threeWord),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 6. 받아올림 없는 두 자리 덧셈과 뺄셈
// ─────────────────────────────────────────────────────────────

const String kTree6Id = '초1-덧뺄-06';

/// 받아올림 없는 두 자리 덧셈 (a, b). [oneDigitB] 면 b는 한 자리.
(int, int) noCarryPair(Random r, {bool oneDigitB = false}) {
  final at = rnd(r, 1, 8);
  final ao = rnd(r, 0, 8);
  final bt = oneDigitB ? 0 : rnd(r, 1, 9 - at);
  final bo = rnd(r, oneDigitB ? 1 : 0, 9 - ao);
  return (at * 10 + ao, bt * 10 + bo);
}

/// 받아내림 없는 두 자리 뺄셈 (a, b).
(int, int) noBorrowPair(Random r, {bool oneDigitB = false}) {
  final at = rnd(r, 2, 9);
  final ao = rnd(r, 1, 9);
  final bt = oneDigitB ? 0 : rnd(r, 1, at - 1);
  final bo = rnd(r, oneDigitB ? 1 : 0, ao);
  return (at * 10 + ao, bt * 10 + bo);
}

ElemProblem _twoDigitWord(Random r, int i, ElemStageKind k) {
  if (i % 4 < 2) {
    final (a, b) = noCarryPair(r);
    return addWordProblem(r, i, k, a, b,
        picture: (s, x, y) => ElemTensOnesFigure([tensOnes(x), tensOnes(y)], op: '+'),
        hint: (x, y) => ElemTensOnesFigure([tensOnes(x), tensOnes(y)], op: '+'),
        how: '십끼리 ${(a ~/ 10 + b ~/ 10) * 10}, 일끼리 ${a % 10 + b % 10}, 합 ${a + b}');
  }
  final (a, b) = noBorrowPair(r);
  return subWordProblem(r, i, k, a, b,
      picture: (s, x, y) => ElemTensOnesFigure([tensOnes(x), tensOnes(y)], op: kMinus),
      hint: (x, y) => ElemTensOnesFigure([tensOnes(x), tensOnes(y)], op: kMinus),
      how: '십끼리 ${(a ~/ 10 - b ~/ 10) * 10}, 일끼리 ${a % 10 - b % 10}, 차 ${a - b}');
}

final ElemTree tree6TwoDigit = ElemTree(
  id: kTree6Id,
  title: '두 자리 수의 덧셈과 뺄셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-05', '2수01-06'],
  summary: '23 + 14처럼 십은 십끼리, 일은 일끼리 계산해요.',
  legacyLevelIds: const ['add_05', 'add_09', 'E-ADD-28', 'sub_05', 'sub_09'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '두 반 친구들이 모두 몇 명인지 셀 때 써요.')],
      figure: ElemTensOnesFigure([(2, 3), (1, 4)], op: '+'),
    ),
    ElemScreen(
      title: '십끼리, 일끼리',
      lines: [
        ElemLine(ElemLineKind.student, '23 + 14는 어떻게 해요?'),
        ElemLine(ElemLineKind.teacher, '십끼리 20 + 10 = 30, 일끼리 3 + 4 = 7이에요.'),
      ],
      figure: ElemTensOnesFigure([(2, 3), (1, 4)], op: '+'),
    ),
    ElemScreen(
      title: '뺄셈도 같아요',
      lines: [
        ElemLine(ElemLineKind.student, '58 − 25는요?'),
        ElemLine(ElemLineKind.teacher, '50 − 20 = 30, 8 − 5 = 3, 그래서 33이에요.'),
      ],
      figure: ElemTensOnesFigure([(5, 8), (2, 5)], op: '−'),
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.teacher, '십 막대는 십 막대끼리, 낱개는 낱개끼리 세요.'),
        ElemLine(ElemLineKind.why, '같은 자리끼리 모아야 헷갈리지 않아요.'),
      ],
      figure: ElemTensOnesFigure([(3, 7)]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '23 + 14 = 37'),
        ElemLine(ElemLineKind.remember, '십은 십끼리, 일은 일끼리!'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '동화책 32권에 15권을 더 꽂으면 모두 몇 권일까요?')],
      figure: ElemTensOnesFigure([(3, 2), (1, 5)], op: '+'),
      check: ElemCheck(choices: ['46', '47', '57'], answerIndex: 1, reveal: '30 + 10 = 40, 2 + 5 = 7, 47권이에요.'),
    ),
  ],
  stages: [
    stage(kTree6Id, 'compute', _c, '두 자리 덧셈 · 뺄셈 연산', 8, 'E1-AS06-C', (r, i) {
      final one = i < 4;
      if (i.isEven) {
        final (a, b) = noCarryPair(r, oneDigitB: one);
        return numQ('${plus(a, b)} = □', a + b, '십끼리, 일끼리 더하면 ${yeyo('${a + b}')}.');
      }
      final (a, b) = noBorrowPair(r, oneDigitB: one);
      return numQ('${minus(a, b)} = □', a - b, '십끼리, 일끼리 빼면 ${yeyo('${a - b}')}.');
    }),
    ...wordStages(treeId: kTree6Id, typePrefix: 'E1-AS06', make: _twoDigitWord),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 7. 받아올림 있는 덧셈 (합 11~18)
// ─────────────────────────────────────────────────────────────

const String kTree7Id = '초1-덧뺄-07';

(int, int) carryPair(Random r) {
  final a = rnd(r, 2, 9);
  final b = rnd(r, max(2, 11 - a), 9);
  return (a, b);
}

String carryHow(int a, int b) {
  final need = 10 - a;
  return '${plus(a, need)} = 10, 10 + ${b - need} = ${a + b}';
}

final ElemTree tree7CarryAdd = ElemTree(
  id: kTree7Id,
  title: '받아올림이 있는 덧셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-06'],
  summary: '8 + 5처럼 10을 먼저 만들어 더해요.',
  legacyLevelIds: const ['E-ADD-25', 'add_02'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '버스에 많이 타도 10을 만들면 쉽게 세요.')],
      figure: ElemTenFrameFigure(first: 8, second: 5),
    ),
    ElemScreen(
      title: '10 만들기',
      lines: [
        ElemLine(ElemLineKind.student, '8 + 5는 어떻게 해요?'),
        ElemLine(ElemLineKind.teacher, '5를 2와 3으로 갈라요. 8 + 2 = 10이에요.'),
      ],
      figure: ElemPartWholeFigure(whole: 5, left: 2, right: 3),
    ),
    ElemScreen(
      title: '나머지 더하기',
      lines: [
        ElemLine(ElemLineKind.student, '남은 3은요?'),
        ElemLine(ElemLineKind.teacher, '10 + 3 = 13이에요.'),
      ],
      figure: ElemTenFrameFigure(first: 8, second: 5),
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.teacher, '10칸을 꽉 채우면 10 하나로 셀 수 있어요.'),
        ElemLine(ElemLineKind.why, '10을 만들면 큰 수도 쉽게 더해요.'),
      ],
      figure: ElemTenFrameFigure(first: 10, second: 3),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '8 + 5 = 8 + 2 + 3 = 13'),
        ElemLine(ElemLineKind.remember, '10을 먼저 만들고 남은 수를 더해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '급식 빵 9개에 4개를 더 가져오면 모두 몇 개일까요?')],
      figure: ElemTenFrameFigure(first: 9, second: 4),
      check: ElemCheck(choices: ['12', '13', '14'], answerIndex: 1, reveal: '9 + 1 = 10, 10 + 3 = 13이에요.'),
    ),
  ],
  stages: [
    stage(kTree7Id, 'compute', _c, '받아올림 덧셈 연산', 6, 'E1-AS07-C', (r, i) {
      final (a, b) = carryPair(r);
      return numQ('${plus(a, b)} = □', a + b, carryHow(a, b));
    }),
    ...wordStages(
      treeId: kTree7Id,
      typePrefix: 'E1-AS07',
      make: (r, i, k) {
        final (a, b) = carryPair(r);
        return addWordProblem(r, i, k, a, b,
            picture: (s, x, y) => ElemTenFrameFigure(first: x, second: y),
            hint: (x, y) => ElemTenFrameFigure(first: x, second: y),
            how: carryHow(a, b));
      },
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 트리 8. 받아내림 있는 뺄셈 (십몇 − 한 자리)
// ─────────────────────────────────────────────────────────────

const String kTree8Id = '초1-덧뺄-08';

(int, int) borrowPair(Random r) {
  final a = rnd(r, 11, 18);
  final b = rnd(r, a % 10 + 1, 9);
  return (a, b);
}

String borrowHow(int a, int b) =>
    '$a = 10 + ${a - 10}, ${minus(10, b)} = ${10 - b}, ${10 - b} + ${a - 10} = ${a - b}';

final ElemTree tree8BorrowSub = ElemTree(
  id: kTree8Id,
  title: '받아내림이 있는 뺄셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수01-06'],
  summary: '13 − 5처럼 10에서 먼저 빼요.',
  legacyLevelIds: const ['sub_02'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '우유를 나누어 주고 남은 개수를 셀 때 써요.')],
      figure: ElemTenFrameFigure(first: 13, faded: 5),
    ),
    ElemScreen(
      title: '10에서 빼기',
      lines: [
        ElemLine(ElemLineKind.student, '13 − 5는 3에서 5를 못 빼요.'),
        ElemLine(ElemLineKind.teacher, '13을 10과 3으로 갈라요. 10 − 5 = 5예요.'),
      ],
      figure: ElemPartWholeFigure(whole: 13, left: 10, right: 3),
    ),
    ElemScreen(
      title: '남은 수 더하기',
      lines: [
        ElemLine(ElemLineKind.student, '남은 3은요?'),
        ElemLine(ElemLineKind.teacher, '5 + 3 = 8, 답은 8이에요.'),
      ],
      figure: ElemTenFrameFigure(first: 13, faded: 5),
    ),
    ElemScreen(
      title: '왜 그럴까?',
      lines: [
        ElemLine(ElemLineKind.teacher, '꽉 찬 10칸에서 덜어 내면 세기 쉬워요.'),
        ElemLine(ElemLineKind.why, '10에서 빼고, 남은 낱개를 더해요.'),
      ],
      figure: ElemTensOnesFigure([(1, 3)], fadedOnes: 0),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '13 − 5 = (10 − 5) + 3 = 8'),
        ElemLine(ElemLineKind.remember, '10에서 빼고, 남은 수를 더해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '버스에 15명이 있었는데 7명이 내렸어요. 남은 사람은?')],
      figure: ElemTenFrameFigure(first: 15, faded: 7),
      check: ElemCheck(choices: ['7', '8', '9'], answerIndex: 1, reveal: '10 − 7 = 3, 3 + 5 = 8, 8명이에요.'),
    ),
  ],
  stages: [
    stage(kTree8Id, 'compute', _c, '받아내림 뺄셈 연산', 6, 'E1-AS08-C', (r, i) {
      final (a, b) = borrowPair(r);
      return numQ('${minus(a, b)} = □', a - b, borrowHow(a, b));
    }),
    ...wordStages(
      treeId: kTree8Id,
      typePrefix: 'E1-AS08',
      make: (r, i, k) {
        final (a, b) = borrowPair(r);
        return subWordProblem(r, i, k, a, b,
            picture: (s, x, y) => ElemTenFrameFigure(first: x, faded: y),
            hint: (x, y) => ElemTenFrameFigure(first: x, faded: y),
            how: borrowHow(a, b));
      },
    ),
  ],
);

// ─────────────────────────────────────────────────────────────
// 2순환(응용·심화) — 대단원별
// ─────────────────────────────────────────────────────────────

/// □ 앞·뒤, 거꾸로, 세 수 섞기, 두 단계 문장제, 시간 단축 다섯 단계.
List<ElemStage> appliedStages({
  required String treeId,
  required String typePrefix,
  required ElemGen blank,
  required ElemGen reverse,
  required ElemGen mixThree,
  required ElemGen twoStep,
  required ElemGen speed,
  double speedSeconds = 4,
  List<String> titles = const [
    '□가 앞에 있는 식',
    '거꾸로 생각하기',
    '세 수 섞어 계산',
    '두 단계 문장제',
    '시간 단축 도전',
  ],
}) =>
    [
      stage(treeId, 'blank', _ap, titles[0], 8, '$typePrefix-A1', blank),
      stage(treeId, 'reverse', _ap, titles[1], 12, '$typePrefix-A2', reverse),
      stage(treeId, 'mix', _ap, titles[2], 8, '$typePrefix-A3', mixThree),
      stage(treeId, 'twostep', _ap, titles[3], 14, '$typePrefix-A4', twoStep),
      stage(treeId, 'speed', _ap, titles[4], speedSeconds, '$typePrefix-A5', speed),
    ];

ElemProblem _blankFront(Random r, int lo, int hi, {bool carry = false}) {
  final n = rnd(r, lo, hi);
  final a = carry ? rnd(r, n - 9, 9) : rnd(r, 1, n - 1);
  return switch (r.nextInt(3)) {
    0 => numQ('□ + $a = $n', n - a, '${minus(n, a)} = ${n - a}이므로 □는 ${yeyo('${n - a}')}.'),
    1 => numQ('□ $kMinus $a = ${n - a}', n, '${plus(n - a, a)} = $n이므로 □는 ${yeyo('$n')}.'),
    _ => numQ('$n $kMinus □ = ${n - a}', a, '${minus(n, n - a)} = $a이므로 □는 ${yeyo('$a')}.'),
  };
}

ElemProblem _reverseWord(Random r, int a, int b, {required bool ate}) {
  final start = a + b;
  if (ate) {
    final t = pick(r, const [('사탕', '개', '먹었더니'), ('색종이', '장', '썼더니'), ('구슬', '개', '친구에게 주었더니')]);
    return numQ(
      '${eulReul(t.$1)} $b${t.$2} ${t.$3} ${iGa('$a${t.$2}')} 남았어요. 처음에 몇 ${t.$2}였을까요?',
      start,
      '남은 $a${t.$2}에 쓴 $b${t.$2}를 다시 더해요: ${plus(a, b)} = $start',
    );
  }
  return numQ(
    '친구에게 동전 $b개를 받았더니 $start개가 되었어요. 처음에 동전은 몇 개였을까요?',
    a,
    '받기 전으로 돌아가려면 빼요: ${minus(start, b)} = $a',
  );
}

final ElemTree appliedAddSub1 = ElemTree(
  id: '초1-덧뺄-응용1',
  title: '덧셈과 뺄셈 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-04', '2수01-05', '2수01-07', '2수01-09'],
  summary: '모으기·가르기, 덧셈, 뺄셈을 엮은 응용 문제를 빠르게 풀어요.',
  legacyLevelIds: const ['add_01', 'sub_01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '모으기는 더하기예요. 가르기는 한 수를 두 수로 쪼개기예요. 덜어 내기는 빼기예요.'),
        ElemLine(ElemLineKind.core, '3 + 4 = 7이면 7 − 4 = 3이에요.'),
      ],
      figure: ElemPartWholeFigure(whole: 7, left: 3, right: 4),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-덧뺄-응용1',
    typePrefix: 'E1-AS1X',
    blank: (r, i) => _blankFront(r, 3, 9),
    reverse: (r, i) {
      final a = rnd(r, 1, 5);
      final b = rnd(r, 1, 9 - a);
      return _reverseWord(r, a, b, ate: i.isEven);
    },
    mixThree: (r, i) {
      final a = rnd(r, 1, 8);
      final b = rnd(r, 1, 9 - a);
      final c = rnd(r, 1, a + b - 1);
      return i.isEven
          ? numQ('$a + $b $kMinus $c = □', a + b - c, '$a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}')
          : numQ('${a + b} $kMinus $b + $c = □', a + c, '${minus(a + b, b)} = $a, $a + $c = ${a + c}');
    },
    twoStep: (r, i) {
      final a = rnd(r, 2, 6);
      final b = rnd(r, 1, 9 - a);
      final c = rnd(r, 1, a + b - 1);
      return i.isEven
          ? numQ('놀이터에 친구 $a명이 있었어요. $b명이 더 왔고, $c명이 집에 갔어요. 놀이터에 남은 친구는 몇 명일까요?',
              a + b - c, '$a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}, ${a + b - c}명')
          : numQ('나는 사탕 $a개, 동생은 나보다 $b개 더 많이 가졌어요. 동생이 $c개를 먹으면 동생 사탕은 몇 개일까요?',
              a + b - c, '동생 ${plus(a, b)} = ${a + b}, ${minus(a + b, c)} = ${a + b - c}');
    },
    speed: (r, i) {
      final a = rnd(r, 1, 8);
      final b = rnd(r, 1, 9 - a);
      return i.isEven
          ? numQ('${plus(a, b)} = □', a + b, '${plus(a, b)} = ${a + b}')
          : numQ('${minus(a + b, b)} = □', a, '${minus(a + b, b)} = $a');
    },
    speedSeconds: 3,
  ),
);

final ElemTree appliedAddSub2 = ElemTree(
  id: '초1-덧뺄-응용2',
  title: '덧셈과 뺄셈(1) 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-05', '2수01-08', '2수01-09'],
  summary: '10 만들기와 세 수 계산을 엮은 응용 문제를 풀어요.',
  legacyLevelIds: const ['add_04', 'sub_03'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '10이 되는 짝을 먼저 찾아요.'),
        ElemLine(ElemLineKind.core, '세 수는 앞에서부터, 10 짝이 보이면 먼저!'),
      ],
      figure: ElemTenFrameFigure(first: 7, second: 3),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-덧뺄-응용2',
    typePrefix: 'E1-AS2X',
    blank: (r, i) {
      final a = rnd(r, 1, 8);
      final b = rnd(r, 1, 9 - a);
      return i.isEven
          ? numQ('$a + $b + □ = 10', 10 - a - b, '$a + $b = ${a + b}, ${a + b} + □ = 10이므로 □는 ${yeyo('${10 - a - b}')}.')
          : numQ('10 $kMinus □ = $a', 10 - a, '10은 ${waGwa(a)} ${euro(10 - a)} 갈라요.');
    },
    reverse: (r, i) {
      final eaten = rnd(r, 1, 9);
      final thing = pick(r, const ['귤', '사탕', '쿠키']);
      return i.isEven
          ? numQ('$thing 한 봉지에서 $eaten개를 먹었더니 ${10 - eaten}개가 남았어요. 처음 ${eunNeun(thing)} 몇 개였을까요?',
              10, '${plus(10 - eaten, eaten)} = 10')
          : numQ('$thing 10개 중에서 몇 개를 먹었더니 ${10 - eaten}개가 남았어요. 먹은 ${eunNeun(thing)} 몇 개일까요?',
              eaten, '10 $kMinus □ = ${10 - eaten}에서 □는 ${yeyo('$eaten')}.');
    },
    mixThree: (r, i) {
      final a = rnd(r, 1, 9);
      final c = rnd(r, 1, 9);
      return i.isEven
          ? numQ('$c + $a + ${10 - a} = □', 10 + c, '$a + ${10 - a} = 10을 먼저: 10 + $c = ${10 + c}')
          : numQ('$a + ${10 - a} $kMinus $c = □', 10 - c, '$a + ${10 - a} = 10, ${minus(10, c)} = ${10 - c}');
    },
    twoStep: (r, i) {
      final a = rnd(r, 2, 8);
      final c = rnd(r, 1, 9);
      return numQ(
        '연필 $a자루에 ${10 - a}자루를 더 사서 10자루를 만들었어요. 그중 $c자루를 친구에게 주면 몇 자루가 남을까요?',
        10 - c,
        '$a + ${10 - a} = 10, ${minus(10, c)} = ${10 - c}',
      );
    },
    speed: (r, i) {
      final a = rnd(r, 1, 9);
      return switch (i % 4) {
        0 => numQ('$a + □ = 10', 10 - a, '${waGwa(a)} ${eulReul(10 - a)} 모으면 10'),
        1 => numQ('${minus(10, a)} = □', 10 - a, '${minus(10, a)} = ${10 - a}'),
        2 => numQ('□ + $a = 10', 10 - a, '${eulReul(10 - a)} ${waGwa(a)} 모으면 10'),
        _ => numQ('10 $kMinus □ = $a', 10 - a, '${minus(10, 10 - a)} = $a'),
      };
    },
    speedSeconds: 3,
  ),
);

final ElemTree appliedAddSub3 = ElemTree(
  id: '초1-덧뺄-응용3',
  title: '덧셈과 뺄셈(2) 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-05', '2수01-06', '2수01-09'],
  summary: '두 자리 수 계산을 엮은 응용 문제를 풀어요.',
  legacyLevelIds: const ['add_09', 'sub_09'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '십은 십끼리, 일은 일끼리!'),
        ElemLine(ElemLineKind.core, '34 + 25 = 59이면 59 − 25 = 34예요.'),
      ],
      figure: ElemTensOnesFigure([(3, 4), (2, 5)], op: '+'),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-덧뺄-응용3',
    typePrefix: 'E1-AS3X',
    blank: (r, i) {
      final (a, b) = noCarryPair(r);
      return i.isEven
          ? numQ('□ + $b = ${a + b}', a, '${minus(a + b, b)} = $a')
          : numQ('${a + b} $kMinus □ = $a', b, '${minus(a + b, a)} = $b');
    },
    reverse: (r, i) {
      final (a, b) = noCarryPair(r);
      return i.isEven
          ? numQ('동전을 $b개 썼더니 $a개가 남았어요. 처음 동전은 몇 개였을까요?', a + b, '${plus(a, b)} = ${a + b}')
          : numQ('동화책 $b권을 더 꽂았더니 ${a + b}권이 되었어요. 처음 동화책은 몇 권이었을까요?', a, '${minus(a + b, b)} = $a');
    },
    mixThree: (r, i) {
      final at = rnd(r, 2, 6), ao = rnd(r, 1, 5);
      final bt = rnd(r, 1, 9 - at), bo = rnd(r, 0, 9 - ao);
      final ct = rnd(r, 1, at), co = rnd(r, 0, ao);
      final a = at * 10 + ao, b = bt * 10 + bo, c = ct * 10 + co;
      return numQ('$a + $b $kMinus $c = □', a + b - c, '$a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}');
    },
    twoStep: (r, i) {
      final at = rnd(r, 2, 5), ao = rnd(r, 1, 5);
      final bt = rnd(r, 1, 9 - at), bo = rnd(r, 0, 9 - ao);
      final ct = rnd(r, 1, at), co = rnd(r, 0, ao);
      final a = at * 10 + ao, b = bt * 10 + bo, c = ct * 10 + co;
      return numQ(
        '도서관에 동화책이 $a권 있었어요. 새 책 $b권이 들어오고, $c권을 빌려 갔어요. 도서관에 남은 동화책은 몇 권일까요?',
        a + b - c,
        '$a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}',
      );
    },
    speed: (r, i) {
      if (i.isEven) {
        final (a, b) = noCarryPair(r);
        return numQ('${plus(a, b)} = □', a + b, '${plus(a, b)} = ${a + b}');
      }
      final (a, b) = noBorrowPair(r);
      return numQ('${minus(a, b)} = □', a - b, '${minus(a, b)} = ${a - b}');
    },
    speedSeconds: 6,
  ),
);

final ElemTree appliedAddSub4 = ElemTree(
  id: '초1-덧뺄-응용4',
  title: '덧셈과 뺄셈(3) 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수01-06', '2수01-07', '2수01-09'],
  summary: '받아올림·받아내림을 엮은 응용 문제를 풀어요.',
  legacyLevelIds: const ['add_02', 'sub_02'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '더할 때는 10을 만들고, 뺄 때는 10에서 빼요.'),
        ElemLine(ElemLineKind.core, '8 + 5 = 13이면 13 − 5 = 8이에요.'),
      ],
      figure: ElemTenFrameFigure(first: 8, second: 5),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-덧뺄-응용4',
    typePrefix: 'E1-AS4X',
    blank: (r, i) => _blankFront(r, 11, 18, carry: true),
    reverse: (r, i) {
      final (a, b) = carryPair(r);
      return _reverseWord(r, a, b, ate: i.isEven);
    },
    mixThree: (r, i) {
      final (a, b) = carryPair(r);
      final c = rnd(r, 1, 9);
      return i.isEven
          ? numQ('$a + $b $kMinus $c = □', a + b - c, '$a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}')
          : numQ('${a + b} $kMinus $b + $c = □', a + c, '${minus(a + b, b)} = $a, $a + $c = ${a + c}');
    },
    twoStep: (r, i) {
      final (a, b) = carryPair(r);
      final c = rnd(r, 2, 9);
      return i.isEven
          ? numQ('급식 빵이 $a개 있었는데 $b개를 더 가져왔어요. 그중 $c개를 먹으면 몇 개가 남을까요?',
              a + b - c, '$a + $b = ${a + b}, ${minus(a + b, c)} = ${a + b - c}')
          : numQ('형은 구슬 ${a + b}개, 나는 형보다 $b개 적게 가졌어요. 내가 $c개를 더 받으면 몇 개일까요?',
              a + c, '나 ${minus(a + b, b)} = $a, $a + $c = ${a + c}');
    },
    speed: (r, i) {
      if (i.isEven) {
        final (a, b) = carryPair(r);
        return numQ('${plus(a, b)} = □', a + b, carryHow(a, b));
      }
      final (a, b) = borrowPair(r);
      return numQ('${minus(a, b)} = □', a - b, borrowHow(a, b));
    },
    speedSeconds: 4,
  ),
);
