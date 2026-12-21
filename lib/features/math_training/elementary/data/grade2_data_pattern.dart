/// 초2 자료와 규칙: 분류하기(1학기) · 표와 그래프(2학기) · 규칙 찾기(2학기).
///
/// 근거: 경기도교육청 2024 1학기 평가계획 예시 「5. 분류하기」[2수04-01],
/// 2학기 수업·평가계획 예시 「5. 표와 그래프」[2수04-02][2수04-03], 「6. 규칙 찾기」[2수02-01].
/// 별책 8 고려 사항: 수 배열표·덧셈표·곱셈표에서 규칙 찾기, 지나치게 복잡한 배열은 피한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

const Map<String, String> _colorName = {'r': '빨간색', 'b': '파란색', 'y': '노란색', 'g': '초록색'};
const Map<String, String> _colorAdj = {'r': '빨간', 'b': '파란', 'y': '노란'};
const Map<String, String> _shapeName = {'△': '삼각형', '□': '사각형', '○': '원'};

/// 분류할 물건 8~12개(색 3가지 × 모양 3가지에서).
List<String> _items(Random r) {
  final n = rnd(r, 8, 12);
  return [for (var k = 0; k < n; k++) pick(r, const ['r', 'b', 'y']) + pick(r, const ['△', '□', '○'])];
}

ElemProblem _sortQ(Random r, int i) {
  final items = _items(r);
  final fig = ElemSortFigure(items);
  switch (i % 4) {
    case 0:
      final c = pick(r, const ['r', 'b', 'y']);
      final n = items.where((e) => e.startsWith(c)).length;
      return numQ('색깔로 분류했어요. ${_colorName[c]}은 몇 개일까요?', n, '${_colorName[c]}만 세면 ${yeyo('$n개')}.', figure: fig);
    case 1:
      final s = pick(r, const ['△', '□', '○']);
      final n = items.where((e) => e.endsWith(s)).length;
      return numQ('모양으로 분류했어요. ${eunNeun(_shapeName[s]!)} 몇 개일까요?', n, '${_shapeName[s]}만 세면 ${yeyo('$n개')}.', figure: fig);
    case 2:
      final c = pick(r, const ['r', 'b', 'y']);
      final s = pick(r, const ['△', '□', '○']);
      final n = items.where((e) => e == '$c$s').length;
      return numQ('${_colorAdj[c]} ${eunNeun(_shapeName[s]!)} 몇 개일까요?', n,
          '색깔과 모양을 모두 맞춰 세면 ${yeyo('$n개')}.', figure: fig);
    default:
      final kinds = items.map((e) => e.substring(1)).toSet().length;
      return numQ('모양을 기준으로 나누면 몇 가지로 분류될까요?', kinds, '서로 다른 모양이 ${yeyo('$kinds가지')}.', figure: fig);
  }
}

ElemProblem _criterionQ(Random r) {
  const goods = ['색깔', '모양', '다리의 수', '바퀴의 수', '사는 곳(땅·물)', '크기(큰 것·작은 것)', '재료(나무·플라스틱)', '날 수 있는지'];
  const bads = ['예쁜 것과 예쁘지 않은 것', '좋아하는 것과 싫어하는 것', '멋진 것과 멋지지 않은 것', '귀여운 것과 귀엽지 않은 것', '재미있는 것과 재미없는 것'];
  if (r.nextBool()) {
    final good = pick(r, goods);
    return choiceQ(r, '누가 분류해도 결과가 같을 기준은?', good, (bads.toList()..shuffle(r)).take(3),
        '누가 분류해도 결과가 같아야 해요. ${eunNeun(good)} 분명한 기준이에요.');
  }
  final bad = pick(r, bads);
  return choiceQ(r, '사람마다 결과가 달라질 수 있는 기준은?', bad, (goods.toList()..shuffle(r)).take(3),
      '「$bad」라는 기준은 사람마다 생각이 달라 분류 결과가 달라져요.');
}

