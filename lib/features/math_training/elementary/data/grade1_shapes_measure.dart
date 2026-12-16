/// 초1 도형·측정·규칙 단원: 여러 가지 모양 · 비교하기 · 모양과 시각 · 규칙 찾기
/// (+ 단원별 2순환).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

// ─────────────────────────────────────────────────────────────
// 여러 가지 모양 (상자·둥근기둥·공 모양)
// ─────────────────────────────────────────────────────────────

const Map<ElemShape, List<ElemEverydayObject>> _solidObjects = {
  ElemShape.box: [
    ElemEverydayObject.dice,
    ElemEverydayObject.tissueBox,
    ElemEverydayObject.giftBox,
    ElemEverydayObject.pencilCase,
    ElemEverydayObject.fridge,
  ],
  ElemShape.cylinder: [
    ElemEverydayObject.drinkCan,
    ElemEverydayObject.toiletPaper,
    ElemEverydayObject.glueStick,
    ElemEverydayObject.drum,
    ElemEverydayObject.pencilHolder,
  ],
  ElemShape.sphere: [
    ElemEverydayObject.soccerBall,
    ElemEverydayObject.marble,
    ElemEverydayObject.watermelon,
    ElemEverydayObject.basketball,
    ElemEverydayObject.baseball,
  ],
};

const _solidExamples = ElemObjectsFigure([
  ElemEverydayObject.dice,
  ElemEverydayObject.drinkCan,
  ElemEverydayObject.soccerBall,
]);

const _solidCoreExamples = ElemObjectsFigure([
  ElemEverydayObject.tissueBox,
  ElemEverydayObject.toiletPaper,
]);

const List<ElemShape> _solids = [ElemShape.box, ElemShape.cylinder, ElemShape.sphere];

const _solidLegend = ElemShapesFigure(_solids, labels: true);

ElemProblem _whichSolid(Random r) {
  final shape = pick(r, _solids);
  final obj = pick(r, _solidObjects[shape]!);
  return choiceQ(r, '${eunNeun(obj.labelKo)} 어떤 모양일까요?', shape.labelKo,
      [for (final s in _solids) if (s != shape) s.labelKo],
      '${eunNeun(obj.labelKo)} ${yeyo(shape.labelKo)}.', figure: ElemObjectsFigure([obj]));
}

const List<(String, ElemShape, List<ElemShape>, String)> _solidTraits = [
  ('평평한 면이 있어 잘 쌓을 수 있고, 굴러가지 않는 모양은?', ElemShape.box, [ElemShape.sphere, ElemShape.cylinder], '상자 모양은 평평한 면만 있어 잘 쌓여요.'),
  ('어느 쪽으로 굴려도 잘 굴러가는 모양은?', ElemShape.sphere, [ElemShape.box, ElemShape.cylinder], '공 모양은 둥글어서 어느 쪽으로도 굴러가요.'),
  ('눕히면 굴러가고, 세우면 쌓을 수 있는 모양은?', ElemShape.cylinder, [ElemShape.box, ElemShape.sphere], '둥근기둥 모양은 둥근 부분과 평평한 면이 같이 있어요.'),
  ('뾰족한 부분이 있는 모양은?', ElemShape.box, [ElemShape.sphere, ElemShape.cylinder], '상자 모양에는 뾰족한 꼭짓점이 있어요.'),
  ('평평한 면이 하나도 없는 모양은?', ElemShape.sphere, [ElemShape.box, ElemShape.cylinder], '공 모양은 모두 둥글어요.'),
];

ElemProblem _solidTrait(Random r) {
  final t = pick(r, _solidTraits);
  return choiceQ(r, t.$1, t.$2.labelKo, [for (final s in t.$3) s.labelKo], t.$4,
      figure: _solidLegend);
}

/// 물건 그림 여러 개 중 한 모양이 몇 개인지 센다.
ElemProblem _solidCountQ(Random r) {
  final all = [for (final s in _solids) for (final o in _solidObjects[s]!) o]..shuffle(r);
  final list = all.take(rnd(r, 4, 6)).toList();
  final target = pick(r, list).shape;
  final hits = [for (final o in list) if (o.shape == target) o];
  return numQ('다음 물건 중에서 ${eunNeun(target.labelKo)} 몇 개일까요?', hits.length,
      '${hits.map((e) => e.labelKo).join(', ')}, 모두 ${yeyo('${hits.length}개')}.',
      figure: ElemObjectsFigure(list));
}

const List<(String, ElemShape)> _solidTraitAsk = [
  ('평평한 면만 있어 잘 쌓이고, 굴러가지 않는 것은?', ElemShape.box),
  ('어느 쪽으로 굴려도 잘 굴러가는 것은?', ElemShape.sphere),
  ('눕히면 굴러가고, 세우면 쌓을 수 있는 것은?', ElemShape.cylinder),
];

/// 모양의 특징에 맞는 물건 고르기(물건 그림 보기 3개, 모양이 모두 다름).
ElemProblem _solidTraitObjQ(Random r) {
  final ask = pick(r, _solidTraitAsk);
  final objs = {for (final s in _solids) s: pick(r, _solidObjects[s]!)};
  final ans = objs[ask.$2]!;
  return figureChoiceQ(
    r,
    ask.$1,
    ans.labelKo,
    [for (final e in objs.entries) if (e.key != ask.$2) e.value.labelKo],
    (c) => ElemObjectsFigure([ElemEverydayObject.byLabel(c)]),
    '${eunNeun(ans.labelKo)} ${yeyo(ask.$2.labelKo)}.',
  );
}

