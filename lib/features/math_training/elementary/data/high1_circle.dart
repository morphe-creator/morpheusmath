/// 고1 2학기 「원의 방정식」 (고1 과정 grade 10, 2022 개정 공통수학2 「도형의 방정식」 두 번째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h1-circle.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다, O/X는 판단이 빛나는 곳에만)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리 Lv 2~4(data/advanced/h1_circle_advanced.dart) → 대단원 평가.
///
/// 소단원
/// - 고1-원-01 원의 방정식 (표준형, 중심 · 반지름 읽기, 원 위의 점, 지름의 양 끝점, 중심이 직선 위에 있는 원, 외접원, 거리의 최댓값 · 최솟값)
/// - 고1-원-02 원의 일반형과 좌표축에 접하는 원 (완전제곱식, 원이 될 조건 A² + B² − 4C > 0, x축 · y축 · 두 축에 접하는 원)
/// - 고1-원-03 원과 직선의 위치 관계 (판별식 D vs 중심과 직선 사이의 거리 d와 반지름 r, 현의 길이, 거리의 최댓값 · 최솟값)
/// - 고1-원-04 원의 접선의 방정식 (원 위의 점에서의 접선, 기울기가 주어진 접선, 평행 · 수직 조건, 접점)
/// - 고1-원-05 원 밖의 점에서 그은 접선 · 두 원의 교점 (접선의 길이, 접선의 기울기, 공통현, 두 원의 교점을 지나는 원)
///
/// 단계 key 규칙은 직선 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
/// 소단원을 늘릴 때는 트리를 [unitH1Circle.trees] 끝에 붙이기만 한다(기존 단계 id · 진도 키는 그대로).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high1_circle_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 공통수학2 성취기준: [10공수2-01-06] 원의 방정식, [10공수2-01-07] 원과 직선의 위치 관계.
const List<String> _codesEq = ['10공수2-01-06'];
const List<String> _codesRel = ['10공수2-01-07'];

typedef _Fact = (String, bool, String);

ElemProblem _fact(Random r, List<_Fact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// 0이 아닌 좌표를 가진 중심 하나.
(int, int) _ctr(Random r, [int lo = -4, int hi = 4]) => (nz(r, lo, hi), nz(r, lo, hi));

// ───────────────────────── 01 원의 방정식 ─────────────────────────

const List<_Fact> _t1Facts = [
  ('원은 한 점(중심)에서 같은 거리에 있는 점들로 이루어진 도형이다.', true, '컴퍼스 바늘(중심)에서 연필 끝까지의 거리가 늘 같아서 원이 그려져요. 그 거리가 반지름의 길이예요.'),
  ('중심이 (a, b)이고 반지름의 길이가 r인 원의 방정식은 (x − a)² + (y − b)² = r²이다.', true, '원 위의 점 (x, y)와 중심 (a, b) 사이의 거리가 r라는 식을 제곱한 거예요.'),
  ('원 (x − 2)² + (y + 3)² = 16의 중심의 좌표는 (2, 3)이다.', false, '(y + 3)² = (y − (−3))²이라 중심은 (2, −3)이에요. 괄호 안 부호와 중심의 좌표의 부호는 반대예요.'),
  ('원 x² + y² = 9의 반지름의 길이는 9이다.', false, '오른쪽 수는 반지름의 길이의 제곱이에요. r² = 9라서 반지름의 길이는 3이에요.'),
  ('중심이 원점이고 반지름의 길이가 r인 원의 방정식은 x² + y² = r이다.', false, '원점에서의 거리가 r이니 √{x² + y²} = r, 양변을 제곱하면 x² + y² = r²이에요.'),
  ('원의 방정식은 두 점 사이의 거리 공식에서 나온다.', true, '점 P(x, y)와 중심 C(a, b) 사이의 거리 √{(x − a)² + (y − b)²} = r의 양변을 제곱한 것이 원의 방정식이에요.'),
  ('지름의 양 끝점이 주어지면 두 점을 이은 선분의 중점이 원의 중심이다.', true, '지름은 중심을 지나고, 중심은 지름을 이등분해요. 그래서 중심은 양 끝점의 중점이에요.'),
  ('지름의 양 끝점 사이의 거리가 그 원의 반지름의 길이이다.', false, '양 끝점 사이의 거리는 지름의 길이예요. 반지름의 길이는 그 절반이에요.'),
  ('점 P의 좌표를 원의 방정식에 대입하여 등식이 성립하면 점 P는 그 원 위에 있다.', true, '방정식을 만족하는 점이 바로 원 위의 점이에요. 등식이 성립하지 않으면 원 위에 있지 않아요.'),
  ('방정식 (x − 1)² + (y − 2)² = −4는 반지름의 길이가 2인 원을 나타낸다.', false, '왼쪽은 제곱의 합이라 0 이상이에요. 음수와 같아질 수 없으니 이 방정식을 만족하는 점은 없어요.'),
  ('원 (x − a)² + (y − b)² = r²을 평면에서 옮겨도 반지름의 길이는 그대로 r이다.', true, '중심의 좌표만 달라지고 모양과 크기는 그대로예요.'),
];

/// 표준형에서 중심 · 반지름 읽기 O/X.
ElemProblem _centerOx(Random r) {
  final (a, b) = _ctr(r);
  final rr = rnd(r, 2, 6), k = rr * rr;
  final truth = r.nextBool();
  var cx = a, cy = b, shownR = '$rr';
  if (!truth) {
    if (r.nextBool()) {
      if (r.nextBool()) {
        cx = -a;
      } else {
        cy = -b;
      }
    } else {
      shownR = '$k';
    }
  }
  return h1Ox('원 ${circStd(a, b, k)}의 중심의 좌표는 ${fgo(pt(cx, cy))} 반지름의 길이는 $shownR이다.', truth,
      '(x − a)² + (y − b)² = r² 꼴과 견주면 중심은 ${pt(a, b)}, 반지름의 길이는 √{$k} = ${fyo(rr)}. 괄호 안 부호와 중심의 좌표의 부호는 반대이고, 오른쪽 수는 반지름의 길이의 제곱이에요.');
}

/// 중심과 반지름으로 원의 방정식 고르기.
ElemProblem _stdChoice(Random r) {
  final (a, b) = _ctr(r);
  final k = pick(r, const [2, 3, 5, 6, 7, 8, 9, 10, 12, 13, 16, 18, 20, 25]);
  final root = isqrt(k);
  return h1Choice(r, '중심이 ${fgo(pt(a, b))} 반지름의 길이가 ${rad(k)}인 원의 방정식은?', circStd(a, b, k), [
    circStd(-a, -b, k),
    if (root != null) circStd(a, b, root) else circStd(a, b, 2 * k),
    circStd(-a, b, k),
    circStd(a, -b, k),
    circStd(b, a, k),
    circStd(a, b, k + 1),
    circStd(-a, -b, k + 1),
  ], '중심 ${fwa(pt(a, b))} 반지름의 길이 ${feul(rad(k))} (x − a)² + (y − b)² = r²에 넣어요. r² = ${fira(k)} 원의 방정식은 ${fyo(circStd(a, b, k))}.');
}

/// 점이 원 위에 있는지 O/X.
ElemProblem _onCircleOx(Random r) {
  final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
  final (k, u, v) = richVec(r);
  final truth = r.nextBool();
  var px = a + u, py = b + v;
  if (!truth) {
    if (r.nextBool()) {
      px += u > 0 ? 1 : -1;
    } else {
      py += v > 0 ? 1 : -1;
    }
  }
  final val = (px - a) * (px - a) + (py - b) * (py - b);
  final on = val == k;
  return h1Ox('점 ${fen(pt(px, py))} 원 ${circStd(a, b, k)} 위의 점이다.', on,
      '점의 좌표를 대입하면 (${numText(px)} − ${par(a)})² + (${numText(py)} − ${par(b)})² = ${fyo(val)}. ${on ? '오른쪽 ${fwa(k)} 같아 원 위에 있어요' : '오른쪽 ${fwa(k)} 달라 원 위에 있지 않아요'}.');
}

/// 지름의 양 끝점으로 원의 방정식 고르기.
ElemProblem _diamChoice(Random r) {
  while (true) {
    final a1 = rnd(r, -5, 5), a2 = rnd(r, -5, 5), b1 = rnd(r, -5, 5), b2 = rnd(r, -5, 5);
    if ((a1 + b1).isOdd || (a2 + b2).isOdd || (a1 == b1 && a2 == b2)) continue;
    final c1 = (a1 + b1) ~/ 2, c2 = (a2 + b2) ~/ 2;
    if (c1 == 0 && c2 == 0) continue;
    final d2 = dist2(a1, a2, b1, b2), k = d2 ~/ 4;
    return h1Choice(r, '두 점 ${npt('A', a1, a2)}, ${npt('B', b1, b2)}에 대하여 선분 AB를 지름으로 하는 원의 방정식은?', circStd(c1, c2, k), [
      circStd(c1, c2, d2),
      circStd(-c1, -c2, k),
      circStd(c1, c2, 2 * k),
      circStd(c1 + 1, c2, k),
      circStd(c1, c2 - 1, k),
      circStd(c1, c2, k + 1),
    ], '중심은 선분 AB의 중점 ${fyo(pt(c1, c2))}. 반지름의 길이는 AB의 절반이라 r² = {AB²/4} = {$d2/4} = ${fyo(k)}. 따라서 원의 방정식은 ${fyo(circStd(c1, c2, k))}.');
  }
}

ElemProblem _t1Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t1Facts),
      1 => _centerOx(r),
      2 => _stdChoice(r),
      3 => _onCircleOx(r),
      _ => _diamChoice(r),
    };

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b) = (rnd(r, -6, 6), rnd(r, -6, 6));
      final rr = rnd(r, 1, 7);
      return signedQ(r, '원 ${circStd(a, b, rr * rr)}의 중심의 좌표를 (p, q), 반지름의 길이를 r이라 할 때, p + q + r의 값은?', a + b + rr,
          '중심은 ${pt(a, b)}, 반지름의 길이는 √{${rr * rr}} = ${fyo(rr)}. p + q + r = ${numText(a)} + ${par(b)} + $rr = ${fyo(numText(a + b + rr))}.');
    case 1:
      final (a, b) = (rnd(r, -5, 5), rnd(r, -5, 5));
      final (u, v) = (nz(r, -4, 4), rnd(r, -4, 4));
      final px = a + u, py = b + v, k = u * u + v * v;
      return signedQ(r, '중심이 ${fgo(npt('C', a, b))} 점 ${feul(npt('P', px, py))} 지나는 원의 방정식을 (x − p)² + (y − q)² = k라 할 때, p + q + k의 값은?', a + b + k,
          '반지름의 길이는 CP예요. k = CP² = (${numText(px)} − ${par(a)})² + (${numText(py)} − ${par(b)})² = ${fira(k)} p + q + k = ${numText(a)} + ${par(b)} + $k = ${fyo(numText(a + b + k))}.');
    case 2:
      while (true) {
        final a1 = rnd(r, -6, 6), a2 = rnd(r, -6, 6), b1 = rnd(r, -6, 6), b2 = rnd(r, -6, 6);
        if ((a1 + b1).isOdd || (a2 + b2).isOdd || (a1 == b1 && a2 == b2)) continue;
        final c1 = (a1 + b1) ~/ 2, c2 = (a2 + b2) ~/ 2, k = dist2(a1, a2, b1, b2) ~/ 4;
        return signedQ(r, '두 점 ${npt('A', a1, a2)}, ${npt('B', b1, b2)}에 대하여 선분 AB를 지름으로 하는 원의 방정식을 (x − p)² + (y − q)² = k라 할 때, p + q + k의 값은?', c1 + c2 + k,
            '중심은 AB의 중점 ${fyo(pt(c1, c2))}. k는 반지름의 길이의 제곱이라 {AB²/4} = {${dist2(a1, a2, b1, b2)}/4} = ${fyo(k)}. p + q + k = ${fyo(numText(c1 + c2 + k))}.');
      }
    default:
      final (a, b) = (rnd(r, -4, 4), rnd(r, -4, 4));
      final (k, u, v) = richVec(r);
      final c = a + u;
      return signedQ(r, '점 (${numText(c)}, t)가 원 ${circStd(a, b, k)} 위에 있을 때, 모든 실수 t의 값의 합은?', 2 * b,
          '대입하면 (${numText(c)} − ${par(a)})² + (t − ${par(b)})² = ${fira(k)} (t − ${par(b)})² = ${k - u * u} = ${par(v.abs())}². t = ${numText(b + v.abs())} 또는 t = ${fyo(numText(b - v.abs()))}. '
          '합은 ${fyo(numText(2 * b))}. 두 점은 중심을 지나고 x축에 평행한 직선에 대하여 대칭이라 합이 늘 2 × ${fyo(par(b))}.');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final p = rnd(r, -4, 4);
        final k = pick(r, kRich2);
        final vs = [...vecsOfLen2(k)]..shuffle(r);
        final v1 = vs[0], v2 = vs[1];
        if (v1.$1 == v2.$1) continue;
        final ax = p + v1.$1, ay = v1.$2, bx = p + v2.$1, by = v2.$2;
        final askR = r.nextBool();
        final head = '중심이 x축 위에 있고 두 점 ${npt('A', ax, ay)}, ${feul(npt('B', bx, by))} 지나는 원';
        final why = '중심을 (t, 0)이라 하면 (t − ${par(ax)})² + ${par(ay)}² = (t − ${par(bx)})² + ${par(by)}²에서 t²이 지워져 일차방정식이 되고, 풀면 t = ${fyo(numText(p))}. '
            '반지름의 길이의 제곱은 (${numText(p)} − ${par(ax)})² + ${par(ay)}² = ${fyo(k)}';
        if (askR) return numQ('$head의 넓이를 Sπ라 할 때, S의 값은?', k, '$why. 넓이는 $kπ예요.');
        return signedQ(r, '$head의 중심의 x좌표는?', p, '$why.');
      }
    case 1:
      while (true) {
        final m = pick(r, const [1, 2, 3, -1, -2]), n = rnd(r, -3, 3);
        final p = rnd(r, -3, 3), q = m * p + n;
        if (q.abs() > 6) continue;
        final k = pick(r, kRich2);
        final vs = [...vecsOfLen2(k)]..shuffle(r);
        final v1 = vs[0], v2 = vs[1];
        final dx = v2.$1 - v1.$1, dy = v2.$2 - v1.$2;
        if (dx + m * dy == 0) continue;
        final ax = p + v1.$1, ay = q + v1.$2, bx = p + v2.$1, by = q + v2.$2;
        return signedQ(r, '중심이 직선 ${yLineI(m, n)} 위에 있고 두 점 ${npt('A', ax, ay)}, ${feul(npt('B', bx, by))} 지나는 원의 중심의 좌표를 (p, q)라 할 때, p + q의 값은?', p + q,
            '중심을 (t, ${lin(m, n, 't')})로 놓고 CA² = CB²을 세우면 t²이 지워져 일차방정식이 돼요. 풀면 t = ${numText(p)}, 중심은 ${fyo(pt(p, q))}. p + q = ${fyo(numText(p + q))}.');
      }
    case 2:
      final c = pick(r, const [5, 10]);
      final (u, v) = pick(r, vecsOfLen2(c * c));
      final (a, b) = (rnd(r, -2, 2), rnd(r, -2, 2));
      final rr = rnd(r, 1, c - 1);
      final ax = a + u, ay = b + v;
      final kind = rnd(r, 0, 2);
      final head = '점 ${fwa(npt('A', ax, ay))} 원 ${circStd(a, b, rr * rr)} 위의 점 P에 대하여 선분 AP의 길이의';
      final why = '중심 C${fwa(pt(a, b))} 점 A 사이의 거리는 √{${par(u)}² + ${par(v)}²} = ${fyo(c)}. A가 원 밖에 있으니 P가 직선 AC 위에 올 때 최대 · 최소예요. '
          '최댓값은 $c + $rr = ${c + rr}, 최솟값은 $c − $rr = ${fyo(c - rr)}';
      return switch (kind) {
        0 => numQ('$head 최댓값은?', c + rr, '$why.'),
        1 => numQ('$head 최솟값은?', c - rr, '$why.'),
        _ => numQ('$head 최댓값을 M, 최솟값을 m이라 할 때, M × m의 값은?', (c + rr) * (c - rr), '$why. M × m = ${c + rr} × ${c - rr} = ${fyo((c + rr) * (c - rr))}.'),
      };
    default:
      while (true) {
        final (p, q) = (rnd(r, -2, 2), rnd(r, -2, 2));
        final k = pick(r, kRich2);
        final vs = [...vecsOfLen2(k)]..shuffle(r);
        final v1 = vs[0], v2 = vs[1], v3 = vs[2];
        if ((v2.$1 - v1.$1) * (v3.$2 - v1.$2) - (v2.$2 - v1.$2) * (v3.$1 - v1.$1) == 0) continue;
        final (aa, bb, cc) = genOf(p, q, k);
        final pts = [(p + v1.$1, q + v1.$2), (p + v2.$1, q + v2.$2), (p + v3.$1, q + v3.$2)];
        return signedQ(r, '세 점 ${npt('A', pts[0].$1, pts[0].$2)}, ${npt('B', pts[1].$1, pts[1].$2)}, ${feul(npt('C', pts[2].$1, pts[2].$2))} 지나는 원의 방정식을 x² + y² + Ax + By + C = 0이라 할 때, A + B + C의 값은?', aa + bb + cc,
            '세 점의 좌표를 대입하면 A, B, C에 대한 연립일차방정식이 돼요(x², y²은 상수로 바뀌어요). 두 식씩 빼서 C를 지우고 풀면 A = ${numText(aa)}, B = ${numText(bb)}, C = ${fyo(numText(cc))}. '
            '곧 ${circStd(p, q, k)}, 중심 ${pt(p, q)}, 반지름의 길이의 제곱 ${fyo(k)}. A + B + C = ${fyo(numText(aa + bb + cc))}.');
      }
  }
}

