/// 고1 2학기 3단원 「함수」 (고1 과정 grade 10, 2022 개정 공통수학2).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h1-fn.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다, O/X는 판단이 빛나는 곳에만)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h1_fn_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고1-함수-01 함수의 뜻과 그래프 (대응 · 정의역 · 공역 · 치역, 세로선 판정, 일대일함수 · 일대일대응 · 항등함수 · 상수함수, 함수의 개수)
/// - 고1-함수-02 합성함수 (뜻과 계산, 교환법칙 불성립 · 결합법칙 성립, 조건을 만족하는 함수, 반복 합성의 주기)
/// - 고1-함수-03 역함수 (존재 조건 = 일대일대응, f(a) = b ⇔ f⁻¹(b) = a, 역함수 식, (g∘f)⁻¹ = f⁻¹∘g⁻¹, y = x 대칭과 교점의 함정)
/// - 고1-함수-07 유리식 (분모 ≠ 0, 약분 · 통분, 부분분수)
/// - 고1-함수-08 유리함수 ① 기본형 y = k/x (k의 부호 · |k| · 점근선 · 대칭 · 점 하나로 k 구하기)
/// - 고1-함수-09 유리함수 ② 평행이동 y = k/(x − p) + q (q만 → p만 → 함께, 중심 기준 갈래, 정의역 · 치역, 점으로 식 구하기)
/// - 고1-함수-10 유리함수 ③ 일반형 y = (ax + b)/(cx + d)를 표준형으로 (분자 쪼개기, 점근선, 점근선 → 중심 → y절편 순서로 그리기)
/// - 고1-함수-11 유리함수 ④ 정의역 · 치역 · 역함수 · 최대 최소 · 직선과의 위치 관계
/// - 고1-함수-12 무리식 (근호 안 조건, 분모의 근호, √(A²) = |A|, 유리화)
/// - 고1-함수-13 무리함수 ① 기본형 y = ±√(ax) (근호 앞 부호 → 안 부호 → 합치기 → |a|)
/// - 고1-함수-14 무리함수 ② 시작점과 평행이동 y = ±√(a(x − p)) + q (q만 → p만 → 함께, 정의역 · 치역)
/// - 고1-함수-15 무리함수 ③ 일반형 · 역함수 · 직선과의 교점 (+ 1학기 판별식 복습)
///
/// 예전 04~06 소단원은 위 07~15로 쪼개졌고, 저장된 진도는 elem_h1fn_migration.dart 가 새 id로 옮긴다.
///
/// 단계 key 규칙은 집합 · 명제 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['10공수2-04-01'];
const List<String> _codes2 = ['10공수2-04-02'];
const List<String> _codes3 = ['10공수2-04-03'];
const List<String> _codes4 = ['10공수2-04-04'];
const List<String> _codes5 = ['10공수2-04-04'];
const List<String> _codes6 = ['10공수2-04-05'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

// ───────────────────────── 01 함수의 뜻과 그래프 ─────────────────────────

const List<String> _ys = ['a', 'b', 'c', 'd'];

/// X에서 Y로의 대응(O/X): 함수 · 한 원소에 두 개 · 대응받지 않는 원소.
ElemProblem _mapOx(Random r) {
  final n = rnd(r, 3, 4);
  final xs = [for (var k = 1; k <= n; k++) k];
  final imgs = [for (final _ in xs) pick(r, _ys)];
  final v = rnd(r, 0, 3);
  final arrowsList = <String>[];
  late bool truth;
  late String why;
  final xText = setText(xs), yText = '{a, b, c, d}';
  switch (v) {
    case 0:
    case 3:
      if (v == 3) {
        for (var k = 0; k < n; k++) {
          imgs[k] = imgs[0];
        }
      }
      for (var k = 0; k < n; k++) {
        arrowsList.add('${xs[k]} → ${imgs[k]}');
      }
      truth = true;
      why = 'X의 원소 ${fga(xs.join(', '))} 모두 Y의 원소에 하나씩만 대응해요. 여러 x가 같은 y에 대응하거나 Y에 대응받지 않는 원소가 남아도 함수예요.';
    case 1:
      final twice = rnd(r, 0, n - 1);
      final other = _ys.firstWhere((y) => y != imgs[twice]);
      for (var k = 0; k < n; k++) {
        arrowsList.add('${xs[k]} → ${imgs[k]}');
        if (k == twice) arrowsList.add('${xs[k]} → $other');
      }
      truth = false;
      why = 'X의 원소 ${fga(xs[twice])} ${imgs[twice]}, $other 두 개에 대응해요. x 하나에 y가 둘이면 함수가 아니에요.';
    default:
      final miss = rnd(r, 0, n - 1);
      for (var k = 0; k < n; k++) {
        if (k != miss) arrowsList.add('${xs[k]} → ${imgs[k]}');
      }
      truth = false;
      why = 'X의 원소 ${fga(xs[miss])} Y의 어떤 원소에도 대응하지 않아요. X의 모든 원소가 빠짐없이 대응해야 함수예요.';
  }
  return h1Ox('X = $xText에서 Y = $yText로의 대응 「${arrowsList.join(', ')}」는 X에서 Y로의 함수이다.', truth, why);
}

const List<_Fact> _t1Facts = [
  ('함수 f: X → Y의 치역은 공역 Y의 부분집합이다.', true, '치역은 실제로 대응된 y값만 모은 집합이라 늘 공역 안에 들어 있어요.'),
  ('함수의 치역과 공역은 항상 같다.', false, 'X = {1, 2}에서 Y = {1, 2, 3}으로의 f(x) = x는 치역이 {1, 2}라 공역과 달라요.'),
  ('일대일대응은 일대일함수이다.', true, '일대일대응은 일대일함수이면서 치역과 공역이 같은 함수예요.'),
  ('일대일함수는 항상 일대일대응이다.', false, 'X = {1, 2}에서 Y = {1, 2, 3}으로의 f(x) = x는 일대일함수지만 3에 대응하는 x가 없어 일대일대응이 아니에요.'),
  ('항등함수는 일대일대응이다.', true, 'I(x) = x는 서로 다른 x를 서로 다른 y로 보내고 치역이 X 전체예요.'),
  ('정의역의 원소가 두 개 이상이면 상수함수는 일대일함수가 아니다.', true, '상수함수는 서로 다른 x를 모두 같은 y로 보내니 일대일함수가 아니에요.'),
  ('정의역의 원소 중 대응하지 않는 것이 있어도 함수가 될 수 있다.', false, '함수는 정의역의 모든 원소가 빠짐없이 하나씩 대응해야 해요.'),
  ('공역의 원소 중 대응받지 않는 것이 있어도 함수가 될 수 있다.', true, '공역에는 남는 원소가 있어도 돼요. 그래서 치역 ⊂ 공역이에요.'),
  ('그래프와 y축에 평행한 직선이 두 점 이상에서 만나는 곳이 있으면 함수의 그래프가 아니다.', true, '세로선이 두 점에서 만나면 x 하나에 y값이 두 개라는 뜻이에요.'),
  ('그래프와 x축에 평행한 직선이 두 점에서 만나는 곳이 있으면 함수의 그래프가 아니다.', false, 'y = x²은 직선 y = 1과 두 점에서 만나지만 함수예요. 가로선은 일대일함수인지 볼 때 써요.'),
  ('실수 전체의 집합에서 정의된 함수 f(x) = x²은 일대일함수이다.', false, 'f(−1) = f(1) = 1이라서 일대일함수가 아니에요.'),
  ('실수 전체의 집합에서 정의된 함수 f(x) = 2x + 1은 일대일대응이다.', true, '기울기가 0이 아닌 일차함수는 서로 다른 x에 서로 다른 y가 대응하고 치역이 실수 전체예요.'),
];

/// 그래프가 함수의 그래프인지(O/X, 그림).
ElemProblem _graphOx(Random r) {
  final v = rnd(r, 0, 5);
  final p = rnd(r, -2, 2), q = rnd(r, -2, 2);
  late ElemPlaneFigure fig;
  late bool truth;
  late String why;
  switch (v) {
    case 0:
      final a = pick<int>(r, const [1, -1]);
      fig = ElemPlaneFigure(range: 6, parabolas: [ElemParabola(a.toDouble(), p.toDouble(), q.toDouble())]);
      truth = true;
      why = '어느 세로선을 그어도 그래프와 한 점에서만 만나요. 가로선과 두 점에서 만나는 것은 상관없어요.';
    case 1:
      fig = ElemPlaneFigure(range: 6, curves: [ElemPlaneCurve.sideways(pick<double>(r, const [1, 0.5]), p.toDouble(), q.toDouble())]);
      truth = false;
      why = '꼭짓점보다 오른쪽에 세로선을 그으면 그래프와 두 점에서 만나요. x 하나에 y값이 둘이라 함수가 아니에요.';
    case 2:
      fig = ElemPlaneFigure(range: 6, verticals: [p == 0 ? 2.0 : p.toDouble()]);
      truth = false;
      why = 'y축에 평행한 직선은 x 하나에 y값이 무수히 많이 대응해요. 그래서 함수의 그래프가 아니에요.';
    case 3:
      fig = ElemPlaneFigure(range: 6, curves: [ElemPlaneCurve.rational(pick<double>(r, const [2, 3, -2, -3]), p.toDouble(), q.toDouble())]);
      truth = true;
      why = '두 갈래로 나뉘어 있어도 어느 세로선과도 많아야 한 점에서 만나요. 점근선 위의 x에서는 정의되지 않을 뿐이에요.';
    case 4:
      fig = ElemPlaneFigure(range: 6, curves: [ElemPlaneCurve.root(pick<double>(r, const [1, -1, 2]), p.toDouble(), q.toDouble(), sign: pick<int>(r, const [1, -1]))]);
      truth = true;
      why = '시작점에서 한쪽으로만 뻗는 곡선이라 세로선과 많아야 한 점에서 만나요.';
    default:
      final k = pick<double>(r, const [1, 2]);
      fig = ElemPlaneFigure(range: 6, curves: [
        ElemPlaneCurve.root(k, p.toDouble(), q.toDouble()),
        ElemPlaneCurve.root(k, p.toDouble(), q.toDouble(), sign: -1),
      ]);
      truth = false;
      why = '위아래 두 곡선이 시작점에서 이어진 모양이라 그 오른쪽 세로선과 두 점에서 만나요. 그래서 함수의 그래프가 아니에요.';
  }
  return h1Ox('그림과 같은 그래프는 x의 값 하나에 y의 값이 하나씩 대응하는 함수의 그래프이다.', truth, why, figure: fig);
}

/// 함수 식 글과 값 계산.
typedef _Fn = (String, int Function(int));

_Fn _smallFn(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final c = rnd(r, -3, 3);
      return (quad(0, c), (x) => x * x + c);
    case 1:
      final c = rnd(r, -3, 3);
      return ('|x|${tail(c)}', (x) => x.abs() + c);
    default:
      final a = nz(r, -3, 3), b = rnd(r, -4, 4);
      return (lin(a, b), (x) => a * x + b);
  }
}

ElemProblem _rangeChoice(Random r) {
  final xs = pickDistinct(r, 4, -3, 3);
  final (e, f) = _smallFn(r);
  final range = {for (final x in xs) f(x)};
  final sorted = range.toList()..sort();
  final wrong = <String>[
    setText(xs),
    setText({...range, f(xs.last + 1)}),
    if (sorted.length >= 2) setText(sorted.sublist(0, sorted.length - 1)),
    setText({for (final v in range) v + 1}),
    setText({for (final v in range) -v}),
    setText({for (final v in range) v - 1}),
    setText({for (final x in xs) x + 1}),
    setText({...range, f(xs.first - 1)}),
    setText({for (final v in range) v + 2}),
    setText({for (final v in range) 2 * v + 1}),
    setText({...range, sorted.last + 1}),
  ];
  return h1Choice(r, '정의역이 X = ${setText(xs)}인 함수 f(x) = $e의 치역은?', setText(range), wrong,
      '${fyo([for (final x in xs) 'f(${numText(x)}) = ${numText(f(x))}'].join(', '))}. 같은 값은 한 번만 모으니 치역은 ${fyo(setText(range))}.');
}

ElemProblem _bijChoice(Random r) {
  final p = rnd(r, -3, 3), q = rnd(r, -3, 3);
  String pw(int c, String e) => c == 0 ? 'x$e' : '(${xm(c)})$e';
  String sq(int shift, int add) => '${pw(p - shift, '²')}${tail(q + add)}';
  final dom = 'X = {x | x ≥ ${numText(p)}}', cod = 'Y = {y | y ≥ ${numText(q)}}';
  final good = [sq(0, 0), lin(1, q - p), lin(2, q - 2 * p), lin(3, q - 3 * p), '${pw(p, '³')}${tail(q)}'];
  if (r.nextBool()) {
    return h1Choice(r, '$dom에서 $cod로의 다음 함수 중 일대일대응인 것은?', 'f(x) = ${sq(0, 0)}', [
      'f(x) = ${sq(0, 1)}',
      'f(x) = ${sq(-1, 0)}',
      'f(x) = −${pw(p, '²')}${tail(q)}',
      'f(x) = ${lin(1, q - p + 1)}',
      'f(x) = ${lin(2, q - 2 * p + 2)}',
    ], 'x ≥ ${fen(numText(p))} 축 x = ${numText(p)}의 오른쪽이라 f(x) = ${fen(sq(0, 0))} 증가하고 f(${numText(p)}) = ${fira(numText(q))} 치역이 Y 전체예요. '
        '다른 함수는 x = ${numText(p)}일 때의 값이 ${fen(numText(q))} 아니어서 치역이 Y보다 작거나, Y 밖의 값을 가져요.');
  }
  final bad = 'f(x) = ${sq(0, 1)}';
  return h1Choice(r, '$dom에서 $cod로의 다음 함수 중 일대일대응이 아닌 것은?', bad, [for (final g in good) 'f(x) = $g'],
      'f(x) = ${fen(sq(0, 1))} x = ${numText(p)}일 때 최솟값 ${fira(numText(q + 1))} y = ${fen(numText(q))} 대응하는 x가 없어요. 치역이 Y보다 작아 일대일대응이 아니에요. '
      '나머지는 모두 f(${numText(p)}) = ${fgo(numText(q))} 증가해서 치역이 Y 전체예요.');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _mapOx(r),
      1 => _fact(r, _t1Facts),
      2 => _graphOx(r),
      3 => _rangeChoice(r),
      _ => _bijChoice(r),
    };

ElemProblem _t1Count(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -3, 3), b = rnd(r, -5, 5), c = rnd(r, -2, 3), d = rnd(r, -6, 6);
      final m = rnd(r, c, c + 4), n = rnd(r, c - 4, c - 1);
      final fm = a * m + b, fn = n * n + d;
      return signedQ(r, '함수 f(x) = cases{${lin(a, b)} | x ≥ ${numText(c)} ; ${quad(0, d)} | x < ${numText(c)}}에 대하여 f(${numText(m)}) + f(${numText(n)})의 값은?',
          fm + fn,
          '${numText(m)} ≥ ${fraseo(numText(c))} f(${numText(m)}) = ${numText(fm)}, ${numText(n)} < ${fraseo(numText(c))} f(${numText(n)}) = ${numText(fn)}. 합은 ${fyo(numText(fm + fn))}. x의 값이 어느 구간에 있는지 먼저 봐요.');
    case 1:
      final n = rnd(r, 2, 3);
      final b = rnd(r, -4, 4), c = rnd(r, -3, 6);
      final xs = [for (var x = -n; x <= n; x++) x];
      final vals = {for (final x in xs) x * x + b * x + c};
      final ask = r.nextBool();
      final sum = vals.fold<int>(0, (s, v) => s + v);
      if (ask && sum >= 0) {
        return numQ('정의역이 X = ${setText(xs)}인 함수 f(x) = ${quad(b, c)}의 치역의 모든 원소의 합은?', sum,
            '함숫값을 모두 구하면 ${[for (final x in xs) numText(x * x + b * x + c)].join(', ')}이고 같은 값은 한 번만 세요. 치역은 ${fraseo(setText(vals))} 합은 ${fyo(numText(sum))}.');
      }
      return numQ('정의역이 X = ${setText(xs)}인 함수 f(x) = ${quad(b, c)}의 치역의 원소의 개수는?', vals.length,
          '함숫값을 모두 구하면 ${fyo([for (final x in xs) numText(x * x + b * x + c)].join(', '))}. 같은 값은 한 번만 세니 치역 ${fen(setText(vals))} 원소가 ${vals.length}개예요.');
    case 2:
      final m = rnd(r, 2, 4), n = rnd(r, m, 5);
      final xText = setText([for (var k = 1; k <= m; k++) k]);
      final yText = setText([for (var k = 1; k <= n; k++) k]);
      switch (rnd(r, 0, 5)) {
        case 0:
          return numQ('X = $xText에서 Y = $yText로의 함수의 개수는?', powInt(n, m),
              'X의 원소 $m개가 각각 Y의 원소 $n개 중 하나를 골라요. ${feul(n)} $m번 곱하면 ${fyo(powInt(n, m))}.');
        case 1:
          return numQ('X = $xText에서 Y = $yText로의 일대일함수의 개수는?', perm(n, m),
              '서로 다른 x가 서로 다른 y를 골라야 해요. ${[for (var k = 0; k < m; k++) n - k].join(' × ')} = ${fyo(perm(n, m))}.');
        case 2:
          return numQ('X = ${setText([for (var k = 1; k <= n; k++) k])}에서 X로의 일대일대응의 개수는?', factorial(n),
              '원소 $n개를 남김없이 한 번씩 짝지어요. ${[for (var k = n; k >= 1; k--) k].join(' × ')} = ${fyo(factorial(n))}.');
        case 3:
          return numQ('X = $xText에서 Y = $yText로의 상수함수의 개수는?', n,
              '모든 x가 같은 y로 가니 그 y를 Y에서 하나 고르면 돼요. 그래서 $n개예요.');
        case 4:
          final k = rnd(r, 1, n);
          return numQ('X = $xText에서 Y = $yText로의 함수 f 중 f(1) = $k인 함수의 개수는?', powInt(n, m - 1),
              'f(1)은 정해졌고 나머지 ${m - 1}개의 x가 각각 $n가지씩 골라요. 그래서 ${fyo(powInt(n, m - 1))}.');
        default:
          return numQ('X = $xText에서 Y = $yText로의 함수 f 중 f(1) ≠ f(2)인 함수의 개수는?', powInt(n, m) - powInt(n, m - 1),
              '전체 ${powInt(n, m)}개에서 f(1) = f(2)인 ${powInt(n, m - 1)}개를 빼요. 답은 ${fyo(powInt(n, m) - powInt(n, m - 1))}.');
      }
    default:
      final n = rnd(r, 3, 6);
      final a = rnd(r, 1, n), b = rnd(r, 1, n), c = rnd(r, 1, n), d = rnd(r, 1, n);
      final xText = setText([for (var k = 1; k <= n; k++) k]);
      return numQ('X = $xText에서 X로의 두 함수 f, g에 대하여 f는 항등함수, g는 상수함수이고 f($a) = g($b)일 때, f($c) + g($d)의 값은?', c + a,
          '항등함수라 f($a) = $a, f($c) = ${fyo(c)}. g는 상수함수라 모든 값이 g($b) = f($a) = ${fyo(a)}. 그래서 $c + $a = ${fyo(c + a)}.');
  }
}