ElemProblem _countShapes(Random r, List<ElemShape> pool) {
  final shapes = [for (var i = 0; i < rnd(r, 5, 8); i++) pick(r, pool)];
  final target = pick(r, shapes);
  final n = shapes.where((s) => s == target).length;
  return numQ('그림에서 ${eunNeun(target.labelKo)} 몇 개일까요?', n,
      '${target.labelKo}만 세면 ${yeyo('$n개')}.', figure: ElemShapesFigure(shapes));
}

final ElemTree _solidFind = ElemTree(
  id: '초1-모양-01',
  title: '상자·둥근기둥·공 모양 찾기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-01'],
  summary: '교실과 집에서 세 가지 모양을 찾아요.',
  legacyLevelIds: const ['E-SHP-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '장난감 정리할 때 모양끼리 모아 봐요.')],
      figure: _solidExamples,
    ),
    ElemScreen(
      title: '세 가지 모양',
      lines: [
        ElemLine(ElemLineKind.student, '주사위, 음료 캔, 축구공은 모양이 달라요.'),
        ElemLine(ElemLineKind.teacher, '상자 모양, 둥근기둥 모양, 공 모양이에요.'),
      ],
      figure: _solidExamples,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '휴지 상자는 상자 모양, 두루마리 휴지는 둥근기둥 모양이에요.'),
        ElemLine(ElemLineKind.remember, '물건을 보고 비슷한 모양끼리 모아요.'),
      ],
      figure: _solidCoreExamples,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '수박은 어떤 모양일까요?')],
      figure: ElemObjectsFigure([ElemEverydayObject.watermelon]),
      check: ElemCheck(choices: ['상자 모양', '둥근기둥 모양', '공 모양'], answerIndex: 2, reveal: '수박은 둥근 공 모양이에요.'),
    ),
  ],
  stages: [stage('초1-모양-01', 'compute', _c, '모양 찾기', 8, 'E1-SH3-01-C', (r, i) => i.isEven ? _whichSolid(r) : _solidCountQ(r))],
);

final ElemTree _solidTraitTree = ElemTree(
  id: '초1-모양-02',
  title: '모양의 특징',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-01'],
  summary: '굴러가는지, 쌓을 수 있는지 알아봐요.',
  legacyLevelIds: const ['E-SHP-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '블록으로 탑을 쌓을 때 어떤 모양이 좋을까요?')],
      figure: _solidLegend,
    ),
    ElemScreen(
      title: '굴러가요',
      lines: [
        ElemLine(ElemLineKind.student, '공은 왜 잘 굴러가요?'),
        ElemLine(ElemLineKind.teacher, '모든 곳이 둥글어서 그래요.'),
      ],
      figure: ElemShapesFigure([ElemShape.sphere], labels: true),
    ),
    ElemScreen(
      title: '쌓을 수 있어요',
      lines: [
        ElemLine(ElemLineKind.student, '상자는 왜 잘 쌓여요?'),
        ElemLine(ElemLineKind.teacher, '평평한 면이 있어서 그래요.'),
        ElemLine(ElemLineKind.why, '둥근기둥은 세우면 쌓이고 눕히면 굴러가요.'),
      ],
      figure: ElemShapesFigure([ElemShape.box, ElemShape.cylinder], labels: true),
    ),
    ElemScreen(
      title: '기억할 것',
      lines: [ElemLine(ElemLineKind.remember, '평평하면 쌓이고, 둥글면 굴러가요.')],
      figureOpen: false,
    ),
  ],
  stages: [stage('초1-모양-02', 'compute', _c, '모양의 특징', 9, 'E1-SH3-02-C', (r, i) => i.isEven ? _solidTrait(r) : _solidTraitObjQ(r))],
);

final ElemTree _solidApplied = ElemTree(
  id: '초1-모양-응용',
  title: '여러 가지 모양 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-01'],
  summary: '모양 세기, 다른 하나 찾기, 조건 두 개 문제를 풀어요.',
  legacyLevelIds: const ['E-SHP-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '평평하면 쌓이고, 둥글면 굴러가요.'),
        ElemLine(ElemLineKind.core, '상자 · 둥근기둥 · 공 모양'),
      ],
      figure: _solidLegend,
    ),
  ],
  stages: appliedStages(
    treeId: '초1-모양-응용',
    typePrefix: 'E1-SH3X',
    titles: const ['모양 세기', '모양이 다른 하나', '조건 두 개', '모양 세고 더하기', '시간 단축 도전'],
    blank: (r, i) => _countShapes(r, _solids),
    reverse: (r, i) {
      final main = pick(r, _solids);
      final other = pick(r, [for (final s in _solids) if (s != main) s]);
      final same = (_solidObjects[main]!.toList()..shuffle(r)).take(2).toList();
      final odd = pick(r, _solidObjects[other]!);
      return figureChoiceQ(
        r,
        '모양이 다른 하나는?',
        odd.labelKo,
        [for (final o in same) o.labelKo],
        (c) => ElemObjectsFigure([ElemEverydayObject.byLabel(c)]),
        '${eunNeun(odd.labelKo)} ${other.labelKo}, 나머지는 ${yeyo(main.labelKo)}.',
      );
    },
    mixThree: (r, i) => i.isEven ? _solidTraitObjQ(r) : _solidCountQ(r),
    twoStep: (r, i) {
      final pair = (_solids.toList()..shuffle(r)).take(2).toList();
      final a = rnd(r, 1, 5);
      final b = rnd(r, 1, 4);
      final figure = ElemShapesFigure([
        for (var k = 0; k < a; k++) pair[0],
        for (var k = 0; k < b; k++) pair[1],
      ]);
      if (i.isOdd && a != b) {
        final (big, small) = a > b ? (pair[0], pair[1]) : (pair[1], pair[0]);
        return numQ('${pair[0].labelKo} $a개와 ${pair[1].labelKo} $b개로 로봇을 만들었어요. ${eunNeun(big.labelKo)} ${small.labelKo}보다 몇 개 더 많을까요?',
            (a - b).abs(), '${minus(max(a, b), min(a, b))} = ${(a - b).abs()}', figure: figure);
      }
      return numQ('${pair[0].labelKo} $a개와 ${pair[1].labelKo} $b개로 로봇을 만들었어요. 모양을 모두 몇 개 썼을까요?', a + b,
          '${plus(a, b)} = ${a + b}', figure: figure);
    },
    speed: (r, i) => i.isEven ? _whichSolid(r) : _solidCountQ(r),
    speedSeconds: 6,
  ),
);

