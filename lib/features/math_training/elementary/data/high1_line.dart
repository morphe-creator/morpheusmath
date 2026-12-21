/// 고1 2학기 「평면좌표와 직선의 방정식」 (고1 과정 grade 10, 2022 개정 공통수학2 「도형의 방정식」 첫 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h1-line.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다, O/X는 판단이 빛나는 곳에만)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h1_line_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고1-직선-01 두 점 사이의 거리 (수직선 · 좌표평면, 피타고라스 정리와의 연결, 삼각형 모양 판별, 같은 거리의 점, 최솟값)
/// - 고1-직선-02 선분의 내분점과 중점 (수직선 · 좌표평면 내분점, 중점, 무게중심, 평행사변형, 각의 이등분선; 외분점은 참고)
/// - 고1-직선-03 직선의 방정식 (기울기와 한 점, 두 점, x절편 · y절편, 일반형 ax + by + c = 0, 정점을 지나는 직선)
/// - 고1-직선-04 두 직선의 위치 관계 (평행 · 일치 · 수직 조건, 표준형 vs 일반형, 수직이등분선, 세 직선)
/// - 고1-직선-05 점과 직선 사이의 거리 (공식, 평행한 두 직선 사이의 거리, 삼각형의 넓이)
///
/// 단계 key 규칙은 집합 · 명제 · 함수 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
/// 소단원을 늘릴 때는 트리를 [unitH1Line.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

const List<String> _codes1 = ['10공수2-01-01'];
const List<String> _codes2 = ['10공수2-01-02'];
const List<String> _codes3 = ['10공수2-01-03'];
const List<String> _codes4 = ['10공수2-01-04'];
const List<String> _codes5 = ['10공수2-01-05'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 뒤에 붙는 항: + 3y, − y, 0이면 빈 글.
String _plus(int k, String v) => k == 0 ? '' : (k > 0 ? ' + ${coefOf(k, v)}' : ' − ${coefOf(-k, v)}');

/// 두 점이 같지 않은 정수 점 하나.
(int, int) _pt(Random r, [int lo = -5, int hi = 5]) => (rnd(r, lo, hi), rnd(r, lo, hi));

// ───────────────────────── 01 두 점 사이의 거리 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('수직선 위의 두 점 A(a), B(b) 사이의 거리는 |b − a|이다.', true, '수직선에서 거리는 두 좌표의 차의 절댓값이에요. 빼는 순서를 바꿔도 절댓값이 같아요.'),
  ('두 점 A(x₁, y₁), B(x₂, y₂) 사이의 거리는 √{(x₂ − x₁)² + (y₂ − y₁)²}이다.', true, '가로 차와 세로 차를 두 변으로 하는 직각삼각형의 빗변이 AB라서 피타고라스 정리를 그대로 써요.'),
  ('두 점 사이의 거리를 구할 때 x좌표끼리 빼는 순서를 바꾸면 거리가 달라진다.', false, '제곱하면 부호가 사라져서 (x₁ − x₂)² = (x₂ − x₁)²이에요. 순서는 상관없어요.'),
  ('원점 O와 점 P(a, b) 사이의 거리는 √{a² + b²}이다.', true, '원점의 좌표가 (0, 0)이라 차가 그대로 a, b예요.'),
  ('좌표평면 위의 두 점 사이의 거리 공식은 피타고라스 정리를 좌표로 옮겨 쓴 것이다.', true, '두 좌표가 모두 다르면 두 점을 잇는 선분을 빗변으로 하는 직각삼각형을 만들 수 있어요. 한 좌표가 같으면 나머지 좌표 차의 절댓값이 거리예요.'),
  ('두 점 A, B 사이의 거리는 x좌표의 차와 y좌표의 차를 더한 값이다.', false, '그건 바둑판 길을 따라 꺾어 간 거리예요. 곧게 잇는 거리는 √{(x좌표의 차)² + (y좌표의 차)²}예요.'),
  ('세 변의 길이가 a, b, c인 삼각형에서 가장 긴 변의 길이가 c이고 a² + b² = c²이면 직각삼각형이다.', true, '피타고라스 정리의 역이에요. 거리 공식으로 세 변을 구한 뒤 이 관계를 확인해요.'),
  ('세 변의 길이가 a, b, c인 삼각형에서 가장 긴 변의 길이가 c이고 c² > a² + b²이면 예각삼각형이다.', false, 'c² > a² + b²이면 둔각삼각형, c² < a² + b²이면 예각삼각형이에요.'),
  ('두 점 A, B에서 같은 거리에 있는 점은 모두 선분 AB의 수직이등분선 위에 있다.', true, 'PA = PB인 점 P를 모으면 선분 AB의 수직이등분선이 돼요.'),
  ('좌표평면 위의 두 점 사이의 거리가 0이면 두 점은 같은 점이다.', true, '√{(x차)² + (y차)²} = 0이면 두 차가 모두 0이라 두 점이 같아요.'),
];

/// 거리 O/X: 흔한 실수(차를 더함 · 제곱을 빼먹음)와 비교.
ElemProblem _distOx(Random r) {
  while (true) {
    final (a, b) = _pt(r);
    final (c, d) = _pt(r);
    final dx = (c - a).abs(), dy = (d - b).abs();
    if (dx == 0 || dy == 0) continue;
    final s = dx * dx + dy * dy;
    final truth = r.nextBool();
    final wrongs = [(dx + dy) * (dx + dy), (dx * dx - dy * dy).abs(), s + 2 * dx, s - 1].where((w) => w > 0 && w != s).toList();
    final shown = truth ? s : pick(r, wrongs);
    return h1Ox('두 점 ${npt('A', a, b)}, ${npt('B', c, d)} 사이의 거리는 ${rad(shown)}이다.', truth,
        'AB = √{${par(c - a)}² + ${par(d - b)}²} = ${fyo(rad(s))}. 가로 차 $dx, 세로 차 ${feul(dy)} 두 변으로 하는 직각삼각형의 빗변이에요.');
  }
}

ElemProblem _lineDistChoice(Random r) {
  while (true) {
    final a = rnd(r, -9, 9), b = rnd(r, -9, 9);
    if (a == b || (a >= 0 && b >= 0)) continue;
    final ans = (a - b).abs();
    return h1Choice(r, '수직선 위의 두 점 A(${numText(a)}), B(${numText(b)}) 사이의 거리는?', '$ans',
        ['${(a + b).abs()}', '${a.abs() + b.abs() + 1}', '${ans + 1}', '${(ans - 1).abs()}', '${ans + 2}', '${ans + 3}'],
        '수직선에서 두 점 사이의 거리는 좌표의 차의 절댓값이에요. |${numText(b)} − ${par(a)}| = ${fyo(ans)}.');
  }
}

ElemProblem _distChoice(Random r) {
  while (true) {
    final (a, b) = _pt(r);
    final (c, d) = _pt(r);
    final dx = (c - a).abs(), dy = (d - b).abs();
    if (dx == 0 || dy == 0) continue;
    final s = dx * dx + dy * dy;
    return radChoice(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)} 사이의 거리는?', s, [(dx + dy) * (dx + dy), (dx * dx - dy * dy).abs()],
        'AB = √{${par(c - a)}² + ${par(d - b)}²} = √{${dx * dx} + ${dy * dy}} = ${fyo(rad(s))}. 근호 안의 수는 가장 작게 정리해요.');
  }
}

/// x축(또는 y축) 위의 같은 거리 점: 길이가 같은 두 벡터로 만든다.
(int, int, int, int, int) _equiAxis(Random r, {required bool onX}) {
  while (true) {
    final len = pick(r, kSameLength.keys.toList());
    final vs = kSameLength[len]!;
    final v1 = pick(r, vs), v2 = pick(r, vs);
    if (v1 == v2) continue;
    final p = rnd(r, -3, 3);
    final (px, py) = onX ? (p, 0) : (0, p);
    final a = px + v1.$1, b = py + v1.$2, c = px + v2.$1, d = py + v2.$2;
    // 축 방향 좌표가 같으면 축 위의 점이 하나로 정해지지 않는다.
    if (onX ? a == c : b == d) continue;
    if (a.abs() > 7 || b.abs() > 7 || c.abs() > 7 || d.abs() > 7) continue;
    return (p, a, b, c, d);
  }
}

ElemProblem _equiXChoice(Random r) {
  final (p, a, b, c, d) = _equiAxis(r, onX: true);
  final ans = pt(p, 0);
  return h1Choice(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에서 같은 거리에 있는 x축 위의 점 P의 좌표는?', ans,
      [pt(-p, 0), pt(0, p), pt(p + 1, 0), pt(p - 1, 0), pt(p + 2, 0), pt(p - 2, 0)],
      'P(x, 0)이라 하면 AP² = BP²에서 (x − ${par(a)})² + ${par(b)}² = (x − ${par(c)})² + ${par(d)}². x²이 지워져 일차방정식이 되고, 풀면 x = ${fyo(numText(p))}. 그래서 P${fyo(ans)}.');
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _distOx(r),
      2 => _lineDistChoice(r),
      3 => _distChoice(r),
      _ => _equiXChoice(r),
    };

const List<String> _shapes = ['직각삼각형', '이등변삼각형', '직각이등변삼각형', '정삼각형', '둔각삼각형'];