final ElemTree _h1Circle1 = manuscriptTree(
  id: '고1-원-01',
  title: '원의 방정식',
  codes: _codesEq,
  summary: '중심이 (a, b)이고 반지름의 길이가 r인 원은 (x − a)² + (y − b)² = r²이에요. 두 점 사이의 거리 공식을 제곱한 식이라 '
      '중심 · 반지름을 바로 읽고, 지름의 양 끝점 · 지나는 점 · 중심의 조건으로 원을 구할 수 있어요.',
  stages: [
    stage('고1-원-01', 'check', _check, '개념 이해', 25, 'H1-CI-01-K', _t1Check),
    stage('고1-원-01', 'compute', _c, '중심 · 반지름 · 지름 · 원 위의 점', 35, 'H1-CI-01-C', _t1Calc),
    stage('고1-원-01', 'compute2', _c, '중심의 조건 · 세 점 · 거리의 최댓값과 최솟값', 45, 'H1-CI-01-D', _t1Deep),
  ],
);

// ───────────────────────── 02 원의 일반형과 좌표축에 접하는 원 ─────────────────────────

const List<_Fact> _t2Facts = [
  ('방정식 x² + y² + Ax + By + C = 0이 원을 나타내려면 A² + B² − 4C > 0이어야 한다.', true, '완전제곱식으로 고치면 (x + {A/2})² + (y + {B/2})² = {A² + B² − 4C/4}예요. 오른쪽이 양수여야 반지름이 있어요.'),
  ('x² + y² + Ax + By + C = 0 꼴의 방정식은 언제나 원을 나타낸다.', false, '오른쪽 {A² + B² − 4C/4}가 0이면 한 점, 음수이면 아무 점도 나타내지 않아요.'),
  ('원의 방정식을 전개하면 x²과 y²의 계수가 같고 xy항이 없다.', true, '(x − a)² + (y − b)² = r²을 펼치면 x² + y² − 2ax − 2by + (a² + b² − r²) = 0이에요.'),
  ('방정식 x² + 2y² − 4x = 0은 원을 나타낸다.', false, 'x²과 y²의 계수가 달라요. 원의 방정식은 두 계수가 같아야 해요.'),
  ('원 x² + y² + Ax + By + C = 0의 중심의 좌표는 (−{A/2}, −{B/2})이다.', true, 'x² + Ax = (x + {A/2})² − {A²/4}처럼 완전제곱식으로 고치면 중심이 보여요.'),
  ('중심이 (a, b)인 원이 x축에 접하면 반지름의 길이는 |b|이다.', true, 'x축에 접하면 중심에서 x축까지의 거리, 곧 중심의 y좌표의 절댓값이 반지름의 길이예요.'),
  ('중심이 (a, b)인 원이 y축에 접하면 반지름의 길이는 |b|이다.', false, 'y축까지의 거리는 x좌표의 절댓값 |a|예요. x축에 접할 때가 |b|예요.'),
  ('x축과 y축에 동시에 접하는 원의 중심은 직선 y = x 또는 직선 y = −x 위에 있다.', true, '두 축까지의 거리가 같아야 하니 |a| = |b|예요.'),
  ('제1사분면에서 x축과 y축에 동시에 접하고 반지름의 길이가 r인 원의 방정식은 (x − r)² + (y − r)² = r²이다.', true, '중심이 (r, r)이고 반지름의 길이가 r이에요.'),
  ('방정식 x² + y² − 2x + 4y + 5 = 0은 반지름의 길이가 양수인 원을 나타낸다.', false, '(x − 1)² + (y + 2)² = 0이라 점 (1, −2) 하나만 나타내요. A² + B² − 4C = 4 + 16 − 20 = 0이에요.'),
  ('원의 일반형에서 중심과 반지름을 찾으려면 x끼리, y끼리 묶어 완전제곱식으로 고친다.', true, '이차함수의 꼭짓점을 찾던 방법과 같아요.'),
];

/// 일반형에서 중심 고르기.
ElemProblem _genCenterChoice(Random r) {
  final (a, b) = _ctr(r);
  final k = rnd(r, 1, 20);
  final (aa, bb, cc) = genOf(a, b, k);
  return h1Choice(r, '원 ${circGen(aa, bb, cc)}의 중심의 좌표는?', pt(a, b), [pt(-a, -b), pt(aa, bb), pt(-aa, -bb), pt(b, a), pt(a, -b), pt(-a, b), pt(a + 1, b)],
      'x끼리, y끼리 묶어 완전제곱식으로 고치면 ${fyo(circStd(a, b, k))}. 중심은 (−{A/2}, −{B/2}) = ${fyo(pt(a, b))}.');
}

/// 일반형의 반지름 O/X.
ElemProblem _genRadiusOx(Random r) {
  final (a, b) = _ctr(r);
  final k = rnd(r, 2, 20);
  final (aa, bb, cc) = genOf(a, b, k);
  final truth = r.nextBool();
  final cands = [k + 1, k + 2, a * a + b * b, k * k, (cc.abs() == k ? k + 3 : cc.abs())].where((w) => w > 0 && w != k).toList();
  final shown = truth ? k : pick(r, cands);
  return h1Ox('원 ${circGen(aa, bb, cc)}의 반지름의 길이는 ${rad(shown)}이다.', truth,
      '완전제곱식으로 고치면 ${fyo(circStd(a, b, k))}. 반지름의 길이는 ${fyo(rad(k))}.');
}

/// 원을 나타내는지 O/X(A² + B² − 4C의 부호).
ElemProblem _isCircleOx(Random r) {
  final aa = 2 * rnd(r, -3, 3), bb = 2 * rnd(r, -3, 3);
  if (aa == 0 && bb == 0) return _isCircleOx(r);
  final edge = (aa * aa + bb * bb) ~/ 4;
  final want = rnd(r, 0, 2);
  final cc = switch (want) { 0 => edge - rnd(r, 1, 4), 1 => edge, _ => edge + rnd(r, 1, 4) };
  final disc = aa * aa + bb * bb - 4 * cc;
  final truth = disc > 0;
  final rest = edge - cc;
  return h1Ox('방정식 ${fen(circGen(aa, bb, cc))} 원을 나타낸다.', truth,
      'A² + B² − 4C = ${aa * aa} + ${bb * bb} − ${par(4 * cc)} = ${fyo(numText(disc))}. 완전제곱식으로 고치면 ${sqTerm(-aa ~/ 2)} + ${sqTerm(-bb ~/ 2, 'y')} = ${fira(numText(rest))} '
      '${truth ? '오른쪽이 양수라 원이에요.' : (disc == 0 ? '오른쪽이 0이라 점 하나만 나타내요.' : '오른쪽이 음수라 만족하는 점이 없어요.')}');
}

/// 좌표축에 접하는 원 고르기.
ElemProblem _axisTanChoice(Random r) {
  while (true) {
    final (a, b) = _ctr(r);
    if (a.abs() == b.abs()) continue;
    final onX = r.nextBool();
    final k = onX ? b * b : a * a;
    final other = onX ? a * a : b * b;
    return h1Choice(r, '중심이 ${fgo(pt(a, b))} ${onX ? 'x축' : 'y축'}에 접하는 원의 방정식은?', circStd(a, b, k), [
      circStd(a, b, other),
      circStd(-a, -b, k),
      circStd(a, b, a * a + b * b),
      circStd(a, b, onX ? b.abs() : a.abs()),
      circStd(-a, -b, other),
      circStd(a, b, k + 1),
    ], '${onX ? 'x축' : 'y축'}에 접하면 반지름의 길이는 중심의 ${onX ? 'y좌표' : 'x좌표'}의 절댓값 ${fyo(onX ? b.abs() : a.abs())}. r² = ${fira(k)} 원의 방정식은 ${fyo(circStd(a, b, k))}.');
  }
}