final ElemUnit unitSolids = ElemUnit(
  id: 'g1-shape3d',
  grade: 1,
  term: 1,
  title: '여러 가지 모양',
  achievementCodes: const ['2수03-01'],
  trees: [_solidFind, _solidTraitTree],
  applied: _solidApplied,
);

// ─────────────────────────────────────────────────────────────
// 비교하기
// ─────────────────────────────────────────────────────────────

const _lengthPairs = [
  ('연필', '크레용'),
  ('줄넘기', '리본'),
  ('빨대', '숟가락'),
  ('기차', '버스'),
];
const _heightPairs = [('기린', '강아지'), ('나무', '꽃'), ('형', '동생'), ('아파트', '집')];
const _weightPairs = [('수박', '사과'), ('가방', '공책'), ('의자', '연필'), ('책', '지우개')];
const _capPairs = [('물병', '컵'), ('냄비', '그릇'), ('어항', '주전자'), ('양동이', '물컵')];
const _areaPairs = [('공책', '수첩'), ('스케치북', '색종이'), ('달력', '우표'), ('식탁', '의자')];

const _cmpColors = ['빨간', '파란', '노란', '초록', '보라'];

ElemProblem _compareItem(Random r, ElemCompareKind kind) {
  final pair = pick(r, switch (kind) {
    ElemCompareKind.length => _lengthPairs,
    ElemCompareKind.height => _heightPairs,
    ElemCompareKind.weight => _weightPairs,
    ElemCompareKind.capacity => _capPairs,
    ElemCompareKind.area => _areaPairs,
  });
  final swap = r.nextBool();
  final names = swap ? [pair.$2, pair.$1] : [pair.$1, pair.$2];
  final values = swap ? [rnd(r, 2, 4), rnd(r, 6, 9)] : [rnd(r, 6, 9), rnd(r, 2, 4)];
  final bigIdx = values[0] > values[1] ? 0 : 1;
  final askBig = r.nextBool();
  final (bigWord, smallWord) = switch (kind) {
    ElemCompareKind.length => ('더 긴', '더 짧은'),
    ElemCompareKind.height => ('키가 더 큰', '키가 더 작은'),
    ElemCompareKind.weight => ('더 무거운', '더 가벼운'),
    ElemCompareKind.capacity => ('더 많이 담을 수 있는', '더 적게 담을 수 있는'),
    ElemCompareKind.area => ('더 넓은', '더 좁은'),
  };
  final ans = askBig ? names[bigIdx] : names[1 - bigIdx];
  final other = askBig ? names[1 - bigIdx] : names[bigIdx];
  final why = switch (kind) {
    ElemCompareKind.length => '한쪽 끝을 맞추고 다른 쪽 끝을 봐요.',
    ElemCompareKind.height => '아래를 맞추고 위쪽 끝을 봐요.',
    ElemCompareKind.weight => '시소에서 아래로 내려간 쪽이 더 무거워요.',
    ElemCompareKind.capacity => '그릇이 클수록 물이 많이 담겨요.',
    ElemCompareKind.area => '겹쳐 보면 남는 쪽이 더 넓어요.',
  };
  return choiceQ(r, '그림에서 ${askBig ? bigWord : smallWord} 것은?', ans, [other], why,
      figure: ElemCompareFigure(kind, values, names), count: 2);
}

final ElemTree _cmpLength = ElemTree(
  id: '초1-비교-01',
  title: '길이와 키 비교',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-06'],
  summary: '끝을 맞추어 길다·짧다, 크다·작다를 말해요.',
  legacyLevelIds: const ['E-CMP-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '연필과 크레용 중 무엇이 더 길까요?')],
      figure: ElemCompareFigure(ElemCompareKind.length, [8, 5], ['연필', '크레용']),
    ),
    ElemScreen(
      title: '끝 맞추기',
      lines: [
        ElemLine(ElemLineKind.student, '어떻게 비교해요?'),
        ElemLine(ElemLineKind.teacher, '한쪽 끝을 맞추고 다른 쪽 끝을 봐요.'),
      ],
      figure: ElemCompareFigure(ElemCompareKind.length, [8, 5], ['연필', '크레용']),
    ),
    ElemScreen(
      title: '키 비교',
      lines: [
        ElemLine(ElemLineKind.student, '키는요?'),
        ElemLine(ElemLineKind.teacher, '발을 맞추고 머리 쪽을 봐요.'),
      ],
      figure: ElemCompareFigure(ElemCompareKind.height, [9, 4], ['기린', '강아지']),
    ),
    ElemScreen(
      title: '기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '끝을 맞추지 않으면 잘못 볼 수 있어요.'),
        ElemLine(ElemLineKind.remember, '길다 ↔ 짧다, 크다 ↔ 작다'),
      ],
      figureOpen: false,
    ),
  ],
  stages: [
    stage('초1-비교-01', 'compute', _c, '길이 · 키 비교', 6, 'E1-CMP-01-C',
        (r, i) => _compareItem(r, i.isEven ? ElemCompareKind.length : ElemCompareKind.height)),
  ],
);