/// 삼각형 모양 판별: 직각이등변 · 직각 · 이등변(예각) · 둔각(부등변)만 낸다.
ElemProblem _shapeChoice(Random r) {
  while (true) {
    final kind = rnd(r, 0, 3);
    final (ax, ay) = _pt(r, -3, 3);
    late int bx, by, cx, cy;
    switch (kind) {
      case 0: // 직각이등변(∠A = 90°)
        final u = nz(r, -3, 3), v = rnd(r, -3, 3);
        bx = ax + u;
        by = ay + v;
        cx = ax - v;
        cy = ay + u;
      case 1: // 직각(부등변)
        final u = nz(r, -2, 2), v = rnd(r, -2, 2), k = rnd(r, 1, 2), m = rnd(r, 2, 3);
        if (k == m) continue;
        bx = ax + k * u;
        by = ay + k * v;
        cx = ax - m * v;
        cy = ay + m * u;
      case 2: // 이등변(예각)
        final len = pick(r, kSameLength.keys.toList());
        final v1 = pick(r, kSameLength[len]!), v2 = pick(r, kSameLength[len]!);
        if (v1 == v2 || v1.$1 * v2.$1 + v1.$2 * v2.$2 <= 0) continue;
        bx = ax + v1.$1;
        by = ay + v1.$2;
        cx = ax + v2.$1;
        cy = ay + v2.$2;
      default: // 둔각(부등변)
        bx = ax + rnd(r, -5, 5);
        by = ay + rnd(r, -5, 5);
        cx = ax + rnd(r, -5, 5);
        cy = ay + rnd(r, -5, 5);
    }
    final ab = dist2(ax, ay, bx, by), bc = dist2(bx, by, cx, cy), ca = dist2(cx, cy, ax, ay);
    if (ab == 0 || bc == 0 || ca == 0) continue;
    if ((bx - ax) * (cy - ay) - (by - ay) * (cx - ax) == 0) continue;
    final sides = [ab, bc, ca]..sort();
    final right = sides[0] + sides[1] == sides[2];
    final iso = ab == bc || bc == ca || ca == ab;
    final obtuse = sides[0] + sides[1] < sides[2];
    late String ans;
    if (right && iso) {
      ans = _shapes[2];
    } else if (right) {
      ans = _shapes[0];
    } else if (iso && !obtuse) {
      ans = _shapes[1];
    } else if (obtuse && !iso) {
      ans = _shapes[4];
    } else {
      continue;
    }
    if (kind == 3 && ans != _shapes[4]) continue;
    final why = StringBuffer('AB² = $ab, BC² = $bc, CA² = ${fyo(ca)} ');
    if (right) why.write('가장 긴 변의 제곱 ${fga(sides[2])} 나머지 두 변의 제곱의 합 ${sides[0]} + ${fwa(sides[1])} 같아 직각삼각형이에요. ');
    if (iso) why.write('두 변의 길이가 같아 이등변삼각형이기도 해요. ');
    if (!right && !iso) why.write('가장 긴 변의 제곱 ${fga(sides[2])} 나머지 두 변의 제곱의 합 ${sides[0] + sides[1]}보다 커서 둔각삼각형이에요. ');
    if (!right && iso) why.write('가장 긴 변의 제곱이 나머지 두 변의 제곱의 합보다 작아 예각인 이등변삼각형이에요. ');
    why.write('답은 ${fyo(ans)}');
    return h1Choice(r, '세 점 ${npt('A', ax, ay)}, ${npt('B', bx, by)}, ${feul(npt('C', cx, cy))} 꼭짓점으로 하는 삼각형 ABC는 어떤 삼각형인가?', ans,
        [..._shapes]..shuffle(r), '${why.toString().trim()}.');
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b) = _pt(r, -4, 4);
      final (u, v) = signedTriple(r);
      final c = a + u, d = b + v, len = isqrt(u * u + v * v)!;
      return numQ('두 점 ${npt('A', a, b)}, ${npt('B', c, d)} 사이의 거리는?', len,
          'AB = √{${par(u)}² + ${par(v)}²} = √{${u * u + v * v}} = ${fyo(len)}.');
    case 1:
      final (a, b) = _pt(r, -4, 4);
      final (u, v) = pick(r, kTriples);
      final c = a + (r.nextBool() ? u : -u), len = isqrt(u * u + v * v)!;
      return signedQ(r, '두 점 ${npt('A', a, b)}, B(${numText(c)}, k) 사이의 거리가 $len일 때, 모든 실수 k의 값의 합은?', 2 * b,
          '(${numText(c)} − ${par(a)})² + (k − ${par(b)})² = $len²에서 (k − ${par(b)})² = ${fira(v * v)} k = ${numText(b + v)} 또는 k = ${numText(b - v)}. 합은 ${fyo(numText(2 * b))}. '
          '오른쪽이 ${v * v} > 0이므로 서로 다른 두 해예요. 합만 필요하면 중심 $b에서 양쪽으로 같은 거리 $v만큼 떨어져 있으니, 두 해를 각각 구하지 않고도 합이 ${fyo('2 × ${par(b)}')}라고 알 수 있어요.');
    case 2:
      return _shapeChoice(r);
    default:
      while (true) {
        final a = rnd(r, -6, 6), c = rnd(r, -6, 6), b = rnd(r, -4, 4), d = rnd(r, -4, 4);
        if (a == c || (a + c).isOdd) continue;
        final onX = r.nextBool();
        final axis = onX ? 'x축' : 'y축';
        final (p1, q1, p2, q2) = onX ? (a, b, c, d) : (b, a, d, c);
        final m = (a + c) ~/ 2, minV = (a - c) * (a - c) ~/ 2 + b * b + d * d;
        final askMin = r.nextBool();
        final head = '두 점 ${npt('A', p1, q1)}, ${fwa(npt('B', p2, q2))} $axis 위의 점 P에 대하여 AP² + BP²';
        final why = 'P의 좌표를 ${onX ? '(t, 0)' : '(0, t)'}이라 하면 AP² + BP² = (t − ${par(a)})² + ${par(b)}² + (t − ${par(c)})² + ${par(d)}²은 t에 대한 이차식 2t²${_plus(-2 * (a + c), 't')} + …예요. '
            '이차식의 꼭짓점 t = ${fen(numText(m))} 두 점의 ${onX ? 'x' : 'y'}좌표의 평균이고, 그때 값은 ${fyo(minV)}';
        if (askMin) return numQ('$head의 최솟값은?', minV, '$why.');
        return signedQ(r, '$head의 값이 최소가 되도록 하는 점 P의 ${onX ? 'x' : 'y'}좌표는?', m, '$why.');
      }
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (k, a, b, c, d) = _equiAxis(r, onX: false);
      return signedQ(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에서 같은 거리에 있는 y축 위의 점 P(0, k)에 대하여 k의 값은?', k,
          'AP² = BP²에서 ${par(a)}² + (k − ${par(b)})² = ${par(c)}² + (k − ${par(d)})². k²이 지워지고 일차방정식을 풀면 k = ${fyo(numText(k))}.');
    case 1:
      while (true) {
        final len = pick(r, const [5, 10, 13, 25]);
        final vs = [...kSameLength[len]!]..shuffle(r);
        final v1 = vs[0], v2 = vs[1], v3 = vs[2];
        final (p, q) = _pt(r, -2, 2);
        if ((v2.$1 - v1.$1) * (v3.$2 - v1.$2) - (v2.$2 - v1.$2) * (v3.$1 - v1.$1) == 0) continue;
        final a = (p + v1.$1, q + v1.$2), b = (p + v2.$1, q + v2.$2), c = (p + v3.$1, q + v3.$2);
        return signedQ(r, '세 점 ${npt('A', a.$1, a.$2)}, ${npt('B', b.$1, b.$2)}, ${feul(npt('C', c.$1, c.$2))} 꼭짓점으로 하는 삼각형 ABC의 외심의 좌표를 (a, b)라 할 때, a + b의 값은?', p + q,
            '외심 P는 세 꼭짓점에서 같은 거리에 있어요. PA² = PB², PB² = PC²를 세우면 x², y²이 지워져 연립일차방정식이 되고, 풀면 P${fyo(pt(p, q))}. '
            '이때 PA² = PB² = PC² = ${fira(len)} 확인도 돼요. a + b = ${fyo(numText(p + q))}.');
      }
    case 2:
      while (true) {
        final (u, v) = pick(r, kTriples);
        final b = rnd(r, 1, v - 1), d = v - b;
        final a = rnd(r, -4, 4), c = a + (r.nextBool() ? u : -u);
        final len = isqrt(u * u + v * v)!;
        if (c.abs() > 12) continue;
        return numQ('두 점 ${npt('A', a, b)}, ${fwa(npt('B', c, d))} x축 위를 움직이는 점 P에 대하여 AP + PB의 최솟값은?', len,
            'B를 x축에 대하여 대칭이동한 점 B′${fen(pt(c, -d))} PB = PB′를 만족해요. AP + PB = AP + PB′ ≥ AB′이고, P가 선분 AB′ 위에 있을 때 같아져요. '
            'AB′ = √{${par(c - a)}² + ${b + d}²} = ${fyo(len)}.',
            figure: planeFig(points: [('A', a, b), ('B', c, d)]));
      }
    default:
      while (true) {
        final (x1, y1) = _pt(r, -3, 3);
        final dx = rnd(r, 1, 3), x2 = x1 + (r.nextBool() ? dx : -dx);
        final s = rnd(r, 1, 20), k = dx * dx + s;
        final t = sqrt(s).floor();
        final cnt = 2 * t + 1;
        return numQ('두 점 ${npt('A', x1, y1)}, B(${numText(x2)}, a) 사이의 거리가 ${rad(k)} 이하가 되도록 하는 정수 a의 개수는?', cnt,
            'AB² = ${par(x2 - x1)}² + (a − ${par(y1)})² ≤ ${fira(k)} (a − ${par(y1)})² ≤ ${fyo(s)}. 정수 ${fen('a − ${par(y1)}')} −$t부터 $t까지 $cnt개예요.');
      }
  }
}