ElemProblem _t2Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t2Facts),
      1 => _genCenterChoice(r),
      2 => _genRadiusOx(r),
      3 => _isCircleOx(r),
      _ => _axisTanChoice(r),
    };

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b) = (rnd(r, -5, 5), rnd(r, -5, 5));
      if (a == 0 && b == 0) return _t2Calc(r, i);
      final rr = rnd(r, 1, 6);
      final (aa, bb, cc) = genOf(a, b, rr * rr);
      return signedQ(r, '원 ${circGen(aa, bb, cc)}의 중심의 좌표를 (p, q), 반지름의 길이를 r이라 할 때, p + q + r의 값은?', a + b + rr,
          '완전제곱식으로 고치면 ${fyo(circStd(a, b, rr * rr))}. 중심은 ${pt(a, b)}, 반지름의 길이는 ${fyo(rr)}. p + q + r = ${fyo(numText(a + b + rr))}.');
    case 1:
      while (true) {
        final aa = rnd(r, -6, 6), bb = rnd(r, -6, 6);
        final s = aa * aa + bb * bb;
        if (s < 8) continue;
        final mx = s % 4 == 0 ? s ~/ 4 - 1 : s ~/ 4;
        return signedQ(r, '방정식 x² + y²${plusTerm(aa, 'x')}${plusTerm(bb, 'y')} + k = 0이 원을 나타내도록 하는 정수 k의 최댓값은?', mx,
            '원이 되려면 A² + B² − 4C > 0, 곧 ${par(aa)}² + ${par(bb)}² − 4k > 0이에요. 4k < ${fira(s)} k < {$s/4}. 이 범위의 가장 큰 정수는 ${fyo(numText(mx))}.');
      }
    case 2:
      final aa = 2 * nz(r, -4, 4), bb = 2 * nz(r, -4, 4);
      if (aa.abs() == bb.abs()) return _t2Calc(r, i);
      final onX = r.nextBool();
      final k = onX ? aa * aa ~/ 4 : bb * bb ~/ 4;
      return numQ('원 x² + y²${plusTerm(aa, 'x')}${plusTerm(bb, 'y')} + k = 0이 ${onX ? 'x축' : 'y축'}에 접할 때, 상수 k의 값은?', k,
          '완전제곱식으로 고치면 ${sqTerm(-aa ~/ 2)} + ${sqTerm(-bb ~/ 2, 'y')} = ${aa * aa ~/ 4 + bb * bb ~/ 4} − ${fyo('k')}. 중심은 ${fyo(pt(-aa ~/ 2, -bb ~/ 2))}. '
          '${onX ? 'x축' : 'y축'}에 접하면 반지름의 길이는 ${fyo((onX ? bb : aa).abs() ~/ 2)}. ${aa * aa ~/ 4 + bb * bb ~/ 4} − k = ${fira((onX ? bb * bb : aa * aa) ~/ 4)} k = ${fyo(k)}.');
    default:
      while (true) {
        final p = rnd(r, 1, 6), q = rnd(r, 1, 6);
        if (p == q) continue;
        final sx = r.nextBool() ? 1 : -1, sy = r.nextBool() ? 1 : -1;
        final px = sx * p, py = sy * q;
        final quad = (sx, sy) == (1, 1) ? '(r, r)' : (sx, sy) == (-1, 1) ? '(−r, r)' : (sx, sy) == (-1, -1) ? '(−r, −r)' : '(r, −r)';
        final head = 'x축과 y축에 동시에 접하고 점 ${feul(npt('P', px, py))} 지나는 원은 두 개 있다.';
        final why = '점 P가 있는 사분면에서 두 축에 접하니 중심은 $quad, 반지름의 길이는 r이에요. (r − $p)² + (r − $q)² = r²을 정리하면 r² − ${2 * (p + q)}r + ${p * p + q * q} = 0이고, '
            '판별식 {D/4} = ${(p + q) * (p + q)} − ${p * p + q * q} = ${2 * p * q} > 0이라 r의 값은 서로 다른 두 양수예요.';
        if (r.nextBool()) {
          return numQ('$head 두 원의 반지름의 길이의 합은?', 2 * (p + q), '$why 근과 계수의 관계로 두 반지름의 길이의 합은 ${fyo(2 * (p + q))}.');
        }
        final d2 = 16 * p * q;
        return radChoice(r, '$head 두 원의 중심 사이의 거리는?', d2, [8 * p * q, 4 * p * q, 2 * (p + q) * (p + q)],
            '$why 두 근을 r₁, r₂라 하면 (r₁ − r₂)² = (r₁ + r₂)² − 4r₁r₂ = ${4 * (p + q) * (p + q)} − ${4 * (p * p + q * q)} = ${fyo(8 * p * q)}. '
            '두 중심은 직선 y = ${sx * sy > 0 ? '' : '−'}x 위에 있어 거리는 √{2} × |r₁ − r₂| = √{2 × ${8 * p * q}} = ${fyo(rad(d2))}.');
      }
  }
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final al = rnd(r, -3, 3), be = rnd(r, -2, 5);
        if (be <= al) continue;
        final m = nz(r, -3, 3), n = al + be, c = m * m - al * be;
        final eq = 'x² + y² − 2kx${plusTerm(2 * m, 'y')}${plusTerm(n, 'k')}${tail(c)} = 0';
        return numQ('방정식 $eq이 원을 나타내지 않도록 하는 정수 k의 개수는?', be - al + 1,
            '완전제곱식으로 고치면 (x − k)² + ${sqTerm(-m, 'y')} = ${fyo('k²${plusTerm(-n, 'k')}${tail(al * be)}')}. 원이 되려면 오른쪽이 양수여야 해요. '
            'k²${plusTerm(-n, 'k')}${tail(al * be)} = ${factK(al, be)} ≤ 0일 때 원이 아니므로 ${numText(al)} ≤ k ≤ ${fyo(numText(be))}. 정수는 ${be - al + 1}개예요.');
      }
    case 1:
      while (true) {
        final a = nz(r, -3, 3), p = nz(r, -3, 3), c = rnd(r, -6, 6);
        final mVal = p * p + a * a - c;
        if (mVal <= 0 || c == 0) continue;
        final eq = 'x² + y²${plusTerm(-2 * a, 'x')} + 2ky + 2k²${plusTerm(-2 * p, 'k')}${tail(c)} = 0';
        return signedQ(r, '방정식 $eq이 나타내는 원의 넓이가 최대가 되도록 하는 실수 k의 값을 α, 이때의 원의 넓이를 Sπ라 할 때, α + S의 값은?', p + mVal,
            '완전제곱식으로 고치면 ${sqTerm(a)} + (y + k)² = ${fyo('−k²${plusTerm(2 * p, 'k')}${tail(a * a - c)}')}. 오른쪽(반지름의 길이의 제곱)은 −(${xm(p, 'k')})² + ${fyo(mVal)}. '
            'k = ${numText(p)}일 때 최대 $mVal이라 α = ${numText(p)}, S = ${fyo(mVal)}. α + S = ${fyo(numText(p + mVal))}.');
      }
    case 2:
      while (true) {
        final m = pick(r, const [2, 3, -2, -3, 0]);
        final step = switch (m) { 2 || -2 => 3, 3 || -3 => 4, _ => 1 };
        final n = step * nz(r, -2, 2);
        if (n.abs() > 8) continue;
        final t1 = n ~/ (1 - m), t2 = -n ~/ (1 + m);
        if (n % (1 - m) != 0 || n % (1 + m) != 0 || t1 == 0 || t2 == 0) continue;
        final ans = t1.abs() + t2.abs();
        return numQ('중심이 직선 ${yLineI(m, n)} 위에 있고 x축과 y축에 동시에 접하는 원은 두 개 있다. 두 원의 반지름의 길이의 합은?', ans,
            '두 축에 접하면 중심은 (t, t) 또는 (t, −t) 꼴이고 반지름의 길이는 |t|예요. (t, t)를 넣으면 t = ${fira(numText(t1))} 반지름 ${t1.abs()}, '
            '(t, −t)를 넣으면 t = ${fira(numText(t2))} 반지름 ${fyo(t2.abs())}. 합은 ${fyo(ans)}.');
      }
    default:
      final (k, p, q) = richVec(r);
      final vs = [for (final v in vecsOfLen2(k)) if (v != (-p, -q)) v]..shuffle(r);
      final v1 = vs[0], v2 = vs[1];
      final ax = p + v1.$1, ay = q + v1.$2, bx = p + v2.$1, by = q + v2.$2;
      final (aa, bb, _) = genOf(p, q, k);
      if (r.nextBool()) {
        return signedQ(r, '원점 O와 두 점 ${npt('A', ax, ay)}, ${feul(npt('B', bx, by))} 지나는 원의 방정식을 x² + y² + Ax + By + C = 0이라 할 때, A + B + C의 값은?', aa + bb,
            '원점을 지나니 C = 0이에요. 두 점을 대입하면 ${ax * ax + ay * ay}${plusTerm(ax, 'A')}${plusTerm(ay, 'B')} = 0, ${bx * bx + by * by}${plusTerm(bx, 'A')}${plusTerm(by, 'B')} = 0이고, '
            '풀면 A = ${numText(aa)}, B = ${fyo(numText(bb))}. A + B + C = ${fyo(numText(aa + bb))}.');
      }
      return numQ('원점 O와 두 점 ${npt('A', ax, ay)}, ${feul(npt('B', bx, by))} 지나는 원의 넓이를 Sπ라 할 때, S의 값은?', k,
          '원을 x² + y² + Ax + By = 0(원점을 지나 C = 0)으로 놓고 두 점을 대입해 풀면 A = ${numText(aa)}, B = ${fyo(numText(bb))}. 완전제곱식으로 고치면 ${fira(circStd(p, q, k))} S = ${fyo(k)}.');
  }
}

final ElemTree _h1Circle2 = manuscriptTree(
  id: '고1-원-02',
  title: '원의 일반형과 좌표축에 접하는 원',
  codes: _codesEq,
  summary: 'x² + y² + Ax + By + C = 0은 완전제곱식으로 고쳐 중심 (−{A/2}, −{B/2})와 반지름을 읽어요. A² + B² − 4C > 0일 때만 원이에요. '
      'x축에 접하면 반지름 = |중심의 y좌표|, y축에 접하면 반지름 = |중심의 x좌표|, 두 축에 접하면 중심이 (±r, ±r)이에요.',
  stages: [
    stage('고1-원-02', 'check', _check, '개념 이해', 25, 'H1-CI-02-K', _t2Check),
    stage('고1-원-02', 'compute', _c, '일반형 · 원이 될 조건 · 축에 접하는 원', 40, 'H1-CI-02-C', _t2Calc),
    stage('고1-원-02', 'compute2', _c, '원이 될 조건 · 넓이 최대 · 두 축에 접하는 원 · 원점을 지나는 원', 45, 'H1-CI-02-D', _t2Deep),
  ],
);

// ───────────────────────── 03 원과 직선의 위치 관계 ─────────────────────────