final ElemTree _cmpOthers = ElemTree(
  id: '초1-비교-02',
  title: '무게·들이·넓이 비교',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-06'],
  summary: '무겁다·가볍다, 많다·적다, 넓다·좁다를 말해요.',
  legacyLevelIds: const ['E-CMP-01'],
  screens: const [
    ElemScreen(
      title: '무게',
      lines: [
        ElemLine(ElemLineKind.student, '시소가 수박 쪽으로 내려갔어요.'),
        ElemLine(ElemLineKind.teacher, '수박이 사과보다 더 무거워요.'),
      ],
      figure: ElemCompareFigure(ElemCompareKind.weight, [8, 3], ['수박', '사과']),
    ),
    ElemScreen(
      title: '들이',
      lines: [
        ElemLine(ElemLineKind.student, '물병과 컵, 물이 많이 담기는 건요?'),
        ElemLine(ElemLineKind.teacher, '더 큰 물병이에요.'),
      ],
      figure: ElemCompareFigure(ElemCompareKind.capacity, [8, 3], ['물병', '컵']),
    ),
    ElemScreen(
      title: '넓이',
      lines: [
        ElemLine(ElemLineKind.student, '공책과 수첩을 겹치면요?'),
        ElemLine(ElemLineKind.teacher, '남는 쪽 공책이 더 넓어요.'),
      ],
      figure: ElemCompareFigure(ElemCompareKind.area, [8, 4], ['공책', '수첩']),
    ),
    ElemScreen(
      title: '기억할 것',
      lines: [ElemLine(ElemLineKind.remember, '무겁다 ↔ 가볍다, 많다 ↔ 적다, 넓다 ↔ 좁다')],
      figureOpen: false,
    ),
  ],
  stages: [
    stage('초1-비교-02', 'compute', _c, '무게 · 들이 · 넓이 비교', 6, 'E1-CMP-02-C', (r, i) {
      const kinds = [ElemCompareKind.weight, ElemCompareKind.capacity, ElemCompareKind.area];
      return _compareItem(r, kinds[i % 3]);
    }),
  ],
);

final ElemTree _cmpApplied = ElemTree(
  id: '초1-비교-응용',
  title: '비교하기 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-06'],
  summary: '셋 비교, 말로 추론하기, 컵으로 재기 문제를 풀어요.',
  legacyLevelIds: const ['E-CMP-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '끝을 맞추고, 시소는 내려간 쪽이 무거워요.'),
        ElemLine(ElemLineKind.core, '길다·무겁다·많다·넓다'),
      ],
      figure: ElemCompareFigure(ElemCompareKind.length, [8, 6, 3], ['빨강', '파랑', '노랑']),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-비교-응용',
    typePrefix: 'E1-CMPX',
    titles: const ['셋 가운데 가장', '말로 추론하기', '컵으로 재어 비교', '두 번 비교', '시간 단축 도전'],
    blank: (r, i) {
      final thing = pick(r, const ['끈', '리본', '줄']);
      final names = [for (final c in (_cmpColors.toList()..shuffle(r)).take(3)) '$c $thing'];
      final vals = (List.generate(8, (k) => k + 2)..shuffle(r)).take(3).toList();
      final askLong = r.nextBool();
      final target = askLong ? vals.reduce(max) : vals.reduce(min);
      final idx = vals.indexOf(target);
      return choiceQ(r, '가장 ${askLong ? '긴' : '짧은'} ${eunNeun(thing)}?', names[idx],
          [for (var k = 0; k < 3; k++) if (k != idx) names[k]],
          '끝을 맞추고 보면 ${iGa(names[idx])} 가장 ${askLong ? '길어요' : '짧아요'}.',
          figure: ElemCompareFigure(ElemCompareKind.length, vals, names));
    },
    reverse: (r, i) {
      final thing = pick(r, const ['연필', '막대', '색연필']);
      final n = [for (final c in (_cmpColors.toList()..shuffle(r)).take(3)) '$c $thing'];
      final askShort = r.nextBool();
      return choiceQ(r, '${eunNeun(n[0])} ${n[1]}보다 길어요. ${eunNeun(n[1])} ${n[2]}보다 길어요. 가장 ${askShort ? '짧은' : '긴'} ${eunNeun(thing)}?',
          askShort ? n[2] : n[0], askShort ? [n[0], n[1]] : [n[1], n[2]],
          '${n[0]} > ${n[1]} > ${n[2]} 순서라서 ${iGa(askShort ? n[2] : n[0])} 가장 ${askShort ? '짧아요' : '길어요'}.');
    },
    mixThree: (r, i) {
      final a = rnd(r, 3, 9);
      var b = rnd(r, 2, 8);
      if (b == a) b = a - 1;
      final big = a > b ? '주전자' : '물병';
      return choiceQ(r, '같은 컵으로 물을 부었어요. 주전자는 컵 $a개, 물병은 컵 $b개가 들어가요. 더 많이 담기는 것은?', big,
          [big == '주전자' ? '물병' : '주전자'], '컵이 더 많이 들어가는 ${iGa(big)} 더 많이 담겨요.', count: 2);
    },
    twoStep: (r, i) {
      final n = (const ['가방', '필통', '공책', '사과', '책', '인형', '수박', '연필']).toList()..shuffle(r);
      final askHeavy = r.nextBool();
      final ans = askHeavy ? n[0] : n[2];
      return choiceQ(r, '시소에서 ${iGa(n[0])} ${n[1]}보다 내려갔어요. ${eunNeun(n[1])} ${n[2]}보다 내려갔어요. 가장 ${askHeavy ? '무거운' : '가벼운'} 것은?',
          ans, askHeavy ? [n[1], n[2]] : [n[0], n[1]],
          '${iGa(n[0])} ${n[1]}보다, ${iGa(n[1])} ${n[2]}보다 무거우니 ${iGa(ans)} 가장 ${askHeavy ? '무거워요' : '가벼워요'}.');
    },
    speed: (r, i) => _compareItem(r, ElemCompareKind.values[i % ElemCompareKind.values.length]),
    speedSeconds: 4,
  ),
);