final ElemTree _h1Line1 = manuscriptTree(
  id: '고1-직선-01',
  title: '두 점 사이의 거리',
  codes: _codes1,
  summary: '수직선 위 두 점 사이의 거리는 |b − a|, 좌표평면 위 두 점 사이의 거리는 √{(x₂ − x₁)² + (y₂ − y₁)²}예요. 중학교 피타고라스 정리를 좌표로 옮긴 거라서 '
      '세 변의 길이로 삼각형 모양을 판별하고, 같은 거리에 있는 점 · 거리의 최솟값까지 구할 수 있어요.',
  stages: [
    stage('고1-직선-01', 'check', _check, '개념 이해', 25, 'H1-LN-01-K', _t1Check),
    stage('고1-직선-01', 'compute', _c, '거리 · 모양 판별 · 제곱의 합 최소', 35, 'H1-LN-01-C', _t1Calc),
    stage('고1-직선-01', 'compute2', _c, '같은 거리의 점 · 외심 · 꺾인 길 최소', 45, 'H1-LN-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 선분의 내분점과 중점 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('선분 AB의 중점은 선분 AB를 1 : 1로 내분하는 점이다.', true, '중점은 두 끝점에서 같은 거리에 있으니 1 : 1로 나눈 점이에요.'),
  ('수직선 위의 두 점 A(a), B(b)에 대하여 선분 AB를 m : n으로 내분하는 점의 좌표는 {mb + na/m + n}이다. (단, m > 0, n > 0)', true, 'A에서 B 쪽으로 전체의 {m/m + n}만큼 간 자리라서 a + {m/m + n}(b − a) = {mb + na/m + n}이에요.'),
  ('선분 AB를 m : n으로 내분하는 점과 선분 BA를 m : n으로 내분하는 점은 항상 같다.', false, 'BA를 m : n으로 내분하는 점은 AB를 n : m으로 내분하는 점이에요. m ≠ n이면 서로 달라요.'),
  ('선분 AB를 m : n으로 내분하는 점은 m > n이면 A보다 B에 더 가깝다.', true, 'AP : PB = m : n에서 m > n이면 PB가 더 짧으니 B에 가까워요.'),
  ('삼각형의 무게중심은 세 중선의 교점이다.', true, '세 중선은 한 점에서 만나고, 그 점이 무게중심이에요.'),
  ('삼각형의 무게중심은 각 중선을 꼭짓점으로부터 1 : 2로 내분한다.', false, '꼭짓점으로부터 2 : 1로 내분해요. 꼭짓점 쪽이 더 길어요.'),
  ('세 점 A(x₁, y₁), B(x₂, y₂), C(x₃, y₃)을 꼭짓점으로 하는 삼각형의 무게중심의 좌표는 ({x₁ + x₂ + x₃/3}, {y₁ + y₂ + y₃/3})이다.', true, '중선을 2 : 1로 내분하는 점을 계산하면 세 좌표의 평균이 나와요.'),
  ('삼각형의 세 변의 중점을 이어 만든 삼각형의 무게중심은 원래 삼각형의 무게중심과 같다.', true, '세 중점의 좌표를 더하면 원래 세 꼭짓점의 좌표의 합과 같아서 평균도 같아요.'),
  ('평행사변형의 두 대각선의 중점은 일치한다.', true, '평행사변형의 두 대각선은 서로를 이등분해서 중점이 같아요.'),
  ('선분 AB를 내분하는 점은 선분 AB의 연장선 위에 있을 수도 있다.', false, '내분점은 늘 두 끝점 사이, 선분 AB 위에 있어요. 연장선 위의 점은 외분점이라 부르고 참고로만 다뤄요.'),
];

/// 서로소이고 서로 다른 비 m : n (1~4).
(int, int) _ratio(Random r) {
  while (true) {
    final m = rnd(r, 1, 4), n = rnd(r, 1, 4);
    if (m != n && gcd(m, n) == 1) return (m, n);
  }
}

String _rt(int m, int n) => '$m : $n';

ElemProblem _midChoice(Random r) {
  while (true) {
    final (a, b) = _pt(r, -6, 6);
    final (c, d) = _pt(r, -6, 6);
    if ((a + c).isOdd || (b + d).isOdd || (a == c && b == d)) continue;
    final mx = (a + c) ~/ 2, my = (b + d) ~/ 2;
    final ans = pt(mx, my);
    return h1Choice(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 선분 AB의 중점의 좌표는?', ans,
        [pt(a + c, b + d), ptq(Fr(c - a, 2), Fr(d - b, 2)), pt(my, mx), pt(mx + 1, my), pt(mx, my - 1), pt(mx - 1, my + 1), pt(mx + 1, my + 1), pt(mx - 1, my), pt(mx, my + 1)],
        '중점은 두 끝점의 좌표를 각각 더해 2로 나눠요. ({${numText(a)} + ${par(c)}/2}, {${numText(b)} + ${par(d)}/2}) = ${fyo(ans)}.');
  }
}

ElemProblem _lineDivChoice(Random r) {
  final (m, n) = _ratio(r);
  final a = rnd(r, -6, 4), t = nz(r, -2, 2);
  final b = a + (m + n) * t, x = a + m * t;
  return frChoice(r, '수직선 위의 두 점 A(${numText(a)}), B(${numText(b)})에 대하여 선분 AB를 ${fro(_rt(m, n))} 내분하는 점 P의 좌표는?', fi(x),
      [fi(a + n * t), Fr(a + b, 2), Fr(m * a + n * b, m + n), fi(b - m * t)],
      'P = {$m × ${par(b)} + $n × ${par(a)}/$m + $n} = ${fyo(numText(x))}. m은 B에, n은 A에 곱해요(가까운 쪽 끝점에 큰 수가 곱해지지 않아요).');
}

ElemProblem _divOx(Random r) {
  final (m, n) = _ratio(r);
  final (a, b) = _pt(r, -4, 4);
  final tx = nz(r, -2, 2), ty = rnd(r, -2, 2);
  final c = a + (m + n) * tx, d = b + (m + n) * ty;
  final truth = r.nextBool();
  final px = a + (truth ? m : n) * tx, py = b + (truth ? m : n) * ty;
  return h1Ox('두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 점 ${fen(npt('P', px, py))} 선분 AB를 ${fro(_rt(m, n))} 내분하는 점이다.', truth,
      '선분 AB를 ${fro(_rt(m, n))} 내분하는 점은 ({$m × ${par(c)} + $n × ${par(a)}/${m + n}}, {$m × ${par(d)} + $n × ${par(b)}/${m + n}}) = ${fyo(pt(a + m * tx, b + m * ty))}.'
      '${truth ? '' : ' 주어진 점은 ${fro(_rt(n, m))} 내분하는 점이에요.'}');
}

ElemProblem _centroidChoice(Random r) {
  while (true) {
    final (a, b) = _pt(r);
    final (c, d) = _pt(r);
    final (e, f) = _pt(r);
    if ((c - a) * (f - b) - (d - b) * (e - a) == 0) continue;
    final sx = a + c + e, sy = b + d + f;
    if (sx % 3 != 0 || sy % 3 != 0) continue;
    final gx = sx ~/ 3, gy = sy ~/ 3;
    final ans = pt(gx, gy);
    return h1Choice(r, '세 점 ${npt('A', a, b)}, ${npt('B', c, d)}, ${feul(npt('C', e, f))} 꼭짓점으로 하는 삼각형 ABC의 무게중심의 좌표는?', ans,
        [pt(sx, sy), ptq(Fr(sx, 2), Fr(sy, 2)), pt(gy, gx), pt(gx + 1, gy), pt(gx, gy + 1), pt(gx - 1, gy - 1), pt(gx - 1, gy), pt(gx, gy - 1), pt(gx + 1, gy + 1)],
        '무게중심은 세 꼭짓점의 좌표의 평균이에요. ({${numText(sx)}/3}, {${numText(sy)}/3}) = ${fyo(ans)}.');
  }
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _midChoice(r),
      2 => _lineDivChoice(r),
      3 => _divOx(r),
      _ => _centroidChoice(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (m, n) = _ratio(r);
      final (a, b) = _pt(r, -4, 4);
      final tx = nz(r, -2, 2), ty = nz(r, -2, 2);
      final c = a + (m + n) * tx, d = b + (m + n) * ty;
      final px = a + m * tx, py = b + m * ty;
      return signedQ(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 선분 AB를 ${fro(_rt(m, n))} 내분하는 점의 좌표를 (p, q)라 할 때, p + q의 값은?', px + py,
          'p = {$m × ${par(c)} + $n × ${par(a)}/${m + n}} = ${numText(px)}, q = {$m × ${par(d)} + $n × ${par(b)}/${m + n}} = ${fira(numText(py))} p + q = ${fyo(numText(px + py))}.');
    case 1:
      while (true) {
        final (a, b) = _pt(r);
        final (c, d) = _pt(r);
        final (gx, gy) = _pt(r, -3, 3);
        final x = 3 * gx - a - c, y = 3 * gy - b - d;
        if ((c - a) * (y - b) - (d - b) * (x - a) == 0) continue;
        return signedQ(r, '세 점 ${npt('A', a, b)}, ${npt('B', c, d)}, C(x, y)를 꼭짓점으로 하는 삼각형 ABC의 무게중심이 ${npt('G', gx, gy)}일 때, x + y의 값은?', x + y,
            '{${numText(a)} + ${par(c)} + x/3} = ${numText(gx)}에서 x = ${numText(x)}, {${numText(b)} + ${par(d)} + y/3} = ${numText(gy)}에서 y = ${fyo(numText(y))}. x + y = ${fyo(numText(x + y))}.');
      }
    case 2:
      while (true) {
        final (a, b) = _pt(r);
        final (c, d) = _pt(r);
        final (e, f) = _pt(r);
        if ((c - a) * (f - b) - (d - b) * (e - a) == 0) continue;
        final px = a + e - c, py = b + f - d;
        return signedQ(r, '네 점 ${npt('A', a, b)}, ${npt('B', c, d)}, ${npt('C', e, f)}, D를 꼭짓점으로 하는 평행사변형 ABCD에서 점 D의 좌표를 (p, q)라 할 때, p + q의 값은?', px + py,
            '평행사변형의 두 대각선 AC, BD의 중점이 같아요. A + C = B + D에서 D = (${numText(a)} + ${par(e)} − ${par(c)}, ${numText(b)} + ${par(f)} − ${par(d)}) = ${fyo(pt(px, py))}. p + q = ${fyo(numText(px + py))}.');
      }
    default:
      final (m, n) = _ratio(r);
      final s = rnd(r, 1, 2);
      final onY = r.nextBool();
      final u = rnd(r, -4, 4), v = rnd(r, -4, 4);
      // y축(x = 0) 또는 x축(y = 0)이 선분을 m : n으로 나눈다.
      final (a, b, c, d) = onY ? (-m * s, u, n * s, v) : (u, -m * s, v, n * s);
      final ans = _rt(m, n);
      final axis = onY ? 'y축' : 'x축';
      return h1Choice(r, '두 점 ${npt('A', a, b)}, ${feul(npt('B', c, d))} 이은 선분 AB와 $axis의 교점을 P라 할 때, AP : PB는?', ans,
          [for (final (p, q) in [(n, m), (1, 1), (m + 1, n), (m, n + 1), (1, 2), (2, 1), (1, 3), (3, 1), (2, 3), (3, 2)]) _rt(p ~/ gcd(p, q), q ~/ gcd(p, q))],
          'P가 $axis 위에 있으니 P의 ${onY ? 'x' : 'y'}좌표가 0이에요. AP : PB = k : l이라 하면 {k × ${par(onY ? c : d)} + l × ${par(onY ? a : b)}/k + l} = 0에서 k : l = ${m * s} : ${n * s} = ${fyo(ans)}. '
          '${onY ? 'x' : 'y'}좌표의 크기 ${m * s}, ${n * s}의 비를 바로 읽어도 돼요.');
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (m, n) = _ratio(r);
      final a = rnd(r, -4, 4), c = rnd(r, -4, 4), u = nz(r, -2, 2);
      final d = c - n * u, k = a + m * u;
      return signedQ(r, '두 점 A(${numText(a)}, k), ${npt('B', c, d)}에 대하여 선분 AB를 ${fro(_rt(m, n))} 내분하는 점이 직선 y = x 위에 있을 때, k의 값은?', k,
          '내분점은 ({$m × ${par(c)} + $n × ${par(a)}/${m + n}}, {$m × ${par(d)} + ${coefOf(n, 'k')}/${m + n}})이에요. x좌표 = y좌표에서 ${numText(m * c + n * a)} = ${numText(m * d)}${_plus(n, 'k')}, k = ${fyo(numText(k))}.');
    case 1:
      while (true) {
        final ax = 2 * rnd(r, -2, 2) + rnd(r, 0, 1), ay = 2 * rnd(r, -2, 2) + rnd(r, 0, 1);
        final bx = ax + 2 * rnd(r, -2, 2), by = ay + 2 * rnd(r, -2, 2), cx = ax + 2 * rnd(r, -2, 2), cy = ay + 2 * rnd(r, -2, 2);
        if ((bx - ax) * (cy - ay) - (by - ay) * (cx - ax) == 0) continue;
        final d = ((ax + bx) ~/ 2, (ay + by) ~/ 2), e = ((bx + cx) ~/ 2, (by + cy) ~/ 2), f = ((cx + ax) ~/ 2, (cy + ay) ~/ 2);
        final lead = '삼각형 ABC의 세 변 AB, BC, CA의 중점이 각각 ${npt('D', d.$1, d.$2)}, ${npt('E', e.$1, e.$2)}, ${npt('F', f.$1, f.$2)}일 때,';
        if (r.nextBool()) {
          final sx = ax + bx + cx, sy = ay + by + cy;
          if (sx % 3 != 0 || sy % 3 != 0) continue;
          return signedQ(r, '$lead 삼각형 ABC의 무게중심의 좌표를 (p, q)라 하면 p + q의 값은?', (sx + sy) ~/ 3,
              '세 중점의 좌표의 합은 세 꼭짓점의 좌표의 합과 같아요(각 꼭짓점이 두 번씩 더해지고 2로 나눠지니까요). 그래서 삼각형 DEF의 무게중심이 곧 삼각형 ABC의 무게중심이에요. '
              '({${numText(sx)}/3}, {${numText(sy)}/3})에서 p + q = ${fyo(numText((sx + sy) ~/ 3))}.');
        }
        return signedQ(r, '$lead 점 A의 좌표를 (p, q)라 하면 p + q의 값은?', ax + ay,
            'D + F − E = {(A + B) + (C + A) − (B + C)/2} = A예요. 그래서 A = (${numText(d.$1)} + ${par(f.$1)} − ${par(e.$1)}, ${numText(d.$2)} + ${par(f.$2)} − ${par(e.$2)}) = ${fyo(pt(ax, ay))}. '
            'p + q = ${fyo(numText(ax + ay))}. 사각형 ADEF가 평행사변형이라고 봐도 같아요.');
      }
    case 2:
      final (m, n) = _ratio(r);
      final (a, b) = _pt(r, -4, 4);
      final tx = nz(r, -2, 2), ty = nz(r, -2, 2);
      final c = a + (m + n) * tx, d = b + (m + n) * ty;
      final px = a + m * tx, py = b + m * ty;
      // nAP = mPB  ⇔  AP : PB = m : n
      return signedQ(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 선분 AB 위의 점 P가 ${n == 1 ? '' : n}AP = ${m == 1 ? '' : m}PB를 만족시킨다. 점 P의 좌표를 (p, q)라 할 때, p + q의 값은?', px + py,
          '${n == 1 ? '' : n}AP = ${m == 1 ? '' : m}PB이면 AP : PB = ${fyo(_rt(m, n))}(${fro(_rt(n, m))} 읽지 않게 조심해요). P는 선분 AB를 ${fro(_rt(m, n))} 내분하는 점이라 '
          'P = ${fyo(pt(px, py))}. p + q = ${fyo(numText(px + py))}.');
    default:
      while (true) {
        final len = pick(r, const [5, 10, 13, 25]);
        final vs = kSameLength[len]!;
        final v1 = pick(r, vs), v2 = pick(r, vs);
        final k = rnd(r, 1, 3), m = rnd(r, 1, 3);
        if (k == m || v1 == v2 || v1.$1 * v2.$2 - v1.$2 * v2.$1 == 0) continue;
        final (ax, ay) = _pt(r, -2, 2);
        final bx = ax + k * v1.$1, by = ay + k * v1.$2, cx = ax + m * v2.$1, cy = ay + m * v2.$2;
        // BD : DC = AB : AC = k : m
        final nx = m * bx + k * cx, ny = m * by + k * cy;
        if (nx % (k + m) != 0 || ny % (k + m) != 0) continue;
        final dx = nx ~/ (k + m), dy = ny ~/ (k + m);
        final ab = rad(k * k * len), ac = rad(m * m * len);
        return signedQ(r, '세 점 ${npt('A', ax, ay)}, ${npt('B', bx, by)}, ${feul(npt('C', cx, cy))} 꼭짓점으로 하는 삼각형 ABC에서 ∠A의 이등분선이 변 BC와 만나는 점을 D(p, q)라 할 때, p + q의 값은?', dx + dy,
            'AB = $ab, AC = ${fira(ac)} 각의 이등분선의 성질에서 BD : DC = AB : AC = ${fyo(_rt(k, m))}. D는 선분 BC를 ${fro(_rt(k, m))} 내분하는 점이라 '
            'D = ({$k × ${par(cx)} + $m × ${par(bx)}/${k + m}}, {$k × ${par(cy)} + $m × ${par(by)}/${k + m}}) = ${fyo(pt(dx, dy))}. p + q = ${fyo(numText(dx + dy))}.');
      }
  }
}

final ElemTree _h1Line2 = manuscriptTree(
  id: '고1-직선-02',
  title: '선분의 내분점과 중점',
  codes: _codes2,
  summary: '선분 AB를 m : n으로 내분하는 점은 ({mx₂ + nx₁/m + n}, {my₂ + ny₁/m + n})이고, 중점은 1 : 1로 내분하는 점이에요. '
      '삼각형의 무게중심은 세 꼭짓점의 좌표의 평균이고, 중학교에서 배운 「중선을 2 : 1로 나누는 점」을 좌표로 계산한 거예요.',
  stages: [
    stage('고1-직선-02', 'check', _check, '개념 이해', 25, 'H1-LN-02-K', _t2Check),
    stage('고1-직선-02', 'compute', _c, '내분점 · 무게중심 · 평행사변형', 35, 'H1-LN-02-C', _t2Calc),
    stage('고1-직선-02', 'compute2', _c, '조건을 만족하는 내분점 · 중점 삼각형 · 각의 이등분선', 45, 'H1-LN-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 직선의 방정식 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('기울기가 m이고 점 (x₁, y₁)을 지나는 직선의 방정식은 y − y₁ = m(x − x₁)이다.', true, '직선 위의 점 (x, y)와 (x₁, y₁)을 이은 기울기가 늘 m이라서 {y − y₁/x − x₁} = m이에요.'),
  ('x축에 평행한 직선의 기울기는 0이다.', true, 'x값이 변해도 y값이 그대로라서 기울기가 0이에요. 방정식은 y = k 꼴이에요.'),
  ('y축에 평행한 직선은 기울기를 정할 수 없고, 방정식은 x = k 꼴이다.', true, 'x값의 증가량이 0이라 기울기를 나눗셈으로 정할 수 없어요.'),
  ('좌표평면 위의 모든 직선은 y = mx + n 꼴로 나타낼 수 있다.', false, 'x = 2처럼 y축에 평행한 직선은 y = mx + n 꼴로 쓸 수 없어요. 그래서 ax + by + c = 0 꼴(일반형)을 함께 써요.'),
  ('x, y에 대한 일차방정식 ax + by + c = 0 (a, b는 동시에 0이 아님)이 나타내는 도형은 항상 직선이다.', true, 'b ≠ 0이면 y = −{a/b}x − {c/b}, b = 0이면 x = −{c/a}라서 모두 직선이에요.'),
  ('직선 ax + by + c = 0에서 a ≠ 0, b = 0이면 y축에 평행한 직선이다.', true, 'ax + c = 0, 곧 x = −{c/a} 꼴이라 y축에 평행해요.'),
  ('x절편이 a, y절편이 b인 직선의 방정식은 {x/a} + {y/b} = 1이다. (단, ab ≠ 0)', true, '두 점 (a, 0), (0, b)를 넣어 보면 모두 식을 만족해요.'),
  ('서로 다른 두 점을 지나는 직선은 오직 하나뿐이다.', true, '두 점이 정해지면 기울기와 지나는 점이 정해져서 직선이 하나로 정해져요.'),
  ('기울기가 음수인 직선은 x값이 커질 때 y값도 커진다.', false, '기울기가 음수면 x값이 커질수록 y값은 작아져요. 오른쪽 아래로 내려가는 직선이에요.'),
  ('직선 y = 3은 x축에 수직이다.', false, 'y = 3은 x축에 평행한 직선이에요. x축에 수직인 직선은 x = k 꼴이에요.'),
  ('중학교에서 배운 일차함수 y = ax + b의 그래프는 기울기가 a, y절편이 b인 직선이다.', true, '고등학교에서는 이 식을 직선의 방정식으로 다시 읽어요.'),
];

const List<Fr> _slopes = [Fr.c(2, 1), Fr.c(3, 1), Fr.c(-2, 1), Fr.c(-1, 1), Fr.c(1, 1), Fr.c(-3, 1), Fr.c(1, 2), Fr.c(-1, 2), Fr.c(2, 3), Fr.c(-3, 2), Fr.c(1, 3), Fr.c(-2, 3)];

ElemProblem _pointSlopeChoice(Random r) {
  final m = pick(r, _slopes);
  final p = rnd(r, -4, 4) * m.d, q = rnd(r, -5, 5);
  final n = fi(q) - m * fi(p);
  final ans = yLine(m, n);
  return h1Choice(r, '점 ${feul(pt(p, q))} 지나고 기울기가 ${m.text}인 직선의 방정식은?', ans,
      [yLine(m, fi(q) + m * fi(p)), yLine(-m, fi(q) + m * fi(p)), yLine(m, fi(p) - m * fi(q)), yLine(m, n + fi(1)), yLine(m, n - fi(1)), yLine(fi(1) / m, n), yLine(m, n + fi(2)), yLine(m, n - fi(2)), yLine(-m, n + fi(1)), yLine(m * fi(2), n)],
      'y − ${par(q)} = ${feul('${m.text}(x − ${par(p)})')} 정리하면 ${fyo(ans)}.');
}

ElemProblem _slopeOx(Random r) {
  while (true) {
    final (a, b) = _pt(r);
    final (c, d) = _pt(r);
    if (a == c || b == d || (d - b).abs() == (c - a).abs()) continue;
    final m = Fr(d - b, c - a);
    final truth = r.nextBool();
    final shown = truth ? m : (r.nextBool() ? Fr(c - a, d - b) : -m);
    return h1Ox('두 점 ${npt('A', a, b)}, ${feul(npt('B', c, d))} 지나는 직선의 기울기는 ${shown.text}이다.', truth,
        '기울기는 {y값의 증가량/x값의 증가량} = {${numText(d)} − ${par(b)}/${numText(c)} − ${par(a)}} = ${fyo(m.text)}.${truth ? '' : ' 분자와 분모를 바꾸거나 부호를 놓치지 않게 해요.'}');
  }
}

ElemProblem _interceptChoice(Random r) {
  while (true) {
    final p = nz(r, -6, 6), q = nz(r, -6, 6);
    if (p.abs() == q.abs()) continue;
    final ans = yLine(Fr(-q, p), fi(q));
    return h1Choice(r, 'x절편이 ${numText(p)}, y절편이 ${numText(q)}인 직선의 방정식은?', ans,
        [yLine(Fr(q, p), fi(q)), yLine(Fr(-p, q), fi(q)), yLine(Fr(-q, p), fi(p)), yLine(Fr(p, q), fi(p)), yLine(Fr(-q, p), fi(-q)), yLine(Fr(q, p), fi(-q))],
        '두 점 (${numText(p)}, 0), ${feul('(0, ${numText(q)})')} 지나요. 기울기는 {${numText(q)} − 0/0 − ${par(p)}} = ${fira(Fr(-q, p).text)} ${fyo(ans)}. {x/${numText(p)}} + {y/${numText(q)}} = 1을 정리해도 같아요.');
  }
}

ElemProblem _generalOx(Random r) {
  while (true) {
    final a = nz(r, -4, 4), b = nz(r, -4, 4), c = nz(r, -8, 8);
    if (gcd(gcd(a.abs(), b.abs()), c.abs()) != 1) continue;
    final kind = rnd(r, 0, 2);
    final truth = r.nextBool();
    final line = gen3(a, b, c);
    switch (kind) {
      case 0:
        final m = Fr(-a, b);
        if (m == Fr(a, b)) continue;
        final shown = truth ? m : Fr(a, b);
        return h1Ox('직선 $line의 기울기는 ${shown.text}이다.', truth,
            '${coefOf(b, 'y')} = ${lin(-a, -c)}에서 y = ${yLine(m, Fr(-c, b)).substring(4)}. 기울기는 −{a/b} = ${fyo(m.text)}.');
      case 1:
        final y0 = Fr(-c, b);
        final shown = truth ? y0 : Fr(c, b);
        return h1Ox('직선 $line의 y절편은 ${shown.text}이다.', truth, 'x = 0을 넣으면 ${coefOf(b, 'y')}${tail(c)} = 0, y = ${fyo(y0.text)}.');
      default:
        final x0 = Fr(-c, a);
        final shown = truth ? x0 : Fr(-c, b);
        if (x0 == Fr(-c, b)) continue;
        return h1Ox('직선 $line의 x절편은 ${shown.text}이다.', truth, 'y = 0을 넣으면 ${coefOf(a, 'x')}${tail(c)} = 0, x = ${fyo(x0.text)}.');
    }
  }
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _pointSlopeChoice(r),
      2 => _slopeOx(r),
      3 => _interceptChoice(r),
      _ => _generalOx(r),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b) = _pt(r, -4, 4);
      final m = nz(r, -3, 3), u = nz(r, -3, 3);
      final c = a + u, d = b + m * u, n = b - m * a;
      return signedQ(r, '두 점 ${npt('A', a, b)}, ${feul(npt('B', c, d))} 지나는 직선의 방정식을 y = mx + n이라 할 때, m + n의 값은?', m + n,
          '기울기 m = {${numText(d)} − ${par(b)}/${numText(c)} − ${par(a)}} = ${fyo(numText(m))}. 점 A를 넣으면 ${numText(b)} = ${numText(m)} × ${par(a)} + n, n = ${fyo(numText(n))}. m + n = ${fyo(numText(m + n))}.');
    case 1:
      final p = nz(r, -6, 6), q = nz(r, -6, 6);
      final (a, b, c) = normLine(q, p, -p * q);
      return signedQ(r, '직선 ${gen3(a, b, c)}의 x절편을 p, y절편을 q라 할 때, p + q의 값은?', p + q,
          'y = 0을 넣으면 x = ${numText(p)}, x = 0을 넣으면 y = ${fyo(numText(q))}. p + q = ${fyo(numText(p + q))}.');
    case 2:
      while (true) {
        final (x1, y1) = _pt(r, -4, 4);
        final u = nz(r, -3, 3), v = rnd(r, -3, 3), s = rnd(r, 2, 3) * (r.nextBool() ? 1 : -1);
        final x2 = x1 + u, k = y1 + v, x3 = x1 + s * u, y3 = y1 + s * v;
        if (x3.abs() > 9 || y3.abs() > 9) continue;
        return signedQ(r, '세 점 ${npt('A', x1, y1)}, B(${numText(x2)}, k), ${fga(npt('C', x3, y3))} 한 직선 위에 있을 때, k의 값은?', k,
            '직선 AB와 직선 AC의 기울기가 같아야 해요. {k − ${par(y1)}/${numText(x2)} − ${par(x1)}} = {${numText(y3)} − ${par(y1)}/${numText(x3)} − ${par(x1)}} = ${fira(Fr(v, u).text)} k = ${fyo(numText(k))}.');
      }
    default:
      while (true) {
        final p = nz(r, -8, 8), q = nz(r, -8, 8);
        if ((p * q).isOdd) continue;
        final (a, b, c) = normLine(q, p, -p * q);
        final area = (p * q).abs() ~/ 2;
        return numQ('직선 ${fwa(gen3(a, b, c))} x축, y축으로 둘러싸인 부분의 넓이는?', area,
            'x절편 ${numText(p)}, y절편 ${fyo(numText(q))} 두 축과 직선이 만드는 직각삼각형의 넓이는 {1/2} × ${p.abs()} × ${q.abs()} = ${fyo(area)}.');
      }
  }
}

const List<String> _quads = ['제1사분면', '제2사분면', '제3사분면', '제4사분면', '모든 사분면'];

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final (p, q) = _pt(r, -4, 4);
        final a1 = rnd(r, -3, 3), b1 = rnd(r, -3, 3), a2 = rnd(r, -2, 2), b2 = rnd(r, -2, 2);
        if (a1 * b2 - a2 * b1 == 0 || (a1 == 0 && b1 == 0) || (a2 == 0 && b2 == 0)) continue;
        if (a2 == 0 || b2 == 0 || a1 == 0 || b1 == 0) continue;
        final c1 = -a1 * p - b1 * q, c2 = -a2 * p - b2 * q;
        // (a1 + a2 k)x + (b1 + b2 k)y + (c1 + c2 k) = 0
        final cTerm = c2 == 0 ? tail(c1) : (c1 == 0 ? _plus(c2, 'k') : ' + (${lin(c2, c1, 'k')})');
        final line = '(${lin(a2, a1, 'k')})x + (${lin(b2, b1, 'k')})y$cTerm = 0';
        return signedQ(r, '직선 ${fga(line)} 실수 k의 값에 관계없이 항상 점 (p, q)를 지날 때, p + q의 값은?', p + q,
            'k에 대하여 정리하면 (${gen3(a1, b1, c1).replaceAll(' = 0', '')}) + k(${gen3(a2, b2, c2).replaceAll(' = 0', '')}) = 0이에요. k의 값에 관계없이 성립하려면 두 괄호가 모두 0이어야 해요(k에 대한 항등식). '
            '두 직선 ${gen3(a1, b1, c1)}, ${gen3(a2, b2, c2)}의 교점을 구하면 ${fyo(pt(p, q))}. p + q = ${fyo(numText(p + q))}.');
      }
    case 1:
      final pairs = rnd(r, 0, 2);
      final s1 = r.nextBool() ? 1 : -1, s2 = r.nextBool() ? 1 : -1;
      // ab · bc · ac 중 두 조건에서 기울기 −a/b, y절편 −c/b의 부호를 정한다.
      late String cond;
      late int slopeSign, interSign;
      switch (pairs) {
        case 0: // ab, bc
          cond = 'ab ${s1 > 0 ? '>' : '<'} 0, bc ${s2 > 0 ? '>' : '<'} 0';
          slopeSign = -s1;
          interSign = -s2;
        case 1: // ab, ac → bc 부호 = ab·ac 부호
          cond = 'ab ${s1 > 0 ? '>' : '<'} 0, ac ${s2 > 0 ? '>' : '<'} 0';
          slopeSign = -s1;
          interSign = -(s1 * s2);
        default: // ac, bc → ab 부호 = ac·bc 부호
          cond = 'ac ${s1 > 0 ? '>' : '<'} 0, bc ${s2 > 0 ? '>' : '<'} 0';
          slopeSign = -(s1 * s2);
          interSign = -s2;
      }
      // 기울기 부호와 y절편 부호로 지나지 않는 사분면이 정해진다.
      final miss = slopeSign > 0 ? (interSign > 0 ? 4 : 2) : (interSign > 0 ? 3 : 1);
      final ans = _quads[miss - 1];
      return h1Choice(r, '세 실수 a, b, c에 대하여 $cond일 때, 직선 ax + by + c = 0이 지나지 않는 사분면은?', ans, [..._quads]..shuffle(r),
          'y = −{a/b}x − {c/b}로 바꿔요. 기울기 −{a/b}는 ${slopeSign > 0 ? '양수' : '음수'}, y절편 −{c/b}는 ${interSign > 0 ? '양수' : '음수'}예요. '
          '그래프를 그려 보면 ${fen(ans)} 지나지 않아요.');
    case 2:
      while (true) {
        final (a, b) = _pt(r);
        final (c, d) = _pt(r);
        if (a == c || b == d) continue;
        final m = Fr(d - b, c - a);
        final x0 = fi(a) - fi(b) / m;
        final yInt = fi(b) - m * fi(a);
        return frChoice(r, '두 점 ${npt('A', a, b)}, ${feul(npt('B', c, d))} 지나는 직선이 x축과 만나는 점의 x좌표는?', x0,
            [yInt, fi(a) + fi(b) / m, fi(b) - fi(a) / m, -x0],
            '기울기는 ${fira(m.text)} 직선은 ${fyo(yLine(m, yInt))}. y = 0을 넣으면 x = ${fyo(x0.text)}.');
      }
    default:
      while (true) {
        final a1 = rnd(r, -3, 3), a2 = rnd(r, -3, 3), b2 = rnd(r, -3, 4), c1 = rnd(r, -3, 4);
        // A(a1, a2), B(k, b2), C(c1, k): (b2 − a2)(c1 − a1) = (k − a1)(k − a2)
        final cst = a1 * a2 - (b2 - a2) * (c1 - a1);
        final sum = a1 + a2;
        final disc = sum * sum - 4 * cst;
        if (disc <= 0 || b2 == a2 || c1 == a1) continue;
        return signedQ(r, '세 점 ${npt('A', a1, a2)}, B(k, ${numText(b2)}), C(${numText(c1)}, k)가 삼각형을 이루지 않도록 하는 모든 실수 k의 값의 합은?', sum,
            '세 점이 삼각형을 이루지 않으려면 한 직선 위에 있어야 해요. 직선 AB, AC의 기울기가 같다는 식을 정리하면 (k − ${par(a1)})(k − ${par(a2)}) = ${par(b2 - a2)} × ${par(c1 - a1)}, 곧 ${quad(-sum, cst, 'k')} = 0이에요. '
            '이 이차방정식의 판별식이 양수라 서로 다른 두 실근이 있고, 근과 계수의 관계에서 합은 ${fyo(numText(sum))}.');
      }
  }
}

