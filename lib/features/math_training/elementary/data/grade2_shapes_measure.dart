/// 초2 도형과 측정: 여러 가지 도형(1학기) · 길이 재기(1학기) · 길이 재기(2학기) · 시각과 시간(2학기).
///
/// 근거: 경기도교육청 2024 1학기 평가계획 예시 「2. 여러 가지 도형」[2수03-02~05], 「4. 길이 재기」[2수03-10],
/// 2학기 수업·평가계획 예시 「3. 길이 재기」[2수03-10~13], 「4. 시각과 시간」[2수03-07~09].
/// 별책 8: 쌓기나무는 '~의 앞/오른쪽/위, 2층'으로 말하기, '몇 시 몇 분 전'은 5분 전·10분 전만,
/// 시간 단위는 지나친 환산 없이 관계 이해 중심, 자 눈금과 맞지 않으면 '약'으로 표현.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade1_addsub.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

// ─────────────────────────────────────────────────────────────
// 여러 가지 도형 (1학기)
// ─────────────────────────────────────────────────────────────

const Map<ElemShape, (String, int, int)> _flatInfo = {
  ElemShape.triangle: ('삼각형', 3, 3),
  ElemShape.square: ('사각형', 4, 4),
  ElemShape.quad: ('사각형', 4, 4),
  ElemShape.circle: ('원', 0, 0),
};

ElemProblem _flatQ(Random r, int i) {
  switch (i % 4) {
    case 0:
      final s = pick(r, const [ElemShape.triangle, ElemShape.quad, ElemShape.square]);
      final (name, sides, _) = _flatInfo[s]!;
      final askSide = r.nextBool();
      final k = rnd(r, 1, 4);
      if (k == 1) {
        return numQ('$name의 ${askSide ? '변' : '꼭짓점'}은 몇 개일까요?', sides,
            '${eunNeun(name)} 곧은 선 $sides개로 둘러싸여 변과 꼭짓점이 $sides개씩 있어요.',
            figure: ElemShapesFigure([s]));
      }
      return numQ('$name $k개의 ${askSide ? '변' : '꼭짓점'}은 모두 몇 개일까요?', sides * k,
          '$name 하나에 $sides개씩, $sides씩 $k번이면 ${yeyo('${sides * k}개')}.',
          figure: ElemShapesFigure([for (var j = 0; j < k; j++) s]));
    case 1:
      final s = pick(r, const [ElemShape.triangle, ElemShape.quad, ElemShape.circle, ElemShape.openTriangle, ElemShape.roundSquare]);
      final ans = switch (s) {
        ElemShape.triangle => '삼각형',
        ElemShape.quad => '사각형',
        ElemShape.circle => '원',
        _ => '어느 것도 아니에요',
      };
      final why = switch (s) {
        ElemShape.openTriangle => '선이 끊어져 둘러싸이지 않았으니 삼각형이 아니에요.',
        ElemShape.roundSquare => '굽은 선이 있으니 사각형이 아니에요.',
        _ => '이 모양은 ${yeyo(ans)}.',
      };
      return choiceQ(r, '이 모양의 이름은?', ans, ['삼각형', '사각형', '원', '어느 것도 아니에요'].where((e) => e != ans), why,
          figure: ElemShapesFigure([s]), count: 4);
    case 2:
      final t = rnd(r, 1, 4);
      final q = rnd(r, 1, 4);
      return numQ('삼각형 $t개와 사각형 $q개의 ${r.nextBool() ? '꼭짓점' : '변'}은 모두 몇 개일까요?', t * 3 + q * 4,
          '삼각형은 3개씩, 사각형은 4개씩: ${t * 3} + ${q * 4} = ${t * 3 + q * 4}',
          figure: ElemShapesFigure([for (var k = 0; k < t; k++) ElemShape.triangle, for (var k = 0; k < q; k++) ElemShape.quad]));
    default:
      const facts = {
        ElemShape.triangle: ['변과 꼭짓점이 3개씩 있어요', '곧은 선 3개로 둘러싸여 있어요'],
        ElemShape.quad: ['변과 꼭짓점이 4개씩 있어요', '곧은 선 4개로 둘러싸여 있어요'],
        ElemShape.circle: ['꼭짓점과 변이 없어요', '굽은 선으로 둘러싸여 있어요'],
      };
      const names = {ElemShape.triangle: '삼각형', ElemShape.quad: '사각형', ElemShape.circle: '원'};
      final shape = pick(r, facts.keys.toList());
      final ans = pick(r, facts[shape]!);
      final wrong = [
        for (final e in facts.entries) if (e.key != shape) ...e.value,
        '꼭짓점이 1개 있어요',
        '변이 5개 있어요',
      ]..shuffle(r);
      return choiceQ(r, '${names[shape]}에 대한 설명으로 알맞은 것은?', ans, wrong.take(3),
          '${eunNeun(names[shape]!)} $ans.',
          figure: ElemShapesFigure([shape]));
  }
}

final ElemTree _flatShapes = ElemTree(
  id: '초2-도형-01',
  title: '삼각형, 사각형, 원',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-03', '2수03-04', '2수03-05'],
  summary: '변과 꼭짓점의 수로 삼각형과 사각형을 알아보고, 원의 특징을 말해요.',
  legacyLevelIds: const ['E-GEO-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '표지판, 창문, 시계에서 여러 가지 모양을 찾아봐요.')],
      figure: ElemShapesFigure([ElemShape.triangle, ElemShape.square, ElemShape.circle], labels: true),
    ),
    ElemScreen(
      title: '변과 꼭짓점',
      lines: [
        ElemLine(ElemLineKind.student, '변과 꼭짓점이 뭐예요?'),
        ElemLine(ElemLineKind.teacher, '도형의 바깥을 둘러싼 곧은 선 하나하나가 변이고, 이웃한 두 변이 만나는 점이 꼭짓점이에요.'),
      ],
      figure: ElemShapesFigure([ElemShape.triangle]),
    ),
    ElemScreen(
      title: '삼각형과 사각형',
      lines: [
        ElemLine(ElemLineKind.student, '삼각형과 사각형은 무엇이 달라요?'),
        ElemLine(ElemLineKind.teacher, '삼각형은 변과 꼭짓점이 3개, 사각형은 4개예요.'),
        ElemLine(ElemLineKind.why, '모양이 달라 보여도 곧은 선 3개로 둘러싸이면 모두 삼각형이에요.'),
      ],
      figure: ElemShapesFigure([ElemShape.triangle, ElemShape.quad, ElemShape.square]),
    ),
    ElemScreen(
      title: '아닌 것',
      lines: [
        ElemLine(ElemLineKind.student, '이 모양들도 삼각형, 사각형이에요?'),
        ElemLine(ElemLineKind.teacher, '아니에요. 선이 끊어졌거나 굽은 선이 있으면 아니에요.'),
      ],
      figure: ElemShapesFigure([ElemShape.openTriangle, ElemShape.roundSquare], labels: true),
    ),
    ElemScreen(
      title: '원',
      lines: [
        ElemLine(ElemLineKind.student, '원은요?'),
        ElemLine(ElemLineKind.teacher, '곧은 선이 없어서 변과 꼭짓점이 없어요. 어느 쪽에서 봐도 똑같이 둥근 모양이에요.'),
      ],
      figure: ElemShapesFigure([ElemShape.circle]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '삼각형: 변 3, 꼭짓점 3 / 사각형: 변 4, 꼭짓점 4'),
        ElemLine(ElemLineKind.remember, '곧은 선으로 빈틈없이 둘러싸여야 해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '꼭짓점이 4개인 모양은?')],
      check: ElemCheck(choices: ['삼각형', '사각형', '원'], answerIndex: 1, reveal: '사각형은 꼭짓점이 4개예요.'),
    ),
  ],
  stages: [
    stage('초2-도형-01', 'compute', _c, '삼각형 · 사각형 · 원', 8, 'E2-SH2-01-C', _flatQ),
  ],
);