ElemProblem _t1Corr(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -3, 3), b = rnd(r, -6, 6), m = rnd(r, -3, 2), n = m + rnd(r, 1, 4);
      final fm = a * m + b, fn = a * n + b;
      final s = min(fm, fn), t = max(fm, fn);
      return signedQ(r, 'X = {x | ${numText(m)} ≤ x ≤ ${numText(n)}}에서 Y = {y | ${numText(s)} ≤ y ≤ ${numText(t)}}로의 함수 f(x) = ax + b가 일대일대응이고 a ${a > 0 ? '>' : '<'} 0일 때, 상수 a, b에 대하여 a + b의 값은?',
          a + b,
          '일차함수가 일대일대응이면 끝점끼리 짝지어져요. a ${a > 0 ? '> 0이라 증가하니 f(${numText(m)}) = ${numText(s)}, f(${numText(n)}) = ${fyo(numText(t))}' : '< 0이라 감소하니 f(${numText(m)}) = ${numText(t)}, f(${numText(n)}) = ${fyo(numText(s))}'}. '
              '두 식을 풀면 a = ${numText(a)}, b = ${fraseo(numText(b))} a + b = ${fyo(numText(a + b))}.');
    case 1:
      final m = rnd(r, 1, 6), n = rnd(r, 1, 6), c = rnd(r, -5, 5);
      return numQ('함수 f(x) = cases{(a + $m)x${tail(c)} | x ≥ 0 ; ($n − a)x${tail(c)} | x < 0}가 실수 전체의 집합에서 일대일대응이 되도록 하는 정수 a의 개수는?',
          m + n - 1,
          'x = 0에서 두 식의 값이 모두 ${fen(numText(c))}니 이어져 있어요. 그래서 두 기울기의 부호가 같으면(0은 안 돼요) 일대일대응이에요. '
              '둘 다 양수: a > −$m 그리고 a < $n, 둘 다 음수: a < −$m 그리고 a > ${fen(n)} 불가능해요. 정수 a는 ${numText(1 - m)}부터 ${n - 1}까지 ${m + n - 1}개예요.');
    case 2:
      final p = rnd(r, 0, 3), k = p + rnd(r, 2, 5);
      final c = k - k * k + 2 * p * k;
      return numQ('X = {x | x ≥ k}에서 Y = {y | y ≥ k}로의 함수 f(x) = ${fga(quad(-2 * p, c))} 일대일대응이 되도록 하는 상수 k의 값은? (단, k ≥ $p)', k,
          'f(x) = (${xm(p)})²${tail(c - p * p)}의 축은 x = ${fyo(p)}. k ≥ ${fraseo(p)} X에서 f는 증가해요. 일대일대응이려면 f(k) = k, 곧 ${quad(-2 * p - 1, c, 'k')} = 0이에요. '
              '근은 k = $k 또는 k = ${numText(2 * p + 1 - k)}이고 k ≥ $p인 것은 ${fyo(k)}.');
    default:
      final p = rnd(r, -4, 4), c = rnd(r, -5, 5);
      return signedQ(r, '정의역이 {x | x ≥ k}인 함수 f(x) = ${fga(quad(-2 * p, c))} 일대일함수가 되도록 하는 실수 k의 최솟값은?', p,
          '이차함수는 축 ${feul('x = ${numText(p)}')} 기준으로 양쪽 y값이 같아요. 축의 한쪽에만 있으면 일대일이니 k ≥ ${numText(p)}, 최솟값은 ${fyo(numText(p))}.');
  }
}

final ElemTree _h1Fn1 = manuscriptTree(
  id: '고1-함수-01',
  title: '함수의 뜻과 그래프',
  codes: _codes1,
  summary: 'X의 원소 하나하나에 Y의 원소가 하나씩만 대응하면 함수예요. 정의역 · 공역 · 치역을 구별하고, 세로선과 두 점에서 만나면 함수의 그래프가 아니에요. '
      '서로 다른 x에 서로 다른 y가 대응하면 일대일함수, 여기에 치역 = 공역까지 되면 일대일대응이에요.',
  stages: [
    stage('고1-함수-01', 'check', _check, '개념 이해', 25, 'H1-FN-01-K', _t1Check),
    stage('고1-함수-01', 'compute', _c, '함숫값 · 치역 · 함수의 개수', 30, 'H1-FN-01-C', _t1Count),
    stage('고1-함수-01', 'compute2', _c, '일대일함수 · 일대일대응 조건', 40, 'H1-FN-01-D', _t1Corr),
  ],
);

// ───────────────────────── 02 합성함수 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('두 함수 f, g에 대하여 f∘g와 g∘f는 항상 같다.', false, 'f(x) = x + 1, g(x) = 2x이면 (f∘g)(x) = 2x + 1, (g∘f)(x) = 2x + 2로 달라요. 합성함수는 교환법칙이 성립하지 않아요.'),
  ('세 함수 f, g, h에 대하여 (f∘g)∘h = f∘(g∘h)이다.', true, '어느 쪽이든 x에 h, g, f를 차례로 적용한 f(g(h(x)))라서 같아요. 결합법칙은 성립해요.'),
  ('(f∘g)(x)를 계산할 때는 g(x)를 먼저 구한 뒤 그 값을 f에 넣는다.', true, '(f∘g)(x) = f(g(x))라서 안쪽의 g가 먼저예요. 오른쪽 함수부터 적용해요.'),
  ('항등함수 I에 대하여 f∘I = I∘f = f이다.', true, 'I는 아무것도 바꾸지 않으니 앞뒤 어디에 합성해도 f 그대로예요.'),
  ('합성함수 g∘f가 정의되려면 f의 치역이 g의 정의역에 포함되어야 한다.', true, 'f(x)의 값이 g에 들어가야 하니 f가 내놓는 y값이 모두 g의 정의역 안에 있어야 해요.'),
  ('f∘f = f이면 f는 항등함수이다.', false, '상수함수 f(x) = 3도 f(f(x)) = f(3) = 3 = f(x)예요. 항등함수가 아니어도 돼요.'),
  ('f∘g = f∘h이면 항상 g = h이다.', false, 'f(x) = 1(상수함수)이면 g, h가 달라도 f∘g = f∘h = 1이에요.'),
  ('(f∘g)(x) = f(x) × g(x)이다.', false, '합성은 곱이 아니에요. f(x) = x + 1, g(x) = x이면 (f∘g)(x) = x + 1이지만 f(x) × g(x) = x² + x예요.'),
];

ElemProblem _commuteOx(Random r) {
  final want = r.nextBool();
  for (var guard = 0; guard < 200; guard++) {
    final a = nz(r, -3, 3), b = nz(r, -5, 5), c = nz(r, -3, 3), d = nz(r, -5, 5);
    if (a == c && b == d) continue;
    final truth = a * d + b == c * b + d;
    if (truth != want && guard < 199) continue;
    return h1Ox('두 함수 f(x) = ${lin(a, b)}, g(x) = ${lin(c, d)}에 대하여 f∘g = g∘f이다.', truth,
        '(f∘g)(x) = ${lin(a * c, a * d + b)}, (g∘f)(x) = ${fyo(lin(a * c, c * b + d))}. 상수항 ${fwa(numText(a * d + b))} ${fga(numText(c * b + d))} ${truth ? '같아서 성립해요.' : '달라서 성립하지 않아요.'}');
  }
  throw StateError('unreachable');
}

ElemProblem _squareOx(Random r) {
  final k = nz(r, -6, 6);
  final which = r.nextBool();
  final shownF = r.nextBool();
  // (f∘g)(x) = (x + k)², (g∘f)(x) = x² + k  (f(x) = x², g(x) = x + k)
  final fg = '(${xm(-k)})²', gf = 'x²${tail(k)}';
  final name = which ? 'f∘g' : 'g∘f';
  final real = which ? fg : gf;
  final shown = shownF ? real : (which ? gf : fg);
  return h1Ox('두 함수 f(x) = x², g(x) = ${lin(1, k)}에 대하여 ($name)(x) = $shown이다.', shown == real,
      '(f∘g)(x) = f(g(x)) = $fg, (g∘f)(x) = g(f(x)) = ${fyo(gf)}. 안쪽 함수를 먼저 계산해요.');
}

ElemProblem _valueOx(Random r) {
  final a = nz(r, -3, 3), b = rnd(r, -4, 4), c = rnd(r, -3, 3), k = rnd(r, -3, 3);
  final g = k * k + c, v = a * g + b;
  final shown = r.nextBool() ? v : (a * k + b) * (a * k + b) + c; // g∘f로 잘못 계산
  final truth = shown == v;
  return h1Ox('두 함수 f(x) = ${lin(a, b)}, g(x) = ${quad(0, c)}에 대하여 (f∘g)(${numText(k)}) = ${numText(shown)}이다.', truth,
      '${feul('g(${numText(k)}) = ${numText(g)}')} 먼저 구하고 f에 넣으면 (f∘g)(${numText(k)}) = f(${numText(g)}) = ${fyo(numText(v))}.${truth ? '' : ' (g∘f)(${numText(k)})와 헷갈리지 않게 안쪽의 g부터 계산해요.'}');
}

ElemProblem _compExprChoice(Random r) {
  final a = nz(r, -3, 3), b = nz(r, -5, 5), c = nz(r, -3, 3), d = nz(r, -5, 5);
  final ans = lin(a * c, a * d + b);
  return h1Choice(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${lin(c, d)}에 대하여 (f∘g)(x)는?', ans, [
    lin(a * c, c * b + d),
    lin(a * c, a * d),
    lin(a + c, b + d),
    lin(a * c, b * d),
    lin(a * c, a * d - b),
    lin(a * c, b + d),
    lin(a * c, a * d + b + 1),
    lin(a * c, a * d + b - 1),
    lin(-a * c, a * d + b),
    lin(a * c + 1, a * d + b),
  ], '(f∘g)(x) = f(g(x)) = ${coefOf(a, '(${lin(c, d)})')}${tail(b)} = ${fyo(ans)}. g(x)를 통째로 f의 x 자리에 넣어요.');
}

ElemProblem _sqChoice(Random r) {
  final k = nz(r, -6, 6);
  final gf = r.nextBool();
  final full = quad(2 * k, k * k), plain = quad(0, k);
  final wrong = [quad(0, k * k), quad(k, k * k), quad(2 * k, k), quad(0, 2 * k), quad(-2 * k, k * k)];
  if (gf) {
    return h1Choice(r, '두 함수 f(x) = ${lin(1, k)}, g(x) = x²에 대하여 (g∘f)(x)는?', full, [plain, ...wrong],
        '(g∘f)(x) = g(f(x)) = (${lin(1, k)})² = ${fyo(full)}. x² 뒤에 그냥 ${feul(numText(k))} 붙이는 것은 (f∘g)(x)예요.');
  }
  return h1Choice(r, '두 함수 f(x) = ${lin(1, k)}, g(x) = x²에 대하여 (f∘g)(x)는?', plain, [full, ...wrong],
      '(f∘g)(x) = f(g(x)) = f(x²) = ${fyo(plain)}. 먼저 제곱하고 그다음에 ${numText(k)}만큼 더하는 거예요.');
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => r.nextBool() ? _commuteOx(r) : _squareOx(r),
      1 => _fact(r, _t2Facts),
      2 => _valueOx(r),
      3 => _compExprChoice(r),
      _ => _sqChoice(r),
    };

/// 1부터 n까지의 함수 표(대응 목록) 글.
String _table(String f, List<int> img) => [for (var k = 0; k < img.length; k++) '$f(${k + 1}) = ${img[k]}'].join(', ');

ElemProblem _t2Value(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -3, 3), b = rnd(r, -5, 5), c = rnd(r, -4, 4), k = rnd(r, -3, 3);
      if (r.nextBool()) {
        final g = k * k + c, v = a * g + b;
        return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${quad(0, c)}에 대하여 (f∘g)(${numText(k)})의 값은?', v,
            'g(${numText(k)}) = ${numText(g)}이고 f(${numText(g)}) = ${fyo(numText(v))}. 안쪽 g부터 계산해요.');
      }
      final f = a * k + b, v = f * f + c;
      return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${quad(0, c)}에 대하여 (g∘f)(${numText(k)})의 값은?', v,
          'f(${numText(k)}) = ${numText(f)}이고 g(${numText(f)}) = ${fyo(numText(v))}. 안쪽 f부터 계산해요.');
    case 1:
      final c = rnd(r, -1, 3), a1 = nz(r, -3, 3), b1 = rnd(r, -5, 5), a2 = nz(r, -3, 3), b2 = rnd(r, -5, 5);
      int f(int x) => x >= c ? a1 * x + b1 : a2 * x + b2;
      final k = rnd(r, c - 3, c + 3);
      final v1 = f(k), v2 = f(v1);
      return signedQ(r, '함수 f(x) = cases{${lin(a1, b1)} | x ≥ ${numText(c)} ; ${lin(a2, b2)} | x < ${numText(c)}}에 대하여 (f∘f)(${numText(k)})의 값은?', v2,
          'f(${numText(k)})는 ${numText(k)} ${k >= c ? '≥' : '<'} ${numText(c)}이니 ${fyo(numText(v1))}. 다음 f(${numText(v1)})는 ${numText(v1)} ${v1 >= c ? '≥' : '<'} ${numText(c)}이니 ${fyo(numText(v2))}. '
              '안쪽 값이 어느 구간에 있는지 매번 다시 봐요.');
    case 2:
      final n = 4;
      final f = [for (var k = 0; k < n; k++) rnd(r, 1, n)];
      final g = [for (var k = 0; k < n; k++) rnd(r, 1, n)];
      final a = rnd(r, 1, n), b = rnd(r, 1, n);
      final fg = f[g[a - 1] - 1], gf = g[f[b - 1] - 1];
      return numQ('X = {1, 2, 3, 4}에서 X로의 두 함수 f, g가 ${_table('f', f)}, ${_table('g', g)}일 때, (f∘g)($a) + (g∘f)($b)의 값은?', fg + gf,
          '(f∘g)($a) = f(g($a)) = f(${g[a - 1]}) = $fg, (g∘f)($b) = g(f($b)) = g(${f[b - 1]}) = ${fyo(gf)}. 합은 ${fyo(fg + gf)}.');
    default:
      while (true) {
        final a = pick<int>(r, const [2, 3, -1, -2, 4]), c = pick<int>(r, const [2, 3, -1, -2, 5]), k = nz(r, -6, 6);
        if (a == c) continue;
        final num = k * (a - 1);
        if (num % (c - 1) != 0) continue;
        final b = num ~/ (c - 1);
        if (b == 0) continue;
        return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${lin(c, 0)} + k에 대하여 f∘g = g∘f가 성립하도록 하는 상수 k의 값은?', k,
            '(f∘g)(x) = f(${lin(c, 0)} + k)의 상수항은 ${coefOf(a, 'k')}${tail(b)}, (g∘f)(x) = g(${lin(a, b)})의 상수항은 ${numText(c * b)} + k예요. '
                '두 상수항이 같아야 하니 ${coefOf(a - 1, 'k')} = ${numText(c * b - b)}에서 k = ${fyo(numText(k))}.');
      }
  }
}

ElemProblem _t2Expr(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = rnd(r, 2, 4), b = nz(r, -5, 5), k = rnd(r, -3, 4);
      return signedQ(r, '일차함수 f(x) = ax + b (a > 0)에 대하여 (f∘f)(x) = ${lin(a * a, a * b + b)}일 때, f(${numText(k)})의 값은?', a * k + b,
          '(f∘f)(x) = a(ax + b) + b = a²x + ab + b예요. a² = ${a * a}, a > 0이니 a = $a이고 ${a}b + b = ${numText(a * b + b)}에서 b = ${fyo(numText(b))}. '
              'f(${numText(k)}) = ${fyo(numText(a * k + b))}.');
    case 1:
      final a = nz(r, -3, 3), b = rnd(r, -4, 4), c = nz(r, -3, 3), d = rnd(r, -5, 5), k = rnd(r, -3, 4);
      if (a == 1 && b == 0) return _t2Expr(r, i);
      return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x)에 대하여 (g∘f)(x) = ${lin(c * a, c * b + d)}일 때, g(${numText(k)})의 값은? (단, g(x)는 일차함수이다.)', c * k + d,
          'g(x) = px + q로 놓으면 (g∘f)(x) = p(${lin(a, b)}) + q = ${lin(c * a, c * b + d)}에서 p = ${numText(c)}, q = ${fyo(numText(d))}. g(${numText(k)}) = ${fyo(numText(c * k + d))}.\n'
              '다른 풀이: f(x) = ${fga(numText(k))} 되는 x를 찾아 넣어도 돼요.');
    case 2:
      final a = nz(r, -3, 3), b = rnd(r, -5, 5), c = nz(r, -3, 3), d = rnd(r, -4, 4), k = rnd(r, -3, 4);
      if (a == 1 && b == 0) return _t2Expr(r, i);
      return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${lin(a * c, a * d + b)}에 대하여 f∘h = g를 만족시키는 일차함수 h(x)가 있을 때, h(${numText(k)})의 값은?', c * k + d,
          'f(h(x)) = ${coefOf(a, 'h(x)')}${tail(b)} = ${lin(a * c, a * d + b)}이니 h(x) = ${fyo(lin(c, d))}. h(${numText(k)}) = ${fyo(numText(c * k + d))}.');
    default:
      final n = rnd(r, 4, 5);
      // 길이 L의 순환 + 고정점
      final l = rnd(r, 2, n - 1);
      final perm0 = [for (var k = 1; k <= n; k++) k]..shuffle(r);
      final img = List<int>.filled(n, 0);
      for (var k = 0; k < l; k++) {
        img[perm0[k] - 1] = perm0[(k + 1) % l];
      }
      for (var k = l; k < n; k++) {
        img[perm0[k] - 1] = perm0[k];
      }
      final m1 = rnd(r, 20, 99), m2 = m1 + 1, s = perm0[0], t = rnd(r, 1, n);
      int iter(int x, int m) {
        var v = x;
        for (var j = 0; j < m; j++) {
          v = img[v - 1];
        }
        return v;
      }

      final v1 = iter(s, m1), v2 = iter(t, m2);
      return numQ('X = ${setText([for (var k = 1; k <= n; k++) k])}에서 X로의 함수 f가 ${_table('f', img)}이다. f¹ = f, fⁿ⁺¹ = f∘fⁿ (n은 자연수)으로 정의할 때, f${sup(m1)}($s) + f${sup(m2)}($t)의 값은?',
          v1 + v2,
          '$s에서 시작하면 ${fro([for (var j = 0; j <= l; j++) iter(s, j)].join(' → '))} $l번마다 제자리로 돌아와요(주기 $l). '
              '$m1 = $l × ${m1 ~/ l} + ${fira(m1 % l)} f${sup(m1)}($s) = ${fyo(v1)}. 같은 방법으로 f${sup(m2)}($t) = ${fyo(v2)}. 합은 ${fyo(v1 + v2)}.');
  }
}