final ElemTree _h1Line3 = manuscriptTree(
  id: '고1-직선-03',
  title: '직선의 방정식',
  codes: _codes3,
  summary: '기울기 m과 한 점 (x₁, y₁)이 정해지면 y − y₁ = m(x − x₁), 두 점이 정해지면 기울기부터 구해요. 모든 직선은 일반형 ax + by + c = 0으로 쓸 수 있고, '
      '중학교 일차함수 y = ax + b는 그중 y축에 평행하지 않은 직선이에요. k가 들어 있는 직선은 k에 대하여 정리해 정점을 찾아요.',
  stages: [
    stage('고1-직선-03', 'check', _check, '개념 이해', 25, 'H1-LN-03-K', _t3Check),
    stage('고1-직선-03', 'compute', _c, '두 점 · 절편 · 한 직선 위의 점 · 넓이', 35, 'H1-LN-03-C', _t3Calc),
    stage('고1-직선-03', 'compute2', _c, '정점 · 계수의 부호 · x절편 · 삼각형이 안 되는 조건', 45, 'H1-LN-03-D', _t3Deep),
  ],
);

// ───────────────────────── 04 두 직선의 위치 관계 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('두 직선 y = mx + n, y = m′x + n′이 평행하면 m = m′, n ≠ n′이다.', true, '기울기가 같고 y절편이 달라야 평행해요. y절편까지 같으면 일치해요.'),
  ('기울기가 같은 두 직선은 항상 평행하다.', false, 'y절편까지 같으면 두 직선은 일치해요. 평행은 기울기가 같고 y절편이 다를 때예요.'),
  ('두 직선 y = mx + n, y = m′x + n′이 서로 수직이면 mm′ = −1이다.', true, '기울기의 곱이 −1이면 수직, 수직이면 기울기의 곱이 −1이에요.'),
  ('x축에 평행한 직선과 y축에 평행한 직선은 서로 수직이다.', true, 'y = k와 x = l은 수직이에요. 이 경우는 기울기의 곱으로 판단할 수 없어서 일반형을 써요.'),
  ('두 직선 ax + by + c = 0, a′x + b′y + c′ = 0이 서로 수직일 조건은 aa′ + bb′ = 0이다.', true, '일반형의 수직 조건이에요. 한 직선이 y축에 평행해도 그대로 쓸 수 있어요.'),
  ('두 직선 ax + by + c = 0, a′x + b′y + c′ = 0이 서로 수직일 조건은 ab′ − a′b = 0이다.', false, 'ab′ − a′b = 0은 평행하거나 일치할 조건이에요. 수직 조건은 aa′ + bb′ = 0이에요.'),
  ('기울기의 곱이 −1인 두 직선은 한 점에서 만난다.', true, '수직인 두 직선은 기울기가 다르니 한 점에서 만나요.'),
  ('두 직선 y = mx + n, y = m′x + n′이 한 점에서 만나려면 m ≠ m′이어야 한다.', true, '기울기가 같으면 평행하거나 일치해요.'),
  ('선분 AB의 수직이등분선은 선분 AB의 중점을 지나고 직선 AB에 수직이다.', true, '그래서 중점과 수직인 기울기만 구하면 방정식이 나와요.'),
  ('직선 y = 2x + 1에 수직인 직선의 기울기는 −2이다.', false, '기울기의 곱이 −1이어야 하니 −{1/2}이에요.'),
  ('두 직선 ax + by + c = 0, a′x + b′y + c′ = 0에서 {a/a′} = {b/b′} = {c/c′}이면 두 직선은 일치한다. (단, a′b′c′ ≠ 0)', true, '한 식에 0이 아닌 수를 곱하면 다른 식이 되니 같은 직선이에요.'),
];

