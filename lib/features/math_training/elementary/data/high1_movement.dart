import 'advanced/h1_circle_movement_hard_addon.dart';
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart'
    show appliedTree, manuscriptTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart'
    show h1Choice, numText, pt, rnd;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _translation = ['10공수2-01-06'];
const _reflection = ['10공수2-01-07'];
const _both = ['10공수2-01-06', '10공수2-01-07'];
const _titles = [
  '점의 평행이동',
  '직선과 원의 평행이동',
  '좌표축과 원점에 대한 대칭이동',
  '직선 y = x에 대한 대칭이동',
  '평행이동과 대칭이동을 이어서 하기',
];
const _summaries = [
  '좌표축은 고정하고 점마다 가로·세로 이동량을 각각 더해요.',
  '새 좌표에서 이동량을 빼면 원래 식에 넣을 좌표가 나와요.',
  '기준에 따라 어느 좌표의 부호가 바뀌는지 확인해요.',
  '대칭된 점의 두 좌표를 바꾸고, 대칭된 식을 새 좌표로 정리해요.',
  '한 번에 하나씩, 문제에 적힌 순서대로 이동해요.',
];
String _id(int n) => '고1-이동-${(n + 1).toString().padLeft(2, '0')}';
int _nz(Random r, int range) {
  final magnitude = rnd(r, 1, range);
  return r.nextBool() ? magnitude : -magnitude;
}

String _shift(int v) => v == 0
    ? ''
    : v > 0
    ? ' + $v'
    : ' − ${-v}';

String _line(int slope, int intercept) =>
    'y = ${slope == 1
        ? ''
        : slope == -1
        ? '−'
        : numText(slope)}x${_shift(intercept)}';

String _circle(int cx, int cy, int rhs) {
  final left = cx == 0 ? 'x²' : '(x${_shift(-cx)})²';
  final right = cy == 0 ? 'y²' : '(y${_shift(-cy)})²';
  return '$left + $right = $rhs';
}

ElemProblem _pointChoice(
  Random r,
  String prompt,
  (int, int) answer,
  List<(int, int)> wrong,
  String explanation,
) {
  final (x, y) = answer;
  return h1Choice(r, prompt, pt(x, y), [
    for (final (a, b) in wrong) pt(a, b),
    pt(x + 1, y),
    pt(x - 1, y),
    pt(x, y + 1),
    pt(x, y - 1),
  ], explanation);
}

ElemProblem _translatePoint(Random r, int i) {
  final x = rnd(r, -7, 7), y = rnd(r, -7, 7);
  final a = _nz(r, 5), b = _nz(r, 5);
  final home = pt(x, y), away = pt(x + a, y + b);
  if (i.isOdd) {
    return _pointChoice(
      r,
      '점 $home에 평행이동을 적용했더니 $away가 되었다. 가로, 세로 이동량을 순서대로 쓰면?',
      (a, b),
      [(-a, b), (a, -b), (-a, -b), (b, a)],
      '가로·세로 각각 새 좌표에서 원래 좌표를 빼요. 이동량은 ${pt(a, b)}예요.',
    );
  }
  return _pointChoice(
    r,
    '점 $home를 가로로 ${numText(a)}, 세로로 ${numText(b)}만큼 평행이동한 점은?',
    (x + a, y + b),
    [(x - a, y + b), (x + a, y - b), (x - a, y - b), (x + b, y + a)],
    '가로 이동량은 x좌표, 세로 이동량은 y좌표에 더해 ${pt(x + a, y + b)}예요.',
  );
}