const Map<String, String> _colorKo = {'w': '나무색', 'r': '빨간색', 'b': '파란색', 'y': '노란색', 'g': '초록색'};

/// 쌓기나무 모양(맨 앞 줄만): 3~4칸, 칸마다 1~3층. 색 쌓기나무 하나를 빨강으로 둔다.
List<String> _randomCubes(Random r) {
  final n = rnd(r, 3, 4);
  final cols = [for (var k = 0; k < n; k++) List.filled(rnd(r, 1, 3), 'w')];
  final c = r.nextInt(n);
  final l = r.nextInt(cols[c].length);
  cols[c][l] = 'r';
  // 다른 색 하나 더
  final c2 = (c + 1) % n;
  cols[c2][cols[c2].length - 1] = pick(r, const ['b', 'y', 'g']);
  return [for (final col in cols) col.join()];
}

ElemProblem _cubesQ(Random r, int i) {
  final cols = _randomCubes(r);
  final fig = ElemCubesFigure(cols);
  final total = cols.fold<int>(0, (s, c) => s + c.length);
  final rc = cols.indexWhere((c) => c.contains('r'));
  final rl = cols[rc].indexOf('r');
  switch (i % 4) {
    case 0:
      return numQ('쌓기나무는 모두 몇 개일까요?', total, '칸마다 세어 더하면 ${cols.map((c) => c.length).join(' + ')} = ${yeyo('$total개')}.',
          figure: fig);
    case 1:
      final second = cols.where((c) => c.length >= 2).length;
      return numQ('2층에 있는 쌓기나무는 몇 개일까요?', second, '아래에서 두 번째 층을 세면 ${yeyo('$second개')}.', figure: fig);
    case 2:
      if (rc + 1 < cols.length) {
        final right = cols[rc + 1].length > rl ? cols[rc + 1][rl] : null;
        if (right != null) {
          final ans = _colorKo[right]!;
          return choiceQ(r, '빨간 쌓기나무 바로 오른쪽에 있는 쌓기나무는 무슨 색일까요?', ans,
              _colorKo.values.where((v) => v != ans && v != '빨간색'), '빨간 쌓기나무의 오른쪽은 ${yeyo(ans)}.', figure: fig);
        }
      }
      final floor = rl + 1;
      return numQ('빨간 쌓기나무는 몇 층에 있을까요?', floor, '아래에서부터 세면 ${yeyo('$floor층')}.', figure: fig);
    default:
      final above = cols[rc].length - rl - 1;
      return numQ('빨간 쌓기나무 위에 쌓기나무가 몇 개 있을까요?', above,
          above == 0 ? '빨간 쌓기나무가 맨 위라서 0개예요.' : '빨간 쌓기나무 위로 ${yeyo('$above개')}.', figure: fig);
  }
}

final ElemTree _cubes = ElemTree(
  id: '초2-도형-02',
  title: '쌓기나무로 만든 모양',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-02'],
  summary: '쌓기나무 모양을 위치와 층으로 말하고 개수를 세요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '쌓기나무로 계단, 탑, 기차를 만들어 봐요.')],
      figure: ElemCubesFigure(['w', 'ww', 'www']),
    ),
    ElemScreen(
      title: '위치 말하기',
      lines: [
        ElemLine(ElemLineKind.student, '빨간 쌓기나무는 어디 있어요?'),
        ElemLine(ElemLineKind.teacher, '파란 쌓기나무의 오른쪽, 2층에 있어요.'),
        ElemLine(ElemLineKind.why, '오른쪽, 왼쪽, 위, 앞 같은 말로 위치를 정확히 알려 줄 수 있어요.'),
      ],
      figure: ElemCubesFigure(['wb', 'wr', 'w']),
    ),
    ElemScreen(
      title: '개수 세기',
      lines: [
        ElemLine(ElemLineKind.student, '모두 몇 개예요?'),
        ElemLine(ElemLineKind.teacher, '칸마다 세어요. 2 + 2 + 1 = 5개예요.'),
      ],
      figure: ElemCubesFigure(['wb', 'wr', 'w']),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '층은 아래에서부터 1층, 2층, 3층으로 세요.'),
        ElemLine(ElemLineKind.remember, '오른쪽·왼쪽은 내가 보는 쪽을 기준으로 해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '3층에 있는 쌓기나무는 몇 개?')],
      figure: ElemCubesFigure(['w', 'ww', 'wwy']),
      check: ElemCheck(choices: ['1', '2', '3'], answerIndex: 0, reveal: '3층은 노란 쌓기나무 1개뿐이에요.'),
    ),
  ],
  stages: [
    stage('초2-도형-02', 'compute', _c, '쌓기나무 위치 · 개수', 8, 'E2-CUBE-01-C', _cubesQ),
  ],
);

final ElemTree _shapesApplied = ElemTree(
  id: '초2-도형-응용',
  title: '여러 가지 도형 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-02', '2수03-03', '2수03-04', '2수03-05'],
  summary: '변·꼭짓점 수로 거꾸로 찾기, 쌓기나무 더하기를 풀어요.',
  legacyLevelIds: const ['E-GEO-01'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '삼각형 꼭짓점 3, 사각형 꼭짓점 4, 원 0'),
        ElemLine(ElemLineKind.core, '쌓기나무는 칸마다 세어 더해요.'),
      ],
      figure: ElemShapesFigure([ElemShape.triangle, ElemShape.square, ElemShape.circle], labels: true),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-도형-응용',
    typePrefix: 'E2-SH2X',
    titles: const ['꼭짓점 수의 □', '거꾸로 생각하기', '모양 섞어 세기', '두 단계 쌓기나무', '시간 단축 도전'],
    blank: (r, i) {
      final n = rnd(r, 2, 9);
      final part = r.nextBool() ? '꼭짓점' : '변';
      return i.isEven
          ? numQ('삼각형 □개의 ${eunNeun(part)} 모두 ${n * 3}개예요.', n, '3씩 $n번이면 ${raseo(n * 3)} □는 ${yeyo('$n')}.')
          : numQ('사각형 □개의 ${eunNeun(part)} 모두 ${n * 4}개예요.', n, '4씩 $n번이면 ${raseo(n * 4)} □는 ${yeyo('$n')}.');
    },
    reverse: (r, i) {
      final q = rnd(r, 1, 4);
      final t = rnd(r, 1, 4);
      return i.isEven
          ? numQ('삼각형 $t개와 사각형 몇 개의 꼭짓점이 모두 ${t * 3 + q * 4}개예요. 사각형은 몇 개일까요?', q,
              '삼각형 꼭짓점 ${t * 3}개를 빼면 ${q * 4}개, 4개씩이니 사각형은 ${yeyo('$q개')}.')
          : numQ('삼각형 몇 개와 사각형 $q개의 변이 모두 ${t * 3 + q * 4}개예요. 삼각형은 몇 개일까요?', t,
              '사각형 변 ${q * 4}개를 빼면 ${t * 3}개, 3개씩이니 삼각형은 ${yeyo('$t개')}.');
    },
    mixThree: (r, i) {
      final t = rnd(r, 1, 3);
      final q = rnd(r, 1, 3);
      final c = rnd(r, 1, 3);
      return numQ('삼각형 $t개, 사각형 $q개, 원 $c개의 ${r.nextBool() ? '변' : '꼭짓점'}은 모두 몇 개일까요?', t * 3 + q * 4,
          '원은 변이 없어요. ${t * 3} + ${q * 4} = ${t * 3 + q * 4}',
          figure: ElemShapesFigure([
            for (var k = 0; k < t; k++) ElemShape.triangle,
            for (var k = 0; k < q; k++) ElemShape.square,
            for (var k = 0; k < c; k++) ElemShape.circle,
          ]));
    },
    twoStep: (r, i) {
      final cols = _randomCubes(r);
      final total = cols.fold<int>(0, (s, c) => s + c.length);
      final add = rnd(r, 1, 4);
      return numQ('이 모양에 쌓기나무 $add개를 더 쌓으면 모두 몇 개가 될까요?', total + add,
          '지금 $total개, ${plus(total, add)} = ${total + add}', figure: ElemCubesFigure(cols));
    },
    speed: (r, i) => _flatQ(r, i.isEven ? 0 : 2),
    speedSeconds: 5,
  ),
);