final ElemTree _sortCriterion = ElemTree(
  id: '초2-분류-01',
  title: '기준을 정해 분류하기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수04-01'],
  summary: '누가 해도 같은 결과가 나오는 분명한 기준으로 분류해요.',
  legacyLevelIds: const ['E-DATA-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '장난감 상자를 정리해요. 무엇끼리 모을까요?')],
      figure: ElemSortFigure(['r△', 'b○', 'y□', 'r○', 'b△', 'y○', 'r□', 'b□']),
    ),
    ElemScreen(
      title: '분명한 기준',
      lines: [
        ElemLine(ElemLineKind.student, '예쁜 것끼리 모으면 안 돼요?'),
        ElemLine(ElemLineKind.teacher, '예쁜지는 사람마다 달라요. 색깔이나 모양처럼 분명한 기준을 써요.'),
        ElemLine(ElemLineKind.why, '누가 분류해도 결과가 같아야 하기 때문이에요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '색깔로 분류',
      lines: [
        ElemLine(ElemLineKind.student, '색깔로 나누면요?'),
        ElemLine(ElemLineKind.teacher, '빨강, 파랑, 노랑 세 가지로 나뉘어요.'),
      ],
      figure: ElemTableFigure(['색깔', '빨강', '파랑', '노랑'], [
        ['물건 수', '3', '3', '2'],
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '분류 기준은 누가 해도 같은 결과가 나와야 해요.'),
        ElemLine(ElemLineKind.remember, '색깔, 모양, 크기, 다리 수 → 좋은 기준'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '분류 기준으로 알맞지 않은 것은?')],
      check: ElemCheck(choices: ['색깔', '귀여운 것', '모양'], answerIndex: 1, reveal: '귀여운지는 사람마다 달라서 기준이 될 수 없어요.'),
    ),
  ],
  stages: [
    stage('초2-분류-01', 'compute', _c, '분류 기준 · 분류하기', 8, 'E2-SORT-01-C', (r, i) => i % 3 == 0 ? _criterionQ(r) : _sortQ(r, i == 1 ? 3 : i)),
  ],
);

final ElemTree _sortCount = ElemTree(
  id: '초2-분류-02',
  title: '분류하여 세고 결과 말하기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수04-01'],
  summary: '분류한 것을 세어 가장 많은 것, 가장 적은 것을 말해요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '반 친구들이 가져온 공을 색깔별로 세어 봐요.')],
      figure: ElemSortFigure(['r○', 'r○', 'b○', 'y○', 'r○', 'b○', 'r○', 'y○', 'b○']),
    ),
    ElemScreen(
      title: '세기',
      lines: [
        ElemLine(ElemLineKind.student, '빨간 공은 몇 개예요?'),
        ElemLine(ElemLineKind.teacher, '빨간 공만 세면 4개예요. 파랑 3개, 노랑 2개예요.'),
      ],
      figure: ElemSortFigure(['r○', 'r○', 'b○', 'y○', 'r○', 'b○', 'r○', 'y○', 'b○']),
    ),
    ElemScreen(
      title: '결과 말하기',
      lines: [
        ElemLine(ElemLineKind.student, '무엇을 알 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '빨간 공이 가장 많고, 노란 공이 가장 적어요.'),
        ElemLine(ElemLineKind.why, '세어 보면 많고 적음을 정확히 비교할 수 있어요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '분류 → 세기 → 비교해서 말하기'),
        ElemLine(ElemLineKind.remember, '빠뜨리거나 두 번 세지 않게 표시하며 세요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '파란 공은 노란 공보다 몇 개 더 많아요?')],
      check: ElemCheck(choices: ['1개', '2개', '3개'], answerIndex: 0, reveal: '3 − 2 = 1, 1개 더 많아요.'),
    ),
  ],
  stages: [
    stage('초2-분류-02', 'compute', _c, '분류하여 세기', 8, 'E2-SORT-02-C', (r, i) {
      if (i % 4 == 3) {
        final items = _items(r);
        final counts = {for (final c in const ['r', 'b', 'y']) c: items.where((e) => e.startsWith(c)).length};
        final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        if (sorted[0].value != sorted[1].value) {
          final ans = _colorName[sorted[0].key]!;
          return choiceQ(r, '색깔로 분류하면 가장 많은 색은?', ans, _colorName.values.where((e) => e != ans && e != '초록색'),
              '${iGa(ans)} ${yeyo('${sorted[0].value}개')}.',
              figure: ElemSortFigure(items));
        }
      }
      return _sortQ(r, i);
    }),
  ],
);

final ElemTree _sortApplied = ElemTree(
  id: '초2-분류-응용',
  title: '분류하기 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수04-01'],
  summary: '두 기준으로 세기, 거꾸로 세기, 차이 구하기를 풀어요.',
  legacyLevelIds: const ['E-DATA-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '분명한 기준 → 세기 → 비교'),
        ElemLine(ElemLineKind.core, '두 기준을 함께 쓰면 더 작게 나눌 수 있어요.'),
      ],
      figure: ElemSortFigure(['r△', 'b○', 'y□', 'r○', 'b△', 'y○']),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-분류-응용',
    typePrefix: 'E2-SORTX',
    titles: const ['두 기준으로 세기', '거꾸로 생각하기', '차이 비교', '두 단계 분류 문제', '시간 단축 도전'],
    blank: (r, i) => _sortQ(r, 2),
    reverse: (r, i) {
      final total = rnd(r, 10, 15);
      final a = rnd(r, 3, 5);
      final b = rnd(r, 2, 4);
      return numQ('공 $total개를 색깔로 나누었더니 빨간 공 $a개, 파란 공 $b개, 나머지는 노란 공이에요. 노란 공은 몇 개일까요?', total - a - b,
          '${minus(total, a)} = ${total - a}, ${minus(total - a, b)} = ${total - a - b}');
    },
    mixThree: (r, i) {
      final items = _items(r);
      final a = pick(r, const ['△', '□', '○']);
      final b = pick(r, const ['△', '□', '○'].where((e) => e != a).toList());
      final na = items.where((e) => e.endsWith(a)).length;
      final nb = items.where((e) => e.endsWith(b)).length;
      return numQ('${waGwa(_shapeName[a]!)} ${_shapeName[b]}의 개수 차이는 몇 개일까요?',
          (na - nb).abs(), '${_shapeName[a]} $na개, ${_shapeName[b]} $nb개, 차이는 ${yeyo('${(na - nb).abs()}개')}.',
          figure: ElemSortFigure(items));
    },
    twoStep: (r, i) {
      final items = _items(r);
      final red = items.where((e) => e.startsWith('r')).length;
      final add = rnd(r, 2, 4);
      return numQ('여기에 빨간 물건 $add개를 더 넣으면 빨간 물건은 모두 몇 개일까요?', red + add, '지금 $red개, ${plus(red, add)} = ${red + add}',
          figure: ElemSortFigure(items));
    },
    speed: (r, i) => _sortQ(r, i % 2),
    speedSeconds: 7,
  ),
);