final ElemTree _h1Fn2 = manuscriptTree(
  id: '고1-함수-02',
  title: '합성함수',
  codes: _codes2,
  summary: '(g∘f)(x) = g(f(x))는 f를 먼저, 그 결과를 g에 넣는 함수예요. f∘g와 g∘f는 보통 달라 교환법칙은 성립하지 않지만, '
      '결합법칙 (f∘g)∘h = f∘(g∘h)는 성립해요. 같은 함수를 여러 번 합성하면 값이 주기적으로 되풀이되기도 해요.',
  stages: [
    stage('고1-함수-02', 'check', _check, '개념 이해', 25, 'H1-FN-02-K', _t2Check),
    stage('고1-함수-02', 'compute', _c, '합성함수의 값', 30, 'H1-FN-02-C', _t2Value),
    stage('고1-함수-02', 'compute2', _c, '합성함수의 식 · 조건 · 주기', 40, 'H1-FN-02-D', _t2Expr),
  ],
);

// ───────────────────────── 03 역함수 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('함수 f의 역함수가 존재하려면 f가 일대일대응이어야 한다.', true, '거꾸로 갈 때도 y 하나에 x가 하나씩만 정해져야 하니 일대일이면서 치역 = 공역이어야 해요.'),
  ('일대일함수는 항상 역함수를 갖는다.', false, 'X = {1, 2}에서 Y = {1, 2, 3}으로의 f(x) = x는 일대일함수지만 Y의 3으로 돌아갈 x가 없어서 역함수가 없어요(치역 ≠ 공역).'),
  ('역함수가 존재하는 함수 f에 대하여 (f⁻¹)⁻¹ = f이다.', true, '거꾸로의 거꾸로는 원래 방향이에요.'),
  ('역함수가 존재하는 두 함수 f, g에 대하여 (g∘f)⁻¹ = g⁻¹∘f⁻¹이다.', false, '양말을 신고(f) 신발을 신었으면(g), 벗을 때는 신발부터 벗어요. (g∘f)⁻¹ = f⁻¹∘g⁻¹예요.'),
  ('역함수가 존재하는 두 함수 f, g에 대하여 (g∘f)⁻¹ = f⁻¹∘g⁻¹이다.', true, '나중에 적용한 g를 먼저 되돌려야 해요. 그래서 g⁻¹ 다음 f⁻¹, 곧 f⁻¹∘g⁻¹예요.'),
  ('역함수가 존재하는 함수 f에 대하여 f(a) = b이면 f⁻¹(b) = a이다.', true, '역함수는 대응의 화살표를 거꾸로 돌린 것이라 b에서 a로 돌아가요.'),
  ('역함수가 존재하는 함수 f에 대하여 f⁻¹(x) = {1/f(x)}이다.', false, '⁻¹은 역수가 아니라 「거꾸로 대응」이라는 기호예요. f(x) = x + 1이면 f⁻¹(x) = x − 1이지만 {1/f(x)} = {1/x + 1}이에요.'),
  ('함수 y = f(x)의 그래프와 그 역함수 y = f⁻¹(x)의 그래프는 직선 y = x에 대하여 대칭이다.', true, '점 (a, b)가 f 위에 있으면 점 (b, a)가 f⁻¹ 위에 있고, 두 점은 y = x에 대하여 대칭이에요.'),
  ('역함수가 존재하는 함수 f에 대하여 y = f(x)와 y = f⁻¹(x)의 그래프의 교점은 항상 직선 y = x 위에 있다.', false, 'f(x) = −x + 2이면 f⁻¹(x) = −x + 2로 같은 직선이라 점 (0, 2)처럼 y = x 밖의 교점도 있어요. 감소함수에서는 y = x 밖의 교점을 조심해요.'),
];

ElemProblem _decTrapOx(Random r) {
  final c = nz(r, -6, 6);
  if (r.nextBool()) {
    return h1Ox('함수 f(x) = ${lin(-1, c)}에 대하여 y = f(x)와 y = f⁻¹(x)의 그래프의 교점은 모두 직선 y = x 위에 있다.', false,
        '${feul('y = −x${tail(c)}')} x에 대하여 풀면 x = −y${tail(c)}, 곧 f⁻¹(x) = ${fyo(lin(-1, c))}. 두 그래프가 완전히 겹쳐서 점 ${fga(pt(0, c))} 교점이지만 y = x 위에 있지 않아요.');
  }
  final a = pick<int>(r, const [2, 3, 4]), t = nz(r, -4, 4);
  final b = t * (1 - a);
  return h1Ox('함수 f(x) = ${lin(a, b)}에 대하여 y = f(x)와 y = f⁻¹(x)의 그래프의 교점은 직선 y = x 위에 있다.', true,
      '기울기가 양수라 f는 증가함수예요. 증가함수와 그 역함수의 교점은 y = x 위에 있어요. 실제로 ${lin(a, b)} = x에서 x = ${numText(t)}, 교점은 ${fyo(pt(t, t))}.');
}

ElemProblem _invValOx(Random r) {
  final a = nz(r, -3, 3), b = nz(r, -5, 5), m = rnd(r, -4, 4);
  final k = a * m + b;
  final wrong = a * k + b; // f(k)를 계산하는 실수
  final truth = r.nextBool() || wrong == m;
  final shown = truth ? m : wrong;
  return h1Ox('함수 f(x) = ${lin(a, b)}에 대하여 f⁻¹(${numText(k)}) = ${numText(shown)}이다.', truth,
      'f⁻¹(${numText(k)}) = t라 하면 f(t) = ${numText(k)}, 곧 ${lin(a, b, 't')} = ${numText(k)}에서 t = ${fyo(numText(m))}.${truth ? '' : ' f(${numText(k)})를 계산한 값과 헷갈리지 않아요.'}');
}

ElemProblem _fixOx(Random r) {
  final a = pick<int>(r, const [2, 3, 4, 5]), t = nz(r, -5, 5);
  final b = t * (1 - a);
  final truth = r.nextBool();
  final shown = truth ? t : t + pick<int>(r, const [1, -1, 2]);
  return h1Ox('함수 f(x) = ${lin(a, b)}에 대하여 y = f(x)와 y = f⁻¹(x)의 그래프의 교점의 좌표는 ${pt(shown, shown)}이다.', truth,
      'f는 증가함수라 교점은 y = x 위에 있어요. ${lin(a, b)} = x에서 x = ${numText(t)}, 교점은 ${fyo(pt(t, t))}.');
}

/// 일차함수의 역함수 글 (x − b)/a.
String _linInv(int a, int b) {
  if (a == 1) return lin(1, -b);
  if (a == -1) return lin(-1, b);
  final top = xm(b);
  return a > 0 ? '{$top/$a}' : '−{$top/${-a}}';
}

ElemProblem _linInvChoice(Random r) {
  final a = pick<int>(r, const [2, 3, 4, -2, -3]), b = nz(r, -7, 7);
  final ans = _linInv(a, b);
  return h1Choice(r, '함수 f(x) = ${lin(a, b)}의 역함수 f⁻¹(x)는?', ans, [
    _linInv(a, -b),
    lin(a, -b),
    '{x/${a.abs()}}${tail(a > 0 ? -b : b)}',
    lin(a, -a * b),
    a > 0 ? '−{${xm(b)}/$a}' : '{${xm(b)}/${-a}}',
    '{${a.abs()}/${xm(b)}}',
  ], '${feul('y = ${lin(a, b)}')} x에 대하여 풀면 x = ${fyo(_linInv(a, b).replaceAll('x', 'y'))}. x와 y를 바꾸면 f⁻¹(x) = ${fyo(ans)}.');
}

const List<(String, String, List<String>)> _invRules = [
  ('(g∘f)⁻¹', 'f⁻¹∘g⁻¹', ['g⁻¹∘f⁻¹', 'g∘f', 'f∘g', 'g⁻¹∘f', 'f⁻¹∘g']),
  ('(f∘g)⁻¹', 'g⁻¹∘f⁻¹', ['f⁻¹∘g⁻¹', 'f∘g', 'g∘f', 'f⁻¹∘g', 'g⁻¹∘f']),
  ('(f⁻¹∘g)⁻¹', 'g⁻¹∘f', ['f∘g⁻¹', 'f⁻¹∘g', 'g∘f⁻¹', 'g⁻¹∘f⁻¹', 'f∘g']),
  ('(f∘g⁻¹)⁻¹', 'g∘f⁻¹', ['f⁻¹∘g', 'g⁻¹∘f', 'f∘g⁻¹', 'g⁻¹∘f⁻¹', 'g∘f']),
  ('(f∘g∘h)⁻¹', 'h⁻¹∘g⁻¹∘f⁻¹', ['f⁻¹∘g⁻¹∘h⁻¹', 'h∘g∘f', 'g⁻¹∘h⁻¹∘f⁻¹', 'h⁻¹∘f⁻¹∘g⁻¹', 'f∘g∘h']),
  ('(g⁻¹∘f⁻¹)⁻¹', 'f∘g', ['g∘f', 'g⁻¹∘f⁻¹', 'f⁻¹∘g⁻¹', 'g⁻¹∘f', 'f∘g⁻¹']),
];

ElemProblem _invRuleChoice(Random r) {
  final (q, ans, wrong) = pick(r, _invRules);
  return h1Choice(r, '역함수가 존재하는 세 함수 f, g, h에 대하여 다음 중 $q 대신 항상 쓸 수 있는 것은?', ans, wrong,
      '나중에 적용한 함수부터 되돌려야 해요. 합성의 순서를 거꾸로 하고 하나하나에 ⁻¹을 붙이면 $q = ${fyo(ans)}.');
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => r.nextBool() ? _fact(r, _t3Facts) : _decTrapOx(r),
      1 => _invValOx(r),
      2 => _fixOx(r),
      3 => _linInvChoice(r),
      _ => _invRuleChoice(r),
    };

ElemProblem _t3Value(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -4, 4), b = rnd(r, -7, 7), m = rnd(r, -4, 6);
      final k = a * m + b;
      return signedQ(r, '함수 f(x) = ${lin(a, b)}에 대하여 f⁻¹(${numText(k)})의 값은?', m,
          'f⁻¹(${numText(k)}) = t라 하면 f(t) = ${fyo(numText(k))}. ${lin(a, b, 't')} = ${numText(k)}에서 t = ${fyo(numText(m))}. 역함수의 식을 구하지 않아도 돼요.');
    case 1:
      final c = rnd(r, -5, 5), m = rnd(r, 1, 6);
      return numQ('X = {x | x ≥ 0}에서 Y = {y | y ≥ ${numText(c)}}로의 함수 f(x) = ${quad(0, c)}에 대하여 f⁻¹(${numText(m * m + c)})의 값은?', m,
          'f⁻¹(${numText(m * m + c)}) = t (t ≥ 0)라 하면 t²${tail(c)} = ${numText(m * m + c)}, t² = ${m * m}이고 t ≥ 0이니 t = ${fyo(m)}. ${fen('t = −$m')} 정의역 밖이에요.');
    case 2:
      final a = nz(r, -3, 3), b = rnd(r, -4, 4), c = nz(r, -3, 3), d = rnd(r, -5, 5), x0 = rnd(r, -3, 4);
      final k = c * x0 + d, ans = a * x0 + b;
      return signedQ(r, '함수 f에 대하여 f(${lin(a, b)}) = ${fga(lin(c, d))} 성립할 때, f⁻¹(${numText(k)})의 값은? (단, f의 역함수가 존재한다.)', ans,
          '${lin(c, d)} = ${fga(numText(k))} 되는 x는 ${fyo(numText(x0))}. 이때 f(${numText(ans)}) = ${numText(k)}이니 f⁻¹(${numText(k)}) = ${fyo(numText(ans))}.');
    default:
      final a = nz(r, -3, 3), b = rnd(r, -4, 4), c = nz(r, -3, 3), m = rnd(r, -3, 4), k = rnd(r, -3, 3);
      switch (rnd(r, 0, 1)) {
        case 0:
          // (f⁻¹∘g)(k) = m ⇔ g(k) = f(m)
          final d = a * m + b - c * k;
          return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${lin(c, d)}에 대하여 (f⁻¹∘g)(${numText(k)})의 값은?', m,
              'g(${numText(k)}) = ${numText(a * m + b)}이고 f⁻¹(${numText(a * m + b)}) = t라 하면 f(t) = ${numText(a * m + b)}에서 t = ${fyo(numText(m))}.');
        default:
          // (g∘f)⁻¹(v) = f⁻¹(g⁻¹(v)) = m
          final d = rnd(r, -5, 5);
          final v = c * (a * m + b) + d;
          return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = ${lin(c, d)}에 대하여 (g∘f)⁻¹(${numText(v)})의 값은?', m,
              '(g∘f)⁻¹(${numText(v)}) = t라 하면 (g∘f)(t) = ${fyo(numText(v))}. g(f(t)) = ${numText(v)}에서 f(t) = ${numText(a * m + b)}, t = ${fyo(numText(m))}. '
                  '(g∘f)⁻¹ = f⁻¹∘g⁻¹로 g⁻¹부터 풀어도 같아요.');
      }
  }
}

/// 식 da + b 글(d = 0이면 b).
String _ab(int d) => d == 0 ? 'b' : '${coefOf(d, 'a')} + b';

ElemProblem _t3Expr(Random r, int i) {
  switch (i % 4) {
    case 0:
      final a = nz(r, -3, 3), b = rnd(r, -5, 5);
      final ds = pickDistinct(r, 2, -3, 4);
      final d = ds[0], e = ds[1];
      return signedQ(r, '함수 f(x) = ax + b에 대하여 f⁻¹(${numText(a * d + b)}) = ${numText(d)}, f(${numText(e)}) = ${numText(a * e + b)}일 때, 상수 a, b에 대하여 a + b의 값은?',
          a + b,
          'f⁻¹(${numText(a * d + b)}) = ${fen(numText(d))} f(${numText(d)}) = ${fyo(numText(a * d + b))}. 두 식 ${_ab(d)} = ${numText(a * d + b)}, ${_ab(e)} = ${feul(numText(a * e + b))} 풀면 '
              'a = ${numText(a)}, b = ${fraseo(numText(b))} a + b = ${fyo(numText(a + b))}.');
    case 1:
      final m = rnd(r, 1, 4), p = rnd(r, 0, 4);
      final sq = p == 0 ? 'x²' : '(${xm(p)})²';
      final f = m == 1 ? '$sq${tail(p)}' : '{1/$m}$sq${tail(p)}';
      if (r.nextBool()) {
        final u = xm(p), fac = p == 0 ? 'x(${xm(m)})' : '($u)(${xm(p + m)})';
        return numQ('X = {x | x ≥ $p}에서 X로의 함수 f(x) = $f의 역함수를 g라 할 때, 두 함수 y = f(x), y = g(x)의 그래프의 교점의 x좌표의 합은?', 2 * p + m,
            'f는 X에서 증가함수라 교점은 y = x 위에 있어요. f(x) = x에서 $sq = ${m == 1 ? u : (p == 0 ? '${m}x' : '$m($u)')}, $fac = 0이라 x = $p 또는 x = ${fyo(p + m)}. 합은 ${fyo(2 * p + m)}.');
      }
      return numQ('X = {x | x ≥ $p}에서 X로의 함수 f(x) = $f의 역함수를 g라 할 때, 두 함수 y = f(x), y = g(x)의 그래프의 두 교점 사이의 거리의 제곱은?', 2 * m * m,
          '증가함수라 교점은 f(x) = x의 해에서 나와요. x = $p, ${p + m}이라 교점은 ${pt(p, p)}, ${fyo(pt(p + m, p + m))}. 거리의 제곱은 $m² + $m² = ${fyo(2 * m * m)}.');
    case 2:
      const choices = ['0개', '1개', '2개', '3개', '무수히 많다'];
      final c = nz(r, -6, 6);
      if (r.nextBool()) {
        return h1Fixed('함수 f(x) = ${lin(-1, c)}에 대하여 y = f(x)와 y = f⁻¹(x)의 그래프의 교점의 개수는?', '무수히 많다', choices,
            'f⁻¹(x)도 ${fraseo(lin(-1, c))} 두 그래프가 완전히 겹쳐요. 교점은 무수히 많고, 대부분 y = x 위에 있지 않아요. 「교점은 y = x 위」라고 바로 단정하면 안 돼요.');
      }
      final a = pick<int>(r, const [-2, -3, 2, 3]);
      return h1Fixed('함수 f(x) = ${lin(a, c)}에 대하여 y = f(x)와 y = f⁻¹(x)의 그래프의 교점의 개수는?', '1개', choices,
          'f⁻¹(x) = ${fyo(_linInv(a, c))}. 기울기가 ${fwa(numText(a))} ${a > 0 ? '{1/$a}' : '−{1/${-a}}'}로 다른 두 직선이라 딱 한 점에서 만나요. 그 점은 y = x 위의 점이에요.');
    default:
      final ab = pickDistinct(r, 2, -4, 6);
      final s = ab[0], t = ab[1];
      return signedQ(r, '함수 f(x) = ax + b의 그래프와 그 역함수의 그래프가 모두 점 ${feul(pt(s, t))} 지날 때, 상수 a, b에 대하여 a + b의 값은?',
          s + t - 1,
          'f(${numText(s)}) = ${numText(t)}이고, 역함수가 ${feul(pt(s, t))} 지나니 f(${numText(t)}) = ${fyo(numText(s))}. 두 점 ${pt(s, t)}, ${fen(pt(t, s))} y = x에 대하여 대칭이라 기울기가 a = −1이에요. '
              'b = ${numText(s + t)}이니 a + b = ${fyo(numText(s + t - 1))}.');
  }
}