final ElemUnit unitShapesG2 = ElemUnit(
  id: 'g2-shapes',
  grade: 2,
  term: 1,
  title: '여러 가지 도형',
  achievementCodes: const ['2수03-02', '2수03-03', '2수03-04', '2수03-05'],
  trees: [_flatShapes, _cubes],
  applied: _shapesApplied,
);

// ─────────────────────────────────────────────────────────────
// 길이 재기 (1학기)
// ─────────────────────────────────────────────────────────────

const List<(String, int)> _smallThings = [
  ('연필', 15),
  ('크레용', 8),
  ('지우개', 5),
  ('풀', 9),
  ('색연필', 13),
  ('머리핀', 6),
  ('숟가락', 14),
  ('클립', 3),
];

ElemProblem _unitQ(Random r, int i) {
  final n = rnd(r, 3, 8);
  final m = rnd(r, 2, n - 1);
  final unit = pick(r, const ['클립', '지우개', '뼘']);
  return switch (i % 3) {
    0 => numQ('리본의 길이는 $unit 몇 번일까요?', n, '$unit $n번만큼이에요.', figure: ElemUnitMeasureFigure(n, unit: unit, label: '리본')),
    1 => numQ('연필은 클립 $n개, 크레용은 클립 $m개 길이예요. 연필이 클립 몇 개만큼 더 길까요?', n - m,
        '${minus(n, m)} = ${n - m}, 클립 ${n - m}개만큼 더 길어요.'),
    _ => choiceQ(r, '책상 길이를 뼘으로 재었더니 사람마다 달랐어요. 왜 그럴까요?', '사람마다 뼘의 길이가 달라서',
        ['책상이 움직여서', '숫자를 잘못 써서', '책상이 두 개라서'], '재는 단위가 다르면 잰 횟수도 달라요. 그래서 cm 같은 같은 단위가 필요해요.'),
  };
}

ElemProblem _rulerQ(Random r, int i) {
  final t = pick(r, _smallThings);
  final len = min(t.$2, 12);
  switch (i % 4) {
    case 0:
      return numQ('${t.$1}의 길이는 몇 cm일까요?', len, '0에서 $len까지, 1 cm가 $len번이에요.',
          figure: ElemRulerFigure(length: len, maxCm: 13, label: t.$1));
    case 1:
      final s = rnd(r, 1, 3);
      final l2 = min(len, 13 - s - 1);
      return numQ('${t.$1}의 길이는 몇 cm일까요?', l2, '$s에서 ${s + l2}까지 1 cm가 $l2번이에요.',
          figure: ElemRulerFigure(length: l2, start: s, maxCm: 14, label: t.$1));
    case 2:
      final n = rnd(r, 3, 12);
      return choiceQ(r, '${t.$1}의 길이는?', '약 $n cm', ['약 ${n + 1} cm', '$n m', '약 ${n - 1} cm'],
          '끝이 $n cm 눈금에 가까우니 약 $n cm라고 해요.', figure: ElemRulerFigure(length: n, maxCm: 13, about: true, label: t.$1));
    default:
      final n = rnd(r, 4, 12);
      return numQ('1 cm가 $n번이면 몇 cm일까요?', n, '1 cm가 $n번이면 $n cm예요.');
  }
}

final ElemTree _lengthUnits = ElemTree(
  id: '초2-길이1-01',
  title: '여러 가지 단위로 재기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-10'],
  summary: '클립, 지우개, 뼘으로 길이를 재고 같은 단위가 필요한 까닭을 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '자가 없을 때 책상 길이를 어떻게 잴까요?')],
      figure: ElemUnitMeasureFigure(6, unit: '뼘', label: '책상'),
    ),
    ElemScreen(
      title: '단위로 재기',
      lines: [
        ElemLine(ElemLineKind.student, '클립을 이어 놓으면 잴 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '네, 리본은 클립 5번 길이예요.'),
      ],
      figure: ElemUnitMeasureFigure(5, label: '리본'),
    ),
    ElemScreen(
      title: '결과가 달라요',
      lines: [
        ElemLine(ElemLineKind.student, '친구는 6뼘, 저는 7뼘이 나왔어요.'),
        ElemLine(ElemLineKind.teacher, '뼘의 길이가 사람마다 달라서 그래요.'),
        ElemLine(ElemLineKind.why, '누가 재도 같도록 정한 단위가 필요해요. 그게 cm예요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '단위가 다르면 잰 횟수가 달라져요.'),
        ElemLine(ElemLineKind.remember, '길이를 비교할 때는 같은 단위로 재요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '연필은 클립 몇 번?')],
      figure: ElemUnitMeasureFigure(4, label: '연필'),
      check: ElemCheck(choices: ['3번', '4번', '5번'], answerIndex: 1, reveal: '클립 4번 길이예요.'),
    ),
  ],
  stages: [
    stage('초2-길이1-01', 'compute', _c, '여러 가지 단위로 재기', 8, 'E2-LEN1-01-C', _unitQ),
  ],
);

final ElemTree _lengthRuler = ElemTree(
  id: '초2-길이1-02',
  title: '1 cm와 자로 재기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-10'],
  summary: '1 cm를 알고 자로 길이를 재요. 눈금 사이에 끝나면 약 몇 cm라고 해요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '필통 속 연필 길이를 자로 재어 봐요.')],
      figure: ElemRulerFigure(length: 9, maxCm: 12, label: '연필'),
    ),
    ElemScreen(
      title: '1 cm',
      lines: [
        ElemLine(ElemLineKind.student, '1 cm가 뭐예요?'),
        ElemLine(ElemLineKind.teacher, '자에서 큰 눈금 한 칸의 길이예요. 1 센티미터라고 읽어요.'),
      ],
      figure: ElemRulerFigure(length: 1, maxCm: 5),
    ),
    ElemScreen(
      title: '자로 재기',
      lines: [
        ElemLine(ElemLineKind.student, '어떻게 재요?'),
        ElemLine(ElemLineKind.teacher, '한쪽 끝을 0에 맞추고, 다른 끝의 눈금을 읽어요. 9 cm예요.'),
        ElemLine(ElemLineKind.why, '0이 아닌 곳에서 시작하면 1 cm가 몇 번인지 세어야 해요.'),
      ],
      figure: ElemRulerFigure(length: 9, maxCm: 12, label: '연필'),
    ),
    ElemScreen(
      title: '약',
      lines: [
        ElemLine(ElemLineKind.student, '끝이 눈금 사이에 있으면요?'),
        ElemLine(ElemLineKind.teacher, '가까운 눈금을 읽고 약 7 cm라고 해요.'),
      ],
      figure: ElemRulerFigure(length: 7, maxCm: 10, about: true, label: '풀'),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '0에 맞추고 끝 눈금을 읽어요.'),
        ElemLine(ElemLineKind.remember, '눈금 사이면 「약 몇 cm」'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '2에서 시작해 8에서 끝나면 몇 cm?')],
      figure: ElemRulerFigure(length: 6, start: 2, maxCm: 10),
      check: ElemCheck(choices: ['6 cm', '8 cm', '10 cm'], answerIndex: 0, reveal: '2에서 8까지 1 cm가 6번, 6 cm예요.'),
    ),
  ],
  stages: [
    stage('초2-길이1-02', 'compute', _c, '자로 길이 재기', 8, 'E2-LEN1-02-C', _rulerQ),
  ],
);