final ElemUnit unitSortG2 = ElemUnit(
  id: 'g2-sort',
  grade: 2,
  term: 1,
  title: '분류하기',
  achievementCodes: const ['2수04-01'],
  trees: [_sortCriterion, _sortCount],
  applied: _sortApplied,
);

// ─────────────────────────────────────────────────────────────
// 표와 그래프 (2학기)
// ─────────────────────────────────────────────────────────────

const List<(String, List<String>)> _surveys = [
  ('좋아하는 계절', ['봄', '여름', '가을', '겨울']),
  ('좋아하는 과일', ['사과', '귤', '포도', '딸기']),
  ('좋아하는 운동', ['축구', '줄넘기', '수영', '피구']),
  ('타고 오는 것', ['걸어서', '버스', '자전거', '자동차']),
];

/// 조사 결과(항목 4개, 2~7명, 가장 많은 항목·가장 적은 항목이 하나씩).
(String, List<String>, List<int>) _survey(Random r) {
  final s = pick(r, _surveys);
  while (true) {
    final c = [for (var k = 0; k < 4; k++) rnd(r, 2, 7)];
    final hi = c.reduce(max);
    final lo = c.reduce(min);
    if (c.where((v) => v == hi).length == 1 && c.where((v) => v == lo).length == 1) {
      return (s.$1, s.$2, c);
    }
  }
}

ElemProblem _tableQ(Random r, int i) {
  final (title, labels, c) = _survey(r);
  final total = c.fold<int>(0, (a, b) => a + b);
  final k = r.nextInt(4);
  final rows = [
    ['학생 수(명)', for (var j = 0; j < 4; j++) '${c[j]}', '$total'],
  ];
  switch (i % 3) {
    case 0:
      return numQ('$title 조사 표예요. ${labels[k]} 칸의 학생 수는 몇 명일까요?', c[k], '합계 $total에서 나머지를 빼면 ${yeyo('${c[k]}명')}.',
          figure: ElemTableFigure([title, ...labels, '합계'], rows, blankRow: 0, blankCol: k + 1));
    case 1:
      return numQ('$title 조사 표에서 합계는 몇 명일까요?', total, '${c.join(' + ')} = ${yeyo('$total명')}.',
          figure: ElemTableFigure([title, ...labels, '합계'], rows, blankRow: 0, blankCol: 5));
    default:
      final hi = c.reduce(max);
      final ans = labels[c.indexOf(hi)];
      return choiceQ(r, '$title 조사에서 가장 많은 학생이 고른 것은?', ans, labels.where((e) => e != ans),
          '표에서 가장 큰 수는 $hi명, ${yeyo(ans)}.', figure: ElemTableFigure([title, ...labels, '합계'], rows), count: 4);
  }
}