ElemProblem _translateEquation(Random r, int i) {
  final x = _nz(r, 6), y = _nz(r, 6);
  final a = _nz(r, 4), b = _nz(r, 4);
  if (i.isOdd) {
    final radius = rnd(r, 2, 5), sx = x + a, sy = y + b;
    final sq = radius * radius;
    return h1Choice(
      r,
      '원 ${_circle(x, y, sq)}을 가로로 ${numText(a)}, 세로로 ${numText(b)}만큼 평행이동한 식은?',
      _circle(sx, sy, sq),
      [
        _circle(x - a, sy, sq),
        _circle(sx, y - b, sq),
        _circle(sx, sy, radius),
        _circle(x - a, y - b, sq),
      ],
      '중심만 ${pt(x, y)}에서 ${pt(sx, sy)}로 옮기고, 반지름의 제곱 $sq는 지켜요.',
    );
  }
  final shift = y + b - x * a;
  return h1Choice(
    r,
    '직선 ${_line(x, y)}을 가로로 ${numText(a)}, 세로로 ${numText(b)}만큼 평행이동한 방정식은?',
    _line(x, shift),
    [
      _line(x, y + b + x * a),
      _line(x, y - b - x * a),
      _line(x, y + b + x * a + b),
      _line(x, shift + 1),
      _line(x, shift - 1),
      _line(x, shift + 2),
      _line(x, shift - 2),
    ],
    '새 점에서 가로·세로 이동량을 각각 빼면 원래 점이에요. 원래 식에 x − a, y − b를 넣고 정리하면 ${_line(x, shift)}이에요.',
  );
}

ElemProblem _reflect(Random r, int i) {
  final x = _nz(r, 9), y = _nz(r, 9);
  final which = i % 3;
  final candidates = [(x, -y), (-x, y), (-x, -y)];
  final names = ['x축', 'y축', '원점'];
  return _pointChoice(
    r,
    '점 ${pt(x, y)}를 ${names[which]}에 대하여 대칭이동한 점의 좌표는?',
    candidates[which],
    [
      for (var j = 0; j < 3; j++)
        if (j != which) candidates[j],
      (x, y),
      (y, x),
    ],
    'x축은 y의 부호, y축은 x의 부호, 원점은 두 부호를 바꿔요. ${names[which]} 대칭의 결과는 ${pt(candidates[which].$1, candidates[which].$2)}예요.',
  );
}

ElemProblem _diagonal(Random r, int i) {
  final x = _nz(r, 9);
  final y = x + _nz(r, 5);
  if (i.isOdd) {
    final m = _nz(r, 4) * 2;
    final c = _nz(r, 8);
    final orig = '(x${_shift(-c)})';
    return h1Choice(
      r,
      '직선 ${_line(m, c)}를 y = x에 대하여 대칭이동하여 y에 대해 정리한 식은?',
      'y = {$orig/${numText(m)}}',
      [
        'y = {(x${_shift(c)})/${numText(m)}}',
        'y = {$orig/${numText(-m)}}',
        'y = {(x${_shift(-c + 1)})/${numText(m)}}',
        'x = {$orig/${numText(m)}}',
      ],
      '원래 식의 x와 y를 바꾸면 x = ${numText(m)}y${_shift(c)}예요. 양변에서 ${numText(c)}를 뺀 뒤 ${numText(m)}로 나눠요.',
    );
  }
  return _pointChoice(
    r,
    '점 ${pt(x, y)}를 직선 y = x에 대하여 대칭이동한 점은?',
    (y, x),
    [(x, y), (-x, -y), (-y, -x), (y, -x)],
    '직선 y = x는 가로와 세로를 바꾸는 거울이에요. 두 좌표의 자리를 바꾸면 ${pt(y, x)}예요.',
  );
}

ElemProblem _compound(Random r, int i) {
  final x = rnd(r, -6, 6), y = rnd(r, -6, 6);
  final a = _nz(r, 4), b = _nz(r, 4);
  final x2 = x + a, y2 = -(y + b);
  if (i.isOdd) {
    final radius = rnd(r, 2, 6), sq = radius * radius;
    return h1Choice(
      r,
      '원 ${_circle(x, y, sq)}을 가로로 ${numText(a)}, 세로로 ${numText(b)}만큼 옮긴 뒤 x축으로 대칭이동한 식은?',
      _circle(x2, y2, sq),
      [
        _circle(x2, -y + b, sq),
        _circle(x2, -y2, sq),
        _circle(x2, y2, radius),
        _circle(x2 + 1, y2, sq),
        _circle(x2 - 1, y2, sq),
      ],
      '중심부터 ${pt(x, y)} → ${pt(x2, y + b)} → ${pt(x2, y2)}로 옮겨요. 반지름은 $radius 그대로예요.',
    );
  }
  return _pointChoice(
    r,
    '점 ${pt(x, y)}를 가로로 ${numText(a)}, 세로로 ${numText(b)}만큼 옮긴 뒤 x축으로 대칭이동한 점은?',
    (x2, y2),
    [(x2, -y + b), (x2, -y2), (-x2, y + b), (x2 + 2, y2)],
    '먼저 가로·세로를 옮겨 ${pt(x2, y + b)}, 다음으로 y의 부호를 바꿔 ${pt(x2, y2)}예요.',
  );
}