final ElemTree _length1Applied = ElemTree(
  id: '초2-길이1-응용',
  title: '길이 재기(1학기) 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-10'],
  summary: '자 눈금 거꾸로 읽기, 단위 비교 문제를 풀어요.',
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '1 cm가 ■번이면 ■ cm'),
        ElemLine(ElemLineKind.core, '0이 아닌 곳에서 시작하면 칸 수를 세요.'),
      ],
      figure: ElemRulerFigure(length: 5, start: 3, maxCm: 10),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-길이1-응용',
    typePrefix: 'E2-LEN1X',
    titles: const ['눈금의 □', '거꾸로 생각하기', '세 가지 비교', '두 단계 길이 문제', '시간 단축 도전'],
    blank: (r, i) {
      final s = rnd(r, 1, 4);
      final l = rnd(r, 3, 8);
      return i.isEven
          ? numQ('자의 $s에서 시작해 □에서 끝난 막대는 $l cm예요.', s + l, '${plus(s, l)} = ${yeyo('${s + l}')}.',
              figure: ElemRulerFigure(length: l, start: s, maxCm: 13))
          : numQ('자의 □에서 시작해 ${s + l}에서 끝난 막대는 $l cm예요.', s, '${minus(s + l, l)} = ${yeyo('$s')}.');
    },
    reverse: (r, i) {
      final n = rnd(r, 4, 15);
      final k = rnd(r, 1, 5);
      return i.isEven
          ? numQ('끈을 $k cm 잘라 냈더니 $n cm가 되었어요. 처음 끈은 몇 cm였을까요?', n + k, '${plus(n, k)} = ${n + k}')
          : numQ('${n + k} cm인 끈을 잘랐더니 $n cm가 남았어요. 잘라 낸 길이는 몇 cm일까요?', k, '${minus(n + k, n)} = $k');
    },
    mixThree: (r, i) {
      final set = <int>{};
      while (set.length < 3) {
        set.add(rnd(r, 4, 14));
      }
      final l = set.toList();
      final names = ['빨간 끈', '파란 끈', '노란 끈'];
      final big = r.nextBool();
      final v = big ? l.reduce(max) : l.reduce(min);
      final ans = names[l.indexOf(v)];
      return choiceQ(r, '빨간 끈 ${l[0]} cm, 파란 끈 ${l[1]} cm, 노란 끈 ${l[2]} cm. 가장 ${big ? '긴' : '짧은'} 끈은?', ans,
          names.where((e) => e != ans), '${l.join(', ')} 가운데 가장 ${big ? '긴' : '짧은'} 길이는 $v cm, ${yeyo(ans)}.');
    },
    twoStep: (r, i) {
      final a = rnd(r, 6, 12);
      final b = rnd(r, 2, 5);
      return i.isEven
          ? numQ('크레용은 $a cm예요. 연필은 크레용보다 $b cm 더 길어요. 연필은 몇 cm일까요?', a + b, '${plus(a, b)} = ${a + b}')
          : numQ('연필은 $a cm예요. 지우개는 연필보다 $b cm 더 짧아요. 지우개는 몇 cm일까요?', a - b, '${minus(a, b)} = ${a - b}');
    },
    speed: (r, i) => _rulerQ(r, i.isEven ? 0 : 1),
    speedSeconds: 5,
  ),
);

final ElemUnit unitLength1 = ElemUnit(
  id: 'g2-len1',
  grade: 2,
  term: 1,
  title: '길이 재기',
  achievementCodes: const ['2수03-10'],
  trees: [_lengthUnits, _lengthRuler],
  applied: _length1Applied,
);

// ─────────────────────────────────────────────────────────────
// 길이 재기 (2학기)
// ─────────────────────────────────────────────────────────────

ElemProblem _meterQ(Random r, int i) {
  final m = rnd(r, 1, 4);
  final cm = rnd(r, 5, 95);
  return switch (i % 4) {
    0 => numQ('$m m = □ cm', m * 100, '1 m = 100 cm이니까 $m m는 ${m * 100} cm예요.'),
    1 => numQ('${m * 100 + cm} cm = □ m $cm cm', m, '${m * 100 + cm} cm = ${m * 100} cm + $cm cm = $m m $cm cm'),
    2 => numQ('$m m $cm cm = □ cm', m * 100 + cm, '$m m = ${m * 100} cm, ${plus(m * 100, cm)} = ${m * 100 + cm}'),
    _ => choiceQ(r, '$m m $cm cm와 ${m * 100 + cm + 10} cm 가운데 더 긴 것은?', '${m * 100 + cm + 10} cm',
        ['$m m $cm cm'], '$m m $cm cm = ${m * 100 + cm} cm라서 ${m * 100 + cm + 10} cm가 더 길어요.',
        figure: ElemTapeFigure(m, cm), count: 2),
  };
}

const List<(String, String, List<String>)> _estimates = [
  ('교실 문의 높이', '약 2 m', ['약 2 cm', '약 20 m']),
  ('연필의 길이', '약 15 cm', ['약 15 m', '약 1 cm']),
  ('공책 긴 쪽의 길이', '약 25 cm', ['약 25 m', '약 2 cm']),
  ('버스의 길이', '약 10 m', ['약 10 cm', '약 100 m']),
  ('책상의 높이', '약 70 cm', ['약 7 cm', '약 70 m']),
  ('칠판 긴 쪽의 길이', '약 4 m', ['약 4 cm', '약 40 m']),
  ('줄넘기 줄의 길이', '약 2 m', ['약 2 cm', '약 200 m']),
  ('클립의 길이', '약 3 cm', ['약 3 m', '약 30 cm']),
  ('숟가락의 길이', '약 20 cm', ['약 2 m', '약 2 cm']),
];

ElemProblem _estimateQ(Random r, int i) {
  if (i % 3 == 1) {
    final span = pick(r, const [10, 12, 15, 20]);
    final k = rnd(r, 3, 6);
    final what = pick(r, const ['책상 긴 쪽', '칠판 높이', '창문 폭']);
    return numQ('내 한 뼘은 약 $span cm예요. ${iGa(what)} $k뼘이면 약 몇 cm일까요?', span * k, '$span cm씩 $k번: ${[for (var j = 0; j < k; j++) span].join(' + ')} = ${span * k}');
  }
  if (i % 3 == 2) {
    final step = pick(r, const [40, 50, 60]);
    final k = rnd(r, 2, 9);
    return numQ('내 한 걸음은 약 $step cm예요. 교실 문까지 $k걸음이면 약 몇 cm일까요?', step * k,
        '$step cm씩 $k번이면 약 ${yeyo('${step * k} cm')}.');
  }
  final e = pick(r, _estimates);
  return choiceQ(r, '${euro(e.$1)} 알맞은 것은?', e.$2, e.$3,
      '${eunNeun(e.$1)} ${yeyo(e.$2)}. 1 m는 양팔을 벌린 길이쯤, 1 cm는 손가락 폭쯤이에요.');
}

String _mcm(int total) => total >= 100 ? '${total ~/ 100} m ${total % 100} cm' : '$total cm';