const List<_Fact> _t3Facts = [
  ('원의 중심과 직선 사이의 거리 d가 반지름의 길이 r보다 작으면 원과 직선은 서로 다른 두 점에서 만난다.', true, 'd < r이면 직선이 원 안쪽을 지나가서 두 점에서 만나요.'),
  ('원의 중심과 직선 사이의 거리 d가 반지름의 길이 r과 같으면 원과 직선은 한 점에서 만난다(접한다).', true, 'd = r이면 직선이 원에 살짝 닿아요. 이 직선이 접선이에요.'),
  ('원의 중심과 직선 사이의 거리 d가 반지름의 길이 r보다 크면 원과 직선은 서로 다른 두 점에서 만난다.', false, 'd > r이면 직선이 원 밖을 지나가서 만나지 않아요.'),
  ('원과 직선의 방정식에서 y를 없앤 이차방정식의 판별식 D가 0이면 원과 직선은 접한다.', true, 'D = 0이면 중근, 곧 교점이 하나라서 접해요.'),
  ('원과 직선의 방정식에서 y를 없앤 이차방정식의 판별식 D가 0보다 작으면 원과 직선은 서로 다른 두 점에서 만난다.', false, 'D < 0이면 실근이 없어 만나지 않아요. 두 점에서 만나는 것은 D > 0일 때예요.'),
  ('반지름의 길이가 r인 원과 중심에서의 거리가 d(d < r)인 직선이 만나서 생기는 현의 길이는 2√{r² − d²}이다.', true, '중심에서 현에 내린 수선이 현을 이등분해요. 피타고라스 정리로 현의 절반이 √{r² − d²}예요.'),
  ('반지름의 길이가 r인 원과 중심에서의 거리가 d(d < r)인 직선이 만나서 생기는 현의 길이는 √{r² − d²}이다.', false, '√{r² − d²}는 현의 절반이에요. 현의 길이는 2√{r² − d²}예요.'),
  ('원의 중심에서 현에 내린 수선은 그 현을 이등분한다.', true, '중학교에서 배운 원의 성질이에요. 그래서 현의 길이를 피타고라스 정리로 구할 수 있어요.'),
  ('원과 직선의 위치 관계는 판별식으로도, 중심과 직선 사이의 거리로도 알 수 있다.', true, '대수(판별식)와 기하(거리) 두 길이 모두 같은 결론을 줘요. 계산이 짧은 쪽을 고르면 돼요.'),
  ('직선이 원의 중심을 지나면 원과 직선이 만나서 생기는 현의 길이는 지름의 길이와 같다.', true, 'd = 0이라 2√{r² − 0} = 2r, 곧 지름이에요.'),
  ('원과 직선은 많아야 세 점에서 만날 수 있다.', false, '대입하면 이차방정식이라 실근은 많아야 2개예요. 교점도 많아야 2개예요.'),
];

/// (a, b, √(a² + b²)): a ≥ 0, a = 0이면 b > 0.
(int, int, int) _nl(Random r) {
  final (a0, b0, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13), (1, 0, 1), (0, 1, 1)]);
  // 교과서처럼 x의 계수(없으면 y의 계수)가 양수인 꼴로만 쓴다.
  return (a0, a0 == 0 || r.nextBool() ? b0 : -b0, h);
}

/// 거리가 d인 직선 ax + by + c = 0의 c(중심 (p, q)에서).
int _cAt(int a, int b, int h, int p, int q, int d, int sg) => -a * p - b * q + sg * h * d;

const List<String> _relClaims = ['서로 다른 두 점에서 만난다', '한 점에서 만난다(접한다)', '만나지 않는다'];

/// 원과 직선의 위치 관계 O/X(거리 d와 반지름 r).
ElemProblem _relOx(Random r) {
  while (true) {
    final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
    final rr = rnd(r, 2, 5);
    final (al, be, h) = _nl(r);
    if (h == 1 && r.nextBool()) continue;
    final d = rnd(r, rr - 1, rr + 2);
    final c = _cAt(al, be, h, a, b, d, r.nextBool() ? 1 : -1);
    final rel = d < rr ? 0 : (d == rr ? 1 : 2);
    final claim = r.nextBool() ? rel : pick(r, [0, 1, 2].where((x) => x != rel).toList());
    final v = al * a + be * b + c;
    final num = '${numText(al)} × ${par(a)} + ${par(be)} × ${par(b)} + ${par(c)}';
    final dist = h == 1 ? '|$num|' : '{|$num|/√{${al * al + be * be}}}';
    final sym = d < rr ? '<' : (d == rr ? '=' : '>');
    return h1Ox('원 ${fwa(circStd(a, b, rr * rr))} 직선 ${fen(gen3(al, be, c))} ${_relClaims[claim]}.', claim == rel,
        '중심 ${fwa(pt(a, b))} 직선 사이의 거리는 $dist = ${fyo(v.abs() ~/ h)}. '
        '반지름의 길이 ${fwa(rr)} 견주면 d $sym r이라서 ${_relClaims[rel].replaceAll('만난다(접한다)', '만나요(접해요)').replaceAll('만난다', '만나요').replaceAll('만나지 않는다', '만나지 않아요')}.');
  }
}

/// 판별식의 부호 O/X.
ElemProblem _discOx(Random r) {
  final tgt = rnd(r, 0, 2);
  while (true) {
    final s = r.nextBool() ? 1 : -1;
    late int n, k;
    if (tgt == 1) {
      n = pick(r, const [2, -2, 4, -4]);
      k = n * n ~/ 2;
    } else {
      n = nz(r, -5, 5);
      k = rnd(r, 2, 13);
    }
    final q = 2 * k - n * n;
    final actual = q > 0 ? 0 : (q == 0 ? 1 : 2);
    if (actual != tgt) continue;
    final claim = r.nextBool() ? actual : pick(r, [0, 1, 2].where((x) => x != actual).toList());
    final sym = const ['>', '=', '<'][claim];
    return h1Ox('직선 ${feul(yLineI(s, n))} 원 x² + y² = $k의 방정식에 대입하여 얻은 x에 대한 이차방정식의 판별식을 D라 할 때, D $sym 0이다.', claim == actual,
        '대입하면 x² + (${lin(s, n)})² = ${fira(k)} 2x²${plusTerm(2 * s * n, 'x')}${tail(n * n - k)} = 0이에요. {D/4} = ${par(s * n)}² − 2 × ${par(n * n - k)} = ${fyo(numText(q))}. '
        '${actual == 0 ? 'D > 0이라 서로 다른 두 점에서 만나요.' : (actual == 1 ? 'D = 0이라 접해요.' : 'D < 0이라 만나지 않아요.')}');
  }
}

/// 접할 때의 y절편(근호) 고르기.
ElemProblem _tanKChoice(Random r) {
  final m = pick(r, const [1, 2, 3, -1, -2]), k = pick(r, const [2, 3, 5, 6, 7, 10]);
  final s = k * (m * m + 1);
  return radChoice(r, '직선 ${fga('y = ${coefOf(m, 'x')} + n')} 원 x² + y² = $k에 접할 때, 양수 n의 값은?', s, [k, k * m * m, 2 * k, k * (m * m + 2)],
      '원의 중심 (0, 0)과 직선 ${mxLine(m, 'n')} 사이의 거리가 반지름의 길이 √{$k}${fnBatchim(k) ? '과' : '와'} 같아야 해요. {|n|/√{${m * m + 1}}} = √{$k}에서 n² = ${fira(s)} 양수 n = ${fyo(rad(s))}.');
}

/// 현의 길이 고르기.
ElemProblem _chordChoice(Random r) {
  final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
  final rr = rnd(r, 3, 6);
  final (al, be, h) = _nl(r);
  final d = rnd(r, 1, rr - 1);
  final c = _cAt(al, be, h, a, b, d, r.nextBool() ? 1 : -1);
  final s = 4 * (rr * rr - d * d);
  return radChoice(r, '원 ${fwa(circStd(a, b, rr * rr))} 직선 ${fga(gen3(al, be, c))} 만나서 생기는 현의 길이는?', s, [rr * rr - d * d, 4 * rr * rr, 4 * (rr * rr + d * d), 2 * (rr * rr - d * d)],
      '중심 ${fwa(pt(a, b))} 직선 사이의 거리는 ${fyo(d)}. 중심에서 현에 내린 수선이 현을 이등분하니 현의 절반은 √{$rr² − $d²} = ${fyo(rad(rr * rr - d * d))}. 현의 길이는 2 × ${rad(rr * rr - d * d)} = ${fyo(rad(s))}.');
}

ElemProblem _t3Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t3Facts),
      1 => _relOx(r),
      2 => _tanKChoice(r),
      3 => _chordChoice(r),
      _ => _discOx(r),
    };

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final m = pick(r, const [0, 1, 2, -1, -2, 3]), k = rnd(r, 2, 10);
      final big = k * (m * m + 1);
      var a = 0;
      while ((a + 1) * (a + 1) < big) {
        a++;
      }
      final line = m == 0 ? 'y = n' : 'y = ${coefOf(m, 'x')} + n';
      return numQ('직선 ${fga(line)} 원 x² + y² = ${fwa(k)} 서로 다른 두 점에서 만나도록 하는 정수 n의 개수는?', 2 * a + 1,
          '중심 (0, 0)과 직선 사이의 거리가 반지름의 길이보다 작아야 해요. {|n|/√{${m * m + 1}}} < √{$k}에서 n² < ${fyo(big)}. '
          '정수 n은 ${numText(-a)}부터 $a까지 ${2 * a + 1}개예요.');
    case 1:
      final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
      final (al, be, h) = _nl(r);
      final sg = r.nextBool() ? 1 : -1;
      if (r.nextBool()) {
        final (d, half) = pick(r, const [(3, 4), (4, 3)]);
        final c = _cAt(al, be, h, a, b, d, sg);
        return numQ('원 ${fwa(circStd(a, b, 25))} 직선 ${fga(gen3(al, be, c))} 만나서 생기는 현의 길이는?', 2 * half,
            '중심 ${fwa(pt(a, b))} 직선 사이의 거리는 ${fyo(d)}. 현의 절반은 √{5² − $d²} = ${fira(half)} 현의 길이는 ${fyo(2 * half)}.');
      }
      return _chordChoice(r);
    case 2:
      while (true) {
        final (a, b) = (rnd(r, -4, 4), rnd(r, -4, 4));
        final (al, be, h) = _nl(r);
        if (h == 1) continue;
        final rr = rnd(r, 1, 4);
        final w = al * a + be * b;
        if (w == 0) continue;
        return signedQ(r, '직선 ${coefOf(al, 'x')}${plusTerm(be, 'y')} + k = 0이 원 ${circStd(a, b, rr * rr)}에 접할 때, 모든 상수 k의 값의 합은?', -2 * w,
            '중심 ${fwa(pt(a, b))} 직선 사이의 거리가 반지름의 길이 ${fwa(rr)} 같아야 해요. {|${numText(w)} + k|/$h} = $rr에서 ${numText(w)} + k = ±${fira(h * rr)} '
            'k = ${numText(-w + h * rr)} 또는 k = ${fyo(numText(-w - h * rr))}. 합은 ${fyo(numText(-2 * w))}.');
      }
    default:
      final (a, b) = (rnd(r, -2, 2), rnd(r, -2, 2));
      final rr = rnd(r, 1, 3);
      final (al, be, h) = _nl(r);
      final d = rnd(r, rr + 1, rr + 4);
      final c = _cAt(al, be, h, a, b, d, r.nextBool() ? 1 : -1);
      final askMax = r.nextBool();
      return numQ('원 ${circStd(a, b, rr * rr)} 위의 점 P와 직선 ${gen3(al, be, c)} 사이의 거리의 ${askMax ? '최댓값' : '최솟값'}은?', askMax ? d + rr : d - rr,
          '중심 ${fwa(pt(a, b))} 직선 사이의 거리는 ${fira(d)} 반지름의 길이 $rr보다 커서 직선은 원 밖을 지나요. '
          'P가 중심에서 직선에 내린 수선 위에 있을 때 최대 · 최소라 최댓값은 $d + $rr = ${d + rr}, 최솟값은 $d − $rr = ${fyo(d - rr)}.',
          figure: circleFig(circles: [(a, b, rr * rr)], lines: [(al, be, c)]));
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (p, q) = (rnd(r, -3, 3), rnd(r, -3, 3));
      final (al, be, h) = _nl(r);
      final d = rnd(r, 1, 4), half = rnd(r, 1, 5);
      final c = _cAt(al, be, h, p, q, d, r.nextBool() ? 1 : -1);
      final big = d * d + half * half;
      return numQ('원 ${fwa('${sqTerm(p)} + ${sqTerm(q, 'y')} = R')} 직선 ${fga(gen3(al, be, c))} 만나서 생기는 현의 길이가 ${2 * half}일 때, 양수 R의 값은?', big,
          '중심 ${fwa(pt(p, q))} 직선 사이의 거리는 ${fyo(d)}. 현의 절반 $half, 거리 $d, 반지름이 직각삼각형을 이루니 R = (반지름의 길이)² = $d² + $half² = ${fyo(big)}.');
    case 1:
      while (true) {
        final (p, q) = (rnd(r, -3, 3), rnd(r, -3, 3));
        final al = rnd(r, 1, 3), be = nz(r, -3, 3);
        if (gcd(al, be.abs()) != 1) continue;
        final t = nz(r, -2, 2);
        final n2 = al * al + be * be;
        final c = t * n2 - al * p - be * q;
        final big = t * t * n2 + rnd(r, 1, 8);
        final hx = p - t * al, hy = q - t * be;
        return signedQ(r, '원 ${fwa(circStd(p, q, big))} 직선 ${fga(gen3(al, be, c))} 만나는 두 점을 A, B라 하자. 선분 AB의 중점의 좌표를 (s, t)라 할 때, s + t의 값은?', hx + hy,
            '중심에서 현에 내린 수선은 현을 이등분하니 AB의 중점은 중심 ${pt(p, q)}에서 직선에 내린 수선의 발이에요. 수선은 기울기가 직선과 수직이고 중심을 지나서 '
            '(${numText(p)}${plusTerm(al, 'u')}, ${numText(q)}${plusTerm(be, 'u')}) 꼴로 쓸 수 있어요. 직선에 대입하면 u = ${fira(numText(-t))} 중점은 ${fyo(pt(hx, hy))}. s + t = ${fyo(numText(hx + hy))}.');
      }
    case 2:
      while (true) {
        final (a, b) = (rnd(r, -2, 2), rnd(r, -2, 2));
        final rr = rnd(r, 2, 4);
        final (al, be, h) = _nl(r);
        final d = rnd(r, 0, rr + 2), t = rnd(r, 1, rr + 1);
        int f(int e) => e < rr ? 2 : (e == rr ? 1 : 0);
        final e1 = (d - t).abs(), e2 = d + t;
        final cnt = f(e1) + f(e2);
        if (cnt == 0 && r.nextBool()) continue;
        final c = _cAt(al, be, h, a, b, d, r.nextBool() ? 1 : -1);
        return numQ('원 ${circStd(a, b, rr * rr)} 위의 점 중에서 직선 ${gen3(al, be, c)}까지의 거리가 $t인 점의 개수는?', cnt,
            '중심과 직선 사이의 거리는 ${fyo(d)}. 직선에서 거리가 $t인 점은 직선의 양쪽에 평행한 두 직선 위에 있고, 두 직선과 중심 사이의 거리는 $e1, ${fyo(e2)}. '
            '반지름의 길이 ${fwa(rr)} 견주면 각각 ${f(e1)}개, ${f(e2)}개라 모두 $cnt개예요.',
            figure: circleFig(circles: [(a, b, rr * rr)], lines: [(al, be, c)]));
      }
    default:
      while (true) {
        final rr = rnd(r, 1, 3);
        final a = (r.nextBool() ? 1 : -1) * rnd(r, rr + 1, 5), b = nz(r, -4, 4);
        final den = a * a - rr * rr;
        final askSum = r.nextBool();
        final ans = askSum ? Fr(2 * a * b, den) : Fr(b * b - rr * rr, den);
        final eq = '${den}k²${plusTerm(-2 * a * b, 'k')}${tail(b * b - rr * rr)} ≤ 0';
        return frOrSigned(r, '직선 y = kx가 원 ${fwa(circStd(a, b, rr * rr))} 만나도록 하는 실수 k의 최댓값을 M, 최솟값을 m이라 할 때, ${askSum ? 'M + m' : 'M × m'}의 값은?', ans,
            [askSum ? Fr(-2 * a * b, den) : Fr(rr * rr - b * b, den), Fr(2 * a * b, den + 1), Fr(b * b, den), Fr(2 * b, a)],
            '중심 ${fwa(pt(a, b))} 직선 kx − y = 0 사이의 거리가 반지름의 길이 $rr 이하여야 해요. {|${coefOf(a, 'k')} − ${par(b)}|/√{k² + 1}} ≤ ${feul(rr)} 제곱해 정리하면 $eq이에요. '
            'M, m은 이 이차방정식의 두 근이라 근과 계수의 관계로 ${askSum ? 'M + m = {${numText(2 * a * b)}/$den}' : 'M × m = {${numText(b * b - rr * rr)}/$den}'} = ${fyo(ans.text)}.');
      }
  }
}