ElemProblem _graphQ(Random r, int i) {
  final (title, labels, c) = _survey(r);
  final fig = ElemGraphFigure(labels, c);
  switch (i % 4) {
    case 0:
      final k = r.nextInt(4);
      return numQ('$title 그래프예요. ${labels[k]} 칸의 ○는 몇 개일까요?', c[k], '${labels[k]} 칸의 ○를 세면 ${yeyo('${c[k]}개')}.', figure: fig);
    case 1:
      final lo = c.reduce(min);
      final ans = labels[c.indexOf(lo)];
      return choiceQ(r, '$title 그래프에서 가장 적은 학생이 고른 것은?', ans, labels.where((e) => e != ans),
          '○가 가장 적게 쌓인 것은 ${yeyo(ans)}.', figure: fig, count: 4);
    case 2:
      final a = c.indexOf(c.reduce(max));
      final b = c.indexOf(c.reduce(min));
      return numQ('${labels[a]} 칸은 ${labels[b]} 칸보다 몇 명 더 많을까요?',
          c[a] - c[b], '${minus(c[a], c[b])} = ${c[a] - c[b]}', figure: fig);
    default:
      return choiceQ(r, '그래프로 나타내면 좋은 점은?', '많고 적음을 한눈에 비교할 수 있어요',
          ['누가 무엇을 골랐는지 이름을 알 수 있어요', '조사를 다시 하지 않아도 돼요', '합계가 저절로 나와요'],
          '○의 높이로 많고 적음을 한눈에 볼 수 있어요.', figure: fig);
  }
}

final ElemTree _tableTree = ElemTree(
  id: '초2-표그래프-01',
  title: '자료를 표로 나타내기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수04-02'],
  summary: '조사한 자료를 분류하고 세어 표로 나타내요.',
  legacyLevelIds: const ['E-DATA-02'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '우리 반 친구들이 한 사람마다 가장 좋아하는 계절 한 가지를 골랐어요.')],
      figure: ElemSortFigure(['g○', 'r○', 'g○', 'y○', 'b○', 'r○', 'g○', 'r○', 'y○', 'r○']),
    ),
    ElemScreen(
      title: '세어서 표로',
      lines: [
        ElemLine(ElemLineKind.student, '어떻게 정리해요?'),
        ElemLine(ElemLineKind.teacher, '계절별로 세어 표에 쓰고, 마지막에 합계를 써요.'),
        ElemLine(ElemLineKind.why, '표로 나타내면 수를 한눈에 알 수 있어요.'),
      ],
      figure: ElemTableFigure(['계절', '봄', '여름', '가을', '겨울', '합계'], [
        ['학생 수(명)', '3', '4', '2', '1', '10'],
      ]),
    ),
    ElemScreen(
      title: '합계 확인',
      lines: [
        ElemLine(ElemLineKind.student, '합계는 왜 써요?'),
        ElemLine(ElemLineKind.teacher, '한 사람이 한 번씩 응답했으니 계절별 수를 더하면 조사한 사람 수가 나와요. 3 + 4 + 2 + 1 = 10이에요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '자료 → 분류 → 세기 → 표'),
        ElemLine(ElemLineKind.remember, '합계 = 조사한 전체 수'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '합계가 12명, 봄 3명, 여름 4명, 가을 2명이면 겨울은?')],
      check: ElemCheck(choices: ['2명', '3명', '4명'], answerIndex: 1, reveal: '12 − 3 − 4 − 2 = 3, 3명이에요.'),
    ),
  ],
  stages: [
    stage('초2-표그래프-01', 'compute', _c, '표 읽고 완성하기', 10, 'E2-DATA-01-C', _tableQ),
  ],
);