ElemProblem _appliedMovement(Random r, int i) {
  final y = _nz(r, 5), a = _nz(r, 4), b = _nz(r, 4);
  final x = y + _nz(r, 4);
  final first = (x + a, -y - b);
  final second = (x + a, -y + b);
  final p = pt(x, y);
  final v = pt(a, b);
  final f = pt(first.$1, first.$2);
  final q = pt(second.$1, second.$2);
  switch (i % 6) {
    case 0:
    case 1:
      return _compound(r, i);
    case 2:
      return _pointChoice(
        r,
        '출발점 $p를 이동 벡터 $v만큼 평행이동한 뒤 x축에 대칭하면, 반대 순서로 이동했을 때보다 결과 좌표가 얼마나 달라지는가? 앞 순서의 결과에서 반대 순서의 결과를 빼세요.',
        (0, -2 * b),
        [(0, 2 * b), (0, -b), (2 * a, 0), (0, 0)],
        '먼저 평행이동하면 $f, 먼저 대칭이동하면 $q예요. x좌표는 같지만 앞 순서에서는 세로 이동량도 함께 부호가 바뀌므로 좌표 차이는 ${pt(0, -2 * b)}예요.',
      );
    case 3:
      return _pointChoice(
        r,
        '어떤 점을 이동 벡터 $v만큼 평행이동한 뒤 x축에 대칭하니 $f에 도착했다. 출발점은?',
        (x, y),
        [(x, y + 2 * b), (x + 2 * a, y), (x, -y - 2 * b), (x + a, y + b)],
        '도착점 $f에서 x축 대칭을 먼저 되돌리면 ${pt(x + a, y + b)}예요. 여기서 가로·세로 이동량을 빼면 출발점 $p예요.',
      );
    case 4:
      return h1Choice(
        r,
        '점 $p를 같은 벡터만큼 평행이동하고 x축 대칭하는 두 동작이 있다. 순서만 바꿔도 결과가 항상 같은 평행이동 벡터의 조건은?',
        '세로 이동량이 0이다.',
        [
          '가로 이동량이 0이다.',
          '가로와 세로 이동량이 같다.',
          '두 이동량의 합이 0이다.',
          '세로 이동량이 0이 아니다.',
        ],
        '가로 좌표는 두 순서 모두 x + a예요. 세로 좌표는 각각 −y − b와 −y + b라서, 서로 같으려면 b가 0이어야 해요.',
      );
    default:
      return _pointChoice(
        r,
        '도착점 $f의 기록에 따르면, 출발점 $p는 x축 대칭을 하기 전에 평행이동했다. 평행이동 벡터는?',
        (a, b),
        [(a, -b), (-a, b), (-a, -b), (b, a)],
        '도착점의 x축 대칭을 되돌려 ${pt(x + a, y + b)}를 얻어요. 여기에서 출발점 $p를 빼면 이동 벡터 $v예요.',
      );
  }
}

final _generators = [
  _translatePoint,
  _translateEquation,
  _reflect,
  _diagonal,
  _compound,
];
final _codes = [_translation, _translation, _reflection, _reflection, _both];