ElemProblem _relOx(Random r) {
  while (true) {
    final m = pick(r, _slopes);
    final n1 = rnd(r, -4, 4);
    final perp = r.nextBool();
    final truth = r.nextBool();
    late Fr m2;
    if (perp) {
      m2 = truth ? fi(-1) / m : (r.nextBool() ? fi(1) / m : -m);
    } else {
      m2 = truth ? m : (r.nextBool() ? -m : fi(1) / m);
    }
    if (!truth && (perp ? m * m2 == fi(-1) : m2 == m)) continue;
    var n2 = rnd(r, -4, 4);
    if (!perp && n2 == n1) n2 = n1 + 1;
    return h1Ox('두 직선 ${yLine(m, fi(n1))}, ${fen(yLine(m2, fi(n2)))} 서로 ${perp ? '수직이다' : '평행하다'}.', truth,
        perp
            ? '기울기의 곱이 ${m.text} × ${m2.text.startsWith('−') ? '(${m2.text})' : m2.text} = ${fyo((m * m2).text)}. 곱이 −1일 때만 수직이에요.'
            : '기울기가 ${m.text}, ${fyo(m2.text)}. 평행하려면 기울기가 같고 y절편이 달라야 해요.');
  }
}

ElemProblem _parallelChoice(Random r) {
  final m = pick(r, _slopes);
  final b0 = rnd(r, -4, 4);
  final p = rnd(r, -3, 3) * m.d, q = rnd(r, -4, 4);
  final n = fi(q) - m * fi(p);
  if (n == fi(b0)) return _parallelChoice(r);
  final ans = yLine(m, n);
  return h1Choice(r, '점 ${feul(pt(p, q))} 지나고 직선 ${yLine(m, fi(b0))}에 평행한 직선의 방정식은?', ans,
      [yLine(fi(-1) / m, fi(q) + fi(p) / m), yLine(m, fi(q) + m * fi(p)), yLine(-m, fi(q) + m * fi(p)), yLine(m, n + fi(1)), yLine(m, n - fi(2)), yLine(fi(1) / m, n), yLine(m, n - fi(1)), yLine(m, n + fi(2)), yLine(-m, n + fi(1)), yLine(m * fi(2), n)],
      '평행하면 기울기가 같아 ${fyo(m.text)}. y − ${par(q)} = ${feul('${m.text}(x − ${par(p)})')} 정리하면 ${fyo(ans)}.');
}

ElemProblem _perpChoice(Random r) {
  final m = pick(r, _slopes);
  final mp = fi(-1) / m;
  final b0 = rnd(r, -4, 4);
  final p = rnd(r, -3, 3) * mp.d, q = rnd(r, -4, 4);
  final n = fi(q) - mp * fi(p);
  final ans = yLine(mp, n);
  return h1Choice(r, '점 ${feul(pt(p, q))} 지나고 직선 ${yLine(m, fi(b0))}에 수직인 직선의 방정식은?', ans,
      [yLine(m, fi(q) - m * fi(p)), yLine(-m, fi(q) + m * fi(p)), yLine(-mp, fi(q) + mp * fi(p)), yLine(mp, fi(q) + mp * fi(p)), yLine(mp, n + fi(1)), yLine(fi(1) / m, n), yLine(mp, n - fi(1)), yLine(mp, n + fi(2)), yLine(mp, n - fi(2)), yLine(mp * fi(2), n)],
      '수직이면 기울기의 곱이 −1이라 기울기는 ${fyo(mp.text)}. y − ${par(q)} = ${feul('${mp.text}(x − ${par(p)})')} 정리하면 ${fyo(ans)}.');
}

/// 일반형 두 직선의 위치 관계 O/X.
ElemProblem _genRelOx(Random r) {
  while (true) {
    final a = nz(r, -3, 3), b = nz(r, -3, 3), c = rnd(r, -5, 5);
    if (gcd(gcd(a.abs(), b.abs()), c.abs()) != 1) continue;
    final kind = rnd(r, 0, 3);
    final k = pick(r, const [2, 3, -2, -1]);
    late int a2, b2, c2;
    switch (kind) {
      case 0: // 평행
        a2 = k * a;
        b2 = k * b;
        c2 = k * c + nz(r, -3, 3);
      case 1: // 일치
        a2 = k * a;
        b2 = k * b;
        c2 = k * c;
      case 2: // 수직
        a2 = -b * (k > 0 ? 1 : -1);
        b2 = a * (k > 0 ? 1 : -1);
        c2 = rnd(r, -5, 5);
      default: // 한 점에서 만나고 수직은 아님
        a2 = a + nz(r, -2, 2);
        b2 = b;
        c2 = rnd(r, -5, 5);
    }
    if (a2 == 0 || b2 == 0) continue;
    final par0 = a * b2 - a2 * b == 0;
    final same = par0 && a * c2 - a2 * c == 0 && b * c2 - b2 * c == 0;
    final perp = a * a2 + b * b2 == 0;
    final claim = rnd(r, 0, 2);
    final (word, truth) = switch (claim) {
      0 => ('서로 평행하다', par0 && !same),
      1 => ('서로 수직이다', perp),
      _ => ('일치한다', same),
    };
    final actual = same ? '일치해요' : (par0 ? '평행해요' : (perp ? '수직으로 만나요' : '수직이 아닌 한 점에서 만나요'));
    return h1Ox('두 직선 ${gen3(a, b, c)}, ${fen(gen3(a2, b2, c2))} $word.', truth,
        'ab′ − a′b = ${numText(a * b2 - a2 * b)}, aa′ + bb′ = ${fyo(numText(a * a2 + b * b2))}. '
        '${par0 ? '계수의 비 {a/a′} = {b/b′}가 같고 상수항의 비가 ${same ? '같아' : '달라'} ' : ''}두 직선은 $actual.');
  }
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _relOx(r),
      2 => _parallelChoice(r),
      3 => _perpChoice(r),
      _ => _genRelOx(r),
    };