final ElemTree _h1Circle3 = manuscriptTree(
  id: '고1-원-03',
  title: '원과 직선의 위치 관계',
  codes: _codesRel,
  summary: '원과 직선의 위치 관계는 판별식 D의 부호로도, 중심과 직선 사이의 거리 d와 반지름의 길이 r의 비교로도 알 수 있어요. '
      'd < r이면 두 점, d = r이면 접하고, d > r이면 만나지 않아요. 현의 길이는 피타고라스 정리로 2√{r² − d²}예요.',
  stages: [
    stage('고1-원-03', 'check', _check, '개념 이해', 25, 'H1-CI-03-K', _t3Check),
    stage('고1-원-03', 'compute', _c, '만나는 조건 · 현의 길이 · 접할 조건 · 최대 거리', 40, 'H1-CI-03-C', _t3Calc),
    stage('고1-원-03', 'compute2', _c, '현의 길이 거꾸로 · 현의 중점 · 거리가 같은 점 · 기울기 범위', 50, 'H1-CI-03-D', _t3Deep),
  ],
);

// ───────────────────────── 04 원의 접선의 방정식 ─────────────────────────

const List<_Fact> _t4Facts = [
  ('원 x² + y² = r² 위의 점 (x₁, y₁)에서의 접선의 방정식은 x₁x + y₁y = r²이다.', true, '접선은 반지름 OP에 수직이고 점 P를 지나요. 정리하면 x₁x + y₁y = x₁² + y₁² = r²이에요.'),
  ('원 x² + y² = r² 위의 점 (x₁, y₁)에서의 접선의 방정식은 x₁x + y₁y = r이다.', false, '오른쪽은 r이 아니라 r²이에요. 점 (x₁, y₁)을 넣어 보면 x₁² + y₁² = r²이 되어야 하거든요.'),
  ('원 x² + y² = r²에 접하고 기울기가 m인 직선의 방정식은 y = mx ± r√{m² + 1}이다.', true, '중심과 직선 y = mx + n 사이의 거리가 r이 되도록 n을 구하면 n = ±r√{m² + 1}이에요.'),
  ('기울기가 주어진 원의 접선은 하나뿐이다.', false, '원의 양쪽에 하나씩, 기울기가 같은 접선이 2개 있어요(± 두 개).'),
  ('원의 접선은 접점을 지나는 반지름과 수직이다.', true, '중학교에서 배운 원의 성질이에요. 접선의 기울기를 반지름의 기울기로 구할 수 있어요.'),
  ('원 위의 한 점에서 그을 수 있는 접선은 2개이다.', false, '원 위의 점에서는 접선이 하나뿐이에요. 접선이 2개인 것은 원 밖의 점에서 그을 때예요.'),
  ('원 (x − a)² + (y − b)² = r² 위의 점 (x₁, y₁)에서의 접선은 (x₁ − a)(x − a) + (y₁ − b)(y − b) = r²이다.', true, '원을 평행이동한 것이라 중심을 원점으로 옮겨 생각한 공식과 같은 모양이에요.'),
  ('기울기가 m인 접선은 판별식 D = 0으로도, 중심과 직선 사이의 거리 d = r로도 구할 수 있다.', true, '접한다 = 교점이 하나 = 중심에서의 거리가 반지름. 어느 쪽이든 같은 답이에요.'),
  ('원 x² + y² = 5 위의 점 (1, 2)에서의 접선의 기울기는 2이다.', false, '2는 반지름 OP의 기울기예요. 접선은 OP에 수직이라 기울기가 −{1/2}예요.'),
  ('접점이 (x₁, y₁)인 원 x² + y² = r²의 접선의 기울기는 −{x₁/y₁}이다(y₁ ≠ 0).', true, '반지름의 기울기 {y₁/x₁}과 곱해서 −1이 되는 기울기예요.'),
];

/// x₁x + y₁y = c 글.
String _tanText(int a, int b, int c) => '${coefOf(a, 'x')}${plusTerm(b, 'y')} = ${numText(c)}';

/// 원 위의 점에서의 접선 고르기.
ElemProblem _tanAtChoice(Random r) {
  final (k, x1, y1) = richVec(r);
  final root = isqrt(k);
  return h1Choice(r, '원 x² + y² = $k 위의 점 ${pt(x1, y1)}에서의 접선의 방정식은?', _tanText(x1, y1, k), [
    _tanText(x1, y1, -k),
    _tanText(y1, x1, k),
    _tanText(x1, -y1, k),
    if (root != null) _tanText(x1, y1, root) else _tanText(x1, y1, 2 * k),
    _tanText(-y1, x1, 0),
    _tanText(-x1, y1, k),
  ], '원 x² + y² = r² 위의 점 (x₁, y₁)에서의 접선은 x₁x + y₁y = r²이에요. x₁ = ${numText(x1)}, y₁ = ${fyo(numText(y1))}. 따라서 ${fyo(_tanText(x1, y1, k))}.');
}

/// 기울기가 주어진 접선 O/X.
ElemProblem _tanSlopeOx(Random r) {
  final m = pick(r, const [1, 2, 3, -1, -2, -3]), k = pick(r, const [2, 3, 4, 5, 8, 9]);
  final good = k * (m * m + 1);
  final truth = r.nextBool();
  final bads = [k * m * m + 1, k + m * m, k * (m * m - 1), k * m * m].where((w) => w > 0 && w != good).toList();
  final shown = truth ? good : pick(r, bads);
  return h1Ox('원 x² + y² = $k에 접하고 기울기가 ${numText(m)}인 직선의 방정식은 y = ${coefOf(m, 'x')} ± ${rad(shown)}이다.', truth,
      'y = mx ± r√{m² + 1}에 r = ${rad(k)}, m = ${fen(numText(m))} 넣으면 ± √{$k × ${m * m + 1}} = ±${fyo(rad(good))}.');
}

/// 원 위의 점에서의 접선의 기울기 O/X.
ElemProblem _tanPerpOx(Random r) {
  final (k, x1, y1) = richVec(r);
  final good = Fr(-x1, y1);
  final truth = r.nextBool();
  final shown = truth ? good : (r.nextBool() ? Fr(y1, x1) : Fr(x1, y1));
  return h1Ox('원 x² + y² = $k 위의 점 ${pt(x1, y1)}에서의 접선의 기울기는 ${shown.text}이다.', truth,
      '반지름 OP의 기울기는 ${fira(Fr(y1, x1).text)} 이에 수직인 접선의 기울기는 −{x₁/y₁} = ${fyo(good.text)}.');
}

/// 기울기가 같은 두 접선의 y절편의 곱 고르기.
ElemProblem _tanProdChoice(Random r) {
  final m = pick(r, const [1, 2, -1, -2, 3]), k = rnd(r, 2, 6);
  final v = k * (m * m + 1);
  return signedQ(r, '원 x² + y² = $k에 접하고 기울기가 ${numText(m)}인 두 직선의 y절편의 곱은?', -v,
      '접선은 y = ${coefOf(m, 'x')} ± √{$k × ${m * m + 1}}이라 두 y절편은 ±${fyo(rad(v))}. 곱은 −($v) = ${fyo(numText(-v))}.');
}