final ElemTree _h1Fn3 = manuscriptTree(
  id: '고1-함수-03',
  title: '역함수',
  codes: _codes3,
  summary: '일대일대응인 함수만 화살표를 거꾸로 돌린 역함수 f⁻¹를 가져요. f(a) = b이면 f⁻¹(b) = a이고 그 역도 성립하므로 역함수의 값은 식을 구하지 않고 f(x) = b를 풀면 돼요. '
      '(g∘f)⁻¹ = f⁻¹∘g⁻¹이고, y = f(x)와 y = f⁻¹(x)의 그래프는 y = x에 대하여 대칭이에요. 감소함수는 y = x 밖에서도 만날 수 있어요.',
  stages: [
    stage('고1-함수-03', 'check', _check, '개념 이해', 25, 'H1-FN-03-K', _t3Check),
    stage('고1-함수-03', 'compute', _c, '역함수의 값', 30, 'H1-FN-03-C', _t3Value),
    stage('고1-함수-03', 'compute2', _c, '역함수의 식 · 교점 · 계수', 40, 'H1-FN-03-D', _t3Expr),
  ],
);

// ───────────────────────── 04 유리식과 유리함수의 기본 ─────────────────────────

/// (x − a)(x − b) 글(한쪽이 0이면 x(x − b)).
String _prod(int a, int b) => a == 0 ? 'x(${xm(b)})' : (b == 0 ? 'x(${xm(a)})' : '(${xm(a)})(${xm(b)})');

/// 정수 분자 / 식 분모의 쌓은 분수(음수는 앞에 −).
String _over(int n, String den) => n < 0 ? '−{${-n}/$den}' : '{$n/$den}';

ElemProblem _sameFnOx(Random r) {
  final a = nz(r, -6, 6);
  final f = '{${quad(0, -a * a)}/${xm(a)}}';
  switch (rnd(r, 0, 2)) {
    case 0:
      return h1Ox('두 함수 f(x) = $f, g(x) = ${lin(1, a)}에 대하여 f와 g는 서로 같은 함수이다.', false,
          '약분하면 식은 같아 보이지만 f는 분모가 0이 되는 ${feul('x = ${numText(a)}')} 정의역에서 빼야 해요. 정의역이 다르니 같은 함수가 아니에요. 약분해도 정의역은 처음 그대로예요.');
    case 1:
      final right = r.nextBool();
      final shown = right ? a : -a;
      return h1Ox('함수 y = $f의 정의역은 {x | x ≠ ${numText(shown)}인 실수}이다.', right,
          '분모 ${fga(xm(a))} 0이 되는 값은 x = ${fyo(numText(a))}. 그래서 정의역은 {x | x ≠ ${numText(a)}인 실수}예요. 분자가 0이 되는 값은 빼지 않아요.');
    default:
      final d = r.nextBool() ? 1 : rnd(r, 2, 4), c = nz(r, -4, 4);
      final truth = d == 1;
      final den = _prod(-c, -c - d);
      return h1Ox('{1/$den} = {1/${xm(-c)}} − {1/${xm(-c - d)}}이다.', truth,
          truth
              ? '오른쪽을 통분하면 분자가 (${xm(-c - d)}) − (${xm(-c)}) = 1이라 {1/$den}이에요. 두 인수의 차가 1일 때만 앞의 계수가 1이에요.'
              : '오른쪽을 통분하면 분자가 두 인수의 차 ${fga(d)} 되어 {$d/$den}예요. 바른 식은 {1/$d}({1/${xm(-c)}} − {1/${xm(-c - d)}})예요.');
  }
}

ElemProblem _kxOx(Random r) {
  final k = nz(r, -12, 12);
  final f = 'y = ${ratStd(k, 0, 0)}';
  switch (rnd(r, 0, 3)) {
    case 0:
      final pair = r.nextBool();
      final truth = pair ? k < 0 : k > 0;
      return h1Ox('함수 $f의 그래프는 ${pair ? '제2사분면과 제4사분면' : '제1사분면과 제3사분면'}을 지난다.', truth,
          'y = {k/x}는 k ${k > 0 ? '> 0이면 제1, 3사분면' : '< 0이면 제2, 4사분면'}을 지나요. 여기서는 k = ${fyo(numText(k))}.');
    case 1:
      final s = pick<int>(r, [for (var d = 1; d <= k.abs(); d++) if (k % d == 0) d]) * (r.nextBool() ? 1 : -1);
      final t = k ~/ s;
      final right = r.nextBool();
      final shown = right ? t : t + pick<int>(r, const [1, -1]);
      return h1Ox('함수 $f의 그래프는 점 ${feul(pt(s, shown))} 지난다.', right,
          '${feul('x = ${numText(s)}')} 넣으면 y = ${numText(k)} ÷ ${par(s)} = ${fyo(numText(t))}.');
    case 2:
      final line = pick(r, const ['직선 y = x', '직선 y = −x', '원점', 'x축', 'y축']);
      final truth = !line.endsWith('축');
      return h1Ox('함수 $f의 그래프는 $line에 대하여 대칭이다.', truth,
          truth
              ? '점 (a, b)가 그래프 위에 있으면 (b, a), (−b, −a), (−a, −b)도 모두 그래프 위에 있어요. 그래서 직선 y = x, 직선 y = −x, 원점에 대하여 대칭이에요.'
              : '점 (a, b)가 그래프 위에 있을 때 ${line == 'x축' ? '(a, −b)' : '(−a, b)'}는 그래프 위에 있지 않아요. $line에 대하여 대칭은 아니에요.');
    default:
      final k2 = k.abs() + rnd(r, 1, 6);
      final far = r.nextBool();
      return h1Ox('함수 y = {$k2/x}의 그래프는 함수 y = {${k.abs()}/x}의 그래프보다 원점에서 ${far ? '더 멀리' : '더 가까이'} 있다.', far,
          '|k|가 클수록 그래프는 원점에서 멀어져요. $k2 > ${k.abs()}이니 y = {$k2/x}의 그래프가 더 멀리 있어요.');
  }
}

ElemProblem _asymChoice(Random r) {
  while (true) {
    final k = nz(r, -8, 8), p = nz(r, -5, 5), q = nz(r, -5, 5);
    if (p == q || p == -q) continue;
    String a(int x, int y) => 'x = ${numText(x)}, y = ${numText(y)}';
    return h1Choice(r, '함수 y = ${ratStd(k, p, q)}의 그래프의 점근선의 방정식은?', a(p, q), [a(-p, q), a(p, -q), a(-p, -q), a(q, p), a(0, q), a(p, 0)],
        '분모 ${fga(xm(p))} 0이 되는 x = ${numText(p)}에서 그래프가 끊기고, 분수 부분은 0이 될 수 없어 y값은 ${numText(q)}에 한없이 가까워지기만 해요. '
        '점근선은 ${fyo(a(p, q))}. 분모 x − p의 p는 부호를 바꿔 읽어요.');
  }
}

ElemProblem _domRangeChoice(Random r) {
  while (true) {
    final k = nz(r, -8, 8), p = nz(r, -5, 5), q = nz(r, -5, 5);
    if (p == q || p == -q) continue;
    String dx(int v) => '{x | x ≠ ${numText(v)}인 실수}';
    String dy(int v) => '{y | y ≠ ${numText(v)}인 실수}';
    if (r.nextBool()) {
      return h1Choice(r, '함수 y = ${ratStd(k, p, q)}의 정의역은?', dx(p), [dx(-p), dx(q), dx(-q), '{x | x > ${numText(p)}}', '실수 전체의 집합'],
          '분모가 0이 되면 안 되니 ${xm(p)} ≠ 0, 정의역은 ${fyo(dx(p))}.');
    }
    return h1Choice(r, '함수 y = ${ratStd(k, p, q)}의 치역은?', dy(q), [dy(-q), dy(p), dy(-p), '{y | y > ${numText(q)}}', '실수 전체의 집합'],
        '${ratStd(k, p, 0)} 부분은 0이 될 수 없으니 y는 ${fga(numText(q))} 될 수 없어요. 치역은 ${fyo(dy(q))}.');
  }
}

ElemProblem _shiftOx(Random r) {
  final k = nz(r, -8, 8), p = nz(r, -5, 5), q = nz(r, -5, 5);
  final v = rnd(r, 0, 2);
  final (m, n) = switch (v) { 0 => (p, q), 1 => (-p, q), _ => (q, p) };
  final truth = m == p && n == q;
  return h1Ox('함수 y = ${ratStd(k, p, q)}의 그래프는 함수 y = ${ratStd(k, 0, 0)}의 그래프를 x축의 방향으로 ${numText(m)}만큼, y축의 방향으로 ${numText(n)}만큼 평행이동한 것이다.', truth,
      'x 대신 ${xm(p)}, y 대신 ${feul(xm(q, 'y'))} 넣은 꼴이라 x축의 방향으로 ${numText(p)}만큼, y축의 방향으로 ${numText(q)}만큼 옮긴 거예요. 분모의 부호를 거꾸로 읽는 것이 핵심이에요.');
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _sameFnOx(r),
      1 => _kxOx(r),
      2 => _asymChoice(r),
      3 => _domRangeChoice(r),
      _ => _shiftOx(r),
    };

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 5) {
    case 0:
      final m = rnd(r, 4, 9), d = rnd(r, 1, 3);
      String term(int j) => '{1/${_prod(-j * d, -(j + 1) * d)}}';
      final c = d == 1 ? '' : '{1/$d}';
      return numQ('x에 대한 항등식 ${term(0)} + ${term(1)} + … + ${term(m - 1)} = {a/x(x + b)}에서 상수 a, b에 대하여 a + b의 값은?', m + m * d,
          '각 항을 $c({1/A} − {1/B}) 꼴로 쪼개면 가운데 항이 모두 지워져요. $c({1/x} − {1/x + ${m * d}}) = {$m/x(x + ${m * d})}라서 '
          'a = $m, b = ${m * d}, a + b = ${fyo(m + m * d)}.');
    case 1:
      final abc = pickDistinct(r, 3, 1, 6)..shuffle(r);
      final a = abc[0], b = abc[1], c = abc[2];
      final top = quad(a - b, -a * b), bot = quad(a + c, a * c);
      final ans = '{${xm(b)}/${xm(-c)}}';
      return h1Choice(r, '다음 식을 간단히 한 것은?\n{$top/$bot}', ans, [
        '{${xm(-b)}/${xm(-c)}}',
        '{${xm(b)}/${xm(c)}}',
        '{${xm(-a)}/${xm(-c)}}',
        '{${xm(b)}/${xm(-a)}}',
        '{${xm(-c)}/${xm(b)}}',
      ], '분자 = (${xm(-a)})(${xm(b)}), 분모 = (${xm(-a)})(${fro(xm(-c))}) 인수분해하고 공통인수 ${feul(xm(-a))} 약분하면 ${fyo(ans)}. 인수분해가 먼저예요.');
    case 2:
      final ab = pickDistinct(r, 2, -5, 6);
      final a = ab[0], b = ab[1];
      final den = _prod(a, b);
      if (r.nextBool()) {
        final n = a - b;
        return h1Choice(r, '다음 식을 계산한 것은?\n{1/${xm(a)}} − {1/${xm(b)}}', _over(n, den),
            [_over(-n, den), _over(n - 1, den), _over(n - 2, den), '{${lin(2, -a - b)}/$den}', '{${lin(1, -a - b)}/$den}'],
            '통분하면 분자는 (${xm(b)}) − (${xm(a)}) = ${fira(numText(n))} 계산 결과는 ${fyo(_over(n, den))}. 분자의 x끼리 지워져요.');
      }
      final ans = '{${lin(2, -a - b)}/$den}';
      return h1Choice(r, '다음 식을 계산한 것은?\n{1/${xm(a)}} + {1/${xm(b)}}', ans, [
        '{${lin(2, a + b)}/$den}',
        '{2/$den}',
        '{${lin(1, -a - b)}/$den}',
        '{${lin(2, -a - b + 1)}/$den}',
        '{${lin(2, -a - b - 1)}/$den}',
      ], '통분하면 분자는 (${xm(b)}) + (${xm(a)}) = ${fira(lin(2, -a - b))} 계산 결과는 ${fyo(ans)}.');
    case 3:
      final ab = pickDistinct(r, 2, -5, 6);
      final a = ab[0], b = ab[1];
      final gap = b - a, k = gap * rnd(r, 1, 4) * (r.nextBool() ? 1 : -1);
      final bigA = k ~/ (a - b), bigB = k ~/ (b - a);
      final ans = bigA - bigB;
      return signedQ(r, 'x에 대한 항등식 ${_over(k, _prod(a, b))} = {A/${xm(a)}} + {B/${xm(b)}}에서 상수 A, B에 대하여 A − B의 값은?', ans,
          '{1/${_prod(a, b)}} = {1/$gap}({1/${xm(b)}} − {1/${xm(a)}})이니 양변에 ${fga(numText(k))} 곱해 A = ${numText(bigA)}, B = ${fraseo(numText(bigB))} A − B = ${fyo(numText(ans))}.');
    default:
      final k = rnd(r, 2, 9);
      switch (rnd(r, 0, 2)) {
        case 0:
          return numQ('x + {1/x} = $k일 때, x² + {1/x²}의 값은?', k * k - 2,
              'x² + {1/x²} = (x + {1/x})² − 2 = $k² − 2 = ${fyo(k * k - 2)}. 가운데 항 2 × x × {1/x} = 2를 빼요.');
        case 1:
          return numQ('x − {1/x} = $k일 때, x² + {1/x²}의 값은?', k * k + 2,
              'x² + {1/x²} = (x − {1/x})² + 2 = $k² + 2 = ${fyo(k * k + 2)}. 빼기 꼴이라 2를 더해요.');
        default:
          return numQ('x + {1/x} = $k일 때, x³ + {1/x³}의 값은?', k * k * k - 3 * k,
              'x³ + {1/x³} = (x + {1/x})³ − 3(x + {1/x}) = $k³ − 3 × $k = ${fyo(k * k * k - 3 * k)}.');
      }
  }
}

ElemProblem _t4Graph(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final p = rnd(r, -3, 3), q = rnd(r, -3, 3), u = nz(r, -3, 3), v = nz(r, -3, 3);
        final s = p + u, t = q + v, k = u * v;
        if (s.abs() > 5 || t.abs() > 5) continue;
        return signedQ(r, '그림과 같이 함수 y = {k/x − p} + q의 그래프의 점근선의 방정식이 x = ${numText(p)}, y = ${fgo(numText(q))}, 그래프가 점 ${feul('A${pt(s, t)}')} 지날 때, 상수 k, p, q에 대하여 k + p + q의 값은?',
            k + p + q,
            '점근선이 x = ${numText(p)}, y = ${fraseo(numText(q))} p = ${numText(p)}, q = ${fyo(numText(q))}. 점 A를 넣으면 ${numText(t)} = {k/${numText(s)} − ${par(p)}}${tail(q)}에서 k = ${fyo(numText(k))}. '
                'k + p + q = ${fyo(numText(k + p + q))}.',
            figure: ratFigure(k, p, q, points: [('A', s, t)]));
      }
    case 1:
      final m = nz(r, -4, 4), n = nz(r, -4, 4), u = nz(r, -4, 4), v = nz(r, -4, 4);
      final s = m + u, t = n + v, k = u * v;
      return signedQ(r, '함수 y = {k/x}의 그래프를 x축의 방향으로 ${numText(m)}만큼, y축의 방향으로 ${numText(n)}만큼 평행이동한 그래프가 점 ${feul(pt(s, t))} 지날 때, 상수 k의 값은?', k,
          '옮긴 그래프는 y = ${fyo('{k/${xm(m)}}${tail(n)}')}. 점을 넣으면 ${numText(t)} = {k/${numText(s)} − ${par(m)}}${tail(n)}, k = (${numText(t)} − ${par(n)}) × (${numText(s)} − ${par(m)}) = ${fyo(numText(k))}.');
    case 2:
      final k = nz(r, -8, 8), p = nz(r, -5, 5), q = nz(r, -5, 5);
      final a = q - p, b = p + q;
      return signedQ(r, '함수 y = ${ratStd(k, p, q)}의 그래프가 두 직선 y = x + a, y = −x + b에 대하여 대칭일 때, 상수 a, b에 대하여 ab의 값은?', a * b,
          '유리함수의 그래프는 점근선의 교점 ${feul(pt(p, q))} 지나고 기울기가 1, −1인 두 직선에 대하여 대칭이에요. '
          'a = ${numText(q)} − ${par(p)} = ${numText(a)}, b = ${numText(q)} + ${par(p)} = ${fraseo(numText(b))} ab = ${fyo(numText(a * b))}.');
    default:
      final p = nz(r, -4, 4), q = nz(r, -4, 4), u = nz(r, -4, 4), v = nz(r, -4, 4);
      final s = p + u, t = q + v, k = u * v;
      return signedQ(r, '함수 y = {k/x + a} + b의 정의역이 {x | x ≠ ${numText(p)}인 실수}, 치역이 {y | y ≠ ${numText(q)}인 실수}이고, 그래프가 점 ${feul(pt(s, t))} 지날 때, 상수 a, b, k에 대하여 a + b + k의 값은?',
          -p + q + k,
          '정의역에서 빠진 값이 ${fira(numText(p))} x + a = 0의 해가 x = ${fyo(numText(p))}. 그래서 a = ${numText(-p)}, 치역에서 빠진 값이 ${fira(numText(q))} b = ${fyo(numText(q))}. '
              '점을 넣으면 k = (${numText(t)} − ${par(q)}) × (${numText(s)} − ${par(p)}) = ${fyo(numText(k))}. 합은 ${fyo(numText(-p + q + k))}.');
  }
}


// ───────────────────────── 05 유리함수의 그래프와 활용 ─────────────────────────

/// 표준형 q + k/(x − p)를 (qx + k − qp)/(x − p)로 펼친 글.
String _gen(int k, int p, int q) => ratGen(q, k - q * p, 1, -p);

/// (k, p, q): 0이 아닌 k, p, q.
(int, int, int) _kpq(Random r, {int kMax = 8}) => (nz(r, -kMax, kMax), nz(r, -4, 4), nz(r, -4, 4));

/// 사분면 묶음 후보(늘 같은 차례). 점근선이 축에서 벗어나면 네 사분면을 모두 지나기도 한다.
const List<List<int>> _quadSets = [
  [1, 3], [2, 4], [1, 2], [3, 4], [1, 4], [2, 3], [1, 2, 3], [1, 2, 4], [1, 3, 4], [2, 3, 4], [1, 2, 3, 4],
];

String _yInt(int k, int p, int q) => fq(q * p - k, p);