/// 상수 a가 들어 있는 x 계수 글: ax, −3x.
String _ax(int k) => '${coefOf(k, '')}x';

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      if (r.nextBool()) {
        // 평행: a(a + r) = pq 의 두 근 s(일치), t(평행)
        while (true) {
          final s = nz(r, -4, 4), t = nz(r, -4, 4);
          if (s == t) continue;
          final st = -s * t;
          final ds = [for (var d = 1; d <= st.abs(); d++) if (st % d == 0) d];
          final p = pick(r, ds) * (r.nextBool() ? 1 : -1), q = st ~/ p;
          final rr = -(s + t), w = nz(r, -2, 2);
          if (rr == 0) continue;
          final c1 = s * w, c2 = q * w;
          if (p.abs() > 6 || q.abs() > 6) continue;
          final l1 = 'ax${_plus(p, 'y')}${tail(c1)} = 0';
          final l2 = '${_ax(q)} + (${lin(1, rr, 'a')})y${tail(c2)} = 0';
          return signedQ(r, '두 직선 $l1, ${fga(l2)} 서로 평행할 때, 상수 a의 값은?', t,
              '평행하려면 x, y의 계수의 비가 같아야 해요. a(${lin(1, rr, 'a')}) − ${par(p)} × ${par(q)} = 0, 곧 ${quad(rr, -p * q, 'a')} = 0에서 a = ${numText(s)} 또는 a = ${fyo(numText(t))}. '
              '그런데 a = ${fen(numText(s))} 상수항의 비까지 같아져 두 직선이 일치해요. 그래서 평행한 것은 a = ${numText(t)}일 때뿐이에요.');
        }
      }
      while (true) {
        final p = pick(r, const [1, -1, 2, -2]), q = nz(r, -4, 4), a0 = nz(r, -4, 4);
        if (q + p == 0 || (a0 * (q + p)) % p != 0) continue;
        final rr = -a0 * (q + p) ~/ p;
        final c1 = rnd(r, -5, 5), c2 = rnd(r, -5, 5);
        final l1 = 'ax${_plus(p, 'y')}${tail(c1)} = 0';
        final l2 = '${_ax(q)} + (${lin(1, rr, 'a')})y${tail(c2)} = 0';
        if (rr == 0) continue;
        return signedQ(r, '두 직선 $l1, ${fga(l2)} 서로 수직일 때, 상수 a의 값은?', a0,
            '일반형의 수직 조건 aa′ + bb′ = 0을 써요. a × ${par(q)} + ${par(p)}(${lin(1, rr, 'a')}) = 0, 곧 ${lin(q + p, p * rr, 'a')} = 0에서 a = ${fyo(numText(a0))}.');
      }
    case 1:
      final a = r.nextBool() ? 1 : -1, b = nz(r, -4, 4), c = rnd(r, -5, 5);
      final (p, q) = _pt(r, -4, 4);
      final m = b * a, n = q - m * p;
      return signedQ(r, '점 ${feul(pt(p, q))} 지나고 직선 ${gen3(a, b, c)}에 수직인 직선의 방정식을 y = mx + n이라 할 때, m + n의 값은?', m + n,
          '주어진 직선의 기울기는 ${fira(Fr(-a, b).text)} 수직인 직선의 기울기는 ${fyo(numText(m))}. y − ${par(q)} = ${numText(m)}(x − ${par(p)})에서 n = ${fyo(numText(n))}. m + n = ${fyo(numText(m + n))}.');
    case 2:
      while (true) {
        final (a, b) = _pt(r, -5, 5);
        final dy = 2 * nz(r, -2, 2), k = nz(r, -2, 2);
        final dx = dy * k;
        final c = a + dx, d = b + dy;
        if (c.abs() > 9 || d.abs() > 9) continue;
        final mx = (a + c) ~/ 2, my = (b + d) ~/ 2;
        final m = -k, n = my - m * mx;
        return signedQ(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 선분 AB의 수직이등분선의 방정식을 y = mx + n이라 할 때, m + n의 값은?', m + n,
            '중점은 ${fyo(pt(mx, my))}. 직선 AB의 기울기가 ${fira(Fr(dy, dx).text)} 수직인 기울기는 ${fyo(numText(m))}. y − ${par(my)} = ${numText(m)}(x − ${par(mx)})에서 n = ${fyo(numText(n))}. m + n = ${fyo(numText(m + n))}.');
      }
    default:
      while (true) {
        final (p, q) = _pt(r, -4, 4);
        final a1 = nz(r, -3, 3), b1 = nz(r, -3, 3), a2 = nz(r, -3, 3), b2 = nz(r, -3, 3);
        if (a1 * b2 - a2 * b1 == 0) continue;
        final c1 = -a1 * p - b1 * q, c2 = -a2 * p - b2 * q;
        return signedQ(r, '두 직선 ${gen3(a1, b1, c1)}, ${gen3(a2, b2, c2)}의 교점의 좌표를 (p, q)라 할 때, p + q의 값은?', p + q,
            '두 식을 연립해 한 문자를 없애면 x = ${numText(p)}, y = ${fyo(numText(q))}. p + q = ${fyo(numText(p + q))}.');
      }
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final (p, q) = _pt(r, -4, 4);
        if (q == 0) continue;
        final a1 = nz(r, -3, 3), b1 = nz(r, -3, 3), a2 = nz(r, -3, 3), b2 = nz(r, -3, 3);
        if (a1 * b2 - a2 * b1 == 0) continue;
        final c1 = -a1 * p - b1 * q, c2 = -a2 * p - b2 * q;
        final a3 = nz(r, -3, 3), k = nz(r, -4, 4), c3 = -a3 * p - k * q;
        if (a3 * b1 - a1 * k == 0 || a3 * b2 - a2 * k == 0) continue;
        return signedQ(r, '세 직선 ${gen3(a1, b1, c1)}, ${gen3(a2, b2, c2)}, ${_ax(a3)} + ky${tail(c3)} = 0이 한 점에서 만날 때, 상수 k의 값은?', k,
            '앞의 두 직선의 교점은 ${fyo(pt(p, q))}. 세 번째 직선도 이 점을 지나야 하니 ${numText(a3)} × ${par(p)} + k × ${par(q)}${tail(c3)} = 0, k = ${fyo(numText(k))}.');
      }
    case 1:
      while (true) {
        final m1 = nz(r, -3, 3), m2 = nz(r, -3, 3);
        if (m1 == m2) continue;
        final px = nz(r, -3, 3), py = rnd(r, -4, 4), c = rnd(r, -4, 4);
        if ((py - c) % px != 0) continue;
        final k3 = (py - c) ~/ px;
        if (k3 == m1 || k3 == m2) continue;
        final n1 = py - m1 * px, n2 = py - m2 * px;
        final sum = m1 + m2 + k3;
        return signedQ(r, '세 직선 ${yLineI(m1, n1)}, ${yLineI(m2, n2)}, ${fga('y = kx${tail(c)}')} 삼각형을 이루지 않도록 하는 모든 실수 k의 값의 합은?', sum,
            '세 직선이 삼각형을 이루지 않는 경우는 ① 두 직선이 평행할 때, ② 세 직선이 한 점에서 만날 때예요. '
            'k = ${numText(m1)} 또는 k = ${fen(numText(m2))} 평행한 경우이고, 앞의 두 직선의 교점 ${feul(pt(px, py))} 지나면 ${numText(py)} = ${numText(px)}k${tail(c)}, k = ${fyo(numText(k3))}. '
            '합은 ${fyo(numText(sum))}.');
      }
    case 2:
      while (true) {
        final dxl = nz(r, -2, 2), dyl = nz(r, -2, 2);
        if (gcd(dxl.abs(), dyl.abs()) != 1) continue;
        final (mx, my) = _pt(r, -3, 3);
        final s = nz(r, -2, 2);
        final ax = mx - s * dyl, ay = my + s * dxl;
        final bx = mx + s * dyl, by = my - s * dxl;
        final (la, lb, lc) = normLine(dyl, -dxl, -dyl * mx + dxl * my);
        return signedQ(r, '점 ${feul(npt('A', ax, ay))} 직선 ${gen3(la, lb, lc)}에 대하여 대칭이동한 점의 좌표를 (p, q)라 할 때, p + q의 값은?', bx + by,
            '대칭인 점을 B(p, q)라 하면 ① 선분 AB의 중점이 직선 위에 있고 ② 직선 AB가 주어진 직선에 수직이에요. '
            '두 조건을 연립하면 중점은 ${fyo(pt(mx, my))}. 그래서 B = (2 × ${par(mx)} − ${par(ax)}, 2 × ${par(my)} − ${par(ay)}) = ${fyo(pt(bx, by))}. p + q = ${fyo(numText(bx + by))}.');
      }
    default:
      while (true) {
        final x0 = nz(r, -3, 3), y0 = rnd(r, -3, 3);
        final u1 = rnd(r, 1, 3), u2 = rnd(r, 1, 3), s1 = rnd(r, -3, 3), s2 = rnd(r, -3, 3);
        if (s1 == s2) continue;
        final ax = x0 + u1, ay = y0 + s1 * u1, bx = x0 + u2, by = y0 + s2 * u2;
        if (ax == bx && ay == by) continue;
        if (ay.abs() > 9 || by.abs() > 9) continue;
        final line = 'mx − y${_plus(-x0, 'm')}${tail(y0)} = 0';
        final lo = min(s1, s2), hi = max(s1, s2);
        return signedQ(r, '직선 ${fga(line)} 두 점 ${npt('A', ax, ay)}, ${feul(npt('B', bx, by))} 이은 선분 AB와 만나도록 하는 실수 m의 값의 범위가 α ≤ m ≤ β일 때, α + β의 값은?', lo + hi,
            '식을 m에 대하여 정리하면 m(x − ${par(x0)}) − (y − ${par(y0)}) = 0이라 이 직선은 m에 관계없이 점 P${feul(pt(x0, y0))} 지나고 기울기가 m이에요. '
            '직선 PA의 기울기는 ${numText(s1)}, 직선 PB의 기울기는 ${fyo(numText(s2))}. 두 점 모두 P보다 오른쪽에 있으니 P를 중심으로 직선을 돌릴 때 ${numText(lo)} ≤ m ≤ ${fyo(numText(hi))}. α + β = ${fyo(numText(lo + hi))}.');
      }
  }
}