final ElemUnit unitCompare = ElemUnit(
  id: 'g1-compare',
  grade: 1,
  term: 1,
  title: '비교하기',
  achievementCodes: const ['2수03-06'],
  trees: [_cmpLength, _cmpOthers],
  applied: _cmpApplied,
);

// ─────────────────────────────────────────────────────────────
// 모양과 시각
// ─────────────────────────────────────────────────────────────

const Map<ElemShape, List<ElemEverydayObject>> _flatObjects = {
  ElemShape.triangle: [
    ElemEverydayObject.setSquare,
    ElemEverydayObject.sandwich,
    ElemEverydayObject.triangleKimbap,
    ElemEverydayObject.trafficSign,
  ],
  ElemShape.square: [
    ElemEverydayObject.notebook,
    ElemEverydayObject.window,
    ElemEverydayObject.frame,
    ElemEverydayObject.sketchbook,
  ],
  ElemShape.circle: [
    ElemEverydayObject.coin,
    ElemEverydayObject.plate,
    ElemEverydayObject.clock,
    ElemEverydayObject.button,
  ],
};

const _flatExamples = ElemObjectsFigure([
  ElemEverydayObject.coin,
  ElemEverydayObject.notebook,
  ElemEverydayObject.triangleKimbap,
]);

const List<ElemShape> _flats = [ElemShape.triangle, ElemShape.square, ElemShape.circle];
const _flatLegend = ElemShapesFigure(_flats, labels: true);

ElemProblem _whichFlat(Random r, int i) {
  if (i % 3 == 2) {
    const traits = [
      ('뾰족한 곳이 3군데인', ElemShape.triangle, '삼각형 모양은 뾰족한 곳이 3군데예요.'),
      ('뾰족한 곳이 4군데인', ElemShape.square, '사각형 모양은 뾰족한 곳이 4군데예요.'),
      ('뾰족한 곳이 없고 둥근', ElemShape.circle, '원 모양은 뾰족한 곳이 없어요.'),
    ];
    final t = pick(r, traits);
    if (r.nextBool()) {
      final objs = {for (final s in _flats) s: pick(r, _flatObjects[s]!)};
      final ans = objs[t.$2]!;
      return figureChoiceQ(
        r,
        '${t.$1} 물건은?',
        ans.labelKo,
        [for (final e in objs.entries) if (e.key != t.$2) e.value.labelKo],
        (c) => ElemObjectsFigure([ElemEverydayObject.byLabel(c)]),
        '${eunNeun(ans.labelKo)} ${yeyo(t.$2.labelKo)}. ${t.$3}',
      );
    }
    return choiceQ(r, '${t.$1} 모양은?', t.$2.labelKo, [for (final s in _flats) if (s != t.$2) s.labelKo], t.$3,
        figure: _flatLegend);
  }
  if (i % 3 == 1) {
    final all = [for (final s in _flats) for (final o in _flatObjects[s]!) o]..shuffle(r);
    final list = all.take(rnd(r, 4, 6)).toList();
    final target = pick(r, list).shape;
    final hits = [for (final o in list) if (o.shape == target) o];
    return numQ('다음 물건 중에서 겉모양이 ${iGa(target.labelKo)} 것은 몇 개일까요?', hits.length,
        '${hits.map((e) => e.labelKo).join(', ')}, 모두 ${yeyo('${hits.length}개')}.',
        figure: ElemObjectsFigure(list));
  }
  final shape = pick(r, _flats);
  final obj = pick(r, _flatObjects[shape]!);
  return choiceQ(r, '${obj.labelKo}의 겉모양은 어떤 모양일까요?', shape.labelKo,
      [for (final s in _flats) if (s != shape) s.labelKo], '${eunNeun(obj.labelKo)} ${yeyo(shape.labelKo)}.',
      figure: ElemObjectsFigure([obj]));
}

String clockText(int h, int m) => m == 0 ? '$h시' : '$h시 30분';