ElemProblem _t5Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      final (k, p, q) = _kpq(r);
      if (p == q || p == -q) return _t5Check(r, i);
      final v = rnd(r, 0, 2);
      final (m, n) = switch (v) { 0 => (p, q), 1 => (q, p), _ => (-p, q) };
      final truth = v == 0;
      return h1Ox('함수 y = ${_gen(k, p, q)}의 그래프의 점근선의 방정식은 x = ${numText(m)}, y = ${numText(n)}이다.', truth,
          '분자를 분모로 나누면 y = ${fyo(ratStd(k, p, q))}. 그래서 점근선은 x = ${numText(p)}, y = ${fyo(numText(q))}. '
          '분모를 0으로 만드는 값 ${fwa(numText(p))} 분자 · 분모의 x의 계수의 비 ${feul(numText(q))} 바로 읽어도 돼요.');
    case 1:
      final (k, p, q) = _kpq(r);
      final qs = ratQuadrants(k, p, q);
      final n = rnd(r, 1, 4);
      final pass = r.nextBool();
      final truth = qs.contains(n) == pass;
      return h1Ox('함수 y = ${_gen(k, p, q)}의 그래프는 제$n사분면을 ${pass ? '지난다' : '지나지 않는다'}.', truth,
          'y = ${fgo(ratStd(k, p, q))} 점근선의 교점은 ${pt(p, q)}, y절편은 ${fyo(_yInt(k, p, q))}. 점근선과 y절편을 함께 그려 보면 그래프는 ${quadText(qs)}만 지나요.');
    case 2:
      while (true) {
        final a = nz(r, -4, 4), b = nz(r, -6, 6), d = nz(r, -4, 4);
        if (a * d - b == 0) continue;
        final v = rnd(r, 0, 3);
        final inv = ratGen(-d, b, 1, -a);
        final shown = switch (v) {
          0 || 1 => inv,
          2 => ratGen(-d, b, 1, a),
          _ => ratGen(d, b, 1, -a),
        };
        final truth = shown == inv;
        return h1Ox('함수 f(x) = ${ratGen(a, b, 1, d)}의 역함수는 f⁻¹(x) = $shown이다.', truth,
            'y = ${ratGen(a, b, 1, d)}에서 y(${lin(1, d)}) = ${lin(a, b)}, x(${xm(a, 'y')}) = ${fraseo(lin(-d, b, 'y'))} x = ${fyo(ratGen(-d, b, 1, -a).replaceAll('x', 'y'))}. '
            'x와 y를 바꾸면 f⁻¹(x) = ${fyo(inv)}. 분모의 상수 ${fwa(numText(d))} 분자의 x의 계수 ${fga(numText(a))} 부호를 바꿔 자리를 맞바꿔요.');
      }
    case 3:
      final (k, p, q) = _kpq(r);
      return h1Choice(r, '함수 y = ${_gen(k, p, q)}의 식을 y = {k/x − p} + q 꼴로 나타낸 것은?', 'y = ${ratStd(k, p, q)}', [
        'y = ${ratStd(k, -p, q)}',
        'y = ${ratStd(-k, p, q)}',
        'y = ${ratStd(k, p, -q)}',
        'y = ${ratStd(k + q * p == 0 ? k + 1 : k + q * p, p, q)}',
        'y = ${ratStd(k, -p, -q)}',
      ], '분자 ${fen(lin(q, k - q * p))} ${numText(q)}(${xm(p)})${fira(tail(k))} y = ${fyo(ratStd(k, p, q))}.');
    default:
      while (true) {
        final c = rnd(r, 1, 2), a = nz(r, -5, 5), b = nz(r, -6, 6), d = nz(r, -5, 5);
        if (a * d - b * c == 0) continue;
        final f = ratGen(a, b, c, d);
        if (r.nextBool()) {
          String w(String v) => '{y | y ≠ $v인 실수}';
          final ans = w(fq(a, c));
          return h1Choice(r, '함수 y = $f의 치역은?', ans, [w(fq(-a, c)), w(fq(-d, c)), w(fq(d, c)), w(fq(b, d)), w(fq(c, a)), '실수 전체의 집합', w(fq(a + 1, c)), w(fq(a - 1, c)), w(fq(2 * a + 1, c))],
              '분자 · 분모의 x의 계수의 비로 점근선은 y = ${fyo(fq(a, c))}. y는 이 값이 될 수 없어 치역은 ${fyo(ans)}.');
        }
        String w(String v) => '{x | x ≠ $v인 실수}';
        final ans = w(fq(-d, c));
        return h1Choice(r, '함수 y = $f의 정의역은?', ans, [w(fq(d, c)), w(fq(a, c)), w(fq(-a, c)), w(fq(-b, a)), w(fq(c, d)), '실수 전체의 집합', w(fq(-d + 1, c)), w(fq(-d - 1, c)), w(fq(-2 * d + 1, c))],
            '분모 ${fga(lin(c, d))} 0이 되는 x = ${fq(-d, c)}만 빼면 돼서 정의역은 ${fyo(ans)}.');
      }
  }
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final p = nz(r, -3, 3), q = nz(r, -3, 3), u = nz(r, -3, 3), v = nz(r, -3, 3);
      final s = p + u, t = q + v, k = u * v;
      final a = q, b = k - q * p, c = -p;
      return signedQ(r, '함수 y = {ax + b/x + c}의 그래프의 점근선의 방정식이 x = ${numText(p)}, y = ${fgo(numText(q))}, 그래프가 점 ${feul(pt(s, t))} 지날 때, 상수 a, b, c에 대하여 a + b + c의 값은?',
          a + b + c,
          '점근선에서 c = ${numText(c)}, a = ${fyo(numText(a))}. y = {k/${xm(p)}}${tail(q)}에 점을 넣으면 k = ${fira(numText(k))} y = ${fyo(_gen(k, p, q))}. '
          '그래서 b = ${numText(b)}, a + b + c = ${fyo(numText(a + b + c))}.');
    case 1:
      while (true) {
        final c = rnd(r, 1, 2), p = nz(r, -4, 4), q = nz(r, -4, 4), b = nz(r, -6, 6);
        final a = c * q, d = -c * p;
        if (a * d - b * c == 0) continue;
        return signedQ(r, '함수 y = ${ratGen(a, b, c, d)}의 그래프가 점 (m, n)에 대하여 대칭일 때, m + n의 값은?', p + q,
            '유리함수의 그래프는 두 점근선의 교점에 대하여 대칭이에요. 점근선은 x = ${fq(-d, c)}, y = ${fraseo(fq(a, c))} m = ${numText(p)}, n = ${fyo(numText(q))}. m + n = ${fyo(numText(p + q))}.');
      }
    case 2:
      final uw = pickDistinct(r, 2, 1, 3);
      final u = uw[0], w = uw[1];
      final k = pick(r, const [6, 12, -6, -12]), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
      final right = r.nextBool();
      final lo = right ? p + u : p - w, hi = right ? p + w : p - u;
      final vLo = q + k ~/ (lo - p), vHi = q + k ~/ (hi - p);
      final ans = vLo + vHi;
      return signedQ(r, '${numText(lo)} ≤ x ≤ ${numText(hi)}인 범위에서 함수 y = ${ratStd(k, p, q)}의 최댓값과 최솟값의 합은?', ans,
          '범위에 점근선 x = ${fga(numText(p))} 들어 있지 않으니 그래프는 이 범위에서 ${k > 0 ? '감소' : '증가'}하기만 해요. 끝값 x = ${numText(lo)}에서 y = ${fgo(numText(vLo))}, '
          'x = ${numText(hi)}에서 y = ${fira(numText(vHi))} 합은 ${fyo(numText(ans))}.');
    default:
      final k = pick(r, const [4, 6, 8, 9, 10, 12, -4, -6, -8, -12]), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
      final dc = divisorCount(k);
      return numQ('함수 y = ${ratStd(k, p, q)}의 그래프 위의 점 중에서 x좌표와 y좌표가 모두 정수인 점의 개수는?', 2 * dc,
          'y가 정수이려면 ${fga(xm(p))} ${k.abs()}의 약수이거나 약수에 −를 붙인 수여야 해요. ${k.abs()}의 양의 약수가 $dc개라서 ${xm(p)}의 값은 ${2 * dc}가지이고 점도 ${2 * dc}개예요.');
  }
}

ElemProblem _t5Graph(Random r, int i) {
  switch (i % 5) {
    case 0:
      while (true) {
        final (k, p, q) = _kpq(r, kMax: 12);
        final ds = [for (var d = 1; d <= k.abs(); d++) if (k % d == 0) d];
        final u = pick(r, ds) * (r.nextBool() ? 1 : -1);
        final x0 = p + u, m = q + k ~/ u;
        if (m.abs() > 15) continue;
        return signedQ(r, '함수 f(x) = ${_gen(k, p, q)}에 대하여 f⁻¹(${numText(m)})의 값은?', x0,
            'f⁻¹(${numText(m)}) = a라 하면 f(a) = ${fyo(numText(m))}. ${ratStd(k, p, q).replaceAll('x', 'a')} = ${numText(m)}에서 {${numText(k)}/${xm(p, 'a')}} = ${numText(m - q)}, a = ${fyo(numText(x0))}. '
            '역함수의 식을 구하지 않아도 돼요.');
      }
    case 1:
      final p = nz(r, -3, 3), u = nz(r, -3, 3), v = nz(r, -3, 3);
      final s = p + u, t = p + v, k = u * v;
      final b = k - p * p;
      return signedQ(r, '함수 f(x) = {ax + b/${xm(p)}}에 대하여 f⁻¹ = f이고 f(${numText(s)}) = ${numText(t)}일 때, 상수 a, b에 대하여 a + b의 값은?',
          p + b,
          'f⁻¹ = f이면 그래프가 y = x에 대하여 대칭이라 점근선의 교점 (${numText(p)}, a)가 y = x 위에 있어요. 그래서 a = ${fyo(numText(p))}. f(x) = {k/${xm(p)}}${tail(p)}에 점을 넣으면 k = ${fira(numText(k))} '
          'b = k − ${par(p)}² = ${numText(b)}, a + b = ${fyo(numText(p + b))}.');
    case 2:
      final m = rnd(r, 1, 3), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
      if (r.nextBool()) {
        final k = m * m;
        return signedQ(r, '직선 y = −x + n이 함수 y = ${ratStd(k, p, q)}의 그래프와 한 점에서만 만나도록 하는 모든 실수 n의 값의 합은?', 2 * (p + q),
            'x − p = X로 두면 {$k/X}${tail(q)} = −X${tail(-p)} + n, X² + (${lin(0, p + q)} − n)X + $k = 0의 판별식이 0이어야 해요. (n − ${par(p + q)})² = ${fyo(4 * k)}. '
            'n = ${numText(p + q + 2 * m)} 또는 n = ${fira(numText(p + q - 2 * m))} 합은 ${fyo(numText(2 * (p + q)))}.');
      }
      final k = -m * m;
      return signedQ(r, '직선 y = x + n이 함수 y = ${ratStd(k, p, q)}의 그래프와 한 점에서만 만나도록 하는 모든 실수 n의 값의 합은?', 2 * (q - p),
          'x − p = X로 두면 −{${-k}/X}${tail(q)} = X${tail(p)} + n, X² + (n − ${par(q - p)})X + ${-k} = 0의 판별식이 0이어야 해요. (n − ${par(q - p)})² = ${fyo(-4 * k)}. '
          'n = ${numText(q - p + 2 * m)} 또는 n = ${fira(numText(q - p - 2 * m))} 합은 ${fyo(numText(2 * (q - p)))}.');
    case 3:
      final p = rnd(r, 1, 4), q = rnd(r, 1, 4);
      return numQ('함수 y = {k/${xm(p)}} + $q의 그래프가 제3사분면을 지나지 않도록 하는 자연수 k의 개수는?', p * q,
          'k > 0이면 x < $p인 부분은 y값이 $q보다 작은 쪽에서 감소해요. x < 0에서 제3사분면에 들어가지 않으려면 x = 0일 때 y값 $q − ${p == 1 ? 'k' : '{k/$p}'}가 0 이상이어야 해요. '
          'k ≤ ${fira(p * q)} 자연수 k는 ${p * q}개예요.');
    default:
      final (k, p, q) = _kpq(r);
      final qs = ratQuadrants(k, p, q).toList()..sort();
      final ans = quadText(qs.toSet());
      return h1Choice(r, '함수 y = ${_gen(k, p, q)}의 그래프가 지나는 사분면을 모두 나타낸 것은?', ans, [for (final s in [..._quadSets]..shuffle(Random(k * 97 + p * 13 + q))) quadText(s.toSet())],
          'y = ${fgo(ratStd(k, p, q))} 점근선의 교점은 ${pt(p, q)}, y절편은 ${fyo(_yInt(k, p, q))}. 이를 바탕으로 그래프를 그리면 ${feul(ans)} 지나요.');
  }
}


// ───────────────────────── 06 무리식과 무리함수 ─────────────────────────

/// 정의역 글: k > 0이면 x ≥ p, k < 0이면 x ≤ p.
String _rootDom(int k, int p) => '{x | x ${k > 0 ? '≥' : '≤'} ${numText(p)}}';

/// 치역 글: 근호 앞이 +면 y ≥ q, −면 y ≤ q.
String _rootRan(int sign, int q) => '{y | y ${sign > 0 ? '≥' : '≤'} ${numText(q)}}';

(int, int, int, int) _rootPars(Random r) => (pick(r, const [1, 2, 3, -1, -2, -3]), nz(r, -4, 4), nz(r, -4, 4), r.nextBool() ? 1 : -1);

ElemProblem _t6Check(Random r, int i) {
  switch (i % 5) {
    case 0:
      final a = rnd(r, 1, 6), b = rnd(r, 1, 6);
      if (r.nextBool()) {
        final v = rnd(r, 0, 2);
        final shown = switch (v) { 0 => '−$a ≤ x ≤ $b', 1 => '−$a < x < $b', _ => '$a ≤ x ≤ $b' };
        return h1Ox('√{x + $a} + √{$b − x}의 값이 실수가 되는 x의 값의 범위는 $shown이다.', v == 0,
            '근호 안이 모두 0 이상이어야 해요. x + $a ≥ 0, $b − x ≥ 0이라 −$a ≤ x ≤ ${fyo(b)}. 근호 안은 0이어도 돼요.');
      }
      final strict = r.nextBool();
      return h1Ox('{1/√{x + $a}}의 값이 실수가 되는 x의 값의 범위는 x ${strict ? '>' : '≥'} −$a이다.', strict,
          '근호 안은 0 이상이고, 분모라서 0이 되면 안 돼요. 그래서 x + $a > 0, 곧 x > −${fyo(a)}.');
    case 1:
      final (k, p, q, sg) = _rootPars(r);
      final f = 'y = ${rootFn(k, p, q, sign: sg)}';
      final askDom = r.nextBool(), right = r.nextBool();
      if (askDom) {
        final shown = _rootDom(right ? k : -k, p);
        return h1Ox('함수 $f의 정의역은 $shown이다.', right,
            '근호 안 ${lin(k, -k * p)} ≥ 0에서 정의역은 ${fyo(_rootDom(k, p))}. x의 계수가 음수이면 부등호 방향이 바뀌어요.');
      }
      final shown = _rootRan(right ? sg : -sg, q);
      return h1Ox('함수 $f의 치역은 $shown이다.', right,
          '근호 부분은 0 이상이고 앞의 부호가 ${sg > 0 ? '+' : '−'}라서 치역은 ${fyo(_rootRan(sg, q))}. 근호 안의 부호는 치역과 관계없어요.');
    case 2:
      final p = nz(r, -4, 4), q = nz(r, -4, 4);
      final v = rnd(r, 0, 2);
      final body = '(${xm(q)})²${tail(p)}';
      final shown = switch (v) { 0 => '$body (x ≥ ${numText(q)})', 1 => body, _ => '$body (x ≥ ${numText(p)})' };
      final truth = v == 0 || (v == 2 && p == q);
      return h1Ox('함수 y = √{${xm(p)}}${tail(q)}의 역함수는 y = $shown이다.', truth,
          'y = √{${xm(p)}}${tail(q)}의 치역은 y ≥ ${fyo(numText(q))}. x에 대하여 풀면 x = (${xm(q, 'y')})²${tail(p)}, x와 y를 바꾸면 y = ${fgo('(${xm(q)})²${tail(p)}')} '
          '정의역은 원래 함수의 치역 x ≥ ${fyo(numText(q))}. 조건을 빠뜨리면 포물선 전체가 되어 틀려요.');
    case 3:
      final (k, p, q, sg) = _rootPars(r);
      final f = 'y = ${rootFn(k, p, q, sign: sg)}';
      if (r.nextBool()) {
        final ans = _rootDom(k, p);
        return h1Choice(r, '함수 $f의 정의역은?', ans, [_rootDom(-k, p), _rootDom(k, -p), _rootDom(-k, -p), _rootDom(k, q), '{x | x ${k > 0 ? '≥' : '≤'} ${numText(k * p)}}', '실수 전체의 집합'],
            '근호 안 ${lin(k, -k * p)} ≥ 0을 풀면 정의역은 ${fyo(ans)}.');
      }
      final ans = _rootRan(sg, q);
      return h1Choice(r, '함수 $f의 치역은?', ans, [_rootRan(-sg, q), _rootRan(sg, -q), _rootRan(-sg, -q), _rootRan(sg, p), _rootRan(-sg, p), '실수 전체의 집합'],
          '근호 부분은 0 이상, 앞의 부호가 ${sg > 0 ? '+' : '−'}라서 치역은 ${fyo(ans)}.');
    default:
      while (true) {
        final (k, p, q, sg) = _rootPars(r);
        if (p == q || p == -q) continue;
        return h1Choice(r, '함수 y = ${rootFn(k, p, q, sign: sg)}의 그래프가 시작하는 점의 좌표는?', pt(p, q), [pt(-p, q), pt(q, p), pt(p, -q), pt(-p, -q), pt(k * p, q)],
            '근호 안이 0이 되는 x = ${numText(p)}에서 y = ${fyo(numText(q))}. 그래서 그래프는 점 ${pt(p, q)}에서 시작해요. 근호 안을 ${numText(k)}(${xm(p)})로 묶으면 바로 보여요.');
      }
  }
}

const List<int> _sqFree = [2, 3, 5, 6, 7, 10, 11, 13];