ElemProblem _t4Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t4Facts),
      1 => _tanAtChoice(r),
      2 => _tanSlopeOx(r),
      3 => _tanPerpOx(r),
      _ => _tanProdChoice(r),
    };

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (k, x1, y1) = richVec(r);
      final onY = r.nextBool();
      final ans = onY ? Fr(k, y1) : Fr(k, x1);
      return frOrSigned(r, '원 x² + y² = $k 위의 점 ${pt(x1, y1)}에서의 접선의 ${onY ? 'y절편' : 'x절편'}은?', ans, [-ans, onY ? Fr(k, x1) : Fr(k, y1), Fr(y1, x1), ans + fi(1)],
          '접선은 ${fyo(_tanText(x1, y1, k))}. ${onY ? 'x = 0' : 'y = 0'}을 넣으면 ${onY ? '${coefOf(y1, 'y')} = ${fira(k)} y' : '${coefOf(x1, 'x')} = ${fira(k)} x'} = ${fyo(ans.text)}.');
    case 1:
      final m = pick(r, const [1, 2, 3, -1, -2, -3]), t = rnd(r, 1, 3);
      final big = (m * m + 1) * t * t;
      return numQ('원 x² + y² = $big에 접하고 기울기가 ${numText(m)}인 두 직선 중 y절편이 양수인 직선의 y절편은?', t * (m * m + 1),
          '접선을 y = ${coefOf(m, 'x')} + n으로 놓으면 원점과의 거리가 반지름의 길이와 같아야 해요. {|n|/√{${m * m + 1}}} = √{$big}에서 n² = ${fira(big * (m * m + 1))} n = ±${fyo(t * (m * m + 1))}. 양수는 ${fyo(t * (m * m + 1))}.');
    case 2:
      final (a, b) = _ctr(r, -3, 3);
      final (k, u, v) = richVec(r);
      final px = a + u, py = b + v;
      final ans = Fr(u * px + v * py, v);
      return frOrSigned(r, '원 ${circStd(a, b, k)} 위의 점 ${npt('P', px, py)}에서의 접선의 y절편은?', ans, [-ans, Fr(u * px + v * py, u), Fr(py, 1) + Fr(v, u) * fi(px), ans + fi(1)],
          '중심 C${pt(a, b)}에서 P로 가는 반지름의 기울기는 ${fira(Fr(v, u).text)} 접선의 기울기는 ${fyo(Fr(-u, v).text)}. '
          '접선 ${numText(u)}(x − ${par(px)}) + ${par(v)}(y − ${par(py)}) = 0에 x = 0을 넣으면 y = ${fyo(ans.text)}.');
    default:
      final (k, x1, y1) = richVec(r);
      final ans = Fr(k * k, 2 * (x1 * y1).abs());
      return frOrSigned(r, '원 x² + y² = $k 위의 점 ${pt(x1, y1)}에서의 접선과 x축, y축으로 둘러싸인 삼각형의 넓이는?', ans, [ans * fi(2), Fr(k, 2 * (x1 * y1).abs()), Fr(k * k, (x1 * y1).abs() * 4)],
          '접선 ${_tanText(x1, y1, k)}의 x절편은 ${Fr(k, x1).text}, y절편은 ${fyo(Fr(k, y1).text)}. 넓이는 {1/2} × {$k/${x1.abs()}} × {$k/${y1.abs()}} = ${fyo(ans.text)}.');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      final m = pick(r, const [1, 2, 3, -1, -2, -3]), t = rnd(r, 1, 3);
      final big = (m * m + 1) * t * t, ans = t * (m * m + 1);
      final c0 = rnd(r, -6, 6);
      final par0 = r.nextBool();
      final given = par0 ? yLineI(m, c0) : gen3(1, m, c0);
      final slopeWhy = par0 ? '평행하니 기울기가 같아요' : '주어진 직선의 기울기는 ${fira(Fr(-1, m).text)} 수직인 직선의 기울기는 ${fyo(numText(m))}';
      return numQ('원 x² + y² = ${fwa(big)} 접하고 직선 $given에 ${par0 ? '평행한' : '수직인'} 직선 중 y절편이 양수인 것의 y절편은?', ans,
          '$slopeWhy. 접선을 y = ${coefOf(m, 'x')} + n으로 놓으면 {|n|/√{${m * m + 1}}} = √{$big}, n = ±${fyo(ans)}. 양수는 ${fyo(ans)}.');
    case 1:
      final (k, x1, y1) = richVec(r);
      final c = rnd(r, -4, 4);
      final ans = Fr(k - y1 * c, x1);
      final q = '(a, ${numText(c)})';
      return frOrSigned(r, '원 x² + y² = $k 위의 점 ${pt(x1, y1)}에서의 접선이 점 ${feul(q)} 지날 때, 상수 a의 값은?', ans,
          [-ans, Fr(k + y1 * c, x1), Fr(k - x1 * c, y1), ans + fi(1)],
          '접선은 ${fyo(_tanText(x1, y1, k))}. 점 ${feul(q)} 넣으면 ${coefOf(x1, 'a')}${tail(y1 * c)} = ${fira(k)} a = ${fyo(ans.text)}.');
    case 2:
      final (a, b) = _ctr(r, -3, 3);
      final m = pick(r, const [1, 2, -1, -2, 3]);
      final rr = pick(r, const [1, 2, 3]);
      final base = b - m * a;
      final big = (m * m + 1) * rr * rr;
      return signedQ(r, '직선 ${fga('y = ${coefOf(m, 'x')} + n')} 원 ${circStd(a, b, big)}에 접할 때, 모든 실수 n의 값의 합은?', 2 * base,
          '중심 ${fwa(pt(a, b))} 직선 ${mxLine(m, 'n')} 사이의 거리가 반지름의 길이 ${fwa(rad(big))} 같아야 해요. '
          '{|${m > 0 ? '${numText(m * a)} − ${par(b)} + n' : '${numText(-m * a)} + ${par(b)} − n'}|/√{${m * m + 1}}} = ${rad(big)}에서 n − ${par(base)} = ±${fira(rr * (m * m + 1))} 합은 2 × ${par(base)} = ${fyo(numText(2 * base))}. '
          '대입해서 판별식 D = 0으로 풀어도 n에 대한 같은 이차방정식이 나와요.');
    default:
      final m = pick(r, const [1, 2, 3, -1, -2, -3]), t = rnd(r, 1, 3);
      final big = (m * m + 1) * t * t;
      final tx = -m * t, ty = t;
      final quad = ty > 0 ? (tx > 0 ? '1' : '2') : (tx > 0 ? '4' : '3');
      return signedQ(r, '원 x² + y² = ${fwa(big)} 기울기가 ${numText(m)}인 직선이 제$quad사분면에서 접할 때, 접점의 좌표를 (p, q)라 하자. p + q의 값은?', tx + ty,
          '접점은 원점에서 접선에 내린 수선의 발이에요. 반지름은 접선에 수직이라 기울기가 ${Fr(-1, m).text}인 직선 ${yLine(Fr(-1, m), fi(0))} 위에 접점이 있어요. '
          '이 직선과 원의 교점 중 제$quad사분면의 점은 ${fyo(pt(tx, ty))}. p + q = ${fyo(numText(tx + ty))}.');
  }
}

final ElemTree _h1Circle4 = manuscriptTree(
  id: '고1-원-04',
  title: '원의 접선의 방정식',
  codes: _codesRel,
  summary: '원 x² + y² = r² 위의 점 (x₁, y₁)에서의 접선은 x₁x + y₁y = r², 기울기가 m인 접선은 y = mx ± r√{m² + 1}이에요. '
      '접선은 접점을 지나는 반지름과 수직이고, 판별식 D = 0과 거리 d = r 어느 쪽으로도 구할 수 있어요.',
  stages: [
    stage('고1-원-04', 'check', _check, '개념 이해', 25, 'H1-CI-04-K', _t4Check),
    stage('고1-원-04', 'compute', _c, '원 위의 점에서의 접선 · 기울기가 주어진 접선 · 넓이', 40, 'H1-CI-04-C', _t4Calc),
    stage('고1-원-04', 'compute2', _c, '평행 · 수직한 접선 · 지나는 점 · 접할 조건 · 접점', 50, 'H1-CI-04-D', _t4Deep),
  ],
);

// ───────────────────────── 05 원 밖의 점에서 그은 접선 · 두 원의 교점 ─────────────────────────

const List<_Fact> _t5Facts = [
  ('원 밖의 한 점에서 그 원에 그을 수 있는 접선은 2개이다.', true, '원 밖의 점에서는 원의 양쪽으로 하나씩, 접선이 2개 그어져요.'),
  ('원 밖의 한 점 P에서 원에 그은 두 접선의 길이는 같다.', true, '두 직각삼각형 PAC, PBC가 합동(빗변 PC 공통, 반지름 CA = CB)이라서 PA = PB예요.'),
  ('원의 중심이 C, 반지름의 길이가 r일 때, 원 밖의 점 P에서 그은 접선의 길이는 √{CP² − r²}이다.', true, '접선과 반지름이 수직이라 피타고라스 정리로 (접선의 길이)² = CP² − r²이에요.'),
  ('원의 중심이 C, 반지름의 길이가 r일 때, 원 밖의 점 P에서 그은 접선의 길이는 CP − r이다.', false, 'CP − r는 P에서 원까지의 가장 짧은 거리예요. 접선의 길이는 √{CP² − r²}예요.'),
  ('원 안의 점에서는 그 원에 접선을 그을 수 없다.', true, '원 안의 점을 지나는 직선은 모두 원과 두 점에서 만나요.'),
  ('원 밖의 점 (x₁, y₁)에서 원 x² + y² = r²에 그은 접선의 방정식은 x₁x + y₁y = r²이다.', false, 'x₁x + y₁y = r²은 (x₁, y₁)이 원 위에 있을 때만 접선이에요. 원 밖의 점이면 접선의 기울기를 m으로 놓고 d = r로 구해요.'),
  ('두 원 x² + y² + Ax + By + C = 0, x² + y² + A′x + B′y + C′ = 0이 두 점에서 만날 때, 두 방정식을 변끼리 빼면 두 교점을 지나는 직선의 방정식이 된다.', true, '빼면 x², y²이 지워져 일차방정식이 되고, 두 교점은 이 식도 만족해요.'),
  ('두 원의 공통현은 두 원의 중심을 이은 직선과 수직이다.', true, '두 중심은 모두 공통현의 수직이등분선 위에 있어요.'),
  ('두 원의 공통현은 언제나 두 원의 중심을 지난다.', false, '공통현은 두 중심을 이은 직선과 수직으로 만나요. 중심을 지나는 것은 특별한 경우뿐이에요.'),
  ('두 원의 교점을 지나는 원은 (첫째 원의 식) + k(둘째 원의 식) = 0 (k ≠ −1) 꼴로 나타낼 수 있다.', true, 'k = −1이면 x², y²이 지워져 공통현(직선)이 되고, 그 밖의 k에서는 두 교점을 지나는 원이에요.'),
];

/// 두 원이 서로 다른 두 점에서 만나는지(반지름의 제곱 k1, k2, 중심 사이 거리의 제곱 d2).
bool _twoMeet(int k1, int k2, int d2) {
  final r1 = sqrt(k1), r2 = sqrt(k2), d = sqrt(d2);
  return d > (r1 - r2).abs() + 1e-9 && d < r1 + r2 - 1e-9;
}

/// 접선의 길이 고르기.
ElemProblem _tanLenChoice(Random r) {
  while (true) {
    final (a, b) = (rnd(r, -2, 2), rnd(r, -2, 2));
    final rr = rnd(r, 1, 3);
    final wx = rnd(r, -5, 5), wy = rnd(r, -5, 5);
    final c2 = wx * wx + wy * wy;
    if (c2 <= rr * rr + 1) continue;
    final l2 = c2 - rr * rr;
    final px = a + wx, py = b + wy;
    if (px.abs() > 7 || py.abs() > 7) continue;
    return radChoice(r, '점 ${npt('P', px, py)}에서 원 ${circStd(a, b, rr * rr)}에 그은 접선의 길이는?', l2, [c2 + rr * rr, c2, c2 - rr, rr * rr + 1],
        '중심 C${fwa(pt(a, b))} P 사이의 거리의 제곱은 CP² = ${par(wx)}² + ${par(wy)}² = ${fyo(c2)}. 접선과 반지름은 수직이라 (접선의 길이)² = CP² − r² = $c2 − ${rr * rr} = ${fyo(l2)}. 접선의 길이는 ${fyo(rad(l2))}.',
        figure: circleFig(circles: [(a, b, rr * rr)], points: [('P', px, py)]));
  }
}

/// 원 밖 · 위 · 안의 점에서 그을 수 있는 접선의 개수 O/X.
ElemProblem _tanCountOx(Random r) {
  final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
  final kind = rnd(r, 0, 2);
  late int k, u, v;
  if (kind == 1) {
    (k, u, v) = richVec(r);
  } else {
    k = pick(r, const [4, 9, 16, 25]);
    while (true) {
      u = rnd(r, -6, 6);
      v = rnd(r, -6, 6);
      final w = u * u + v * v;
      if (kind == 0 ? w > k : (w < k && w > 0)) break;
    }
  }
  final w = u * u + v * v;
  final actual = w > k ? 2 : (w == k ? 1 : 0);
  final claim = r.nextBool() ? actual : pick(r, [0, 1, 2].where((x) => x != actual).toList());
  final px = a + u, py = b + v;
  return h1Ox('점 ${npt('P', px, py)}에서 원 ${circStd(a, b, k)}에 그을 수 있는 접선은 $claim개이다.', claim == actual,
      '중심과 P 사이의 거리의 제곱은 ${par(u)}² + ${par(v)}² = ${fyo(w)}. 반지름의 길이의 제곱 ${fwa(k)} 견주면 P는 ${w > k ? '원 밖에 있어 접선이 2개' : (w == k ? '원 위에 있어 접선이 1개' : '원 안에 있어 접선이 0개')}예요.');
}

/// 접선의 길이 O/X.
ElemProblem _powOx(Random r) {
  while (true) {
    final (a, b) = (rnd(r, -2, 2), rnd(r, -2, 2));
    final rr = rnd(r, 1, 3);
    final wx = nz(r, -4, 4), wy = nz(r, -4, 4);
    final c2 = wx * wx + wy * wy;
    if (c2 <= rr * rr + 1) continue;
    final l2 = c2 - rr * rr;
    final truth = r.nextBool();
    final shown = truth ? l2 : pick(r, [c2 + rr * rr, c2 - rr, c2].where((x) => x != l2 && rad(x) != rad(l2)).toList());
    return h1Ox('점 ${npt('P', a + wx, b + wy)}에서 원 ${circStd(a, b, rr * rr)}에 그은 접선의 길이는 ${rad(shown)}이다.', truth,
        'CP² = ${par(wx)}² + ${par(wy)}² = ${fira(c2)} (접선의 길이)² = CP² − r² = $c2 − ${rr * rr} = ${fyo(l2)}. 접선의 길이는 ${fyo(rad(l2))}.');
  }
}