ElemProblem _lengthOpQ(Random r, int i) {
  final a = rnd(r, 1, 3);
  final ac = rnd(r, 10, 60);
  final b = rnd(r, 1, 3);
  final bc = rnd(r, 5, 99 - ac);
  if (i.isEven) {
    return numQ('$a m $ac cm + $b m $bc cm = ${a + b} m □ cm', ac + bc,
        'm는 m끼리 ${a + b}, cm는 cm끼리 ${plus(ac, bc)} = ${ac + bc}', figure: ElemTapeFigure(a, ac));
  }
  final big = a + b;
  final bigC = ac + bc;
  return numQ('$big m $bigC cm $kMinus $b m $bc cm = □ m $ac cm', a, 'm는 m끼리 ${minus(big, b)} = $a, cm는 cm끼리 ${minus(bigC, bc)} = $ac');
}

/// 길이 문장제(cm 단위, 두 자리 덧셈·뺄셈).
ElemProblem _lengthWord(Random r, int i, ElemStageKind k) {
  final add = i % 4 < 2;
  final a = rnd(r, 25, 60);
  final b = rnd(r, 12, add ? 39 : a - 10);
  final scene = add
      ? pick(r, [
          '빨간 끈 $a cm와 파란 끈 $b cm를 겹치지 않게 이었어요. 이은 끈은 몇 cm일까요?',
          '나무 막대 $a cm에 $b cm 막대를 이어 붙였어요. 모두 몇 cm일까요?',
        ])
      : '리본 $a cm에서 $b cm를 잘라 썼어요. 남은 리본은 몇 cm일까요?';
  final x = a;
  final ans = add ? x + b : x - b;
  final expr = add ? plus(x, b) : minus(x, b);
  final how = '$expr = ${yeyo('$ans cm')}.';
  if (k == ElemStageKind.wordPicture) {
    return ElemProblem(prompt: scene, answer: '$ans', explanation: how, figure: ElemRowFigure([ElemTapeFigure(0, x), ElemTapeFigure(0, b)], joiner: add ? '+' : kMinus));
  }
  final fig = k == ElemStageKind.wordHint ? ElemTensOnesFigure([tensOnes(x), tensOnes(b)], op: add ? '+' : kMinus) : null;
  if (i.isEven) {
    return ElemProblem(
      prompt: '$scene\n알맞은 식을 고르세요.',
      answer: expr,
      choices: exprChoices(r, x, b, add: add),
      explanation: add ? '두 길이를 이으니까 더해요: $expr' : '잘라 낸 만큼 빼요: $expr',
      figure: fig,
    );
  }
  return ElemProblem(prompt: scene, answer: '$ans', explanation: how, figure: fig);
}

final ElemTree _meter = ElemTree(
  id: '초2-길이2-01',
  title: '1 m와 몇 m 몇 cm',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-10', '2수03-11'],
  summary: '100 cm = 1 m를 알고, 길이를 몇 m 몇 cm와 몇 cm로 나타내요.',
  legacyLevelIds: const ['E-UNIT-04'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '교실 칠판처럼 긴 길이는 cm로 재기 힘들어요.')],
      figure: ElemTapeFigure(2, 0),
    ),
    ElemScreen(
      title: '1 m',
      lines: [
        ElemLine(ElemLineKind.student, '1 m는 몇 cm예요?'),
        ElemLine(ElemLineKind.teacher, '100 cm예요. 1 미터라고 읽어요.'),
        ElemLine(ElemLineKind.why, '긴 길이를 짧은 수로 말하려고 큰 단위를 써요.'),
      ],
      figure: ElemTapeFigure(1, 0),
    ),
    ElemScreen(
      title: '몇 m 몇 cm',
      lines: [
        ElemLine(ElemLineKind.student, '135 cm는요?'),
        ElemLine(ElemLineKind.teacher, '100 cm와 35 cm라서 1 m 35 cm예요.'),
      ],
      figure: ElemTapeFigure(1, 35),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '1 m = 100 cm'),
        ElemLine(ElemLineKind.remember, '135 cm = 1 m 35 cm'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '2 m 8 cm는 몇 cm?')],
      check: ElemCheck(choices: ['28 cm', '208 cm', '280 cm'], answerIndex: 1, reveal: '200 cm와 8 cm, 208 cm예요.'),
    ),
  ],
  stages: [
    stage('초2-길이2-01', 'compute', _c, 'm와 cm 바꾸기', 8, 'E2-LEN2-01-C', _meterQ),
  ],
);

final ElemTree _estimate = ElemTree(
  id: '초2-길이2-02',
  title: '길이 어림하기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-12'],
  summary: '몸의 일부나 아는 길이로 어림하고 알맞은 단위를 골라요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '자가 없어도 길이를 짐작할 수 있어요.')],
      figure: ElemUnitMeasureFigure(5, unit: '뼘', label: '책상'),
    ),
    ElemScreen(
      title: '몸으로 재기',
      lines: [
        ElemLine(ElemLineKind.student, '어떻게 짐작해요?'),
        ElemLine(ElemLineKind.teacher, '내 뼘이 약 10 cm면 5뼘은 약 50 cm예요.'),
      ],
      figure: ElemUnitMeasureFigure(5, unit: '뼘', label: '책상'),
    ),
    ElemScreen(
      title: '알맞은 단위',
      lines: [
        ElemLine(ElemLineKind.student, '버스 길이는 cm로 말해요?'),
        ElemLine(ElemLineKind.teacher, '긴 것은 m가 알맞아요. 버스는 약 10 m예요.'),
        ElemLine(ElemLineKind.why, '알맞은 단위를 쓰면 길이를 쉽게 떠올릴 수 있어요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '짧은 것은 cm, 긴 것은 m'),
        ElemLine(ElemLineKind.remember, '어림한 길이는 「약」을 붙여요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '교실 문의 높이로 알맞은 것은?')],
      check: ElemCheck(choices: ['약 2 cm', '약 2 m', '약 20 m'], answerIndex: 1, reveal: '교실 문은 약 2 m예요.'),
    ),
  ],
  stages: [
    stage('초2-길이2-02', 'compute', _c, '길이 어림', 8, 'E2-LEN2-02-C', _estimateQ),
  ],
);

final ElemTree _lengthOps = ElemTree(
  id: '초2-길이2-03',
  title: '길이의 덧셈과 뺄셈',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-13'],
  summary: 'm는 m끼리, cm는 cm끼리 더하고 빼요.',
  legacyLevelIds: const ['E-UNIT-04'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '끈 두 개를 이으면 얼마나 길어질까요?')],
      figure: ElemRowFigure([ElemTapeFigure(1, 20), ElemTapeFigure(1, 35)], joiner: '+'),
    ),
    ElemScreen(
      title: '길이 더하기',
      lines: [
        ElemLine(ElemLineKind.student, '1 m 20 cm + 1 m 35 cm는요?'),
        ElemLine(ElemLineKind.teacher, 'm끼리 1 + 1 = 2, cm끼리 20 + 35 = 55, 2 m 55 cm예요.'),
        ElemLine(ElemLineKind.why, '같은 단위끼리 계산해야 정확해요.'),
      ],
      figure: ElemTapeFigure(2, 55),
    ),
    ElemScreen(
      title: '길이 빼기',
      lines: [
        ElemLine(ElemLineKind.student, '3 m 60 cm − 1 m 40 cm는요?'),
        ElemLine(ElemLineKind.teacher, 'm끼리 3 − 1 = 2, cm끼리 60 − 40 = 20, 2 m 20 cm예요.'),
      ],
      figure: ElemTapeFigure(2, 20),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, 'm는 m끼리, cm는 cm끼리!'),
        ElemLine(ElemLineKind.remember, '단위를 꼭 붙여 답해요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '2 m 15 cm + 1 m 50 cm = ?')],
      check: ElemCheck(choices: ['3 m 65 cm', '3 m 35 cm', '365 m'], answerIndex: 0, reveal: '2 + 1 = 3, 15 + 50 = 65, 3 m 65 cm예요.'),
    ),
  ],
  stages: [
    stage('초2-길이2-03', 'compute', _c, '길이 덧셈 · 뺄셈', 10, 'E2-LEN2-03-C', _lengthOpQ),
    ...wordStages(treeId: '초2-길이2-03', typePrefix: 'E2-LEN2-03', make: _lengthWord),
  ],
);