ElemProblem _t6Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final m = rnd(r, 3, 10), n = m * m;
      return numQ('다음 식의 값은?\n{1/√{2} + 1} + {1/√{3} + √{2}} + {1/√{4} + √{3}} + … + {1/√{$n} + √{${n - 1}}}', m - 1,
          '각 항의 분모를 유리화하면 {1/√{k + 1} + √{k}} = √{k + 1} − √{k}예요. 더하면 가운데가 지워져 √{$n} − 1 = $m − 1 = ${fyo(m - 1)}.');
    case 1:
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
      if (r.nextBool()) {
        return numQ('√{x + $a} + √{$b − x}의 값이 실수가 되도록 하는 정수 x의 개수는?', a + b + 1,
            'x + $a ≥ 0, $b − x ≥ 0에서 −$a ≤ x ≤ ${fira(b)} 정수는 −$a부터 $b까지 ${a + b + 1}개예요.');
      }
      return numQ('√{x + $a} + {1/√{$b − x}}의 값이 실수가 되도록 하는 정수 x의 개수는?', a + b,
          'x + $a ≥ 0이고 분모의 근호 안은 0보다 커야 해서 $b − x > 0, −$a ≤ x < ${fira(b)} 정수는 −$a부터 ${b - 1}까지 ${a + b}개예요.');
    case 2:
      final b = rnd(r, 1, 6), a = b + rnd(r, 1, 6);
      final x = '√{$a} + √{$b}', y = '√{$a} − √{$b}';
      switch (rnd(r, 0, 2)) {
        case 0:
          return numQ('x = $x, y = $y일 때, x² + y²의 값은?', 2 * (a + b),
              'x + y = 2√{$a}, xy = $a − $b = ${fira(a - b)} x² + y² = (x + y)² − 2xy = ${4 * a} − ${2 * (a - b)} = ${fyo(2 * (a + b))}.');
        case 1:
          return numQ('x = $x, y = $y일 때, (x − y)²의 값은?', 4 * b,
              'x − y = ${fira('2√{$b}')} (x − y)² = 4 × $b = ${fyo(4 * b)}.');
        default:
          final bb = rnd(r, 1, 8);
          final aa = bb + 1;
          return numQ('x = √{$aa} + √{$bb}, y = √{$aa} − √{$bb}일 때, {y/x} + {x/y}의 값은?', 2 * (aa + bb),
              'xy = $aa − $bb = 1이라 {y/x} + {x/y} = {x² + y²/xy} = x² + y² = 2($aa + $bb) = ${fyo(2 * (aa + bb))}.');
      }
    default:
      final ab = pickDistinct(r, 2, 0, _sqFree.length - 1);
      final b = _sqFree[ab[0]], a = _sqFree[ab[1]];
      final k = rnd(r, 1, 2), c = k * (a - b);
      final sum = '√{$a} + √{$b}';
      final ans = k == 1 ? sum : '2($sum)';
      return h1Choice(r, '다음 식의 분모를 유리화한 것은?\n{$c/√{$a} − √{$b}}', ans, [
        k == 1 ? '√{$a} − √{$b}' : '2(√{$a} − √{$b})',
        k == 1 ? '2($sum)' : sum,
        '{$sum/${a + b}}',
        '−$sum',
        '√{${a + b}}',
        '${k + 2}($sum)',
      ], '분모와 분자에 ${feul(sum)} 곱하면 분모는 $a − $b = ${fira(a - b)} {$c($sum)/${a - b}} = ${fyo(ans)}. 합과 차를 곱해 근호를 없애요.');
  }
}

ElemProblem _t6Graph(Random r, int i) {
  switch (i % 5) {
    case 0:
      while (true) {
        final v = rnd(r, 1, 4), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
        final ds = [for (var d = 1; d <= v * v; d++) if (v * v % d == 0) d];
        final u = pick(r, ds) * (r.nextBool() ? 1 : -1);
        final a = v * v ~/ u;
        final s = p + u, t = q + v;
        if (s.abs() > 9 || a.abs() > 9) continue;
        final inner = p == 0 ? 'ax' : 'a(${xm(p)})';
        return signedQ(r, '함수 y = √{$inner}${tail(q)}의 그래프가 점 ${feul(pt(s, t))} 지날 때, 상수 a의 값은?', a,
            '점을 넣으면 ${numText(t)} = √{a × ${par(u)}}${tail(q)}, √{${numText(u)}a} = ${fyo(v)}. 양변을 제곱하면 ${numText(u)}a = ${fira(v * v)} a = ${fyo(numText(a))}.');
      }
    case 1:
      while (true) {
        final v = rnd(r, 1, 3), p = rnd(r, -3, 3), q = rnd(r, -3, 2);
        final ds = [for (var d = 1; d <= v * v; d++) if (v * v % d == 0) d];
        final u = pick(r, ds) * (r.nextBool() ? 1 : -1);
        final a = v * v ~/ u;
        final s = p + u, t = q + v;
        if (s.abs() > 5 || t.abs() > 5) continue;
        final b = -a * p, ans = a + b + q;
        return signedQ(r, '그림과 같이 함수 y = √{ax + b} + c의 그래프가 점 ${pt(p, q)}에서 시작하고 점 ${feul('A${pt(s, t)}')} 지날 때, 상수 a, b, c에 대하여 a + b + c의 값은?', ans,
            '시작점이 ${fraseo(pt(p, q))} y = √{a(${xm(p)})}${tail(q)}, 곧 c = ${fyo(numText(q))}. 점 A를 넣으면 √{${numText(u)}a} = ${fira(v)} a = ${numText(a)}, b = −ap = ${fyo(numText(b))}. '
            'a + b + c = ${fyo(numText(ans))}.',
            figure: rootFigure(a, p, q, points: [('A', s, t)]));
      }
    case 2:
      final p = rnd(r, -4, 4), q = rnd(r, -4, 4), w = rnd(r, 1, 4);
      final k = q + w;
      final ans = q + w * w + p;
      return signedQ(r, '함수 f(x) = √{${xm(p)}}${tail(q)}의 역함수를 g라 하자. g의 정의역이 {x | x ≥ m}일 때, m + g(${numText(k)})의 값은?', ans,
          'g의 정의역은 f의 치역이라 m = ${fyo(numText(q))}. g(${numText(k)}) = c라 하면 f(c) = ${fira(numText(k))} √{c${tail(-p)}} = ${fyo(w)}. c = ${fyo(numText(w * w + p))}. '
          'm + g(${numText(k)}) = ${fyo(numText(ans))}.');
    case 3:
      final p = rnd(r, -4, 4), q = rnd(r, -4, 4);
      final al = q - p;
      final cn = p == q ? 'n' : '(n${tail(p - q)})';
      return signedQ(r, '함수 y = 2√{${xm(p)}}${tail(q)}의 그래프와 직선 y = x + n이 서로 다른 두 점에서 만나도록 하는 실수 n의 값의 범위가 α ≤ n < β일 때, α + β의 값은?', 2 * al + 1,
          '√{${xm(p)}} = t (t ≥ 0)로 두면 x = t²${tail(p)}이라 2t${tail(q)} = t²${tail(p)} + n, t² − 2t + $cn = 0이 서로 다른 두 실근을 모두 0 이상으로 가져야 해요. '
          '1학기에 배운 판별식으로 {D/4} = 1 − $cn > 0, 두 근의 곱 ${p == q ? 'n' : 'n${tail(p - q)}'} ≥ 0이라 ${numText(al)} ≤ n < ${fira(numText(al + 1))} α + β = ${fyo(numText(2 * al + 1))}.');
    default:
      while (true) {
        final p = nz(r, -4, 4), q = nz(r, -4, 4);
        if (p == q || p == -q) continue;
        String g(String body, int lo) => 'f⁻¹(x) = $body (x ≥ ${numText(lo)})';
        final body = '(${xm(q)})²${tail(p)}';
        final ans = g(body, q);
        return h1Choice(r, '함수 f(x) = √{${xm(p)}}${tail(q)}의 역함수는?', ans, [
          'f⁻¹(x) = $body',
          g(body, p),
          g('(${xm(-q)})²${tail(p)}', q),
          g('(${xm(p)})²${tail(q)}', p),
          g('(${xm(q)})²${tail(-p)}', q),
        ], 'f의 치역은 y ≥ ${fyo(numText(q))}. ${feul('y = √{${xm(p)}}${tail(q)}')} x에 대하여 풀면 x = (${xm(q, 'y')})²${tail(p)}, x와 y를 바꾸고 정의역 x ≥ ${feul(numText(q))} 붙이면 ${fyo(ans)}.');
      }
  }
}


// ───────────────────────── 2순환 응용 ─────────────────────────

// ───────────────────────── 07~15 유리식 · 유리함수 · 무리식 · 무리함수 (단원 쪼개기) ─────────────────────────
//
// 예전 04(유리식 + 유리함수 기본) · 05(유리함수 활용) · 06(무리식 + 무리함수)을 아홉 개로 나눴다.
// 새 id는 07~15라서 예전 04~06의 저장 기록(진도 키)과 겹치지 않는다. 옮기는 방법은 elem_h1fn_migration.dart.
//   07 유리식 / 08 유리함수① 기본형 / 09 유리함수② 평행이동 / 10 유리함수③ 일반형 → 표준형 / 11 유리함수④ 정의역 · 치역 · 역함수 · 직선
//   12 무리식 / 13 무리함수① 기본형 / 14 무리함수② 시작점 · 평행이동 / 15 무리함수③ 일반형 · 역함수 · 직선
// 문항은 예전 생성기를 문항 종류(case)별로 나눠 쓰고, 새 단계에 맞는 생성기를 더했다.

/// 예전 생성기 [g]에서 [cases]의 문항 종류만 번갈아 낸다.
ElemGen _only(ElemProblem Function(Random, int) g, List<int> cases) => (r, i) => g(r, cases[i % cases.length]);

/// 여러 생성기를 번갈아 낸다(각 생성기는 자기 차례 번호를 받는다).
ElemGen _alt(List<ElemGen> gens) => (r, i) => gens[i % gens.length](r, i ~/ gens.length);

/// 근호 안이 (x − p)로 묶인 무리함수 글에서 쓰는 (k, p, q, 앞부호) 후보.
(int, int, int, int) _stdRoot(Random r) => (pick(r, const [1, 2, 3, 4, 5, -1, -2, -3, -4, -5]), nz(r, -5, 5), nz(r, -5, 5), r.nextBool() ? 1 : -1);

/// 근호 안 k(x − p) 글.
String _stdInner(int k, int p) => k == 1 ? xm(p) : (k == -1 ? '−(${xm(p)})' : '${numText(k)}(${xm(p)})');

// ── 07 유리식 ──

/// 분모가 0이 되어 식이 정의되지 않는 x의 값을 고르는 문제.
ElemProblem _g7Undef(Random r) {
  final ab = pickDistinct(r, 2, -5, 5);
  final a = ab[0], b = ab[1];
  final top = lin(nz(r, -3, 3), nz(r, -6, 6));
  final den = _prod(a, b);
  String two(int u, int v) {
    if (u == v) return 'x = ${numText(u)}';
    final s = [u, v]..sort();
    return 'x = ${numText(s[0])}, x = ${numText(s[1])}';
  }
  return h1Choice(r, '유리식 {$top/$den}이 정의되지 않는 x의 값을 모두 고른 것은?', two(a, b),
      [two(-a, -b), two(a, -b), two(-a, b), 'x = ${numText(a)}', 'x = ${numText(b)}', two(a, b + 1), two(a + 1, b)],
      '분모 ${fga(den)} 0이 되는 x는 x = ${numText(a)} 또는 x = ${fyo(numText(b))}. 이 두 값에서는 식이 정의되지 않아요. 분자가 0이 되는 값은 빼지 않아요.');
}

ElemProblem _t7Check(Random r, int i) => i.isEven ? _sameFnOx(r) : _g7Undef(r);

// ── 08 유리함수 ① 기본형 y = k/x ──

/// 기본형 개념 확인(5지선다): 사분면 · 지나는 점 · 원점에서의 거리.
ElemProblem _g8Choice(Random r, int i) {
  switch (i % 3) {
    case 0:
      final k = nz(r, -12, 12);
      final ans = k > 0 ? '제1, 3사분면' : '제2, 4사분면';
      return h1Choice(r, '함수 y = ${ratStd(k, 0, 0)}의 그래프가 지나는 사분면은?', ans,
          ['제1, 3사분면', '제2, 4사분면', '제1, 2사분면', '제3, 4사분면', '제1, 4사분면', '제2, 3사분면'],
          'k = ${numText(k)}이고 k ${k > 0 ? '> 0이면 x와 y의 부호가 같아서 제1, 3사분면' : '< 0이면 x와 y의 부호가 달라서 제2, 4사분면'}을 지나요.');
    case 1:
      final k = nz(r, -36, 36);
      final ds = [for (var d = 1; d <= k.abs(); d++) if (k % d == 0 && d <= 9) d];
      final s = pick(r, ds) * (r.nextBool() ? 1 : -1), t = k ~/ s;
      return h1Choice(r, '함수 y = ${ratStd(k, 0, 0)}의 그래프 위의 점 중에서 x좌표가 ${numText(s)}인 점은?', pt(s, t),
          [pt(s, t + 1), pt(s, t - 1), pt(s, -t), pt(s, k), pt(t, s + 1), pt(-s, t), pt(s + 1, t), pt(s - 1, t)],
          '${feul('x = ${numText(s)}')} y = ${ratStd(k, 0, 0)}에 넣으면 y = ${numText(k)} ÷ ${par(s)} = ${fyo(numText(t))} 그래서 ${fyo(pt(s, t))}. 그래프 위의 점은 (x좌표) × (y좌표) = k를 만족해요.');
    default:
      final ks = pickDistinct(r, 3, 1, 9);
      final sg = [for (var j = 0; j < 3; j++) r.nextBool() ? 1 : -1];
      final vals = [for (var j = 0; j < 3; j++) ks[j] * sg[j]];
      final order = [0, 1, 2]..shuffle(r);
      final fs = [for (final j in order) 'y = ${ratStd(vals[j], 0, 0)}'];
      final far = vals.map((v) => v.abs()).reduce(max);
      final ans = 'y = ${ratStd(vals.firstWhere((v) => v.abs() == far), 0, 0)}';
      return h1Choice(r, '세 함수 ${fs.join(', ')} 중 그래프가 원점에서 가장 멀리 있는 것은?', ans,
          [for (final f in fs) f, '모두 같다', '알 수 없다'],
          '|k|가 클수록 같은 x에서 |y|가 커서 원점에서 멀어져요. |k|는 ${vals.map((v) => v.abs()).join(', ')}이라 가장 큰 $far인 ${fyo(ans)}. k의 부호는 멀고 가까움과 상관없어요.');
  }
}

ElemProblem _t8Check(Random r, int i) => i.isEven ? _kxOx(r) : _g8Choice(r, i ~/ 2);

ElemProblem _g8Calc(Random r, int i) {
  switch (i % 3) {
    case 0:
      final s = nz(r, -6, 6), t = nz(r, -6, 6);
      return signedQ(r, '함수 y = {k/x}의 그래프가 점 ${feul(pt(s, t))} 지날 때, 상수 k의 값은?', s * t,
          '점을 y = {k/x}에 넣으면 ${numText(t)} = {k/${numText(s)}}, k = ${numText(s)} × ${par(t)} = ${fyo(numText(s * t))}. 그래프 위의 점에서는 (x좌표) × (y좌표) = k예요.');
    case 1:
      while (true) {
        final s = nz(r, -6, 6), t = nz(r, -6, 6);
        final k = s * t;
        final ds = [for (var d = 1; d <= k.abs(); d++) if (k % d == 0) d];
        final u = pick(r, ds) * (r.nextBool() ? 1 : -1);
        final a = k ~/ u;
        if (u == s) continue;
        return signedQ(r, '함수 y = {k/x}의 그래프가 점 ${feul(pt(s, t))} 지난다. 이 그래프가 점 (${numText(u)}, a)도 지날 때, a의 값은?', a,
            '먼저 k = ${numText(s)} × ${par(t)} = ${numText(k)}. y = ${ratStd(k, 0, 0)}에 ${feul('x = ${numText(u)}')} 넣으면 a = ${numText(k)} ÷ ${par(u)} = ${fyo(numText(a))}.');
      }
    default:
      final k = pick(r, const [4, 6, 8, 9, 10, 12, 15, 16, 18, 20, 24, -4, -6, -8, -9, -10, -12, -15, -16, -18, -20, -24]);
      final dc = divisorCount(k);
      return numQ('함수 y = ${ratStd(k, 0, 0)}의 그래프 위의 점 중에서 x좌표와 y좌표가 모두 정수인 점의 개수는?', 2 * dc,
          'x좌표가 ${k.abs()}의 약수이거나 약수에 −를 붙인 수일 때 y좌표도 정수예요. ${k.abs()}의 양의 약수가 $dc개라서 양수 쪽 $dc개, 음수 쪽 $dc개로 모두 ${fyo(2 * dc)}.');
  }
}

ElemProblem _g8Calc2(Random r, int i) {
  switch (i % 3) {
    case 0:
      final k = rnd(r, 2, 36);
      return numQ('함수 y = {k/x} (k = $k)의 그래프 위의 제1사분면의 점 P에서 x축, y축에 각각 내린 수선의 발을 A, B라 하고 원점을 O라 할 때, 사각형 OAPB의 넓이는?', k,
          '점 P(a, b)이면 가로 a, 세로 b라서 넓이는 ab = ${fyo(k)}. 그래프 위의 점에서는 ab = k라서 점의 위치와 상관없이 늘 같아요.');
    case 1:
      while (true) {
        final m = rnd(r, 1, 12), a = rnd(r, 1, 12);
        if ((2 * m) % a != 0) continue;
        final b = 2 * m ~/ a;
        return numQ('함수 y = {k/x} (k > 0)의 그래프 위의 제1사분면의 점 P(a, b)에서 x축에 내린 수선의 발을 H라 하자. a = ${fgo(a)} 삼각형 OPH의 넓이가 $m일 때, b의 값은?', b,
            '삼각형 OPH는 가로 a, 세로 b인 직각삼각형이라 넓이는 {ab/2} = $m. ab = ${2 * m}이고 a = ${fira(a)} b = ${fyo(b)}.');
      }
    default:
      final m = rnd(r, 1, 4), s = rnd(r, 1, 5);
      final k = m * s * s;
      return numQ('함수 y = {$k/x}의 그래프와 직선 y = ${m == 1 ? '' : m}x가 제1사분면에서 만나는 점의 좌표를 (a, b)라 할 때, a + b의 값은?', s + m * s,
          '{$k/x} = ${m == 1 ? 'x' : '${m}x'}에서 ${m == 1 ? 'x²' : '${m}x²'} = $k, x² = $s², 제1사분면이라 x = ${fgo(s)} y = ${m * s}. a + b = ${fyo(s + m * s)}.');
  }
}

// ── 10 유리함수 ③ 일반형 → 표준형 ──

ElemProblem _g10Std(Random r, int i) {
  while (true) {
    final (k, p, q) = _kpq(r);
    if (q == 0 || p == q || p == -q) continue;
    if (i.isEven) {
      return signedQ(r, '함수 y = ${_gen(k, p, q)}를 y = {k/x − p} + q 꼴로 나타낼 때, 상수 k, p, q에 대하여 k + p + q의 값은?', k + p + q,
          '분자 ${lin(q, k - q * p)} = ${numText(q)}(${xm(p)})${tail(k)}로 쪼개면 y = ${fyo(ratStd(k, p, q))}. k = ${numText(k)}, p = ${numText(p)}, q = ${numText(q)}라서 합은 ${fyo(numText(k + p + q))}.');
    }
    return signedQ(r, '${_gen(k, p, q)} = a + {m/${xm(p)}}가 x에 대한 항등식일 때, 상수 a, m에 대하여 a + m의 값은?', q + k,
        '분자를 분모 ${fga(xm(p))} 나타나게 쪼개면 ${lin(q, k - q * p)} = ${numText(q)}(${xm(p)})${tail(k)}. 약분하면 a = ${numText(q)}, m = ${numText(k)}. a + m = ${fyo(numText(q + k))}.');
  }
}