final ElemTree _h1Line4 = manuscriptTree(
  id: '고1-직선-04',
  title: '두 직선의 위치 관계',
  codes: _codes4,
  summary: '표준형 y = mx + n에서는 기울기가 같고 y절편이 다르면 평행, 기울기의 곱이 −1이면 수직이에요. 일반형 ax + by + c = 0에서는 ab′ − a′b = 0(평행 · 일치), aa′ + bb′ = 0(수직)으로 판단해요. '
      '수직이등분선은 중점을 지나고 수직인 직선이에요.',
  stages: [
    stage('고1-직선-04', 'check', _check, '개념 이해', 25, 'H1-LN-04-K', _t4Check),
    stage('고1-직선-04', 'compute', _c, '평행 · 수직 조건 · 수직이등분선 · 교점', 40, 'H1-LN-04-C', _t4Calc),
    stage('고1-직선-04', 'compute2', _c, '세 직선 · 대칭인 점 · 선분과 만나는 직선', 50, 'H1-LN-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 점과 직선 사이의 거리 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('점 (x₁, y₁)과 직선 ax + by + c = 0 사이의 거리는 {|ax₁ + by₁ + c|/√{a² + b²}}이다.', true, '점에서 직선에 내린 수선의 발까지의 거리를 계산해 정리한 공식이에요.'),
  ('점과 직선 사이의 거리는 점에서 직선에 내린 수선의 발까지의 거리이다.', true, '직선 위의 점 중 가장 가까운 점이 수선의 발이에요. 건물에서 도로까지 가장 짧은 길은 도로에 수직으로 가는 길이에요.'),
  ('점과 직선 사이의 거리 공식에서 분자의 절댓값 기호는 빼도 된다.', false, '점이 직선의 어느 쪽에 있느냐에 따라 ax₁ + by₁ + c가 음수일 수 있어요. 거리는 0 이상이라 절댓값이 꼭 필요해요.'),
  ('점이 직선 위에 있으면 점과 직선 사이의 거리는 0이다.', true, '직선 위의 점을 넣으면 ax₁ + by₁ + c = 0이라 분자가 0이에요.'),
  ('평행한 두 직선 ax + by + c = 0, ax + by + c′ = 0 사이의 거리는 {|c − c′|/√{a² + b²}}이다.', true, '한 직선 위의 점을 잡아 다른 직선까지의 거리를 구하면 이 식이 나와요.'),
  ('평행한 두 직선 사이의 거리는 한 직선 위의 점을 어디로 잡느냐에 따라 달라진다.', false, '평행한 두 직선 사이의 거리는 어디서 재도 같아요. 그래서 계산하기 쉬운 점을 아무거나 잡으면 돼요.'),
  ('평행한 두 직선 사이의 거리를 공식으로 구할 때는 두 식의 x, y의 계수를 같게 맞춘 뒤 써야 한다.', true, '예를 들어 2x + 4y + 1 = 0은 x + 2y + {1/2} = 0으로 바꿔 x + 2y + c = 0 꼴과 맞춰요.'),
  ('원점과 직선 ax + by + c = 0 사이의 거리는 {|c|/√{a² + b²}}이다.', true, '공식에 (0, 0)을 넣으면 분자가 |c|만 남아요.'),
  ('점 (p, q)와 직선 y = k 사이의 거리는 |q − k|이다.', true, 'x축에 평행한 직선까지는 세로로 곧게 재요. y좌표의 차예요.'),
  ('점 (p, q)와 y축 사이의 거리는 |q|이다.', false, 'y축(x = 0)까지의 거리는 x좌표의 절댓값 |p|예요.'),
];

/// 부호를 섞은 (a, b, √(a² + b²)).
(int, int, int) _normAB(Random r) {
  final (a, b, h) = pick(r, kNormTriples);
  return (r.nextBool() ? a : -a, r.nextBool() ? b : -b, h);
}

ElemProblem _pdChoice(Random r) {
  while (true) {
    final (a, b, h) = _normAB(r);
    final c = rnd(r, -9, 9);
    final (p, q) = _pt(r, -4, 4);
    final v = a * p + b * q + c;
    if (v == 0 || gcd(gcd(a.abs(), b.abs()), c.abs()) != 1) continue;
    final ans = Fr(v.abs(), h);
    return frChoice(r, '점 ${fwa(npt('P', p, q))} 직선 ${gen3(a, b, c)} 사이의 거리는?', ans,
        [fi(v.abs()), Fr((a * p + b * q - c).abs(), h), Fr(v.abs(), h * h), Fr((a * p + b * q).abs(), h), Fr(v.abs(), a.abs() + b.abs())],
        '{|${numText(a)} × ${par(p)} + ${par(b)} × ${par(q)} + ${par(c)}|/√{${a * a} + ${b * b}}} = {${v.abs()}/$h} = ${fyo(ans.text)}.');
  }
}

ElemProblem _originOx(Random r) {
  while (true) {
    final (a, b, h) = _normAB(r);
    final c = nz(r, -9, 9);
    if (gcd(gcd(a.abs(), b.abs()), c.abs()) != 1) continue;
    final ans = Fr(c.abs(), h);
    final truth = r.nextBool();
    final wrong = r.nextBool() ? Fr(c.abs(), a.abs() + b.abs()) : Fr(c.abs(), h * h);
    if (wrong == ans) continue;
    return h1Ox('원점과 직선 ${gen3(a, b, c)} 사이의 거리는 ${(truth ? ans : wrong).text}이다.', truth,
        '공식에 (0, 0)을 넣으면 {|${numText(c)}|/√{${a * a} + ${b * b}}} = ${fyo(ans.text)}. 분모는 √{a² + b²}예요.');
  }
}

ElemProblem _parDistChoice(Random r) {
  while (true) {
    final (a, b, h) = _normAB(r);
    final c1 = rnd(r, -9, 9), c2 = rnd(r, -9, 9);
    if (c1 == c2 || c1 == -c2) continue;
    final ans = Fr((c1 - c2).abs(), h);
    return frChoice(r, '평행한 두 직선 ${gen3(a, b, c1)}, ${gen3(a, b, c2)} 사이의 거리는?', ans,
        [Fr((c1 + c2).abs(), h), fi((c1 - c2).abs()), Fr((c1 - c2).abs(), h * h), Fr(c1.abs() + c2.abs() + 1, h)],
        'x, y의 계수가 같으니 공식을 바로 써요. {|${numText(c1)} − ${par(c2)}|/√{${a * a} + ${b * b}}} = ${fyo(ans.text)}.');
  }
}

ElemProblem _axisDistOx(Random r) {
  final (p, q) = _pt(r, -6, 6);
  final k = rnd(r, -6, 6);
  final vertical = r.nextBool();
  final actual = vertical ? (p - k).abs() : (q - k).abs();
  final claim = r.nextBool() ? actual : (vertical ? (q - k).abs() : (p - k).abs());
  final truth = claim == actual;
  final line = vertical ? 'x = ${numText(k)}' : 'y = ${numText(k)}';
  return h1Ox('점 ${fwa(npt('P', p, q))} 직선 $line 사이의 거리는 $claim이다.', truth,
      '직선 ${fen(line)} ${vertical ? 'y축' : 'x축'}에 평행해서 ${vertical ? 'x' : 'y'}좌표의 차만 보면 돼요. |${numText(vertical ? p : q)} − ${par(k)}| = ${fyo(actual)}.');
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _pdChoice(r),
      2 => _originOx(r),
      3 => _parDistChoice(r),
      _ => _axisDistOx(r),
    };

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b, h) = _normAB(r);
      final (p, q) = _pt(r, -4, 4);
      final d = rnd(r, 1, 4);
      final c = -(a * p + b * q) + (r.nextBool() ? h * d : -h * d);
      return numQ('점 ${fwa(npt('P', p, q))} 직선 ${gen3(a, b, c)} 사이의 거리는?', d,
          '{|${numText(a)} × ${par(p)} + ${par(b)} × ${par(q)} + ${par(c)}|/√{${a * a} + ${b * b}}} = {${h * d}/$h} = ${fyo(d)}.');
    case 1:
      final (a, b, h) = _normAB(r);
      final (p, q) = _pt(r, -4, 4);
      final d = rnd(r, 1, 3), s = a * p + b * q;
      return signedQ(r, '점 ${fwa(pt(p, q))} 직선 ${_ax(a)}${_plus(b, 'y')} + k = 0 사이의 거리가 $d일 때, 모든 실수 k의 값의 합은?', -2 * s,
          '{|${numText(s)} + k|/$h} = ${fyo(d)}. |${numText(s)} + k| = ${fira(h * d)} k = ${numText(-s + h * d)} 또는 k = ${fyo(numText(-s - h * d))}. 합은 ${fyo(numText(-2 * s))}.');
    case 2:
      while (true) {
        final (ax, ay) = _pt(r, -4, 4);
        final (bx, by) = _pt(r, -4, 4);
        final (cx, cy) = _pt(r, -4, 4);
        final cross = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
        if (cross == 0 || cross.isOdd) continue;
        final ab2 = dist2(ax, ay, bx, by);
        final (la, lb, lc) = normLine(by - ay, -(bx - ax), -(by - ay) * ax + (bx - ax) * ay);
        final area = cross.abs() ~/ 2;
        return numQ('세 점 ${npt('A', ax, ay)}, ${npt('B', bx, by)}, ${feul(npt('C', cx, cy))} 꼭짓점으로 하는 삼각형 ABC의 넓이는?', area,
            'AB = ${fyo(rad(ab2))}. 직선 AB는 ${fyo(gen3(la, lb, lc))}. 점 C와 직선 AB 사이의 거리가 ${fyo(radFrac(cross.abs(), ab2, ab2))}. '
            '넓이는 {1/2} × ${rad(ab2)} × ${radFrac(cross.abs(), ab2, ab2)} = ${fyo(area)}.');
      }
    default:
      while (true) {
        final (a, b, h) = _normAB(r);
        final c1 = rnd(r, -6, 6), c2 = 2 * rnd(r, -6, 6) + 1;
        final ans = Fr((2 * c1 - c2).abs(), 2 * h);
        if (ans.isZero) continue;
        return frOrSigned(r, '평행한 두 직선 ${gen3(a, b, c1)}, ${gen3(2 * a, 2 * b, c2)} 사이의 거리는?', ans,
            [Fr((c1 - c2).abs(), h), Fr((2 * c1 - c2).abs(), h), Fr((c1 - c2).abs(), 2 * h), Fr((2 * c1 + c2).abs(), 2 * h)],
            '계수를 맞춰야 해요. 첫 번째 식에 2를 곱하면 ${fyo(gen3(2 * a, 2 * b, 2 * c1))}. 이제 {|${numText(2 * c1)} − ${par(c2)}|/√{${4 * a * a} + ${4 * b * b}}} = {${(2 * c1 - c2).abs()}/${2 * h}} = ${fyo(ans.text)}.');
      }
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final d = rnd(r, 1, 3), t = rnd(r, 2, 4), sg = r.nextBool() ? 1 : -1;
      final n = sg * d * t;
      return numQ('원점과 직선 y = mx${tail(n)} 사이의 거리가 $d일 때, m²의 값은?', t * t - 1,
          '직선을 mx − y${tail(n)} = 0으로 바꾸면 {|${numText(n)}|/√{m² + 1}} = ${fyo(d)}. √{m² + 1} = ${fira(t)} m² + 1 = ${t * t}, m² = ${fyo(t * t - 1)}.');
    case 1:
      while (true) {
        final q = nz(r, -3, 3), k = nz(r, -3, 3), p = q * k;
        if (r.nextBool()) {
          final m = -k, c = q - m * p;
          return signedQ(r, '점 ${feul(pt(p, q))} 지나는 직선 중에서 원점과의 거리가 최대인 직선의 방정식을 y = mx + n이라 할 때, m + n의 값은?', m + c,
              '점 A${feul(pt(p, q))} 지나는 직선과 원점 사이의 거리는 OA보다 클 수 없고, 직선이 OA에 수직일 때 OA와 같아져 최대예요. '
              '직선 OA의 기울기가 ${fira(Fr(q, p).text)} 구하는 직선의 기울기는 ${fyo(numText(m))}. y − ${par(q)} = ${numText(m)}(x − ${par(p)})에서 n = ${fyo(numText(c))}. m + n = ${fyo(numText(m + c))}.');
        }
        return numQ('점 ${feul(pt(p, q))} 지나는 직선과 원점 사이의 거리의 최댓값을 d라 할 때, d²의 값은?', p * p + q * q,
            '점 A${feul(pt(p, q))} 지나는 직선과 원점 사이의 거리는 OA 이하이고, 직선이 OA에 수직일 때 OA가 돼요. d² = OA² = ${par(p)}² + ${par(q)}² = ${fyo(p * p + q * q)}.');
      }
    case 2:
      final (a, b, h) = _normAB(r);
      final c1 = rnd(r, -9, 9), d = rnd(r, 1, 3);
      final c2 = c1 + (r.nextBool() ? h * d : -h * d);
      return numQ('직선 ${gen3(a, b, c1)} 위의 점 P와 직선 ${gen3(a, b, c2)} 위의 점 Q에 대하여 선분 PQ의 길이의 최솟값은?', d,
          '두 직선은 x, y의 계수가 같아 평행해요. PQ가 가장 짧을 때는 PQ가 두 직선에 수직일 때라서 최솟값은 두 직선 사이의 거리예요. '
          '{|${numText(c1)} − ${par(c2)}|/√{${a * a} + ${b * b}}} = ${fyo(d)}.');
    default:
      while (true) {
        final (a, b) = _pt(r, -6, 6);
        final (c, d) = _pt(r, -6, 6);
        final cross = a * d - b * c;
        if (cross == 0 || cross.isOdd) continue;
        final oa2 = a * a + b * b;
        return numQ('원점 O와 두 점 ${npt('A', a, b)}, ${feul(npt('B', c, d))} 꼭짓점으로 하는 삼각형 OAB의 넓이는?', cross.abs() ~/ 2,
            '밑변을 OA = ${fro(rad(oa2))} 보면 직선 OA는 ${fyo(gen3(b, -a, 0))}. 점 B와 이 직선 사이의 거리는 {|${numText(b)} × ${par(c)} − ${par(a)} × ${par(d)}|/√{$oa2}} = ${fyo(radFrac(cross.abs(), oa2, oa2))}. '
            '넓이는 {1/2} × ${rad(oa2)} × ${radFrac(cross.abs(), oa2, oa2)} = ${fyo(cross.abs() ~/ 2)}. 결국 {1/2}|${numText(a)} × ${par(d)} − ${par(b)} × ${par(c)}|와 같아요.');
      }
  }
}

final ElemTree _h1Line5 = manuscriptTree(
  id: '고1-직선-05',
  title: '점과 직선 사이의 거리',
  codes: _codes5,
  summary: '점 (x₁, y₁)과 직선 ax + by + c = 0 사이의 거리는 {|ax₁ + by₁ + c|/√{a² + b²}}이고, 수선의 발까지의 가장 짧은 거리예요. '
      '평행한 두 직선 사이의 거리는 계수를 맞춘 뒤 {|c − c′|/√{a² + b²}}, 삼각형의 넓이는 밑변과 이 거리로 구해요.',
  stages: [
    stage('고1-직선-05', 'check', _check, '개념 이해', 25, 'H1-LN-05-K', _t5Check),
    stage('고1-직선-05', 'compute', _c, '점과 직선 · 평행한 두 직선 · 넓이', 40, 'H1-LN-05-C', _t5Calc),
    stage('고1-직선-05', 'compute2', _c, '거리 조건 · 최대 거리 · 최솟값 · 넓이', 45, 'H1-LN-05-D', _t5Deep),
  ],
);

// ───────────────────────── 2순환 응용 ─────────────────────────

const List<String> _codesAll = ['10공수2-01-01', '10공수2-01-02', '10공수2-01-03', '10공수2-01-04', '10공수2-01-05'];