final ElemTree _length2Applied = ElemTree(
  id: '초2-길이2-응용',
  title: '길이 재기(2학기) 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-11', '2수03-12', '2수03-13'],
  summary: 'm와 cm 섞어 비교하기, 거꾸로 길이 찾기, 두 단계 길이 문제를 풀어요.',
  legacyLevelIds: const ['E-UNIT-04'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '1 m = 100 cm'),
        ElemLine(ElemLineKind.core, '같은 단위끼리 계산해요.'),
      ],
      figure: ElemTapeFigure(1, 35),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-길이2-응용',
    typePrefix: 'E2-LEN2X',
    titles: const ['m · cm의 □', '거꾸로 생각하기', '세 길이 비교', '두 단계 길이 문제', '시간 단축 도전'],
    blank: (r, i) {
      final m = rnd(r, 1, 5);
      final cm = rnd(r, 1, 9);
      return i.isEven
          ? numQ('□ cm = $m m $cm cm', m * 100 + cm, '$m m = ${m * 100} cm, ${m * 100 + cm} cm예요. 십의 자리 0에 주의!')
          : numQ('${m * 100 + cm * 10} cm = $m m □ cm', cm * 10, '${m * 100} cm가 $m m, 남은 ${yeyo('${cm * 10} cm')}.');
    },
    reverse: (r, i) {
      final rest = rnd(r, 110, 180);
      final cut = rnd(r, 12, 45);
      return numQ('끈에서 $cut cm를 잘라 냈더니 ${_mcm(rest)}가 남았어요. 처음 끈은 몇 cm였을까요?', rest + cut,
          '${_mcm(rest)} = $rest cm, ${plus(rest, cut)} = ${rest + cut}');
    },
    mixThree: (r, i) {
      final base = rnd(r, 1, 2) * 100 + rnd(r, 10, 60);
      final l = [base, base + 15, base - 12]..shuffle(r);
      final labels = [_mcm(l[0]), '${l[1]} cm', _mcm(l[2])];
      final big = r.nextBool();
      final v = big ? l.reduce(max) : l.reduce(min);
      final ans = labels[l.indexOf(v)];
      return choiceQ(r, '${labels.join(', ')} 가운데 가장 ${big ? '긴' : '짧은'} 길이는?', ans, labels.where((e) => e != ans),
          '모두 cm로 바꾸면 ${l.join(', ')}, 가장 ${big ? '긴' : '짧은'} 것은 ${yeyo(ans)}.');
    },
    twoStep: (r, i) {
      final a = rnd(r, 30, 60);
      final b = rnd(r, 20, 39);
      final c = rnd(r, 10, 25);
      return numQ('빨간 끈 $a cm와 파란 끈 $b cm를 이은 뒤 $c cm를 잘라 냈어요. 남은 끈은 몇 cm일까요?', a + b - c,
          '${plus(a, b)} = ${a + b}, ${minus(a + b, c)} = ${a + b - c}');
    },
    speed: (r, i) => _meterQ(r, i % 3),
    speedSeconds: 6,
  ),
);

final ElemUnit unitLength2 = ElemUnit(
  id: 'g2-len2',
  grade: 2,
  term: 2,
  title: '길이 재기',
  achievementCodes: const ['2수03-10', '2수03-11', '2수03-12', '2수03-13'],
  trees: [_meter, _estimate, _lengthOps],
  applied: _length2Applied,
);

// ─────────────────────────────────────────────────────────────
// 시각과 시간 (2학기)
// ─────────────────────────────────────────────────────────────

String _hm(int h, int m) => m == 0 ? '$h시' : '$h시 $m분';

ElemProblem _clockQ(Random r, int i) {
  final h = rnd(r, 1, 12);
  final five = r.nextInt(4) != 0;
  final m = five ? rnd(r, 1, 11) * 5 : rnd(r, 1, 58);
  final fig = ElemClockFigure(h, m);
  switch (i % 3) {
    case 0:
      final ans = _hm(h, m);
      final swapped = m % 5 == 0 && m ~/ 5 != h && m ~/ 5 >= 1 && m ~/ 5 <= 12 ? _hm(m ~/ 5, h * 5 % 60) : _hm(h % 12 + 1, m);
      final wrongs = {swapped, _hm(h, (m + 5) % 60 == 0 ? 5 : (m + 5) % 60), _hm(h % 12 + 1, m)}..remove(ans);
      return choiceQ(r, '시계가 나타내는 시각은?', ans, wrongs, '짧은바늘은 ${waGwa(h)} ${h % 12 + 1} 사이, 긴바늘은 $m분을 가리켜요. ${yeyo(ans)}.', figure: fig);
    case 1:
      final k = rnd(r, 1, 11);
      return numQ('긴바늘이 숫자 $k 쪽을 가리키면 몇 분일까요?', k * 5, '숫자 한 칸이 5분이라서 5씩 $k번, ${yeyo('${k * 5}분')}.');
    default:
      return numQ('시계가 $h시 몇 분을 나타낼까요? 분만 쓰세요.', m, '긴바늘이 가리키는 작은 눈금을 세면 ${yeyo('$m분')}.', figure: fig);
  }
}

final ElemTree _readClock = ElemTree(
  id: '초2-시각-01',
  title: '몇 시 몇 분 읽기',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-07'],
  summary: '긴바늘이 가리키는 눈금으로 몇 분인지 읽어요.',
  legacyLevelIds: const ['E-TIME-01'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '학교 가는 시각, 점심시간을 시계로 읽어 봐요.')],
      figure: ElemClockFigure(8, 20),
    ),
    ElemScreen(
      title: '5분씩',
      lines: [
        ElemLine(ElemLineKind.student, '긴바늘이 4를 가리키면 몇 분이에요?'),
        ElemLine(ElemLineKind.teacher, '숫자 한 칸이 5분이라서 5, 10, 15, 20, 20분이에요.'),
        ElemLine(ElemLineKind.why, '숫자 사이에 작은 눈금이 5칸씩 있기 때문이에요.'),
      ],
      figure: ElemClockFigure(8, 20),
    ),
    ElemScreen(
      title: '1분 단위',
      lines: [
        ElemLine(ElemLineKind.student, '긴바늘이 눈금 사이에 있으면요?'),
        ElemLine(ElemLineKind.teacher, '작은 눈금 한 칸이 1분이에요. 6에서 2칸 더 가면 32분이에요.'),
      ],
      figure: ElemClockFigure(3, 32),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '짧은바늘 → 시, 긴바늘 → 분'),
        ElemLine(ElemLineKind.remember, '숫자 한 칸 5분, 작은 눈금 한 칸 1분'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '이 시계는 몇 시 몇 분?')],
      figure: ElemClockFigure(10, 45),
      check: ElemCheck(choices: ['9시 45분', '10시 45분', '10시 9분'], answerIndex: 1, reveal: '짧은바늘이 10과 11 사이, 긴바늘이 9 → 10시 45분이에요.'),
    ),
  ],
  stages: [
    stage('초2-시각-01', 'compute', _c, '시각 읽기', 8, 'E2-TIME-01-C', _clockQ),
  ],
);