ElemTree _tree(int n) {
  final id = _id(n);
  final gen = _generators[n];
  return manuscriptTree(
    id: id,
    title: _titles[n],
    codes: _codes[n],
    summary: _summaries[n],
    stages: [
      stage(
        id,
        'check',
        ElemStageKind.conceptCheck,
        '개념 이해',
        25,
        'H1-MV-${n + 1}-K',
        gen,
      ),
      stage(
        id,
        'compute',
        ElemStageKind.compute,
        '기본 적용',
        35,
        'H1-MV-${n + 1}-C',
        (r, i) => gen(r, i + 1),
      ),
    ],
  );
}

final unitH1Movement = ElemUnit(
  id: 'h1-movement',
  grade: 10,
  term: 2,
  title: '도형의 이동',
  achievementCodes: _both,
  trees: List.generate(_generators.length, _tree, growable: false),
  applied: appliedTree(
    id: '고1-이동-응용',
    title: '도형의 이동 응용',
    codes: _both,
    summary: '좌표·방정식·이동 순서를 섞어 확인해요.',
    remember: '평행이동은 같은 벡터, 대칭이동은 기준에 맞는 좌표 변화예요.',
    core: '식으로 확인할 때는 새 좌표를 원래 좌표로 돌려 놓고 대입해요.',
    typePrefix: 'H1-MV-AP',
    titles: const ['이동량 읽기', '직선과 원의 식', '대칭 섞기', '순서가 있는 이동', '좌표 점검'],
    blank: _translatePoint,
    reverse: _translateEquation,
    mix: (r, i) => i.isEven ? _reflect(r, i) : _diagonal(r, i),
    twoStep: _appliedMovement,
    speed: (r, i) => _generators[i % _generators.length](r, i),
  ),
);


/// /adv4는 고등 맵의 심화 Lv2. 2순환 응용 기록과는 별개다.
final h1MovementBaselineLadder = ElemAdvancedLadder(
  unitId: unitH1Movement.id,
  treeId: unitH1Movement.trees.last.id,
  steps: [
    _movementStep(ElemAdvancedLevel.applied, '이동량과 대칭축', 45, (r, i) =>
        i.isEven ? _translateEquation(r, i) : _diagonal(r, i),
        guideSource: _h1MovementGuideLv2),
    _movementStep(ElemAdvancedLevel.deep, '순서와 역이동', 65, _appliedMovement,
        guideSource: _h1MovementGuideLv3),
    _movementStep(ElemAdvancedLevel.top, '같은 결과를 내는 이동', 80, _sameMove,
        guideSource: _h1MovementGuideLv4),
    _movementStep(ElemAdvancedLevel.challenge, '다른 대칭축, 같은 도착점', 110, _sameEndpoint,
        guideSource: _h1MovementGuideLv5),
  ],
);

ElemAdvancedStep _movementStep(
  ElemAdvancedLevel level, String title, double seconds,
  ElemProblem Function(Random, int) gen, {
  String guideSource = '',
}) => ElemAdvancedStep(
  level: level,
  title: title,
  summary: '두 방법의 중간점과 도착점을 구하고, 어떤 좌표가 달라지는지 비교해요.',
  typeTitles: [title],
  seconds: seconds,
  gen: (r, i) => ElemAdvancedItem(gen(r, i)),
  guideSource: guideSource,
);

const String _h1MovementGuideLv2 = r'''
@unit h1-movement
@level 2
@title Lv 2 응용 · 호롱이 풀이 요령

## 이동량과 대칭축
핵심: 도형의 방정식을 (a, b)만큼 평행이동하면 x 대신 x − a, y 대신 y − b를 넣고, 직선 y = x에 대칭이동하면 x와 y의 자리를 바꾼다
호롱: 점은 (x, y) → (x + a, y + b)로 바로 더하지만, 도형의 식에서는 새 좌표에서 이동량을 빼서 x − a, y − b를 대입해요.
호롱: 원은 중심 좌표만 점처럼 옮기고 반지름은 그대로 두면 실수가 확 줄어요.
주의: 직선 y = x 대칭은 부호를 바꾸는 것이 아니라 x와 y를 서로 맞바꾸는 거예요.
기억: 점은 더하고 식은 빼기, 원은 중심만 점처럼 이동!
''';