ElemProblem _readClock(Random r, int i) {
  final h = rnd(r, 1, 12);
  final m = r.nextBool() ? 0 : 30;
  if (i % 4 == 3) {
    return choiceQ(r, '${clockText(h, m)}에 긴바늘은 어떤 숫자를 가리킬까요?', m == 0 ? '12' : '6', [m == 0 ? '6' : '12', '$h'],
        m == 0 ? '몇 시 정각에는 긴바늘이 12를 가리켜요.' : '30분에는 긴바늘이 6을 가리켜요.');
  }
  final wrong = <String>[
    clockText(h, m == 0 ? 30 : 0),
    clockText(h == 12 ? 1 : h + 1, m),
    if (m == 30) clockText(h == 12 ? 1 : h + 1, 0),
  ];
  return choiceQ(r, '시계가 가리키는 시각은?', clockText(h, m), wrong,
      m == 0 ? '짧은바늘이 $h, 긴바늘이 12라서 ${yeyo('$h시')}.' : '짧은바늘이 ${waGwa(h)} ${h == 12 ? 1 : h + 1} 사이, 긴바늘이 6이라서 ${clockText(h, m)}이에요.',
      figure: ElemClockFigure(h, m));
}

final ElemTree _flatTree = ElemTree(
  id: '초1-모양시각-01',
  title: '삼각형·사각형·원 모양',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-03'],
  summary: '물건의 겉모양에서 세모·네모·동그라미를 찾아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '동전, 공책, 삼각김밥의 모양을 찾아봐요.')],
      figure: _flatExamples,
    ),
    ElemScreen(
      title: '세 가지 모양',
      lines: [
        ElemLine(ElemLineKind.student, '동전을 종이에 대고 그리면요?'),
        ElemLine(ElemLineKind.teacher, '동그란 원 모양이 나와요.'),
      ],
      figure: ElemObjectsFigure([ElemEverydayObject.coin]),
    ),
    ElemScreen(
      title: '뾰족한 곳',
      lines: [
        ElemLine(ElemLineKind.student, '세모와 네모는 어떻게 달라요?'),
        ElemLine(ElemLineKind.teacher, '뾰족한 곳이 세모는 3군데, 네모는 4군데예요.'),
      ],
      figure: ElemShapesFigure([ElemShape.triangle, ElemShape.square], labels: true),
    ),
    ElemScreen(
      title: '기억할 것',
      lines: [ElemLine(ElemLineKind.remember, '세모 3, 네모 4, 동그라미 0 (뾰족한 곳)')],
      figureOpen: false,
    ),
  ],
  stages: [stage('초1-모양시각-01', 'compute', _c, '평면 모양 찾기', 8, 'E1-SH2-01-C', _whichFlat)],
);

final ElemTree _clockTree = ElemTree(
  id: '초1-모양시각-02',
  title: '몇 시와 몇 시 30분',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-07'],
  summary: '모형 시계를 보고 몇 시, 몇 시 30분을 읽어요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '학교 가는 시각, 점심 시각을 시계로 읽어요.')],
      figure: ElemClockFigure(8, 0),
    ),
    ElemScreen(
      title: '몇 시',
      lines: [
        ElemLine(ElemLineKind.student, '짧은바늘이 8, 긴바늘이 12예요.'),
        ElemLine(ElemLineKind.teacher, '8시예요. 학교 갈 시각이에요.'),
      ],
      figure: ElemClockFigure(8, 0),
    ),
    ElemScreen(
      title: '몇 시 30분',
      lines: [
        ElemLine(ElemLineKind.student, '긴바늘이 6을 가리키면요?'),
        ElemLine(ElemLineKind.teacher, '30분이에요. 12시 30분, 점심 시각이에요.'),
      ],
      figure: ElemClockFigure(12, 30),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '짧은바늘은 시, 긴바늘은 분이에요.'),
        ElemLine(ElemLineKind.remember, '긴바늘 12 → 몇 시, 긴바늘 6 → 몇 시 30분'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '시계가 가리키는 시각은?')],
      figure: ElemClockFigure(3, 30),
      check: ElemCheck(choices: ['3시', '3시 30분', '6시 15분'], answerIndex: 1, reveal: '짧은바늘이 3과 4 사이, 긴바늘이 6이라 3시 30분이에요.'),
    ),
  ],
  stages: [stage('초1-모양시각-02', 'compute', _c, '시각 읽기', 7, 'E1-TIME-01-C', _readClock)],
);