ElemProblem _beforeQ(Random r, int i) {
  final h = rnd(r, 2, 12);
  final before = pick(r, const [5, 10]);
  final m = 60 - before;
  return switch (i % 3) {
    0 => numQ('${h - 1}시 $m분은 $h시 몇 분 전일까요?', before, '$m분에서 $before분 더 가면 $h시라서 ${yeyo('$before분 전')}.',
        figure: ElemClockFigure(h - 1, m)),
    1 => numQ('$h시 $before분 전은 ${h - 1}시 몇 분일까요?', m, '$h시에서 $before분 거꾸로 가면 ${h - 1}시 ${yeyo('$m분')}.'),
    _ => choiceQ(r, '시계의 시각을 「몇 시 몇 분 전」으로 읽으면?', '$h시 $before분 전',
        ['${h - 1}시 $before분 전', '$h시 $m분 전', '${h - 1}시 $m분 전'], '${h - 1}시 $m분 = $h시 $before분 전',
        figure: ElemClockFigure(h - 1, m)),
  };
}

final ElemTree _clockBefore = ElemTree(
  id: '초2-시각-02',
  title: '몇 시 몇 분 전',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-07'],
  summary: '정각 몇 분 전인지 5분 전, 10분 전으로 말해요.',
  legacyLevelIds: const ['E-TIME-03'],
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '9시에 수업이 시작해요. 지금은 8시 55분이에요.')],
      figure: ElemClockFigure(8, 55),
    ),
    ElemScreen(
      title: '5분 전',
      lines: [
        ElemLine(ElemLineKind.student, '8시 55분을 다르게 말할 수 있어요?'),
        ElemLine(ElemLineKind.teacher, '5분 더 지나면 9시라서 9시 5분 전이라고 해요.'),
        ElemLine(ElemLineKind.why, '곧 다가올 정각을 기준으로 말하면 남은 시간을 알기 쉬워요.'),
      ],
      figure: ElemClockFigure(8, 55),
    ),
    ElemScreen(
      title: '10분 전',
      lines: [
        ElemLine(ElemLineKind.student, '3시 50분은요?'),
        ElemLine(ElemLineKind.teacher, '4시 10분 전이에요.'),
      ],
      figure: ElemClockFigure(3, 50),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '■시 55분 = (■+1)시 5분 전'),
        ElemLine(ElemLineKind.remember, '■시 50분 = (■+1)시 10분 전'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '6시 50분은 몇 시 몇 분 전?')],
      check: ElemCheck(choices: ['6시 10분 전', '7시 10분 전', '7시 50분 전'], answerIndex: 1, reveal: '10분 더 가면 7시, 7시 10분 전이에요.'),
    ),
  ],
  stages: [
    stage('초2-시각-02', 'compute', _c, '몇 시 몇 분 전', 8, 'E2-TIME-02-C', _beforeQ),
  ],
);

ElemProblem _durationQ(Random r, int i) {
  final h = rnd(r, 1, 3);
  final m = rnd(r, 1, 11) * 5;
  return switch (i % 4) {
    0 => numQ('$h시간 $m분 = □분', h * 60 + m, '1시간 = 60분, ${plus(h * 60, m)} = ${h * 60 + m}'),
    1 => numQ('${h * 60 + m}분 = $h시간 □분', m, '${h * 60}분이 $h시간, 남은 ${yeyo('$m분')}.'),
    2 => numQ('${h * 60 + m}분 = □시간 $m분', h, '60분이 1시간이라서 ${h * 60}분은 ${yeyo('$h시간')}.'),
    _ => (() {
        final s0 = rnd(r, 1, 9);
        return numQ('$s0시에 시작해 1시간 $m분 뒤에 끝났어요. 몇 분 걸렸을까요?', 60 + m, '1시간 = 60분, ${plus(60, m)} = ${60 + m}');
      })(),
  };
}

ElemProblem _durationWord(Random r, int i, ElemStageKind k) {
  final start = rnd(r, 1, 9);
  final m = rnd(r, 1, 5) * 10;
  final what = pick(r, const ['수영 강습', '피아노 연습', '영화', '축구 경기']);
  final text = '${iGa(what)} $start시에 시작해서 ${start + 1}시 $m분에 끝났어요. 몇 분 동안 했을까요?';
  final how = '1시간은 60분이에요. ${plus(60, m)} = ${yeyo('${60 + m}분')}.';
  if (k == ElemStageKind.wordPicture) {
    return ElemProblem(
      prompt: text,
      answer: '${60 + m}',
      explanation: how,
      figure: ElemRowFigure([ElemClockFigure(start, 0), ElemClockFigure(start + 1, m)], joiner: '→'),
    );
  }
  final fig = k == ElemStageKind.wordHint ? ElemNumberLineFigure(min: 0, max: 60 + m, start: 0, jumps: [60, m]) : null;
  if (i.isEven) {
    return ElemProblem(
      prompt: '$text\n알맞은 식을 고르세요.',
      answer: plus(60, m),
      choices: choicesWith(r, plus(60, m), [plus(1, m), minus(60, m), plus(100, m)], count: 4),
      explanation: '1시간(60분)에 $m분을 더해요: ${plus(60, m)}',
      figure: fig,
    );
  }
  return ElemProblem(prompt: text, answer: '${60 + m}', explanation: how, figure: fig);
}

final ElemTree _duration = ElemTree(
  id: '초2-시각-03',
  title: '1시간과 걸린 시간',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-08'],
  summary: '1시간 = 60분을 알고 걸린 시간을 시간과 분으로 나타내요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '수영 강습은 2시에 시작해 3시 20분에 끝나요. 얼마나 걸릴까요?')],
      figure: ElemRowFigure([ElemClockFigure(2, 0), ElemClockFigure(3, 20)], joiner: '→'),
    ),
    ElemScreen(
      title: '1시간',
      lines: [
        ElemLine(ElemLineKind.student, '긴바늘이 한 바퀴 돌면요?'),
        ElemLine(ElemLineKind.teacher, '60분이 지나요. 60분이 1시간이에요.'),
        ElemLine(ElemLineKind.why, '긴바늘이 한 바퀴 도는 동안 짧은바늘은 숫자 한 칸을 가요.'),
      ],
      figure: ElemClockFigure(3, 0),
    ),
    ElemScreen(
      title: '걸린 시간',
      lines: [
        ElemLine(ElemLineKind.student, '2시부터 3시 20분까지는요?'),
        ElemLine(ElemLineKind.teacher, '1시간 20분, 분으로는 60 + 20 = 80분이에요.'),
      ],
      figure: ElemNumberLineFigure(min: 0, max: 80, start: 0, jumps: [60, 20]),
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '1시간 = 60분'),
        ElemLine(ElemLineKind.remember, '1시간 20분 = 80분'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '90분은 몇 시간 몇 분?')],
      check: ElemCheck(choices: ['1시간 30분', '9시간', '1시간 90분'], answerIndex: 0, reveal: '60분 + 30분, 1시간 30분이에요.'),
    ),
  ],
  stages: [
    stage('초2-시각-03', 'compute', _c, '시간과 분', 8, 'E2-TIME-03-C', _durationQ),
    ...wordStages(treeId: '초2-시각-03', typePrefix: 'E2-TIME-03', make: _durationWord),
  ],
);

const List<(int, int)> _monthDays = [(1, 31), (2, 28), (3, 31), (4, 30), (5, 31), (6, 30), (7, 31), (8, 31), (9, 30), (10, 31), (11, 30), (12, 31)];
const List<String> _weekKo = ['일', '월', '화', '수', '목', '금', '토'];