const String _h1MovementGuideLv3 = r'''
@unit h1-movement
@level 3
@title Lv 3 심화 · 호롱이 풀이 요령

## 순서와 역이동
핵심: 평행이동과 대칭이동은 순서를 바꾸면 대칭축에 수직인 이동량의 부호가 달라지고, 출발점을 거꾸로 찾을 때는 마지막 이동부터 반대로 되돌린다
호롱: (x, y)를 (a, b)만큼 옮긴 뒤 x축 대칭하면 (x + a, −y − b)이지만, x축 대칭을 먼저 하면 (x + a, −y + b)로 y좌표가 2b만큼 달라져요.
호롱: 도착점에서 출발점을 찾을 때는 마지막 대칭부터 되돌린 뒤 이동량을 빼면 깔끔해요.
주의: 두 순서의 결과가 항상 같으려면 대칭축에 수직인 이동량(x축 대칭이면 b)이 0이어야 해요.
기억: 순서가 바뀌면 결과도 바뀐다 — 역추적은 마지막 동작부터 반대로!
''';

const String _h1MovementGuideLv4 = r'''
@unit h1-movement
@level 4
@title Lv 4 심화 · 호롱이 풀이 요령

## 같은 결과를 내는 이동
핵심: 「평행이동 → 대칭이동」을 「대칭이동 → 평행이동」으로 바꿀 때는 먼저 대칭한 중간점을 구한 뒤 도착점에서 빼면 새 이동 벡터가 바로 나온다
호롱: (x, y)를 (a, b)만큼 옮겨 x축 대칭한 도착점 (x + a, −y − b)에서 먼저 x축 대칭한 중간점 (x, −y)를 빼면 새 벡터는 (a, −b)예요.
호롱: 직선 y = x 대칭이면 새 벡터는 (b, a)처럼 이동 벡터 자체에도 같은 대칭이 적용돼요.
요점: 공식으로 외우지 않아도 「도착점 − 중간점 = 새 이동 벡터」 한 줄로 바로 검산할 수 있어요.
기억: 순서를 바꾸면 평행이동 벡터에도 대칭이동이 적용된다!
''';

const String _h1MovementGuideLv5 = r'''
@unit h1-movement
@level 5
@title Lv 5 최상위 · 호롱이 풀이 요령

## 다른 대칭축, 같은 도착점
핵심: 대칭축이 달라도 첫 방법의 도착점과 두 번째 방법의 중간점을 좌표로 적고, (도착점 − 중간점)을 계산하면 필요한 평행이동 벡터를 바로 찾는다
호롱: 첫 번째 경로의 도착점 (tx, ty)와 두 번째 경로에서 먼저 대칭한 중간점 (mx, my)를 따로 적어 두세요.
호롱: 그다음 (tx − mx, ty − my)를 구하면 어떤 대칭축 조합이 나와도 흔들리지 않아요.
주의: 두 번째 방법의 대칭축이 첫 번째와 다르므로, 이동 벡터만 대칭해서 구하려 하면 출발점 좌표 항이 빠져 틀려요.
기억: 다른 대칭축 조합은 반드시 「도착점 − 중간점」으로 좌표 차이를 직접 계산!
''';

ElemProblem _sameMove(Random r, int i) {
  final x = rnd(r, -7, 7), y = _nz(r, 7);
  final a = _nz(r, 7), b = _nz(r, 7);
  final swap = i.isOdd;
  final (u, v) = swap ? (b, a) : (a, -b);
  final axis = swap ? '직선 y = x' : 'x축';
  final midpoint = swap ? pt(y, x) : pt(x, -y);
  final target = swap ? pt(y + b, x + a) : pt(x + a, -y - b);
  final result = pt(u, v);
  return _pointChoice(
    r,
    '점 P${pt(x, y)}를 ${pt(a, b)}만큼 평행이동한 뒤 $axis에 대하여 대칭이동한다. '
    '같은 결과를 얻으려면 P를 같은 기준으로 먼저 대칭이동한 다음 어떤 벡터만큼 평행이동해야 하는가?',
    (u, v),
    [(a, b), (-u, v), (u, -v), (-u, -v)],
    '평행이동부터 하면 도착점은 $target이에요. 대칭이동부터 하면 중간점은 $midpoint예요. '
    '도착점에서 중간점을 빼면 이동 벡터는 $result예요. '
    '순서를 바꾸면 이동 벡터에도 대칭이 적용돼요.',
  );
}