final ElemTree _graphTree = ElemTree(
  id: '초2-표그래프-02',
  title: '○ 그래프로 나타내기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수04-03'],
  summary: '표를 ○ 그래프로 나타내고, 그래프를 보고 알게 된 것을 말해요.',
  legacyLevelIds: const ['E-DATA-02'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '좋아하는 계절 표를 그림처럼 나타내 봐요.')],
      figure: ElemGraphFigure(['봄', '여름', '가을', '겨울'], [3, 4, 2, 1]),
    ),
    ElemScreen(
      title: '그래프 그리기',
      lines: [
        ElemLine(ElemLineKind.student, '어떻게 그려요?'),
        ElemLine(ElemLineKind.teacher, '한 명에 ○ 하나씩, 아래에서 위로 빈칸 없이 그려요.'),
        ElemLine(ElemLineKind.why, '아래부터 채워야 높이로 많고 적음을 비교할 수 있어요.'),
      ],
      figure: ElemGraphFigure(['봄', '여름', '가을', '겨울'], [3, 4, 2, 1]),
    ),
    ElemScreen(
      title: '그래프 읽기',
      lines: [
        ElemLine(ElemLineKind.student, '무엇을 알 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '여름이 가장 많고, 겨울이 가장 적어요. 한눈에 보여요.'),
      ],
      figure: ElemGraphFigure(['봄', '여름', '가을', '겨울'], [3, 4, 2, 1]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '표는 수를 정확히, 그래프는 많고 적음을 한눈에!'),
        ElemLine(ElemLineKind.remember, '○는 아래에서부터 한 칸에 하나씩'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '봄은 겨울보다 몇 명 더 많아요?')],
      figure: ElemGraphFigure(['봄', '여름', '가을', '겨울'], [3, 4, 2, 1]),
      check: ElemCheck(choices: ['1명', '2명', '3명'], answerIndex: 1, reveal: '3 − 1 = 2, 2명이에요.'),
    ),
  ],
  stages: [
    stage('초2-표그래프-02', 'compute', _c, '그래프 읽기', 10, 'E2-DATA-02-C', _graphQ),
  ],
);

final ElemTree _dataApplied = ElemTree(
  id: '초2-표그래프-응용',
  title: '표와 그래프 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수04-02', '2수04-03'],
  summary: '표의 빈칸, 합계 거꾸로, 그래프 비교 문제를 풀어요.',
  legacyLevelIds: const ['E-DATA-02'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '합계 = 항목 수를 모두 더한 것'),
        ElemLine(ElemLineKind.core, '그래프는 ○가 높을수록 많아요.'),
      ],
      figure: ElemGraphFigure(['봄', '여름', '가을', '겨울'], [3, 4, 2, 1]),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-표그래프-응용',
    typePrefix: 'E2-DATAX',
    titles: const ['표의 □', '합계에서 거꾸로', '그래프 비교', '두 단계 자료 문제', '시간 단축 도전'],
    blank: (r, i) => _tableQ(r, 0),
    reverse: (r, i) {
      final (title, labels, c) = _survey(r);
      final total = c.fold<int>(0, (a, b) => a + b);
      return numQ('$title 조사에 모두 $total명이 답했어요. ${labels[0]} ${c[0]}명, ${labels[1]} ${c[1]}명, ${labels[2]} ${c[2]}명이면 ${labels[3]} 칸은 몇 명일까요?',
          c[3], '$total − ${c[0]} − ${c[1]} − ${c[2]} = ${c[3]}');
    },
    mixThree: (r, i) => _graphQ(r, 2),
    twoStep: (r, i) {
      final (title, labels, c) = _survey(r);
      final add = rnd(r, 1, 3);
      final k = r.nextInt(4);
      return numQ('$title 그래프예요. ${labels[k]} 칸의 학생이 $add명 더 늘면 몇 명이 될까요?',
          c[k] + add, '${c[k]} + $add = ${c[k] + add}', figure: ElemGraphFigure(labels, c));
    },
    speed: (r, i) => _graphQ(r, 0),
    speedSeconds: 6,
  ),
);

final ElemUnit unitDataG2 = ElemUnit(
  id: 'g2-data',
  grade: 2,
  term: 2,
  title: '표와 그래프',
  achievementCodes: const ['2수04-02', '2수04-03'],
  trees: [_tableTree, _graphTree],
  applied: _dataApplied,
);

// ─────────────────────────────────────────────────────────────
// 규칙 찾기 (2학기)
// ─────────────────────────────────────────────────────────────

const Map<String, String> _tokenKo = {'r': '빨강', 'b': '파랑', 'y': '노랑', 'g': '초록', '△': '세모', '□': '네모', '○': '동그라미'};