final ElemTree _shapeTimeApplied = ElemTree(
  id: '초1-모양시각-응용',
  title: '모양과 시각 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-03', '2수03-07'],
  summary: '모양 세기, 뾰족한 곳 더하기, 시각 순서 문제를 풀어요.',
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '세모 3, 네모 4, 동그라미 0 (뾰족한 곳)'),
        ElemLine(ElemLineKind.core, '긴바늘 12 → 몇 시, 긴바늘 6 → 몇 시 30분'),
      ],
      figure: ElemClockFigure(12, 30),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-모양시각-응용',
    typePrefix: 'E1-SH2X',
    titles: const ['모양 세기', '먼저 한 일 찾기', '1시간 뒤 · 30분 뒤', '뾰족한 곳 더하기', '시간 단축 도전'],
    blank: (r, i) => _countShapes(r, _flats),
    reverse: (r, i) {
      final h1 = rnd(r, 7, 10);
      final h2 = rnd(r, h1 + 1, 12);
      final m2 = r.nextBool() ? 0 : 30;
      final acts = (['아침밥 먹기', '학교 도착', '줄넘기', '도서관 가기']..shuffle(r)).take(2).toList();
      final early = r.nextBool();
      return choiceQ(r, '${eunNeun(acts[0])} ${clockText(h1, 0)}, ${eunNeun(acts[1])} ${clockText(h2, m2)}에 했어요. ${early ? '먼저' : '나중에'} 한 일은?',
          early ? acts[0] : acts[1], [early ? acts[1] : acts[0]],
          '${clockText(h1, 0)}가 ${clockText(h2, m2)}보다 빨라요.', count: 2);
    },
    mixThree: (r, i) {
      final h = rnd(r, 2, 11);
      return switch (i % 4) {
        0 => choiceQ(r, '지금은 ${clockText(h, 0)}예요. 1시간 뒤는 몇 시일까요?', clockText(h + 1, 0),
            [clockText(h, 30), clockText(h - 1, 0)], '짧은바늘이 한 칸 가면 ${clockText(h + 1, 0)}예요.',
            figure: ElemClockFigure(h, 0)),
        1 => choiceQ(r, '지금은 ${clockText(h, 0)}예요. 30분 뒤는?', clockText(h, 30), [clockText(h + 1, 0), clockText(h + 1, 30)],
            '긴바늘이 12에서 6으로 가면 30분 뒤예요.', figure: ElemClockFigure(h, 0)),
        2 => choiceQ(r, '지금은 ${clockText(h, 0)}예요. 1시간 전은 몇 시였을까요?', clockText(h - 1, 0),
            [clockText(h + 1, 0), clockText(h - 1, 30)], '짧은바늘이 한 칸 거꾸로 가면 ${clockText(h - 1, 0)}예요.',
            figure: ElemClockFigure(h, 0)),
        _ => choiceQ(r, '지금은 ${clockText(h, 30)}이에요. 30분 뒤는?', clockText(h + 1, 0), [clockText(h, 0), clockText(h + 1, 30)],
            '긴바늘이 6에서 12로 가면 ${clockText(h + 1, 0)}예요.', figure: ElemClockFigure(h, 30)),
      };
    },
    twoStep: (r, i) {
      const kinds = [(ElemShape.triangle, '삼각형', 3), (ElemShape.square, '사각형', 4), (ElemShape.circle, '원', 0)];
      final pair = (kinds.toList()..shuffle(r)).take(2).toList();
      final a = rnd(r, 1, 4);
      final b = rnd(r, 1, 4);
      final total = pair[0].$3 * a + pair[1].$3 * b;
      return numQ('${pair[0].$2} $a개와 ${pair[1].$2} $b개의 뾰족한 곳은 모두 몇 군데일까요?', total,
          '${pair[0].$2} ${pair[0].$3 * a}군데, ${pair[1].$2} ${pair[1].$3 * b}군데, 모두 $total군데',
          figure: ElemShapesFigure([
            for (var k = 0; k < a; k++) pair[0].$1,
            for (var k = 0; k < b; k++) pair[1].$1,
          ]));
    },
    speed: (r, i) => i.isEven ? _readClock(r, i) : _whichFlat(r, i),
    speedSeconds: 5,
  ),
);

final ElemUnit unitShapeTime = ElemUnit(
  id: 'g1-shapetime',
  grade: 1,
  term: 2,
  title: '모양과 시각',
  achievementCodes: const ['2수03-03', '2수03-07'],
  trees: [_flatTree, _clockTree],
  applied: _shapeTimeApplied,
);

// ─────────────────────────────────────────────────────────────
// 규칙 찾기
// ─────────────────────────────────────────────────────────────

const Map<String, String> _tokenName = {
  'r': '빨강',
  'b': '파랑',
  'y': '노랑',
  'g': '초록',
  '△': '세모',
  '□': '네모',
  '○': '동그라미',
};

ElemProblem _repeatPattern(Random r) {
  final colors = r.nextBool();
  final pool = (colors ? ['r', 'b', 'y', 'g'] : ['△', '□', '○'])..shuffle(r);
  final unit = switch (r.nextInt(3)) {
    0 => [pool[0], pool[1]],
    1 => [pool[0], pool[0], pool[1]],
    _ => [pool[0], pool[1], pool[2]],
  };
  final len = rnd(r, 6, 8);
  final seq = [for (var k = 0; k < len; k++) unit[k % unit.length]];
  final blank = len - 1 - r.nextInt(2);
  final ans = _tokenName[seq[blank]]!;
  return choiceQ(r, '규칙에 따라 빈칸에 알맞은 것은?', ans,
      [for (final t in pool.take(3)) if (_tokenName[t] != ans) _tokenName[t]!],
      '${iGa(unit.map((t) => _tokenName[t]).join(', '))} 되풀이돼요.',
      figure: ElemPatternFigure(seq, blank: blank));
}

ElemProblem _numberPattern(Random r, {bool middle = false}) {
  final step = pick(r, const [1, 2, 5, 10, -1, -2, -10]);
  final start = step > 0 ? rnd(r, 1, 50) : rnd(r, 45, 95);
  final seq = [for (var k = 0; k < 5; k++) start + step * k];
  final blank = middle ? rnd(r, 1, 3) : 4;
  return numQ('${[for (var k = 0; k < 5; k++) k == blank ? '□' : '${seq[k]}'].join(', ')}\n□에 알맞은 수는?', seq[blank],
      step > 0 ? '$step씩 커지는 규칙이에요.' : '${-step}씩 작아지는 규칙이에요.',
      figure: ElemPatternFigure([for (final v in seq) '$v'], blank: blank));
}