ElemProblem _sameEndpoint(Random r, int i) {
  final x = rnd(r, -7, 7), y = rnd(r, -7, 7);
  final a = _nz(r, 7), b = _nz(r, 7);
  final at = pt(x, y), shift = pt(a, b);
  final (tx, ty) = i.isEven ? (y + b, x + a) : (x + a, -y - b);
  final (mx, my) = i.isEven ? (x, -y) : (y, x);
  final first = i.isEven ? '직선 y = x' : 'x축';
  final second = i.isEven ? 'x축' : '직선 y = x';
  final result = pt(tx - mx, ty - my);
  return _pointChoice(
    r,
    '점 P$at를 $shift만큼 평행이동한 뒤 $first에 대하여 대칭이동한다. '
    'P를 먼저 $second에 대하여 대칭이동하고 평행이동해 같은 점에 도착하려면, 두 번째 방법의 이동 벡터는?',
    (tx - mx, ty - my),
    [(a, b), (b, a), (tx + mx, ty + my), (tx, ty)],
    '첫 방법의 도착점은 ${pt(tx, ty)}, 두 번째 방법의 중간점은 ${pt(mx, my)}예요. '
    '대칭 기준이 다르므로 이동 벡터의 두 성분만 바꾸면 안 돼요. 도착점에서 중간점을 빼면 $result예요.',
  );
}

ElemAdvancedStep _appendHardMovement(ElemAdvancedStep s, String title, ElemAdvancedGen added) => ElemAdvancedStep(
  level:s.level,title:s.title,summary:s.summary,typeTitles:[...s.typeTitles,title],seconds:s.seconds,guideSource:s.guideSource,
  displayDifficulty:s.displayDifficulty,directTypeReview:s.directTypeReview,
  gen:(r,i)=>i.isEven?s.gen(r,i~/2):added(r,i~/2),
);
// 03-15 제외 뒤에도 Lv 5 기존 유형의 슬롯 0, 2가 같은 문제를 내도록 유지한다.
ElemAdvancedStep _movementLv5Without15(ElemAdvancedStep s) => ElemAdvancedStep(
  level: s.level, title: s.title, summary: s.summary,
  typeTitles: s.typeTitles, seconds: s.seconds, guideSource: s.guideSource,
  displayDifficulty: s.displayDifficulty, directTypeReview: s.directTypeReview,
  gen: (r, i) => s.gen(r, i ~/ 2),
);

// 03-15를 Lv 3 끝에 추가한다. 기존 Lv 3의 사용 슬롯(0, 1, 2, 4, 6, 8, 10)은 그대로 둔다.
ElemAdvancedStep _addMovedMovement15(ElemAdvancedStep s) => ElemAdvancedStep(
  level: s.level, title: s.title, summary: s.summary,
  typeTitles: [...s.typeTitles, h1MovCoach15.problemTitle],
  seconds: s.seconds, guideSource: s.guideSource,
  displayDifficulty: s.displayDifficulty, directTypeReview: s.directTypeReview,
  gen: (r, i) => i == 3 ? h1MovHardGenLv5(r) : s.gen(r, i),
);

final ElemAdvancedLadder h1MovementLadder=ElemAdvancedLadder(
  unitId:h1MovementBaselineLadder.unitId,treeId:h1MovementBaselineLadder.treeId,branches:h1MovementBaselineLadder.branches,
  steps:[
    h1MovementBaselineLadder.steps[0],
    _addMovedMovement15(_appendHardMovement(h1MovementBaselineLadder.steps[1],h1MovCoach14.problemTitle,(r,i)=>h1MovHardGenLv3(r))),
    h1MovementBaselineLadder.steps[2],
    _movementLv5Without15(h1MovementBaselineLadder.steps[3]),
  ],
);