// ── 12 무리식 ──

ElemProblem _g12Range(Random r, int i) {
  final ab = pickDistinct(r, 2, 1, 8)..shuffle(r);
  final a = ab[0], b = ab[1];
  if (i.isEven) {
    final ans = '−$a ≤ x ≤ $b';
    return h1Choice(r, '√{x + $a} + √{$b − x}의 값이 실수가 되도록 하는 x의 값의 범위는?', ans,
        ['−$a < x < $b', '−$a ≤ x < $b', '−$a < x ≤ $b', '$a ≤ x ≤ $b', 'x ≤ −$a 또는 x ≥ $b', '−$b ≤ x ≤ $a'],
        '두 근호 안이 모두 0 이상이어야 해요. x + $a ≥ 0에서 x ≥ −$a, $b − x ≥ 0에서 x ≤ $b. 근호 안은 0이어도 되니까 ${fyo(ans)}.');
  }
  final ans = '−$a < x ≤ $b';
  return h1Choice(r, '{1/√{x + $a}} + √{$b − x}의 값이 실수가 되도록 하는 x의 값의 범위는?', ans,
      ['−$a ≤ x ≤ $b', '−$a < x < $b', '−$a ≤ x < $b', '$a < x ≤ $b', 'x < −$a 또는 x > $b', '−$b < x ≤ $a'],
      '√{x + $a}는 분모에 있어서 근호 안이 0보다 커야 해요. x + $a > 0에서 x > −$a. √{$b − x}는 $b − x ≥ 0에서 x ≤ $b. 그래서 ${fyo(ans)}.');
}

ElemProblem _g12Abs(Random r, int i) {
  final a = nz(r, -6, 6);
  final less = r.nextBool(), minus = r.nextBool();
  final cond = 'x ${less ? '<' : '>'} ${numText(a)}';
  final shown = minus ? '${numText(a)} − x' : xm(a);
  final truth = less == minus;
  final inner = xm(a), flip = '${numText(a)} − x';
  final why = truth
      ? (less
          ? '근호의 값은 0 이상이에요. ${fmyeon(cond)} ${fga(inner)} 음수라서 √{($inner)²} = |$inner| = −($inner) = ${fyo(flip)}.'
          : '근호의 값은 0 이상이에요. ${fmyeon(cond)} ${fga(inner)} 양수라서 √{($inner)²} = |$inner| = ${fyo(inner)}.')
      : (less
          ? '√{A²} = |A|예요. ${fmyeon(cond)} ${fen(inner)} 음수라서 부호를 바꿔 $flip가 돼요. 제곱근과 제곱이 서로 없애 준다고 부호를 놓치면 안 돼요.'
          : '√{A²} = |A|예요. ${fmyeon(cond)} ${fen(inner)} 양수라서 그대로 ${fyo(inner)}. $flip로 바꾸면 음수가 되어 근호의 값이 될 수 없어요.');
  return h1Ox('$cond일 때 √{($inner)²} = $shown이다.', truth, why);
}

ElemProblem _t12Check(Random r, int i) => switch (i % 3) {
      0 => _t6Check(r, 0),
      1 => _g12Range(r, i ~/ 3),
      _ => _g12Abs(r, i ~/ 3),
    };

// ── 13 무리함수 ① 기본형 y = ±√(ax) ──

const List<int> _baseK = [1, 2, 3, 4, 5, 6, 8, 9, -1, -2, -3, -4, -5, -6, -8, -9];

ElemProblem _g13Check(Random r, int i) {
  final k = pick(r, _baseK), sg = r.nextBool() ? 1 : -1;
  final f = 'y = ${rootFn(k, 0, 0, sign: sg)}';
  switch (i % 4) {
    case 0:
      final askDom = r.nextBool();
      if (askDom) {
        return h1Ox('함수 $f의 정의역은 {x | x ≥ 0}이다.', k > 0,
            '근호 안 ${lin(k, 0)} ≥ 0에서 ${k > 0 ? 'x ≥ 0' : '양변을 ${numText(k)}로 나누면 부등호가 바뀌어 x ≤ 0'}이라 정의역은 ${fyo(_rootDom(k, 0))}. 근호 앞의 부호는 정의역과 관계없어요.');
      }
      return h1Ox('함수 $f의 치역은 {y | y ≥ 0}이다.', sg > 0,
          '근호 부분은 0 이상이고 앞의 부호가 ${sg > 0 ? '+' : '−'}라서 치역은 ${fyo(_rootRan(sg, 0))}. 근호 안의 부호는 치역과 관계없어요.');
    case 1:
      final ans = '${k > 0 ? '오른쪽' : '왼쪽'} ${sg > 0 ? '위' : '아래'}';
      return h1Choice(r, '함수 $f의 그래프가 원점에서 뻗는 방향은?', ans, ['오른쪽 위', '오른쪽 아래', '왼쪽 위', '왼쪽 아래', '그래프가 없다'],
          '근호 안 부호가 ${k > 0 ? '+라서 오른쪽' : '−라서 왼쪽'}, 근호 앞 부호가 ${sg > 0 ? '+라서 위' : '−라서 아래'}예요. 그래서 ${fyo(ans)}.');
    case 2:
      final a = rnd(r, 1, 9), b = pick(r, [for (var v = 1; v <= 9; v++) if (v != a) v]);
      final truth = a > b;
      return h1Ox('x > 0일 때 y = √{${a}x}의 y값은 y = √{${b}x}의 y값보다 크다.', truth,
          '같은 x에서 근호 안이 클수록 y도 커요. $a ${a > b ? '>' : '<'} ${fraseo(b)} y = √{${a}x}의 y값이 ${a > b ? '더 커요' : '더 작아요'}. |a|가 클수록 그래프는 더 가파르게 올라가요.');
    default:
      final q = k > 0 ? (sg > 0 ? 1 : 4) : (sg > 0 ? 2 : 3);
      return h1Choice(r, '함수 $f의 그래프가 지나는 사분면은? (원점 제외)', '제$q사분면', ['제1사분면', '제2사분면', '제3사분면', '제4사분면', '제1, 3사분면'],
          '근호 안 부호가 ${k > 0 ? '+라서 x > 0' : '−라서 x < 0'}, 근호 앞 부호가 ${sg > 0 ? '+라서 y > 0' : '−라서 y < 0'}이에요. 그래서 제$q사분면이에요.');
  }
}

ElemProblem _g13Calc(Random r, int i) {
  switch (i % 3) {
    case 0:
      final t = rnd(r, 1, 6), sg = r.nextBool() ? 1 : -1;
      final ds = [for (var d = 1; d <= t * t; d++) if (t * t % d == 0 && d <= 12) d];
      final s = pick(r, ds) * (r.nextBool() ? 1 : -1);
      final a = t * t ~/ s;
      return signedQ(r, '함수 y = ${sg < 0 ? '−' : ''}√{ax}의 그래프가 점 ${feul(pt(s, sg * t))} 지날 때, 상수 a의 값은?', a,
          '점을 넣으면 ${numText(sg * t)} = ${sg < 0 ? '−' : ''}√{a × ${par(s)}}, √{${numText(s)}a} = ${fyo(t)}. 양변을 제곱하면 ${numText(s)}a = ${fira(t * t)} a = ${fyo(numText(a))}.');
    case 1:
      final a = pick(r, const [1, 2, 3, 4, 5, 6, 8, -1, -2, -3, -4, -5, -6, -8]), w = rnd(r, 1, 3);
      final x0 = a * w * w, m = a.abs() * w;
      return signedQ(r, '함수 f(x) = √{${lin(a, 0)}}에 대하여 ${feul('f(x) = $m')} 만족하는 x의 값은?', x0,
          '√{${lin(a, 0)}} = $m의 양변을 제곱하면 ${lin(a, 0)} = ${fira(m * m)} x = ${numText(m * m)} ÷ ${par(a)} = ${fyo(numText(x0))}. 근호 안 ${lin(a, 0)}이 ${fira(m * m)} 0 이상이니 조건에도 맞아요.');
    default:
      final a = rnd(r, 1, 8), n = rnd(r, 12, 40);
      var cnt = 0;
      for (var x = 1; x <= n; x++) {
        final v = a * x, y = sqrt(v).round();
        if (y * y == v && y <= n) cnt++;
      }
      return numQ('함수 y = √{${a == 1 ? '' : a}x}의 그래프 위의 점 중에서 x좌표와 y좌표가 모두 1 이상 $n 이하의 정수인 점의 개수는?', cnt,
          '${a == 1 ? 'x' : '${a}x'}가 완전제곱수일 때 y가 정수예요. x = 1, 2, …, $n 중에서 ${a == 1 ? 'x' : '${a}x'}가 완전제곱수이고 y도 $n 이하인 x를 하나씩 세면 ${fyo('$cnt개')}.');
  }
}

ElemProblem _g13Calc2(Random r, int i) {
  final a = pick(r, const [1, 2, 3, 5, 6, -1, -2, -3, -5, -6]);
  final w = rnd(r, 1, 3), v = rnd(r, 1, 4);
  if (v == w) return _g13Calc2(r, i);
  final sg = r.nextBool() ? 1 : -1;
  final s = a * w * w, t = sg * a.abs() * w, m = a * v * v, ans = sg * a.abs() * v;
  final f = '${sg < 0 ? '−' : ''}√{${lin(a, 0)}}';
  return signedQ(r, '함수 f(x) = ${sg < 0 ? '−' : ''}√{ax}의 그래프가 점 ${feul(pt(s, t))} 지날 때, f(${numText(m)})의 값은?', ans,
      '점을 넣으면 ${numText(t)} = ${sg < 0 ? '−' : ''}√{a × ${par(s)}}에서 a = ${fyo(numText(a))}. 그래서 f(x) = ${fgo(f)} f(${numText(m)}) = ${sg < 0 ? '−' : ''}√{${numText(a * m)}} = ${fyo(numText(ans))}.');
}

// ── 14 무리함수 ② 시작점과 평행이동 ──

ElemProblem _g14Check(Random r, int i) {
  final (k, p, q, sg) = _stdRoot(r);
  final f = 'y = ${rootStd(k, p, q, sign: sg)}';
  switch (i % 3) {
    case 0:
      final askDom = r.nextBool(), right = r.nextBool();
      if (askDom) {
        final shown = _rootDom(right ? k : -k, p);
        return h1Ox('함수 $f의 정의역은 $shown이다.', right,
            '근호 안이 0 이상이어야 해요. ${k > 0 ? '안쪽 부호가 +라서 x ≥ ${numText(p)}' : '안쪽 부호가 −라서 x ≤ ${numText(p)}'}, 정의역은 ${fyo(_rootDom(k, p))}.');
      }
      final shown = _rootRan(right ? sg : -sg, q);
      return h1Ox('함수 $f의 치역은 $shown이다.', right,
          '시작점의 y좌표가 ${numText(q)}이고 근호 앞이 ${sg > 0 ? '+라서 위로' : '−라서 아래로'} 뻗어요. 치역은 ${fyo(_rootRan(sg, q))}.');
    case 1:
      return h1Choice(r, '함수 $f의 그래프가 시작하는 점의 좌표는?', pt(p, q), [pt(-p, q), pt(q, p), pt(p, -q), pt(-p, -q), pt(p, q + 1), pt(p + 1, q)],
          '근호 안 ${fga(_stdInner(k, p))} 0이 되는 x = ${numText(p)}, 근호 밖에 더한 수 ${fga(numText(q))} y좌표예요. 시작점은 ${fyo(pt(p, q))}.');
    default:
      if (r.nextBool()) {
        final ans = _rootDom(k, p);
        return h1Choice(r, '함수 $f의 정의역은?', ans, [_rootDom(-k, p), _rootDom(k, -p), _rootDom(-k, -p), _rootDom(k, q), '실수 전체의 집합'],
            '근호 안이 0이 되는 x = ${numText(p)}에서 시작하고, 안쪽 부호가 ${k > 0 ? '+라서 오른쪽' : '−라서 왼쪽'}이니 정의역은 ${fyo(ans)}.');
      }
      final ans = _rootRan(sg, q);
      return h1Choice(r, '함수 $f의 치역은?', ans, [_rootRan(-sg, q), _rootRan(sg, -q), _rootRan(-sg, -q), _rootRan(sg, p), '실수 전체의 집합'],
          '시작점의 y좌표 ${numText(q)}에서 근호 앞 부호가 ${sg > 0 ? '+라서 위로' : '−라서 아래로'} 가요. 치역은 ${fyo(ans)}.');
  }
}

ElemProblem _g14Shift(Random r, int i) {
  switch (i % 2) {
    case 0:
      while (true) {
        final a = pick(r, const [1, 2, 3, 4, -1, -2, -3]), m = nz(r, -4, 4), n = nz(r, -4, 4);
        if (m.abs() == n.abs()) continue;
        final ans = 'y = ${rootStd(a, m, n)}';
        return h1Choice(r, '함수 y = √{${lin(a, 0)}}의 그래프를 x축의 방향으로 ${numText(m)}만큼, y축의 방향으로 ${numText(n)}만큼 평행이동한 그래프의 식은?', ans,
            ['y = ${rootStd(a, -m, n)}', 'y = ${rootStd(a, m, -n)}', 'y = ${rootStd(a, -m, -n)}', 'y = ${rootStd(a, n, m)}', 'y = ${rootStd(-a, m, n)}'],
            'x 대신 ${xm(m)}, y 대신 ${feul(xm(n, 'y'))} 넣어요. 그래서 y = ${fyo(rootStd(a, m, n))}. 시작점이 (0, 0)에서 ${fyo(pt(m, n))}.');
      }
    default:
      final (k, p, q, sg) = _stdRoot(r);
      return signedQ(r, '함수 y = ${rootStd(k, p, q, sign: sg)}의 그래프의 시작점을 (m, n)이라 할 때, m + n의 값은?', p + q,
          '근호 안이 0이 되는 ${fga('x = ${numText(p)}')} 시작점의 x좌표, 근호 밖에 더한 ${fga(numText(q))} y좌표예요. m + n = ${numText(p)} + ${par(q)} = ${fyo(numText(p + q))}.');
  }
}

// ── 15 무리함수 ③ 일반형 · 역함수 · 직선 ──

ElemProblem _g15Calc(Random r, int i) {
  if (i.isEven) {
    final (k, p, q, sg) = _rootPars(r);
    return signedQ(r, '함수 y = ${rootFn(k, p, q, sign: sg)}의 그래프의 시작점을 (m, n)이라 할 때, m + n의 값은?', p + q,
        '근호 안 ${lin(k, -k * p)} = 0에서 x = ${numText(p)}라서 m = ${numText(p)}, 근호 밖에 더한 수가 ${numText(q)}이라 n = ${numText(q)}. m + n = ${fyo(numText(p + q))}.');
  }
  while (true) {
    final a = pick(r, const [2, 3, 4, -2, -3, -4]), b = nz(r, -9, 9), c = nz(r, -5, 5);
    if (b % a == 0) continue;
    // 근호 안 ax + b ≥ 0: a > 0이면 x ≥ −b/a(가장 작은 정수 = 올림), a < 0이면 x ≤ −b/a(가장 큰 정수 = 내림).
    final x0 = a > 0 ? _ceilDiv(-b, a) : _floorDiv(-b, a);
    final f = 'y = √{${lin(a, b)}}${tail(c)}';
    return signedQ(r, '함수 $f의 정의역에 속하는 정수 중에서 ${a > 0 ? '가장 작은' : '가장 큰'} 수는?', x0,
        '근호 안 ${lin(a, b)} ≥ 0을 풀어요. ${a > 0 ? 'x ≥' : '음수로 나누니 부등호 방향이 바뀌어 x ≤'} ${fq(-b, a)}. 이 범위에서 ${a > 0 ? '가장 작은' : '가장 큰'} 정수는 ${fyo(numText(x0))}.');
  }
}

int _floorDiv(int a, int b) {
  var q = a ~/ b;
  if ((a % b != 0) && ((a < 0) != (b < 0))) q--;
  return q;
}

int _ceilDiv(int a, int b) => -_floorDiv(-a, b);

// ── 트리 정의 ──

final ElemTree _h1Fn7 = manuscriptTree(
  id: '고1-함수-07',
  title: '유리식',
  codes: _codes4,
  summary: '분모에 문자가 있는 식이 유리식이고, 분모가 0이 되는 값은 늘 빼요. 약분은 인수분해로, 덧셈 · 뺄셈은 통분해서 해요. '
      '부분분수 {1/AB} = {1/B − A}({1/A} − {1/B})로 쪼개면 여러 항의 합에서 가운데 항이 지워져요.',
  stages: [
    stage('고1-함수-07', 'check', _check, '개념 이해', 25, 'H1-FN-07-K', _t7Check),
    stage('고1-함수-07', 'compute', _c, '약분 · 통분', 35, 'H1-FN-07-C', _only(_t4Calc, const [1, 2])),
    stage('고1-함수-07', 'compute2', _c, '부분분수 · 식의 값', 35, 'H1-FN-07-D', _only(_t4Calc, const [0, 3, 4])),
  ],
);

final ElemTree _h1Fn8 = manuscriptTree(
  id: '고1-함수-08',
  title: '유리함수 ① 기본형',
  codes: _codes5,
  summary: 'y = {k/x}는 가장 기본이 되는 유리함수예요. 그래프는 두 갈래 곡선이고 x축 · y축(점근선)에 한없이 가까워지지만 만나지 않아요. '
      'k > 0이면 제1, 3사분면, k < 0이면 제2, 4사분면을 지나고, |k|가 클수록 원점에서 멀어져요. 점 하나를 알면 k = (x좌표) × (y좌표)로 정해져요.',
  stages: [
    stage('고1-함수-08', 'check', _check, '개념 이해', 25, 'H1-FN-08-K', _t8Check),
    stage('고1-함수-08', 'compute', _c, 'k 구하기 · 그래프 위의 점', 35, 'H1-FN-08-C', _g8Calc),
    stage('고1-함수-08', 'compute2', _c, '넓이 · 직선과의 교점', 35, 'H1-FN-08-D', _g8Calc2),
  ],
);