/// 두 원의 교점을 지나는 직선 고르기.
ElemProblem _chordLineChoice(Random r) {
  while (true) {
    final k1 = rnd(r, 4, 16);
    final (p, q) = _ctr(r, -3, 3);
    final k2 = rnd(r, 2, 16);
    if (!_twoMeet(k1, k2, p * p + q * q)) continue;
    final (aa, bb, cc) = genOf(p, q, k2);
    final good = normLine(aa, bb, cc + k1);
    final opts = [normLine(aa, bb, cc - k1), normLine(aa, bb, cc), normLine(aa, -bb, cc + k1), normLine(bb, aa, cc + k1), normLine(-aa, bb, cc + k1), normLine(aa, bb, cc + k1 + 2), normLine(aa, bb, cc + 2 * k1), normLine(aa, bb, cc + k1 - 2), normLine(aa + 2, bb, cc + k1), normLine(aa, bb + 2, cc + k1)];
    String t((int, int, int) l) => gen3(l.$1, l.$2, l.$3);
    return h1Choice(r, '두 원 x² + y² = $k1, ${fen(circGen(aa, bb, cc))} 서로 다른 두 점에서 만난다. 두 교점을 지나는 직선의 방정식은?', t(good), [for (final o in opts) t(o)],
        '두 방정식을 x² + y² + … = 0 꼴로 맞춘 뒤 변끼리 빼요. (x² + y² − $k1) − (${circGen(aa, bb, cc).replaceAll(' = 0', '')}) = 0을 정리하면 ${fyo(t(good))}.');
  }
}

ElemProblem _t5Check(Random r, int i) => switch (i % 5) {
      0 => _fact(r, _t5Facts),
      1 => _tanLenChoice(r),
      2 => _tanCountOx(r),
      3 => _chordLineChoice(r),
      _ => _powOx(r),
    };

/// 중심에서 거리가 c인 정수 벡터와 (반지름, 접선의 길이).
(int, int, int, int, int) _tanTri(Random r) {
  final (c, rr, l) = pick(r, const [(5, 3, 4), (5, 4, 3), (10, 6, 8), (10, 8, 6)]);
  final (u, v) = pick(r, vecsOfLen2(c * c));
  return (c, rr, l, u, v);
}

ElemProblem _t5Calc(Random r, int i) {
  switch (i % 4) {
    case 0:
      final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
      final (c, rr, l, u, v) = _tanTri(r);
      return numQ('점 ${npt('P', a + u, b + v)}에서 원 ${circStd(a, b, rr * rr)}에 그은 접선의 길이는?', l,
          '중심 C${pt(a, b)}에서 CP = √{${par(u)}² + ${par(v)}²} = ${fyo(c)}. 접선과 반지름이 수직이니 √{$c² − $rr²} = ${fyo(l)}.');
    case 1:
      while (true) {
        final k1 = rnd(r, 4, 20);
        final (p, q) = _ctr(r, -3, 3);
        final k2 = rnd(r, 2, 20);
        if (!_twoMeet(k1, k2, p * p + q * q)) continue;
        final (aa, bb, cc) = genOf(p, q, k2);
        final onX = r.nextBool();
        final ans = onX ? Fr(-(cc + k1), aa) : Fr(-(cc + k1), bb);
        final line = gen3n(aa, bb, cc + k1);
        return frOrSigned(r, '두 원 x² + y² = $k1, ${fen(circGen(aa, bb, cc))} 서로 다른 두 점에서 만난다. 두 교점을 지나는 직선의 ${onX ? 'x절편' : 'y절편'}은?', ans,
            [-ans, onX ? Fr(cc - k1, aa) : Fr(cc - k1, bb), onX ? Fr(-(cc + k1), bb) : Fr(-(cc + k1), aa), ans + fi(1)],
            '두 방정식을 변끼리 빼면 x², y²이 지워져 두 교점을 지나는 직선 ${fga(line)} 나와요. ${onX ? 'y = 0' : 'x = 0'}을 넣으면 ${fyo(ans.text)}.');
      }
    case 2:
      while (true) {
        final d = rnd(r, 1, 3), e = rnd(r, 1, 4);
        final k1 = d * d + e * e;
        final (al, be, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5), (1, 0, 1), (0, 1, 1)]);
        final ga = (r.nextBool() ? 1 : -1) * h * d;
        final lam = pick(r, const [1, 2, -1, -2]);
        final aa = lam * al, bb = lam * be, cc = lam * ga - k1;
        if (aa * aa + bb * bb - 4 * cc <= 0) continue;
        return numQ('두 원 x² + y² = $k1, ${fen(circGen(aa, bb, cc))} 서로 다른 두 점에서 만난다. 두 교점을 이은 선분(공통현)의 길이는?', 2 * e,
            '두 식을 빼면 공통현을 품은 직선 ${fyo(gen3(al, be, ga))}. 원점과 이 직선 사이의 거리는 ${h == 1 ? '${ga.abs()}' : '{${ga.abs()}/$h}'} = ${fyo(d)}. '
            '반지름의 길이의 제곱이 ${fira(k1)} 공통현의 절반은 √{$k1 − $d²} = ${fyo(e)}. 길이는 ${fyo(2 * e)}.');
      }
    default:
      while (true) {
        final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
        final wx = rnd(r, -5, 5), wy = rnd(r, -5, 5);
        final c2 = wx * wx + wy * wy;
        final l = rnd(r, 1, 5);
        final k = c2 - l * l;
        if (k <= 0) continue;
        return numQ('점 ${npt('P', a + wx, b + wy)}에서 원 ${sqTerm(a)} + ${sqTerm(b, 'y')} = k에 그은 접선의 길이가 $l일 때, 상수 k의 값은?', k,
            '중심 C${pt(a, b)}에서 CP² = ${par(wx)}² + ${par(wy)}² = ${fyo(c2)}. (접선의 길이)² = CP² − k이므로 $l² = $c2 − k, k = ${fyo(k)}.');
      }
  }
}

ElemProblem _t5Deep(Random r, int i) {
  switch (i % 4) {
    case 0:
      while (true) {
        final k = rnd(r, 1, 10);
        final p = nz(r, -5, 5), q = nz(r, -5, 5);
        if (p * p == k || p * p + q * q <= k) continue;
        final den = p * p - k;
        final askSum = r.nextBool();
        final ans = askSum ? Fr(2 * p * q, den) : Fr(q * q - k, den);
        return frOrSigned(r, '점 ${npt('P', p, q)}에서 원 x² + y² = $k에 그은 두 접선의 기울기의 ${askSum ? '합' : '곱'}은?', ans,
            [-ans, askSum ? Fr(2 * p * q, q * q - k == 0 ? den + 1 : q * q - k) : Fr(den, q * q - k == 0 ? 1 : q * q - k), Fr(q, p), ans + fi(1)],
            '접선을 y − ${par(q)} = m(x − ${par(p)}), 곧 mx − y${tail(q)}${plusTerm(-p, 'm')} = 0으로 놓아요. 원점과의 거리가 반지름의 길이 ${fwa(rad(k))} 같아야 하니 '
            '{|${numText(q)}${plusTerm(-p, 'm')}|/√{m² + 1}} = ${rad(k)}, 제곱해 정리하면 ${fyo(mQuad(den, -2 * p * q, q * q - k))}. '
            '두 근이 두 접선의 기울기라 근과 계수의 관계로 ${askSum ? '합' : '곱'}은 ${fyo(ans.text)}.');
      }
    case 1:
      final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
      final (c, rr, l, u, v) = _tanTri(r);
      return numQ('점 ${npt('P', a + u, b + v)}에서 원 ${circStd(a, b, rr * rr)}에 그은 두 접선의 접점을 A, B라 하고 원의 중심을 C라 할 때, 사각형 PACB의 넓이는?', rr * l,
          'CP = ${fyo(c)}. 접선의 길이는 PA = PB = √{$c² − $rr²} = ${fyo(l)}. 사각형 PACB는 합동인 두 직각삼각형 PAC, PBC로 나뉘어 넓이는 2 × {1/2} × $l × $rr = ${fyo(rr * l)}.');
    case 2:
      while (true) {
        final (a1, b1) = (rnd(r, -3, 3), rnd(r, -3, 3));
        final (a2, b2) = (rnd(r, -3, 3), rnd(r, -3, 3));
        final k1 = rnd(r, 2, 12), k2 = rnd(r, 2, 12);
        if (!_twoMeet(k1, k2, dist2(a1, b1, a2, b2))) continue;
        final (aa1, bb1, cc1) = genOf(a1, b1, k1);
        final (aa2, bb2, cc2) = genOf(a2, b2, k2);
        if (cc1 == 0 || cc2 == 0 || cc1 == cc2) continue;
        final ans = Fr(cc2 * (a1 + b1) - cc1 * (a2 + b2), cc2 - cc1);
        final kk = Fr(-cc1, cc2);
        final one = fi(1) + kk;
        final cx = (fi(a1) + kk * fi(a2)) / one, cy = (fi(b1) + kk * fi(b2)) / one;
        return frOrSigned(r, '두 원 ${circGen(aa1, bb1, cc1)}, ${circGen(aa2, bb2, cc2)}의 두 교점과 원점을 지나는 원의 중심의 좌표를 (p, q)라 할 때, p + q의 값은?', ans,
            [-ans, Fr(a1 + b1 + a2 + b2, 2), Fr(cc1 * (a1 + b1) - cc2 * (a2 + b2), cc1 - cc2 == 0 ? 1 : cc1 - cc2) + fi(1), ans + fi(1)],
            '두 원의 교점을 지나는 원은 (${circGen(aa1, bb1, cc1).replaceAll(' = 0', '')}) + k(${circGen(aa2, bb2, cc2).replaceAll(' = 0', '')}) = 0 꼴이에요(k ≠ −1). '
            '원점을 넣으면 ${numText(cc1)}${plusTerm(cc2, 'k')} = 0이라 k = ${fyo(kk.text)}. 이 식을 1 + k = ${fro(one.text)} 나누어 완전제곱식으로 고치면 '
            '중심은 ({${numText(a1)} + ${par(a2)}k/1 + k}, {${numText(b1)} + ${par(b2)}k/1 + k}) = ${fyo(ptq(cx, cy))}. p + q = ${fyo(ans.text)}.');
      }
    default:
      while (true) {
        final k1 = rnd(r, 4, 16);
        final aa = 2 * nz(r, -3, 3), bb = 2 * nz(r, -3, 3);
        final (p, q) = (rnd(r, -3, 3), rnd(r, -3, 3));
        final k = -k1 - aa * p - bb * q;
        final k2 = aa * aa ~/ 4 + bb * bb ~/ 4 - k;
        if (k2 <= 0 || !_twoMeet(k1, k2, aa * aa ~/ 4 + bb * bb ~/ 4)) continue;
        return signedQ(r, '두 원 x² + y² = $k1, x² + y²${plusTerm(aa, 'x')}${plusTerm(bb, 'y')} + k = 0의 두 교점을 지나는 직선이 점 ${feul(pt(p, q))} 지날 때, 상수 k의 값은?', k,
            '두 식을 변끼리 빼면 두 교점을 지나는 직선 ${aa > 0 ? '${coefOf(aa, 'x')}${plusTerm(bb, 'y')} + k + $k1' : '${coefOf(-aa, 'x')}${plusTerm(-bb, 'y')} − k − $k1'} = 0이 나와요. 점 ${feul(pt(p, q))} 넣으면 '
            '${aa > 0 ? '${numText(aa * p + bb * q)} + k + $k1' : '${numText(-aa * p - bb * q)} − k − $k1'} = 0, k = ${fyo(numText(k))}. 이때 두 원이 실제로 두 점에서 만나는지도 확인했어요.');
      }
  }
}

final ElemTree _h1Circle5 = manuscriptTree(
  id: '고1-원-05',
  title: '원 밖의 점에서 그은 접선과 두 원의 교점',
  codes: _codesRel,
  summary: '원 밖의 점 P에서 그은 접선은 2개이고 길이는 √{CP² − r²}로 같아요. 접선의 기울기는 m으로 놓고 d = r로 구해요. '
      '두 원의 방정식을 변끼리 빼면 두 교점을 지나는 직선(공통현), (첫째 식) + k(둘째 식) = 0은 두 교점을 지나는 원이에요.',
  stages: [
    stage('고1-원-05', 'check', _check, '개념 이해', 25, 'H1-CI-05-K', _t5Check),
    stage('고1-원-05', 'compute', _c, '접선의 길이 · 공통현의 방정식과 길이', 40, 'H1-CI-05-C', _t5Calc),
    stage('고1-원-05', 'compute2', _c, '접선의 기울기 · 사각형의 넓이 · 교점을 지나는 원과 직선', 50, 'H1-CI-05-D', _t5Deep),
  ],
);