final ElemTree _patternShape = ElemTree(
  id: '초1-규칙-01',
  title: '무늬의 규칙',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수02-01', '2수02-02'],
  summary: '되풀이되는 색과 모양을 찾아 다음을 맞혀요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '목걸이 구슬, 보도블록에도 규칙이 있어요.')],
      figure: ElemPatternFigure(['r', 'b', 'r', 'b', 'r', 'b']),
    ),
    ElemScreen(
      title: '되풀이',
      lines: [
        ElemLine(ElemLineKind.student, '빨강, 파랑, 빨강, 파랑… 다음은요?'),
        ElemLine(ElemLineKind.teacher, '빨강이에요. 빨강, 파랑이 되풀이돼요.'),
      ],
      figure: ElemPatternFigure(['r', 'b', 'r', 'b', 'r'], blank: 4),
    ),
    ElemScreen(
      title: '기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '되풀이되는 묶음을 찾으면 다음이 보여요.'),
        ElemLine(ElemLineKind.remember, '반복되는 부분에 선을 그어 봐요.'),
      ],
      figureOpen: false,
    ),
  ],
  stages: [stage('초1-규칙-01', 'compute', _c, '무늬 규칙', 8, 'E1-PAT-01-C', (r, i) => _repeatPattern(r))],
);

final ElemTree _patternNumber = ElemTree(
  id: '초1-규칙-02',
  title: '수 배열의 규칙',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수02-01'],
  summary: '2씩, 5씩, 10씩 커지는 수의 규칙을 찾아요.',
  legacyLevelIds: const ['E-PAT-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '사물함 번호, 달력의 수에도 규칙이 있어요.')],
      figure: ElemPatternFigure(['2', '4', '6', '8', '10']),
    ),
    ElemScreen(
      title: '뛰어 세기',
      lines: [
        ElemLine(ElemLineKind.student, '5, 10, 15, 20 다음은요?'),
        ElemLine(ElemLineKind.teacher, '5씩 커지니까 25예요.'),
      ],
      figure: ElemPatternFigure(['5', '10', '15', '20', '25'], blank: 4),
    ),
    ElemScreen(
      title: '기억할 것',
      lines: [
        ElemLine(ElemLineKind.why, '옆의 수와 얼마나 차이 나는지 봐요.'),
        ElemLine(ElemLineKind.remember, '커지면 더하고, 작아지면 빼요.'),
      ],
      figureOpen: false,
    ),
  ],
  stages: [stage('초1-규칙-02', 'compute', _c, '수 배열 규칙', 8, 'E1-PAT-02-C', (r, i) => _numberPattern(r))],
);

final ElemTree _patternApplied = ElemTree(
  id: '초1-규칙-응용',
  title: '규칙 찾기 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수02-01', '2수02-02'],
  summary: '가운데 빈칸, 몇째 수, 생활 속 규칙 문제를 풀어요.',
  legacyLevelIds: const ['E-PAT-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '되풀이 묶음, 옆 수와의 차이를 찾아요.'),
        ElemLine(ElemLineKind.core, '2, 4, 6, 8 → 2씩 커져요.'),
      ],
      figure: ElemPatternFigure(['2', '4', '6', '8']),
    ),
  ],
  stages: appliedStages(
    treeId: '초1-규칙-응용',
    typePrefix: 'E1-PATX',
    titles: const ['가운데 빈칸', '몇째 수 찾기', '무늬와 수 섞기', '생활 속 규칙', '시간 단축 도전'],
    blank: (r, i) => _numberPattern(r, middle: true),
    reverse: (r, i) {
      final step = pick(r, const [2, 3, 5, 10]);
      final start = rnd(r, 1, 5);
      final k = rnd(r, 5, 7);
      const ord = ['', '', '', '', '', '다섯째', '여섯째', '일곱째'];
      return numQ('$start, ${start + step}, ${start + 2 * step}, … ${ord[k]} 수는?', start + step * (k - 1),
          '$step씩 커지니까 ${ord[k]} 수는 ${yeyo('${start + step * (k - 1)}')}.');
    },
    mixThree: (r, i) => i.isEven ? _repeatPattern(r) : _numberPattern(r),
    twoStep: (r, i) {
      if (i.isEven) {
        final d = rnd(r, 1, 7);
        final w = rnd(r, 1, 3);
        return numQ('달력에서 이번 주 월요일은 $d일이에요. $w주 뒤 월요일은 며칠일까요?', d + 7 * w,
            '일주일은 7일, 7씩 $w번 더하면 ${d + 7 * w}일');
      }
      final s = rnd(r, 3, 6);
      final add = rnd(r, 1, 3);
      return numQ('줄넘기를 첫날 $s번 하고, 날마다 $add번씩 늘려요. 넷째 날은 몇 번일까요?', s + 3 * add,
          '$s → ${s + add} → ${s + 2 * add} → ${s + 3 * add}');
    },
    speed: (r, i) => i.isEven ? _repeatPattern(r) : _numberPattern(r),
    speedSeconds: 6,
  ),
);

final ElemUnit unitPattern = ElemUnit(
  id: 'g1-pattern',
  grade: 1,
  term: 2,
  title: '규칙 찾기',
  achievementCodes: const ['2수02-01', '2수02-02'],
  trees: [_patternShape, _patternNumber],
  applied: _patternApplied,
);