final ElemTree _h1Fn9 = manuscriptTree(
  id: '고1-함수-09',
  title: '유리함수 ② 평행이동과 점근선',
  codes: _codes5,
  summary: 'y = {k/x − p} + q의 그래프는 y = {k/x}를 x축의 방향으로 p만큼, y축의 방향으로 q만큼 평행이동한 것이에요. 위아래(q)와 좌우(p)를 따로 보면 '
      '점근선은 x = p, y = q, 중심은 (p, q), 정의역은 x ≠ p, 치역은 y ≠ q예요. k의 부호는 중심을 기준으로 갈래의 방향을 정해요.',
  stages: [
    stage('고1-함수-09', 'check', _check, '개념 이해', 25, 'H1-FN-09-K', _only(_t4Check, const [4, 2, 3])),
    stage('고1-함수-09', 'compute', _c, '점근선 · 점으로 식 구하기', 35, 'H1-FN-09-C', _only(_t4Graph, const [0, 1])),
    stage('고1-함수-09', 'compute2', _c, '대칭 · 정의역 · 치역', 35, 'H1-FN-09-D', _only(_t4Graph, const [2, 3])),
  ],
);

final ElemTree _h1Fn10 = manuscriptTree(
  id: '고1-함수-10',
  title: '유리함수 ③ 일반형을 표준형으로',
  codes: _codes5,
  summary: 'y = {ax + b/cx + d}는 분자를 (분모) × (몫) + (나머지)로 쪼개 y = {k/x − p} + q 꼴로 바꾸면 그래프가 보여요. '
      '점근선은 x = −{d/c}, y = {a/c}이고 그래프는 두 점근선의 교점에 대하여 대칭이에요. 점근선 → 중심 → y절편 순서로 그려요.',
  stages: [
    stage('고1-함수-10', 'check', _check, '개념 이해', 25, 'H1-FN-10-K', _only(_t5Check, const [0, 3, 1])),
    stage('고1-함수-10', 'compute', _c, '점근선 · 대칭의 중심', 35, 'H1-FN-10-C', _only(_t5Calc, const [0, 1])),
    stage('고1-함수-10', 'compute2', _c, '표준형으로 바꾸기 · 사분면', 35, 'H1-FN-10-D', _alt([_g10Std, _only(_t5Graph, const [4])])),
  ],
);

final ElemTree _h1Fn11 = manuscriptTree(
  id: '고1-함수-11',
  title: '유리함수 ④ 정의역 · 치역 · 역함수 · 직선',
  codes: _codes5,
  summary: '정의역은 x ≠ −{d/c}, 치역은 y ≠ {a/c}예요. 역함수는 x에 대하여 풀어 x와 y를 바꾸고, 점근선도 x와 y가 서로 바뀌어요. '
      '점근선의 교점이 y = x 위에 있으면 f⁻¹ = f예요. 닫힌 범위에 점근선이 없으면 끝값에서 최댓값 · 최솟값이 나오고, 직선과의 교점은 판별식으로 따져요.',
  stages: [
    stage('고1-함수-11', 'check', _check, '개념 이해', 25, 'H1-FN-11-K', _only(_t5Check, const [4, 2])),
    stage('고1-함수-11', 'compute', _c, '최대 최소 · 정수점 · 역함수의 값', 35, 'H1-FN-11-C',
        _alt([_only(_t5Calc, const [2, 3]), _only(_t5Graph, const [0, 1])])),
    stage('고1-함수-11', 'compute2', _c, '직선과의 위치 관계', 40, 'H1-FN-11-D', _only(_t5Graph, const [2, 3])),
  ],
);

final ElemTree _h1Fn12 = manuscriptTree(
  id: '고1-함수-12',
  title: '무리식',
  codes: _codes6,
  summary: '근호 안이 0 이상일 때만 무리식이 실수가 돼요(분모에 있으면 0보다 커야 해요). √{A²} = |A|라서 부호를 확인해야 하고, '
      '분모는 합과 차를 곱해 유리화해요.',
  stages: [
    stage('고1-함수-12', 'check', _check, '개념 이해', 25, 'H1-FN-12-K', _t12Check),
    stage('고1-함수-12', 'compute', _c, '근호 안 조건 · 유리화', 35, 'H1-FN-12-C', _only(_t6Calc, const [1, 3])),
    stage('고1-함수-12', 'compute2', _c, '식의 값 · 합과 차의 곱', 35, 'H1-FN-12-D', _only(_t6Calc, const [0, 2])),
  ],
);

final ElemTree _h1Fn13 = manuscriptTree(
  id: '고1-함수-13',
  title: '무리함수 ① 기본형',
  codes: _codes6,
  summary: 'y = √{x}는 점 (0, 0)에서 시작해 오른쪽 위로 뻗어요. 근호 앞의 부호는 위 · 아래(치역), 근호 안의 부호는 오른쪽 · 왼쪽(정의역)을 정하고, '
      '|a|가 클수록 y = √{ax}는 더 가파르게 올라가요. 점 하나를 알면 a가 정해져요.',
  stages: [
    stage('고1-함수-13', 'check', _check, '개념 이해', 25, 'H1-FN-13-K', _g13Check),
    stage('고1-함수-13', 'compute', _c, 'a 구하기 · 점 읽기', 35, 'H1-FN-13-C', _only(_g13Calc, const [0, 1])),
    stage('고1-함수-13', 'compute2', _c, '함숫값 · 정수점', 35, 'H1-FN-13-D', _alt([_g13Calc2, _g13Calc2, _only(_g13Calc, const [2])])),
  ],
);

final ElemTree _h1Fn14 = manuscriptTree(
  id: '고1-함수-14',
  title: '무리함수 ② 시작점과 평행이동',
  codes: _codes6,
  summary: 'y = √{a(x − p)} + q의 그래프는 y = √{ax}를 x축의 방향으로 p만큼, y축의 방향으로 q만큼 평행이동한 것이에요. '
      '시작점은 (p, q)이고 정의역과 치역은 시작점에서 안쪽 부호와 앞의 부호가 정하는 방향으로 읽어요.',
  stages: [
    stage('고1-함수-14', 'check', _check, '개념 이해', 25, 'H1-FN-14-K', _g14Check),
    stage('고1-함수-14', 'compute', _c, '점으로 식 구하기', 35, 'H1-FN-14-C', _alt([_only(_t6Graph, const [0]), _only(_g14Shift, const [1])])),
    stage('고1-함수-14', 'compute2', _c, '평행이동 · 그래프에서 식 구하기', 40, 'H1-FN-14-D', _alt([_only(_g14Shift, const [0]), _only(_t6Graph, const [1])])),
  ],
);

final ElemTree _h1Fn15 = manuscriptTree(
  id: '고1-함수-15',
  title: '무리함수 ③ 일반형 · 역함수 · 직선과의 교점',
  codes: _codes6,
  summary: '근호 안을 풀어 쓴 √{ax + b} + c에서는 ax + b = 0으로 시작점을 찾아요(음수로 나누면 부등호 방향이 바뀌어요). '
      '역함수는 이차함수의 절반이라 정의역은 원래 함수의 치역이어야 하고, 직선과의 교점은 √ 부분을 t로 두고 1학기의 판별식으로 따져요.',
  stages: [
    stage('고1-함수-15', 'check', _check, '개념 이해', 25, 'H1-FN-15-K', _only(_t6Check, const [2, 4, 3, 1])),
    stage('고1-함수-15', 'compute', _c, '시작점 · 정의역(일반형)', 35, 'H1-FN-15-C', _g15Calc),
    stage('고1-함수-15', 'compute2', _c, '역함수 · 직선과의 교점', 40, 'H1-FN-15-D', _only(_t6Graph, const [2, 3, 4])),
  ],
);

const List<String> _codesAll = ['10공수2-04-01', '10공수2-04-02', '10공수2-04-03', '10공수2-04-04', '10공수2-04-05'];

/// f(x) = 1/(1 − x)를 n번 합성한 값(주기 3).
String _cyc3(int k, int n) => switch (n % 3) { 0 => numText(k), 1 => fq(1, 1 - k), _ => fq(k - 1, k) };

final ElemTree _h1FnApplied = appliedTree(
  id: '고1-함수-응용',
  title: '함수 응용',
  codes: _codesAll,
  summary: '합성 · 역함수 · 유리함수 · 무리함수를 거꾸로 쓰거나 두 단계로 이어 써요. 1학기의 이차방정식 · 판별식이 교점 문제의 도구로 다시 나와요.',
  remember: '(g∘f)(x) = g(f(x)) · f(a) = b이면 f⁻¹(b) = a · y = {k/x − p} + q의 점근선 x = p, y = q · y = √{a(x − p)} + q는 (p, q)에서 시작 · 역함수의 정의역 = 원래 함수의 치역',
  core: '식부터 구하지 말고 「무엇을 넣어 무엇이 나오는가」를 먼저 적어요. 역함수 값은 f(x) = b를 풀고, 그래프는 점근선 · 시작점부터 잡아요',
  typePrefix: 'H1-FNX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 2, 9), b = rnd(r, -9, 9), x0 = rnd(r, 1, 5);
        return numQ('함수 f(x) = □x${tail(b)}에 대하여 f($x0) = ${numText(a * x0 + b)}일 때, □ 안에 알맞은 수는?', a,
            '□ × $x0${tail(b)} = ${numText(a * x0 + b)}에서 □ × $x0 = ${fira(a * x0)} □ = ${fyo(a)}.');
      case 1:
        final p = rnd(r, -3, 3), q = rnd(r, -3, 3), u = rnd(r, 1, 3), v = rnd(r, 1, 4);
        final s = p + u, t = q + v;
        return numQ('함수 y = {□/${xm(p)}}${tail(q)}의 그래프가 점 ${feul(pt(s, t))} 지날 때, □ 안에 알맞은 수는?', u * v,
            '점을 넣으면 ${numText(t)} = {□/${numText(s)} − ${par(p)}}${tail(q)}, {□/$u} = ${fira(v)} □ = ${fyo(u * v)}.');
      default:
        final w = rnd(r, 2, 5), c = rnd(r, 1, w * w - 1);
        return numQ('함수 f(x) = √{x + □}의 역함수를 g라 할 때, g($w) = $c이다. □ 안에 알맞은 수는?', w * w - c,
            'g($w) = ${fen(c)} f($c) = ${feul(w)} 뜻해요. √{$c + □} = ${fira(w)} $c + □ = ${fira(w * w)} □ = ${fyo(w * w - c)}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final a = rnd(r, 2, 4), b = rnd(r, -6, 6);
        return signedQ(r, '일차함수 f(x) = ax + b (a > 0)에 대하여 (f∘f)(x) = ${lin(a * a, a * b + b)}일 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
            '(f∘f)(x) = a(ax + b) + b = a²x + ab + b예요. a² = ${fyo(a * a)}. a > 0이라 a = ${fyo(a)}. (a + 1)b = ${fira(numText(a * b + b))} b = ${fyo(numText(b))}. a + b = ${fyo(numText(a + b))}.');
      case 1:
        while (true) {
          final a = nz(r, -4, 4), b = nz(r, -4, 4), c = nz(r, -6, 6);
          if (a * b == -c || a == b) continue;
          return signedQ(r, '함수 y = {ax${tail(c)}/x − b}의 그래프가 점 ${pt(b, a)}에 대하여 대칭일 때, 상수 a, b에 대하여 a + b의 값은?',
              a + b,
              '그래프는 점근선의 교점 (b, a)에 대하여 대칭이에요. 점근선이 x = b, y = a라서 a = ${numText(a)}, b = ${fyo(numText(b))}. a + b = ${fyo(numText(a + b))}.');
        }
      default:
        final p = rnd(r, -3, 3), m = rnd(r, 1, 6);
        final s = p + m;
        return numQ('함수 f(x) = √{${p == 0 ? 'ax' : 'a(${xm(p)})'}}${tail(p)} (a > 0)의 그래프와 그 역함수의 그래프가 점 ${pt(s, s)}에서 만날 때, 상수 a의 값은?', m,
            '점 ${fen(pt(s, s))} y = x 위의 점이라 f(${numText(s)}) = ${fyo(numText(s))}. √{a × $m}${tail(p)} = ${numText(s)}에서 √{${coefOf(m, 'a')}} = ${fira(m)} ${coefOf(m, 'a')} = ${fira(m * m)} a = ${fyo(m)}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final a = nz(r, -3, 3), b = rnd(r, -4, 4), x0 = rnd(r, -3, 3), p = rnd(r, -4, 4);
          final w = a * x0 + b;
          if (w < 0 || w > 4) continue;
          final s = p + w * w;
          return signedQ(r, '두 함수 f(x) = ${lin(a, b)}, g(x) = √{${xm(p)}}에 대하여 (f⁻¹∘g)(${numText(s)})의 값은?', x0,
              'g(${numText(s)}) = √{${numText(s)} − ${par(p)}} = ${fyo(w)}. f⁻¹($w) = t라 하면 f(t) = $w, ${lin(a, b, 't')} = $w에서 t = ${fyo(numText(x0))}.');
        }
      case 1:
        final uw = pickDistinct(r, 2, 1, 3);
        final u = uw[0], w = uw[1];
        final k = pick(r, const [6, 12]), p = rnd(r, -3, 3), q = rnd(r, -3, 3);
        final lo = p + u, hi = p + w;
        final top = q + k ~/ u, bot = q + k ~/ w;
        return signedQ(r, '집합 X = {x | ${numText(lo)} ≤ x ≤ ${numText(hi)}}에서 집합 Y = {y | m ≤ y ≤ n}으로의 함수 f(x) = ${fga(ratStd(k, p, q))} 일대일대응일 때, m + n의 값은?', top + bot,
            '이 범위에서 f는 감소하니 일대일대응이 되려면 치역 = 공역이어야 해요(3-1 일대일대응). n = f(${numText(lo)}) = ${numText(top)}, m = f(${numText(hi)}) = ${fyo(numText(bot))}. m + n = ${fyo(numText(top + bot))}.');
      default:
        final a = rnd(r, 1, 4), b = rnd(r, 1, 5), k = rnd(r, 1, 3);
        // f(x) = √{x + b} (x ≥ −b), g(x) = (x − a)², (g∘f)(x) = (√{x + b} − a)²
        final x0 = (a + k) * (a + k) - b;
        return numQ('두 함수 f(x) = √{x + $b}, g(x) = (x − $a)²에 대하여 (g∘f)(${numText(x0)})의 값은?', k * k,
            'f(${numText(x0)}) = √{${numText(x0)} + $b} = √{${(a + k) * (a + k)}} = ${fyo(a + k)}. g(${a + k}) = (${a + k} − $a)² = ${fyo(k * k)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final (k, p, q) = _kpq(r, kMax: 12);
          final ds = [for (var d = 1; d <= k.abs(); d++) if (k % d == 0) d];
          final u = pick(r, ds) * (r.nextBool() ? 1 : -1);
          final m = q + k ~/ u;
          if (u == 1 || m.abs() > 15) continue;
          return signedQ(r, '함수 f(x) = {ax + b/${xm(p)}}의 그래프의 점근선이 직선 y = ${fgo(numText(q))} f(${numText(p + 1)}) = ${numText(q + k)}일 때, f⁻¹(${numText(m)})의 값은?', p + u,
              '점근선에서 a = ${fyo(numText(q))}. f(x) = ${fro('{k/${xm(p)}}${tail(q)}')} 두면 f(${numText(p + 1)}) = ${fraseo('k${tail(q)}')} k = ${fyo(numText(k))}. '
              'f(t) = ${numText(m)}에서 {${numText(k)}/${xm(p, 't')}} = ${fira(numText(m - q))} t = ${fyo(numText(p + u))}.');
        }
      case 1:
        final s = rnd(r, -3, 6), t = rnd(r, 1, 4), m = rnd(r, 1, 5);
        final a = t * t - s;
        return signedQ(r, '함수 f(x) = √{x + a}의 그래프가 점 ${feul(pt(s, t))} 지나고, g가 f의 역함수일 때, g(${numText(m)})의 값은?', m * m - a,
            '먼저 √{${numText(s)} + a} = ${fyo(t)}. 그래서 a = ${fyo(numText(a))}. g(${numText(m)}) = c라 하면 f(c) = $m, √{c${tail(a)}} = ${fira(m)} c = ${fyo(numText(m * m - a))}.');
      default:
        final k = pick(r, const [2, 3, 4, 5, -1, -2, -3]), n = rnd(r, 10, 40);
        final ans = _cyc3(k, n);
        return h1Choice(r, '함수 f(x) = {1/1 − x}에 대하여 f¹ = f, fⁿ⁺¹ = f∘fⁿ (n은 자연수)라 할 때, f${sup(n)}(${numText(k)})의 값은?', ans,
            [_cyc3(k, 0), _cyc3(k, 1), _cyc3(k, 2), numText(-k), fq(1, k), numText(k + 1), numText(1 - k)],
            'f(${numText(k)}) = ${_cyc3(k, 1)}, f²(${numText(k)}) = ${_cyc3(k, 2)}, f³(${numText(k)}) = ${fira(numText(k))} 값이 3번마다 되풀이돼요. '
            '${feul(n)} 3으로 나눈 나머지가 ${fira(n % 3)} 답은 ${fyo(ans)}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (k, p, q) = _kpq(r);
        return signedQ(r, '함수 y = ${ratStd(k, p, q)}의 그래프의 두 점근선의 교점을 (a, b)라 할 때, a + b의 값은?', p + q,
            '점근선이 x = ${numText(p)}, y = ${fira(numText(q))} a + b = ${fyo(numText(p + q))}.');
      case 1:
        final a = nz(r, -5, 5), b = rnd(r, -9, 9), s = rnd(r, 1, 20);
        return numQ('함수 f(x) = ${lin(a, b)}에 대하여 (f⁻¹∘f)($s)의 값은?', s,
            'f⁻¹∘f는 항등함수라 넣은 값이 그대로 나와요. 답은 ${fyo(s)}.');
      default:
        final (k, p, q, sg) = _rootPars(r);
        return signedQ(r, '함수 y = ${rootFn(k, p, q, sign: sg)}의 그래프가 시작하는 점을 (a, b)라 할 때, a + b의 값은?', p + q,
            '근호 안이 0인 x = ${numText(p)}에서 y = ${fira(numText(q))} a + b = ${fyo(numText(p + q))}.');
    }
  },
);

/// 고1 2학기 3단원 「함수」.
final ElemUnit unitH1Fn = ElemUnit(
  id: 'h1-fn',
  grade: 10,
  term: 2,
  title: '함수',
  achievementCodes: _codesAll,
  trees: [_h1Fn1, _h1Fn2, _h1Fn3, _h1Fn7, _h1Fn8, _h1Fn9, _h1Fn10, _h1Fn11, _h1Fn12, _h1Fn13, _h1Fn14, _h1Fn15],
  applied: _h1FnApplied,
);