final ElemTree _h1LineApplied = appliedTree(
  id: '고1-직선-응용',
  title: '평면좌표와 직선 응용',
  codes: _codesAll,
  summary: '거리 · 내분점 · 직선의 방정식 · 평행 수직 · 점과 직선 사이의 거리를 거꾸로 쓰거나 두 단계로 이어 써요. 도형의 성질(중선정리 · 무게중심)을 좌표로 확인해요.',
  remember: 'AB = √{(x₂ − x₁)² + (y₂ − y₁)²} · m : n 내분점 ({mx₂ + nx₁/m + n}, {my₂ + ny₁/m + n}) · 평행: 기울기 같음 · 수직: 기울기의 곱 −1 · 거리 {|ax₁ + by₁ + c|/√{a² + b²}}',
  core: '그림을 먼저 그리고 「무엇이 같은가(거리 · 기울기 · 중점)」를 식으로 옮겨요. k가 들어 있는 직선은 k에 대하여 정리해 정점부터 찾아요',
  typePrefix: 'H1-LNX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final (u, v) = pick(r, kTriples);
          final a = rnd(r, 0, u), b = rnd(r, -4, 4);
          if (a - u > 0 || a + u <= 0) continue;
          final d = b + (r.nextBool() ? v : -v), len = isqrt(u * u + v * v)!;
          return numQ('두 점 ${npt('A', a, b)}, B(□, ${numText(d)}) 사이의 거리가 $len일 때, □ 안에 알맞은 양수는?', a + u,
              '(□ − ${par(a)})² + ${par(d - b)}² = $len²에서 (□ − ${par(a)})² = ${fira(u * u)} □ = ${numText(a + u)} 또는 □ = ${fyo(numText(a - u))}. 양수는 ${fyo(a + u)}.');
        }
      case 1:
        while (true) {
          final (p, q) = _pt(r, -4, 4);
          final (a, b) = _pt(r, -5, 5);
          final x = 2 * p - a, t = 2 * q - b;
          if (x < 0) continue;
          return numQ('선분 AB의 중점이 ${npt('M', p, q)}이고 두 끝점이 ${npt('A', a, b)}, B(□, ${numText(t)})일 때, □ 안에 알맞은 수는?', x,
              '{${numText(a)} + □/2} = ${fira(numText(p))} □ = 2 × ${par(p)} − ${par(a)} = ${fyo(x)}.');
        }
      default:
        final p = nz(r, -4, 4), m = nz(r, -4, 4), n = rnd(r, -5, 5);
        final q = m * p + n;
        return signedQ(r, '직선 ${fga('y = □x${tail(n)}')} 점 ${feul(pt(p, q))} 지날 때, □ 안에 알맞은 수는?', m,
            '점을 넣으면 ${numText(q)} = □ × ${par(p)}${tail(n)}, □ × ${par(p)} = ${fira(numText(q - n))} □ = ${fyo(numText(m))}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final b = rnd(r, 3, 9), c = rnd(r, 3, 9), m = rnd(r, 2, 8);
          final bc2 = 2 * (b * b + c * c) - 4 * m * m;
          if (bc2 <= (b - c) * (b - c) || bc2 >= (b + c) * (b + c)) continue;
          return numQ('삼각형 ABC의 변 BC의 중점을 M이라 하자. AB = $c, AC = $b, AM = $m일 때, BC²의 값은?', bc2,
              '중선정리(파푸스의 정리) AB² + AC² = 2(AM² + BM²)을 써요. ${c * c} + ${b * b} = 2(${m * m} + BM²)에서 BM² = ${fyo(Fr(b * b + c * c - 2 * m * m, 2).text)}. '
              'BC = 2BM이라 BC² = 4BM² = ${fyo(bc2)}. 좌표평면에 M을 원점, B, C를 x축 위에 놓고 거리 공식으로 정리하면 이 식이 나와요.');
        }
      case 1:
        while (true) {
          final (px, py) = _pt(r, -3, 3);
          final a1 = nz(r, -3, 3), b1 = nz(r, -3, 3), a2 = nz(r, -3, 3), b2 = nz(r, -3, 3);
          if (a1 * b2 - a2 * b1 == 0) continue;
          final c1 = -a1 * px - b1 * py, c2 = -a2 * px - b2 * py;
          final m = nz(r, -3, 3), u = nz(r, -2, 2);
          final qx = px + u, qy = py + m * u, n = py - m * px;
          return signedQ(r, '두 직선 ${gen3(a1, b1, c1)}, ${gen3(a2, b2, c2)}의 교점과 점 ${feul(pt(qx, qy))} 지나는 직선의 방정식을 y = mx + n이라 할 때, m + n의 값은?', m + n,
              '두 직선의 교점을 지나는 직선은 (${gen3(a1, b1, c1).replaceAll(' = 0', '')}) + k(${gen3(a2, b2, c2).replaceAll(' = 0', '')}) = 0 꼴로 쓸 수 있어요. 교점을 직접 구해도 돼요. '
              '교점은 ${fyo(pt(px, py))}. 두 점을 지나는 직선의 기울기는 ${fyo(numText(m))}. n = ${numText(py)} − ${par(m)} × ${par(px)} = ${fyo(numText(n))}. m + n = ${fyo(numText(m + n))}.');
        }
      default:
        final (mm, nn) = _ratio(r);
        final (a, b) = _pt(r, -4, 4);
        final tx = nz(r, -2, 2), ty = nz(r, -2, 2);
        final px = a + mm * tx, py = b + mm * ty, sx = a + (mm + nn) * tx, sy = b + (mm + nn) * ty;
        return signedQ(r, '선분 AB를 ${fro(_rt(mm, nn))} 내분하는 점이 ${npt('P', px, py)}이고 점 A의 좌표가 ${pt(a, b)}일 때, 점 B의 좌표를 (s, t)라 하면 s + t의 값은?', sx + sy,
            '{$mm × s + $nn × ${par(a)}/${mm + nn}} = ${fira(numText(px))} s = ${fyo(numText(sx))}. 같은 방법으로 t = ${fyo(numText(sy))}. s + t = ${fyo(numText(sx + sy))}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final (p, q) = _pt(r, -3, 3);
          final a1 = nz(r, -3, 3), b1 = nz(r, -3, 3), a2 = nz(r, -2, 2), b2 = nz(r, -2, 2);
          if (a1 * b2 - a2 * b1 == 0) continue;
          final c1 = -a1 * p - b1 * q, c2 = -a2 * p - b2 * q;
          final cTerm = c2 == 0 ? tail(c1) : (c1 == 0 ? _plus(c2, 'k') : ' + (${lin(c2, c1, 'k')})');
          final line = '(${lin(a2, a1, 'k')})x + (${lin(b2, b1, 'k')})y$cTerm = 0';
          final m = pick(r, _slopes), c0 = rnd(r, -3, 3);
          final mp = fi(-1) / m;
          final ans = fi(q) - mp * fi(p);
          return frOrSigned(r, '직선 ${fga(line)} 실수 k의 값에 관계없이 지나는 점을 P라 할 때, 점 P를 지나고 직선 ${yLine(m, fi(c0))}에 수직인 직선의 y절편은?', ans,
              [fi(q) + mp * fi(p), fi(q) - m * fi(p), fi(p) - mp * fi(q), -ans],
              'k에 대하여 정리한 두 괄호 ${gen3(a1, b1, c1)}, ${feul(gen3(a2, b2, c2))} 연립하면 P${fyo(pt(p, q))}. 수직인 직선의 기울기는 ${fira(mp.text)} '
              'y − ${par(q)} = ${feul('${mp.text}(x − ${par(p)})')} 정리하면 y절편은 ${fyo(ans.text)}.');
        }
      case 1:
        while (true) {
          final (a, b) = _pt(r, -5, 5);
          final dx = 2 * nz(r, -3, 3), dy = 2 * nz(r, -3, 3);
          final c = a + dx, d = b + dy;
          final x0 = Fr(c * c + d * d - a * a - b * b, 2 * (c - a));
          return frOrSigned(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 선분 AB의 수직이등분선이 x축과 만나는 점의 x좌표는?', x0,
              [Fr(a + c, 2), -x0, Fr(c * c + d * d - a * a - b * b, c - a), Fr(c * c - a * a, 2 * (c - a))],
              '수직이등분선 위의 점은 A, B에서 같은 거리에 있어요. x축 위의 점 (x, 0)에 대하여 (x − ${par(a)})² + ${par(b)}² = (x − ${par(c)})² + ${par(d)}²을 풀면 x = ${fyo(x0.text)}. '
              '중점 ${fwa(pt((a + c) ~/ 2, (b + d) ~/ 2))} 수직인 기울기 ${fro(Fr(-dx, dy).text)} 직선을 세워 y = 0을 넣어도 같아요.');
        }
      default:
        final m = nz(r, -3, 3), n = nz(r, -6, 6);
        final ans = Fr(n * n, m * m + 1);
        return frOrSigned(r, '직선 ${yLineI(m, n)} 위의 점 P(a, b)에 대하여 a² + b²의 최솟값은?', ans,
            [Fr(n * n, m * m), fi(n * n), Fr(n.abs(), m * m + 1), Fr(n * n, m.abs() + 1)],
            'a² + b²은 원점과 P 사이의 거리의 제곱이에요. 최솟값은 원점과 직선 ${gen3(m, -1, n)} 사이의 거리의 제곱이라 ({|${numText(n)}|/√{${m * m} + 1}})² = ${fyo(ans.text)}.');
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final (ax, ay) = _pt(r, -4, 4);
          final (bx, by) = _pt(r, -5, 5);
          final (cx, cy) = _pt(r, -5, 5);
          if ((bx - ax) * (cy - ay) - (by - ay) * (cx - ax) == 0) continue;
          final mx = Fr(bx + cx, 2), my = Fr(by + cy, 2);
          if (mx == fi(ax)) continue;
          final m = (my - fi(ay)) / (mx - fi(ax));
          if (m.isZero) continue;
          return frOrSigned(r, '세 점 ${npt('A', ax, ay)}, ${npt('B', bx, by)}, ${feul(npt('C', cx, cy))} 꼭짓점으로 하는 삼각형 ABC의 넓이를 이등분하고 점 A를 지나는 직선의 기울기는?', m,
              [fi(1) / m, -m, bx == ax || (fi(by) - fi(ay)) / (fi(bx) - fi(ax)) == m ? m + fi(5) : (fi(by) - fi(ay)) / (fi(bx) - fi(ax))],
              '꼭짓점 A를 지나며 넓이를 이등분하는 직선은 변 BC의 중점 M을 지나요(밑변 BM = MC, 높이가 같아요). M${fyo(ptq(mx, my))}. '
              '기울기는 ${my.text.contains('/') || mx.text.contains('/') ? '(${my.text} − ${par(ay)}) ÷ (${mx.text} − ${par(ax)})' : '{${my.text} − ${par(ay)}/${mx.text} − ${par(ax)}}'} = ${fyo(m.text)}.');
        }
      case 1:
        while (true) {
          final x1 = rnd(r, -5, 5), x2 = rnd(r, -5, 5), px = rnd(r, -4, 4), py = nz(r, -6, 6);
          if (x1 == x2 || px == x1 || px == x2) continue;
          final area2 = (x1 - x2).abs() * py.abs();
          if (area2.isOdd) continue;
          final (a1, b1, c1) = normLine(py, -(px - x1), -py * x1);
          final (a2, b2, c2) = normLine(py, -(px - x2), -py * x2);
          return numQ('두 직선 ${gen3(a1, b1, c1)}, ${fwa(gen3(a2, b2, c2))} x축으로 둘러싸인 부분의 넓이는?', area2 ~/ 2,
              '두 직선의 x절편은 ${numText(x1)}, ${fyo(numText(x2))}. 두 직선의 교점은 ${fyo(pt(px, py))}. 밑변 ${(x1 - x2).abs()}, 높이 ${fyo(py.abs())}. '
              '넓이는 {1/2} × ${(x1 - x2).abs()} × ${py.abs()} = ${fyo(area2 ~/ 2)}.');
        }
      default:
        while (true) {
          final (ax, ay) = _pt(r, -4, 4);
          final (bx, by) = _pt(r, -4, 4);
          final (cx, cy) = _pt(r, -4, 4);
          if ((bx - ax) * (cy - ay) - (by - ay) * (cx - ax) == 0) continue;
          final sx = ax + bx + cx, sy = ay + by + cy;
          if (sx % 3 != 0 || sy % 3 != 0) continue;
          String lineOf(int x1, int y1, int x2, int y2) {
            final (a, b, c) = normLine(y2 - y1, -(x2 - x1), -(y2 - y1) * x1 + (x2 - x1) * y1);
            return gen3(a, b, c);
          }

          final l1 = lineOf(ax, ay, bx, by), l2 = lineOf(bx, by, cx, cy), l3 = lineOf(cx, cy, ax, ay);
          final g = (sx + sy) ~/ 3;
          return signedQ(r, '세 직선 $l1, $l2, ${fen(l3)} 삼각형을 이룬다. 이 삼각형의 무게중심의 좌표를 (p, q)라 할 때, p + q의 값은?', g,
              '두 직선씩 연립해 세 꼭짓점을 구하면 ${pt(ax, ay)}, ${pt(bx, by)}, ${fyo(pt(cx, cy))}. 무게중심은 ({${numText(sx)}/3}, {${numText(sy)}/3})라 p + q = ${fyo(numText(g))}.');
        }
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (u, v) = signedTriple(r);
        final len = isqrt(u * u + v * v)!;
        return numQ('원점과 점 ${pt(u, v)} 사이의 거리는?', len, '√{${par(u)}² + ${par(v)}²} = √{${u * u + v * v}} = ${fyo(len)}.');
      case 1:
        while (true) {
          final (a, b) = _pt(r, -6, 6);
          final (c, d) = _pt(r, -6, 6);
          if ((a + c).isOdd || (b + d).isOdd || (a == c && b == d)) continue;
          final s = (a + c + b + d) ~/ 2;
          return signedQ(r, '두 점 ${npt('A', a, b)}, ${npt('B', c, d)}에 대하여 선분 AB의 중점의 좌표를 (p, q)라 할 때, p + q의 값은?', s,
              '중점은 ${fyo(pt((a + c) ~/ 2, (b + d) ~/ 2))}. p + q = ${fyo(numText(s))}.');
        }
      default:
        while (true) {
          final b = nz(r, -3, 3), m = nz(r, -4, 4), c = rnd(r, -6, 6);
          final a = -m * b;
          if (gcd(gcd(a.abs(), b.abs()), c.abs()) != 1) continue;
          return signedQ(r, '직선 ${gen3(a, b, c)}의 기울기는?', m, 'y에 대하여 풀면 기울기는 −{a/b} = −{${numText(a)}/${numText(b)}} = ${fyo(numText(m))}.');
        }
    }
  },
);

/// 고1 2학기 「평면좌표와 직선의 방정식」(공통수학2 도형의 방정식 첫 단원).
final ElemUnit unitH1Line = ElemUnit(
  id: 'h1-line',
  grade: 10,
  term: 2,
  title: '평면좌표와 직선의 방정식',
  achievementCodes: _codesAll,
  trees: [_h1Line1, _h1Line2, _h1Line3, _h1Line4, _h1Line5],
  applied: _h1LineApplied,
);