ElemProblem _repeatQ(Random r) {
  final pool = r.nextBool() ? const ['r', 'b', 'y', 'g'] : const ['△', '□', '○'];
  final unitLen = rnd(r, 2, 3);
  final unit = [for (var k = 0; k < unitLen; k++) pick(r, pool)];
  if (unit.toSet().length == 1) unit[unitLen - 1] = pool.firstWhere((e) => e != unit[0]);
  final len = unitLen * 2 + rnd(r, 1, unitLen);
  final seq = [for (var k = 0; k < len; k++) unit[k % unitLen]];
  final blank = len - 1;
  final ans = _tokenKo[seq[blank]]!;
  return choiceQ(r, '규칙에 따라 □에 올 것은?', ans, pool.map((e) => _tokenKo[e]!).where((e) => e != ans),
      '${iGa(unit.map((e) => _tokenKo[e]).join(', '))} 되풀이돼요. □는 ${yeyo(ans)}.',
      figure: ElemPatternFigure(seq, blank: blank));
}

ElemProblem _growQ(Random r) {
  final step = rnd(r, 1, 2);
  final first = rnd(r, 1, 3);
  final counts = [for (var k = 0; k < 3; k++) first + step * k];
  return numQ('쌓기나무를 규칙에 따라 쌓았어요. ${counts.join('개, ')}개 다음에는 몇 개일까요?', first + step * 3,
      '$step개씩 늘어나요. ${plus(counts.last, step)} = ${first + step * 3}',
      figure: ElemCubesFigure([for (final n in counts) 'w' * n]));
}

ElemProblem _tableRuleQ(Random r, int i) {
  final mul = i.isOdd;
  final start = rnd(r, 1, 5);
  final rowsN = 4;
  final colsN = 4;
  final br = rnd(r, 1, rowsN - 1);
  final bc = rnd(r, 1, colsN - 1);
  final headers = [for (var k = 0; k < colsN; k++) start + k];
  final left = [for (var k = 0; k < rowsN; k++) start + k];
  int v(int a, int b) => mul ? a * b : a + b;
  final rows = [
    for (var y = 0; y < rowsN; y++) ['${left[y]}', for (var x = 0; x < colsN; x++) '${v(left[y], headers[x])}'],
  ];
  final ans = v(left[br], headers[bc]);
  return numQ('${mul ? '곱셈표' : '덧셈표'}에서 □에 알맞은 수는?', ans,
      mul ? '오른쪽으로 갈수록 ${left[br]}씩 커져요. ${times(left[br], headers[bc])} = $ans' : '오른쪽으로 갈수록 1씩 커져요. ${plus(left[br], headers[bc])} = $ans',
      figure: ElemTableFigure([mul ? '×' : '+', for (final h in headers) '$h'], rows, blankRow: br, blankCol: bc + 1));
}

ElemProblem _lifeRuleQ(Random r, int i) {
  if (i.isEven) {
    final first = rnd(r, 0, 6);
    final d = rnd(r, 2, 9);
    final down = rnd(r, 1, 2);
    return numQ('달력에서 $d일 바로 ${down == 1 ? '아래' : '두 칸 아래'} 날짜는?', d + 7 * down,
        '아래로 한 칸 갈 때마다 7씩 커져요. ${plus(d, 7 * down)} = ${d + 7 * down}',
        figure: ElemCalendarFigure(month: rnd(r, 3, 11), days: 30, firstWeekday: first, marks: [d], blank: d + 7 * down));
  }
  final per = pick(r, const [5, 6, 8, 10]);
  final row = rnd(r, 2, 4);
  final seat = rnd(r, 1, per);
  return numQ('공연장 의자 번호는 한 줄에 $per개씩 1번부터 차례로 붙어 있어요. 1줄 $seat번과 같은 자리에 있는 $row줄 의자의 번호는?',
      seat + per * (row - 1), '한 줄 뒤로 갈 때마다 $per씩 커져요. $seat + ${per * (row - 1)} = ${seat + per * (row - 1)}');
}