ElemProblem _calendarQ(Random r, int i) {
  switch (i % 5) {
    case 0:
      return pick(r, [
        numQ('하루는 몇 시간일까요?', 24, '오전 12시간과 오후 12시간, 하루는 24시간이에요.'),
        numQ('1주일은 며칠일까요?', 7, '일요일부터 토요일까지 7일이에요.'),
        numQ('1년은 몇 개월일까요?', 12, '1월부터 12월까지 12개월이에요.'),
      ]);
    case 1:
      final w = rnd(r, 2, 4);
      return numQ('$w주일은 며칠일까요?', w * 7, '1주일은 7일, 7씩 $w번: ${[for (var j = 0; j < w; j++) 7].join(' + ')} = ${w * 7}');
    case 2:
      final first = rnd(r, 0, 6);
      final d = rnd(r, 1, 14);
      final wd = (first + d - 1) % 7;
      return numQ('달력에서 $d일은 ${_weekKo[wd]}요일이에요. 다음 주 ${_weekKo[wd]}요일은 며칠일까요?', d + 7,
          '같은 요일은 7일마다 와요. ${plus(d, 7)} = ${d + 7}',
          figure: ElemCalendarFigure(month: rnd(r, 3, 11), days: 30, firstWeekday: first, marks: [d]));
    case 3:
      final (mo, days) = pick(r, _monthDays.where((e) => e.$1 != 2).toList());
      return numQ('$mo월은 며칠까지 있을까요?', days, '$mo월은 $days일까지 있어요.');
    default:
      final a = rnd(r, 8, 11);
      final b = rnd(r, 1, 5);
      return numQ('오전 $a시부터 오후 $b시까지는 몇 시간일까요?', 12 - a + b, '오전 $a시부터 낮 12시까지 ${12 - a}시간, 오후 $b시까지 $b시간: ${plus(12 - a, b)} = ${12 - a + b}');
  }
}

final ElemTree _calendar = ElemTree(
  id: '초2-시각-04',
  title: '하루, 1주일, 1개월, 1년',
  cycle: ElemCycle.foundation,
  achievementCodes: const ['2수03-09'],
  summary: '오전·오후, 하루 24시간, 1주일 7일, 1년 12개월을 달력으로 알아요.',
  screens: const [
    ElemScreen(
      title: '단원 소개',
      lines: [ElemLine(ElemLineKind.intro, '생일이 며칠 남았는지 달력으로 세어 봐요.')],
      figure: ElemCalendarFigure(month: 5, days: 31, firstWeekday: 3, marks: [5]),
    ),
    ElemScreen(
      title: '오전과 오후',
      lines: [
        ElemLine(ElemLineKind.student, '오전, 오후가 뭐예요?'),
        ElemLine(ElemLineKind.teacher, '밤 12시부터 낮 12시까지가 오전, 낮 12시부터 밤 12시까지가 오후예요.'),
        ElemLine(ElemLineKind.why, '시계 바늘은 하루에 두 바퀴 돌아서 하루는 24시간이에요.'),
      ],
      figure: ElemRowFigure([ElemClockFigure(9, 0), ElemClockFigure(3, 0)]),
    ),
    ElemScreen(
      title: '1주일',
      lines: [
        ElemLine(ElemLineKind.student, '5일이 금요일이면 다음 금요일은요?'),
        ElemLine(ElemLineKind.teacher, '1주일은 7일이라서 5 + 7 = 12, 12일이에요.'),
      ],
      figure: ElemCalendarFigure(month: 5, days: 31, firstWeekday: 1, marks: [5, 12]),
    ),
    ElemScreen(
      title: '1년',
      lines: [
        ElemLine(ElemLineKind.student, '1년은 몇 개월이에요?'),
        ElemLine(ElemLineKind.teacher, '12개월이에요. 달마다 날수가 30일, 31일로 달라요. 2월은 28일이나 29일이에요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '핵심 문답 · 기억할 것',
      lines: [
        ElemLine(ElemLineKind.core, '하루 24시간, 1주일 7일, 1년 12개월'),
        ElemLine(ElemLineKind.remember, '같은 요일은 7일마다 돌아와요.'),
      ],
      figureOpen: false,
    ),
    ElemScreen(
      title: '짧은 점검',
      lines: [ElemLine(ElemLineKind.teacher, '2주일은 며칠?')],
      check: ElemCheck(choices: ['7일', '14일', '21일'], answerIndex: 1, reveal: '7 + 7 = 14일이에요.'),
    ),
  ],
  stages: [
    stage('초2-시각-04', 'compute', _c, '하루 · 1주일 · 1년', 8, 'E2-TIME-04-C', _calendarQ),
  ],
);

final ElemTree _timeApplied = ElemTree(
  id: '초2-시각-응용',
  title: '시각과 시간 응용·심화',
  cycle: ElemCycle.applied,
  achievementCodes: const ['2수03-07', '2수03-08', '2수03-09'],
  summary: '끝난 시각 거꾸로 찾기, 걸린 시간 비교, 달력 두 단계 문제를 풀어요.',
  legacyLevelIds: const ['E-TIME-01', 'E-TIME-03'],
  screens: const [
    ElemScreen(
      title: '떠올리기',
      lines: [
        ElemLine(ElemLineKind.remember, '1시간 = 60분, 1주일 = 7일'),
        ElemLine(ElemLineKind.core, '■시 50분 = (■+1)시 10분 전'),
      ],
      figure: ElemClockFigure(3, 50),
    ),
  ],
  stages: appliedStages(
    treeId: '초2-시각-응용',
    typePrefix: 'E2-TIMEX',
    titles: const ['시간의 □', '거꾸로 생각하기', '시각 섞어 읽기', '두 단계 시간 문제', '시간 단축 도전'],
    blank: (r, i) => _durationQ(r, i.isEven ? 0 : 1),
    reverse: (r, i) {
      final end = rnd(r, 3, 9);
      final m = rnd(r, 1, 5) * 10;
      return numQ('1시간 $m분 동안 공부했더니 $end시 $m분이었어요. 몇 시에 시작했을까요?', end - 1,
          '$end시 $m분에서 $m분 전은 $end시, 다시 1시간 전은 ${yeyo('${end - 1}시')}.');
    },
    mixThree: (r, i) => i.isEven ? _clockQ(r, 0) : _beforeQ(r, 2),
    twoStep: (r, i) {
      final w = rnd(r, 1, 3);
      if (i % 4 == 0) {
        final d = rnd(r, 1, 30 - 7 * w);
        return numQ('오늘은 $d일이에요. $w주일 뒤는 며칠일까요?', d + 7 * w, '$w주일 = ${7 * w}일, ${plus(d, 7 * w)} = ${d + 7 * w}');
      }
      if (i % 4 == 2) {
        final d = rnd(r, 7 * w + 1, 30);
        return numQ('오늘은 $d일이에요. $w주일 전은 며칠이었을까요?', d - 7 * w, '$w주일 = ${7 * w}일, ${minus(d, 7 * w)} = ${d - 7 * w}');
      }
      final (k, n) = pick(r, const [(20, 3), (30, 2), (15, 4), (10, 6), (30, 4), (20, 6), (15, 8), (20, 9), (30, 6), (30, 8), (10, 12)]);
      final what = pick(r, const ['줄넘기', '책 읽기', '피아노 연습']);
      final hours = k * n ~/ 60;
      return numQ('${eulReul(what)} 매일 $k분씩 $n일 동안 했어요. 모두 몇 시간일까요?', hours,
          '$k분씩 $n번은 ${k * n}분, 60분이 1시간이니 ${yeyo('$hours시간')}.');
    },
    speed: (r, i) => _calendarQ(r, i.isEven ? 1 : 2),
    speedSeconds: 6,
  ),
);

final ElemUnit unitTimeG2 = ElemUnit(
  id: 'g2-time',
  grade: 2,
  term: 2,
  title: '시각과 시간',
  achievementCodes: const ['2수03-07', '2수03-08', '2수03-09'],
  trees: [_readClock, _clockBefore, _duration, _calendar],
  applied: _timeApplied,
);