// ───────────────────────── 2순환 응용 ─────────────────────────

const List<String> _codesAll = ['10공수2-01-06', '10공수2-01-07'];

final ElemTree _h1CircleApplied = appliedTree(
  id: '고1-원-응용',
  title: '원의 방정식 응용',
  codes: _codesAll,
  summary: '원의 방정식 · 일반형 · 원과 직선의 위치 관계 · 접선 · 공통현을 거꾸로 쓰거나 두 단계로 이어 써요. 그림을 그리고 「중심과 반지름」부터 찾는 습관을 길러요.',
  remember: '(x − a)² + (y − b)² = r² · 원이 될 조건 A² + B² − 4C > 0 · d < r 두 점, d = r 접함, d > r 만나지 않음 · 현의 길이 2√{r² − d²} · 접선 x₁x + y₁y = r², y = mx ± r√{m² + 1} · 접선의 길이 √{CP² − r²}',
  core: '원 문제는 먼저 중심과 반지름을 찾고, 직선과의 관계는 중심에서 직선까지의 거리 d로 바꿔 생각해요. 직각삼각형(반지름 · 거리 · 현의 절반 또는 접선)이 보이면 피타고라스 정리',
  typePrefix: 'H1-CIX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final a = rnd(r, 1, 4), b = rnd(r, -3, 3);
          final (k, u, v) = richVec(r);
          if (a + 2 * u > 0) continue;
          final px = a + u, py = b + v;
          return numQ('원 (x − □)² + ${sqTerm(b, 'y')} = ${fga(k)} 점 ${feul(pt(px, py))} 지날 때, □ 안에 알맞은 양수는?', a,
              '(${numText(px)} − □)² + (${numText(py)} − ${par(b)})² = $k에서 (${numText(px)} − □)² = ${fira(u * u)} □ = ${numText(px - u)} 또는 □ = ${fyo(numText(px + u))}. 양수는 ${fyo(a)}.');
        }
      case 1:
        final (a, b) = _ctr(r);
        final k = rnd(r, 1, 12);
        final (aa, bb, cc) = genOf(a, b, k);
        return signedQ(r, '원 x² + y² + □x${plusTerm(bb, 'y')}${tail(cc)} = 0의 중심이 ${fga(pt(a, b))} 되도록 □ 안에 알맞은 수는?', aa,
            '중심의 x좌표는 −{□/2}예요. −{□/2} = ${fira(numText(a))} □ = ${fyo(numText(aa))}.');
      default:
        final m = pick(r, const [1, 2, 3, -1, -2]), t = rnd(r, 1, 3);
        final big = (m * m + 1) * t * t;
        return numQ('직선 y = ${coefOf(m, 'x')} + □가 원 x² + y² = $big에 접할 때, □ 안에 알맞은 양수는?', t * (m * m + 1),
            '{|□|/√{${m * m + 1}}} = √{$big}에서 □² = ${fira(big * (m * m + 1))} 양수 □ = ${fyo(t * (m * m + 1))}.');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = _ctr(r);
        final rr = rnd(r, 1, 5);
        final (aa, bb, cc) = genOf(a, b, rr * rr);
        return signedQ(r, '중심이 ${fgo(pt(a, b))} 반지름의 길이가 $rr인 원의 방정식을 x² + y² + Ax + By + C = 0이라 할 때, A + B + C의 값은?', aa + bb + cc,
            '${feul(circStd(a, b, rr * rr))} 펼치면 ${fyo(circGen(aa, bb, cc))}. A + B + C = ${numText(aa)} + ${par(bb)} + ${par(cc)} = ${fyo(numText(aa + bb + cc))}.');
      case 1:
        final (al, be, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5)]);
        final d = rnd(r, 1, 4), half = rnd(r, 1, 5);
        final c = (r.nextBool() ? 1 : -1) * h * d;
        return numQ('원 x² + y² = ${fwa('k')} 직선 ${fga(gen3(al, be, c))} 만나서 생기는 현의 길이가 ${2 * half}일 때, 상수 k의 값은?', d * d + half * half,
            '원점과 직선 사이의 거리는 {${c.abs()}/$h} = ${fyo(d)}. 현의 절반 ${fwa(half)} 이 거리, 반지름이 직각삼각형을 이루니 k = $d² + $half² = ${fyo(d * d + half * half)}.');
      default:
        final (a, b) = (rnd(r, -3, 3), rnd(r, -3, 3));
        final (c, rr, l, u, v) = _tanTri(r);
        return numQ('점 ${npt('P', a + u, b + v)}에서 중심이 ${npt('C', a, b)}인 원에 그은 접선의 길이가 $l일 때, 이 원의 반지름의 길이는?', rr,
            'CP = √{${par(u)}² + ${par(v)}²} = ${fyo(c)}. 반지름 · 접선 · CP가 직각삼각형을 이루니 r = √{$c² − $l²} = ${fyo(rr)}.');
    }
  },
  mix: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = _ctr(r, -3, 3);
        final rr = rnd(r, 1, 6);
        final (aa, bb, cc) = genOf(a, b, rr * rr);
        final (al, be, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5)]);
        final d = rnd(r, 1, 6);
        final c = _cAt(al, be, h, a, b, d, r.nextBool() ? 1 : -1);
        return numQ('원 ${circGen(aa, bb, cc)}의 중심과 직선 ${gen3(al, be, c)} 사이의 거리는?', d,
            '완전제곱식으로 고치면 ${fira(circStd(a, b, rr * rr))} 중심은 ${fyo(pt(a, b))}. 거리는 {|${numText(al)} × ${par(a)} + ${par(be)} × ${par(b)} + ${par(c)}|/$h} = ${fyo(d)}.');
      case 1:
        final m = pick(r, const [1, 2, 3, -1, -2, -3]), t = rnd(r, 1, 3);
        final big = (m * m + 1) * t * t;
        return signedQ(r, '원 x² + y² = ${fwa(big)} 접하고 기울기가 ${numText(m)}인 직선 중 y절편이 양수인 직선의 접점의 좌표를 (p, q)라 할 때, p + q의 값은?', t * (1 - m),
            '접선은 y = ${coefOf(m, 'x')} + ${fyo(t * (m * m + 1))}. 접점은 원점에서 이 직선에 내린 수선의 발이라 직선 ${fwa(yLine(Fr(-1, m), fi(0)))} 만나는 점 ${fyo(pt(-m * t, t))}. '
            'p + q = ${fyo(numText(t * (1 - m)))}.');
      default:
        final (a, b) = (rnd(r, -2, 2), rnd(r, -2, 2));
        final rr = rnd(r, 1, 3);
        final (al, be, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5)]);
        final d = rnd(r, rr + 1, rr + 4);
        final c = _cAt(al, be, h, a, b, d, r.nextBool() ? 1 : -1);
        return numQ('원 ${circStd(a, b, rr * rr)} 위의 점 P와 직선 ${gen3(al, be, c)} 사이의 거리의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', 2 * d,
            '중심과 직선 사이의 거리는 ${fyo(d)}. M = $d + $rr, m = $d − ${fira(rr)} M + m = 2 × $d = ${fyo(2 * d)}. 반지름이 지워져 중심까지 거리의 2배가 돼요.',
            figure: circleFig(circles: [(a, b, rr * rr)], lines: [(al, be, c)]));
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = _ctr(r, -3, 3);
        final (k, u, v) = richVec(r);
        final (aa, bb, cc) = genOf(a, b, k);
        final px = a + u, py = b + v;
        final ans = Fr(u * px + v * py, v);
        return frOrSigned(r, '원 ${circGen(aa, bb, cc)} 위의 점 ${npt('P', px, py)}에서의 접선의 y절편은?', ans, [-ans, Fr(u * px + v * py, u), ans + fi(1)],
            '① 완전제곱식으로 고치면 ${fira(circStd(a, b, k))} 중심은 C${fyo(pt(a, b))}. ② 반지름 CP의 기울기는 ${fira(Fr(v, u).text)} 접선의 기울기는 ${fyo(Fr(-u, v).text)}. '
            '접선 ${numText(u)}(x − ${par(px)}) + ${par(v)}(y − ${par(py)}) = 0에 x = 0을 넣으면 ${fyo(ans.text)}.');
      case 1:
        while (true) {
          final a1 = rnd(r, -5, 5), a2 = rnd(r, -5, 5), b1 = rnd(r, -5, 5), b2 = rnd(r, -5, 5);
          if ((a1 + b1).isOdd || (a2 + b2).isOdd || (a1 == b1 && a2 == b2)) continue;
          final c1 = (a1 + b1) ~/ 2, c2 = (a2 + b2) ~/ 2, k = dist2(a1, a2, b1, b2) ~/ 4;
          if (k <= c2 * c2) continue;
          final s = 4 * (k - c2 * c2);
          return radChoice(r, '두 점 ${npt('A', a1, a2)}, ${npt('B', b1, b2)}에 대하여 선분 AB를 지름으로 하는 원이 x축과 만나서 생기는 현의 길이는?', s, [k - c2 * c2, 4 * k, 4 * (k + c2 * c2)],
              '① 중심은 AB의 중점 ${fgo(pt(c1, c2))} 반지름의 길이의 제곱은 {AB²/4} = ${fyo(k)}. ② 중심과 x축 사이의 거리는 |${numText(c2)}| = ${fira(c2.abs())} '
              '현의 길이는 2√{$k − ${c2 * c2}} = ${fyo(rad(s))}.');
        }
      default:
        final (k, p, q) = richVec(r);
        final vs = [for (final v in vecsOfLen2(k)) if (v != (-p, -q)) v]..shuffle(r);
        final v1 = vs[0];
        final ax = p + v1.$1, ay = q + v1.$2;
        final (al, be, h) = pick(r, const [(3, 4, 5), (4, 3, 5), (3, -4, 5), (4, -3, 5)]);
        final w = al * p + be * q;
        return signedQ(r, '원점 O, 점 ${npt('A', ax, ay)}, 점 ${feul(npt('B', p + vs[1].$1, q + vs[1].$2))} 지나는 원에 직선 ${coefOf(al, 'x')}${plusTerm(be, 'y')} + c = 0이 접할 때, 모든 상수 c의 값의 합은?', -2 * w,
            '① 원을 x² + y² + Ax + By = 0으로 놓고 두 점을 넣어 풀면 ${fira(circStd(p, q, k))} 중심 ${pt(p, q)}, 반지름의 길이 ${fyo(rad(k))}. '
            '② {|${numText(w)} + c|/$h} = ${rad(k)}에서 c = ${numText(-w)} ± $h × ${rad(k)}. 두 값의 합은 ${fyo(numText(-2 * w))}.');
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b) = (rnd(r, -6, 6), rnd(r, -6, 6));
        final rr = rnd(r, 1, 9);
        return numQ('원 ${circStd(a, b, rr * rr)}의 반지름의 길이는?', rr, '오른쪽 ${fen(rr * rr)} 반지름의 길이의 제곱이라 √{${rr * rr}} = ${fyo(rr)}.');
      case 1:
        final (a, b) = _ctr(r, -6, 6);
        final k = rnd(r, 1, 30);
        final (aa, bb, cc) = genOf(a, b, k);
        return signedQ(r, '원 ${circGen(aa, bb, cc)}의 중심의 좌표를 (p, q)라 할 때, p + q의 값은?', a + b, '중심은 (−{A/2}, −{B/2}) = ${fyo(pt(a, b))}. p + q = ${fyo(numText(a + b))}.');
      default:
        final (a, b) = _ctr(r, -7, 7);
        final onX = r.nextBool();
        return numQ('중심이 ${fgo(pt(a, b))} ${onX ? 'x축' : 'y축'}에 접하는 원의 반지름의 길이는?', onX ? b.abs() : a.abs(),
            '${onX ? 'x축' : 'y축'}까지의 거리는 중심의 ${onX ? 'y좌표' : 'x좌표'}의 절댓값 ${fyo((onX ? b : a).abs())}.');
    }
  },
);

/// 고1 2학기 「원의 방정식」(공통수학2 도형의 방정식 두 번째 단원).
final ElemUnit unitH1Circle = ElemUnit(
  id: 'h1-circle',
  grade: 10,
  term: 2,
  title: '원의 방정식',
  achievementCodes: _codesAll,
  trees: [_h1Circle1, _h1Circle2, _h1Circle3, _h1Circle4, _h1Circle5],
  applied: _h1CircleApplied,
);