final ElemTree _patternShape = ElemTree(
  id: '초2-규칙-01',
  title: '무늬와 쌓은 모양의 규칙',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수02-01'],
  summary: '되풀이되는 무늬와 늘어나는 쌓기나무에서 규칙을 찾아요.',
  legacyLevelIds: const ['E-PAT-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '포장지 무늬와 계단 모양에도 규칙이 숨어 있어요.')],
      figure: ElemPatternFigure(['r', 'b', 'b', 'r', 'b', 'b', 'r']),
    ),
    ElemScreen(
      title: '되풀이 규칙',
      lines: [
        ElemLine(ElemLineKind.student, '빨강, 파랑, 파랑이 계속 나와요.'),
        ElemLine(ElemLineKind.teacher, '맞아요. 세 개가 한 묶음으로 되풀이되는 규칙이에요.'),
        ElemLine(ElemLineKind.why, '되풀이되는 묶음을 찾으면 다음에 올 것을 알 수 있어요.'),
      ],
      figure: ElemPatternFigure(['r', 'b', 'b', 'r', 'b', 'b', 'r', 'b'], blank: 7),
    ),
    ElemScreen(
      title: '늘어나는 규칙',
      lines: [
        ElemLine(ElemLineKind.student, '쌓기나무가 1개, 2개, 3개로 늘어요.'),
        ElemLine(ElemLineKind.teacher, '1개씩 늘어나는 규칙이에요. 다음은 4개예요.'),
      ],
      figure: ElemCubesFigure(['w', 'ww', 'www']),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '되풀이되는 묶음, 늘어나는 수를 찾아요.'),
        ElemLine(ElemLineKind.remember, '규칙을 말로 설명할 수 있어야 해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '세모, 네모, 세모, 네모, □')],
      figure: ElemPatternFigure(['△', '□', '△', '□', '△'], blank: 4),
      check: ElemCheck(choices: ['세모', '네모', '동그라미'], answerIndex: 0, reveal: '세모, 네모가 되풀이되니 □는 세모예요.'),
    ),
  ],
  stages: [
    stage('초2-규칙-01', 'compute', _c, '무늬 · 쌓은 모양 규칙', 8, 'E2-PAT-01-C', (r, i) => i % 3 == 2 ? _growQ(r) : _repeatQ(r)),
  ],
);

final ElemTree _patternTable = ElemTree(
  id: '초2-규칙-02',
  title: '덧셈표와 곱셈표의 규칙',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수02-01'],
  summary: '덧셈표와 곱셈표에서 수가 커지는 규칙을 찾아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '덧셈표와 곱셈표에는 재미있는 규칙이 많아요.')],
      figure: ElemTableFigure(['+', '1', '2', '3', '4'], [
        ['1', '2', '3', '4', '5'],
        ['2', '3', '4', '5', '6'],
        ['3', '4', '5', '6', '7'],
      ]),
    ),
    ElemScreen(
      title: '덧셈표',
      lines: [
        ElemLine(ElemLineKind.student, '오른쪽으로 가면 어떻게 돼요?'),
        ElemLine(ElemLineKind.teacher, '1씩 커져요. 아래로 가도 1씩 커져요.'),
        ElemLine(ElemLineKind.why, '더하는 수가 1씩 커지기 때문이에요.'),
      ],
      figure: ElemTableFigure(['+', '1', '2', '3', '4'], [
        ['1', '2', '3', '4', '5'],
        ['2', '3', '4', '5', '6'],
        ['3', '4', '5', '6', '7'],
      ]),
    ),
    ElemScreen(
      title: '곱셈표',
      lines: [
        ElemLine(ElemLineKind.student, '곱셈표 3단 줄은요?'),
        ElemLine(ElemLineKind.teacher, '오른쪽으로 갈수록 3씩 커져요. 3, 6, 9, 12예요.'),
      ],
      figure: ElemTableFigure(['×', '1', '2', '3', '4'], [
        ['2', '2', '4', '6', '8'],
        ['3', '3', '6', '9', '12'],
        ['4', '4', '8', '12', '16'],
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '덧셈표: 1씩 커져요 / 곱셈표: 그 단의 수만큼 커져요.'),
        ElemLine(ElemLineKind.remember, '곱셈표는 대각선으로 접으면 같은 수가 만나요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '곱셈표 4단 줄은 몇씩 커져요?')],
      check: ElemCheck(choices: ['1씩', '4씩', '8씩'], answerIndex: 1, reveal: '4, 8, 12, 16… 4씩 커져요.'),
    ),
  ],
  stages: [
    stage('초2-규칙-02', 'compute', _c, '덧셈표 · 곱셈표 규칙', 8, 'E2-PAT-02-C', _tableRuleQ),
  ],
);

final ElemTree _patternLife = ElemTree(
  id: '초2-규칙-03',
  title: '생활 속 수의 규칙',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수02-01'],
  summary: '달력과 자리 번호에서 수의 규칙을 찾아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '달력, 공연장 자리 번호에도 규칙이 있어요.')],
      figure: ElemCalendarFigure(month: 9, days: 30, firstWeekday: 2, marks: [3, 10, 17]),
    ),
    ElemScreen(
      title: '달력의 규칙',
      lines: [
        ElemLine(ElemLineKind.student, '3, 10, 17은 왜 한 줄로 서 있어요?'),
        ElemLine(ElemLineKind.teacher, '같은 요일이라서요. 아래로 한 칸 가면 7씩 커져요.'),
        ElemLine(ElemLineKind.why, '1주일이 7일이기 때문이에요.'),
      ],
      figure: ElemCalendarFigure(month: 9, days: 30, firstWeekday: 2, marks: [3, 10, 17]),
    ),
    ElemScreen(
      title: '자리 번호',
      lines: [
        ElemLine(ElemLineKind.student, '한 줄에 6자리면 뒤 줄 같은 자리는요?'),
        ElemLine(ElemLineKind.teacher, '6씩 커져요. 2번 뒤는 8번, 그 뒤는 14번이에요.'),
      ],
      figure: ElemTableFigure(['', '1', '2', '3', '4', '5', '6'], [
        ['1줄', '1', '2', '3', '4', '5', '6'],
        ['2줄', '7', '8', '9', '10', '11', '12'],
        ['3줄', '13', '14', '15', '16', '17', '18'],
      ]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '달력 아래로 한 칸 = 7 큰 수'),
        ElemLine(ElemLineKind.remember, '한 줄의 개수만큼 커지는 규칙도 있어요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '달력에서 12일 바로 아래 날짜는?')],
      check: ElemCheck(choices: ['13일', '19일', '20일'], answerIndex: 1, reveal: '12 + 7 = 19, 19일이에요.'),
    ),
  ],
  stages: [
    stage('초2-규칙-03', 'compute', _c, '달력 · 자리 번호 규칙', 10, 'E2-PAT-03-C', _lifeRuleQ),
  ],
);

final ElemTree _patternApplied = ElemTree(
  id: '초2-규칙-응용',
  title: '규칙 찾기 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수02-01'],
  summary: '규칙의 중간 □, 거꾸로 찾기, 두 단계 규칙 문제를 풀어요.',
  legacyLevelIds: const ['E-PAT-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '되풀이 묶음 / 일정하게 커지는 수'),
        ElemLine(ElemLineKind.core, '달력 아래로 한 칸은 7 큰 수'),
      ],
      figure: ElemPatternFigure(['3', '6', '9', '12']),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-규칙-응용',
    typePrefix: 'E2-PATX',
    titles: const ['가운데 빠진 수', '거꾸로 생각하기', '표와 무늬 섞기', '두 단계 규칙 문제', '시간 단축 도전'],
    blank: (r, i) {
      final step = rnd(r, 2, 9);
      final s = rnd(r, 1, 20);
      final seq = [for (var k = 0; k < 5; k++) s + step * k];
      final b = rnd(r, 1, 3);
      return numQ('${[for (var k = 0; k < 5; k++) k == b ? '□' : '${seq[k]}'].join(', ')}\n□에 알맞은 수는?', seq[b],
          '$step씩 커지는 규칙이에요.', figure: ElemPatternFigure([for (final v in seq) '$v'], blank: b));
    },
    reverse: (r, i) {
      final d = rnd(r, 15, 30);
      final up = rnd(r, 1, 2);
      return numQ('달력에서 어떤 날짜의 ${up == 1 ? '바로 아래' : '두 칸 아래'} 날짜가 $d일이에요. 어떤 날짜는?', d - 7 * up,
          '위로 한 칸 갈 때마다 7씩 작아져요. ${minus(d, 7 * up)} = ${d - 7 * up}');
    },
    mixThree: (r, i) => i.isEven ? _tableRuleQ(r, i) : _repeatQ(r),
    twoStep: (r, i) {
      final s = rnd(r, 2, 9);
      final step = rnd(r, 2, 5);
      final day = rnd(r, 4, 6);
      const ord = {4: '넷째', 5: '다섯째', 6: '여섯째'};
      return numQ('첫째 날 줄넘기를 $s번 하고, 날마다 $step번씩 늘려요. ${ord[day]} 날은 몇 번일까요?', s + step * (day - 1),
          [for (var k = 0; k < day; k++) s + step * k].join(' → '));
    },
    speed: (r, i) => _lifeRuleQ(r, 0),
    speedSeconds: 7,
  ),
);

final ElemUnit unitPatternG2 = ElemUnit(
  id: 'g2-pattern',
  grade: 2,
  term: 2,
  title: '규칙 찾기',
  achievementCodes: const ['2수02-01'],
  trees: [_patternShape, _patternTable, _patternLife],
  applied: _patternApplied,
);
