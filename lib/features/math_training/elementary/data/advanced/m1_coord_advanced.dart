/// 중1 「좌표평면과 그래프」(대단원 `m1-coord`, 저장 기준 `중1-좌표-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 부호로 사분면 판단, 좌표평면 위 삼각형의 넓이, 대칭인 점, 〈보기〉(정비례 그래프), 풀이 비교(대칭점 삼각형).
/// - Lv 3 심화: 그래프 위의 점과 상수, 반비례 그래프 위의 정수 좌표, 반비례와 직사각형 넓이, 〈보기〉(반비례 그래프), 풀이 비교(정수 좌표 세기).
/// - Lv 4 최상위: 넓이를 이등분하는 정비례 직선, 반비례 그래프 위 두 점과 원점의 삼각형, 정수 좌표 세기, 〈보기〉(두 그래프의 교점), 풀이 비교(직사각형 이등분).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_coord_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

String _pt(int x, int y) => '(${mn(x)}, ${mn(y)})';

const List<String> _quadNames = ['제1사분면', '제2사분면', '제3사분면', '제4사분면', '어느 사분면에도 속하지 않는다.'];

/// 부호(+1/−1)로 사분면 번호(1~4).
int _quadOf(int sx, int sy) => sx > 0 ? (sy > 0 ? 1 : 4) : (sy > 0 ? 2 : 3);

/// y = ax의 a 글: 2x, −{2/3}x, x.
String _ax(Q a) => linFr(a.$1, a.$2, 0, 1);

/// y = {k/x} 글.
String _inv(int k) => k < 0 ? '−{${-k}/x}' : '{$k/x}';

/// 부호가 정해지는 식들: (글, 계산).
final List<(String, int Function(int, int))> _exprs = [
  ('a', (a, b) => a),
  ('b', (a, b) => b),
  ('−a', (a, b) => -a),
  ('−b', (a, b) => -b),
  ('ab', (a, b) => a * b),
  ('−ab', (a, b) => -a * b),
  ('a − b', (a, b) => a - b),
  ('b − a', (a, b) => b - a),
  ('a²', (a, b) => a * a),
  ('−b²', (a, b) => -b * b),
  ('a²b', (a, b) => a * a * b),
  ('ab²', (a, b) => a * b * b),
];

/// 사분면 [q]의 (a, b)에서 식 e의 부호가 늘 같으면 그 부호, 아니면 0.
int _fixedSign(int q, int Function(int, int) f) {
  final sa = (q == 1 || q == 4) ? 1 : -1, sb = (q == 1 || q == 2) ? 1 : -1;
  final signs = <int>{};
  for (final m in const [1, 2, 5, 9]) {
    for (final n in const [1, 3, 4, 8]) {
      signs.add(f(sa * m, sb * n).sign);
    }
  }
  return signs.length == 1 ? signs.first : 0;
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Quad(Random r) {
  final q = rnd(r, 1, 4);
  final ok = [for (final e in _exprs) if (_fixedSign(q, e.$2) != 0) e];
  final (ex, fx) = pick(r, ok);
  final (ey, fy) = retry(() => pick(r, ok), ((String, int Function(int, int)) e) => e.$1 != ex);
  final sx = _fixedSign(q, fx), sy = _fixedSign(q, fy);
  final ans = _quadNames[_quadOf(sx, sy) - 1];
  String sg(int s) => s > 0 ? '양수' : '음수';
  return m1Fixed('점 (a, b)가 ${_quadNames[q - 1]} 위의 점일 때, 점 ${m1Eun('($ex, $ey)')} 어느 사분면 위의 점인가?', ans, _quadNames,
      trig('${_quadNames[q - 1]}에서는 a가 ${sg((q == 1 || q == 4) ? 1 : -1)}, b가 ${sg((q == 1 || q == 2) ? 1 : -1)}예요. 그래서 $ex는 ${sg(sx)}, $ey는 ${sg(sy)}라 점은 ${yo(ans)}.'
          .replaceFirst('$ex는', m1Eun(ex)).replaceFirst('$ey는', m1Eun(ey)),
          '먼저 a, b의 부호를 정하고, 곱 · 차 · 제곱의 부호를 하나씩 따져요.', '점이 어느 사분면에 있는지는 x좌표와 y좌표의 부호로만 정해지고, 곱이나 차의 부호는 부호 규칙으로 정해져요.'));
}

ElemAdvancedItem _lv2Area(Random r) {
  final horiz = r.nextBool();
  final c = _nz(r, -6, 6), u1 = rnd(r, -6, 2), w = rnd(r, 2, 8), h = retry(() => _nz(r, -7, 7), (int v) => v.abs() >= 2);
  final u2 = u1 + w, t = rnd(r, -6, 6);
  final pts = horiz ? [(u1, c), (u2, c), (t, c + h)] : [(c, u1), (c, u2), (c + h, t)];
  final area = qn(w * h.abs(), 2);
  final names = ['A', 'B', 'C'];
  final list = [for (var i = 0; i < 3; i++) '${names[i]}${_pt(pts[i].$1, pts[i].$2)}'].join(', ');
  return m1QAns(r, '좌표평면 위의 세 점 ${m1Eul(list)} 꼭짓점으로 하는 삼각형 ABC의 넓이는?', area, [qn(w * h.abs()), qn(w + h.abs()), qn((w + 1) * h.abs(), 2)],
      trig('변 AB는 ${horiz ? 'x축' : 'y축'}에 평행하고 길이가 ${yo(w)}. 점 C까지의 높이는 ${yo(h.abs())}. 넓이는 {1/2} × $w × ${h.abs()} = ${yo(qs(area))}.',
          '좌표축에 평행한 변을 밑변으로 잡으면 길이 · 높이를 좌표의 차로 바로 구할 수 있어요.', '좌표축에 평행한 선분의 길이는 한 좌표만 달라서 그 좌표의 차가 곧 길이예요.'));
}

ElemAdvancedItem _lv2Sym(Random r) {
  final a = _nz(r, -7, 7), b = _nz(r, -7, 7);
  final kinds = [('x축', (a, -b)), ('y축', (-a, b)), ('원점', (-a, -b))];
  final i = rnd(r, 0, 2), j = retry(() => rnd(r, 0, 2), (int v) => v != i);
  final (n1, p1) = kinds[i];
  final (n2, p2) = kinds[j];
  final area2 = ((p1.$1 - a) * (p2.$2 - b) - (p2.$1 - a) * (p1.$2 - b)).abs();
  final area = qn(area2, 2);
  return m1QAns(r, '점 A${_pt(a, b)}와 $n1에 대하여 대칭인 점을 B, $n2에 대하여 대칭인 점을 C라 할 때, 삼각형 ABC의 넓이는?'.replaceFirst('${_pt(a, b)}와', '${_pt(a, b)}${m1Bat(mn(b)) ? '과' : '와'}'),
      area, [qn(a.abs() * b.abs()), qn(4 * a.abs() * b.abs()), qn(a.abs() + b.abs())],
      trig('B${_pt(p1.$1, p1.$2)}, C${_pt(p2.$1, p2.$2)}예요. 세 점은 가로 ${2 * a.abs()}, 세로 ${2 * b.abs()}인 직사각형의 세 꼭짓점이라 넓이는 그 절반인 ${yo(qs(area))}.',
          'x축 대칭은 y좌표, y축 대칭은 x좌표, 원점 대칭은 두 좌표의 부호를 바꿔요.', '대칭축까지의 거리는 그대로이고 방향만 반대가 되니, 대칭축과 수직인 방향의 좌표만 부호가 바뀌어요.'));
}

HapStmt _stPass(Random r, bool t, Q a) {
  final p = _nz(r, -6, 6) * a.$2;
  final qv = qmul(a, qn(p));
  final shown = t ? qv : qadd(qv, qn(pick<int>(r, const [-2, -1, 1, 2])));
  return (text: 'y = ${_ax(a)}의 그래프는 점 (${mn(p)}, ${qs(shown)})를 지난다.'.replaceFirst('${qs(shown)})를', '${qs(shown)})${m1Bat(qs(shown)) ? '을' : '를'}'),
      truth: t, why: 'x = ${mn(p)}을 넣으면 y = ${yo(qs(qv))}.'.replaceFirst('${mn(p)}을', m1Eul(mn(p))));
}

ElemAdvancedItem _lv2Hap(Random r) {
  final a = retry(() => qn(_nz(r, -6, 6), pick<int>(r, const [1, 1, 2, 3])), (Q q) => q.$1.abs() != q.$2 || r.nextBool());
  final b = retry(() => qn(_nz(r, -6, 6), pick<int>(r, const [1, 2, 3])), (Q q) => qabs(q) != qabs(a));
  final makers = <HapStmt Function(bool)>[
    (t) => _stPass(r, t, a),
    (t) {
      final pos = a.$1 > 0;
      final say = t == pos ? '제1사분면과 제3사분면' : '제2사분면과 제4사분면';
      return (text: 'y = ${_ax(a)}의 그래프는 $say을 지난다.', truth: t, why: 'a ${pos ? '> 0' : '< 0'}이라 ${pos ? '제1사분면과 제3사분면' : '제2사분면과 제4사분면'}을 지나요.');
    },
    (t) {
      final dec = a.$1 < 0;
      return (text: 'y = ${_ax(a)}에서 x의 값이 증가하면 y의 값은 ${t == dec ? '감소' : '증가'}한다.', truth: t, why: 'a ${dec ? '< 0이라 감소' : '> 0이라 증가'}해요.');
    },
    (t) {
      final closer = qcmp(qabs(a), qabs(b)) > 0;
      final (u, v) = t == closer ? (a, b) : (b, a);
      return (text: 'y = ${_ax(u)}의 그래프는 y = ${_ax(v)}의 그래프보다 y축에 더 가깝다.', truth: t, why: 'a의 절댓값이 클수록 y축에 가까워요. |${qs(u)}|${qcmp(qabs(u), qabs(v)) > 0 ? ' > ' : ' < '}|${qs(v)}|예요.');
    },
  ];
  return m1Hap('정비례 관계의 그래프에 대하여', m1HapStmts(r, makers), '정비례 y = ax는 a의 부호로 지나는 사분면, |a|로 기울어진 정도를 판단해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = _nz(r, -7, 7), b = _nz(r, -7, 7);
  if (a.abs() == 1 && b.abs() == 1) return _lv2Compare(r);
  final area = 2 * a.abs() * b.abs();
  final q = 'A${_pt(a, b)}와 x축에 대하여 대칭인 점을 B, 원점에 대하여 대칭인 점을 C라 할 때, 삼각형 ABC의 넓이는?';
  final question = '점 ${q.replaceFirst('${_pt(a, b)}와', '${_pt(a, b)}${m1Bat(mn(b)) ? '과' : '와'}')}';
  final good1 = 'B${_pt(a, -b)}, C${_pt(-a, -b)}이므로 AB = ${2 * b.abs()}, BC = ${2 * a.abs()}이고 넓이는 {1/2} × ${2 * b.abs()} × ${2 * a.abs()} = $area이다. 따라서 답은 $area이다.';
  final good2 = '세 점은 가로 ${2 * a.abs()}, 세로 ${2 * b.abs()}인 직사각형의 세 꼭짓점이므로 넓이는 직사각형의 절반인 $area이다. 따라서 답은 $area이다.';
  final badV = qn(a.abs() * b.abs(), 2);
  final bad = 'AB = ${b.abs()}, BC = ${a.abs()}이므로 넓이는 {1/2} × ${b.abs()} × ${a.abs()} = ${qs(badV)}이다. 따라서 답은 ${qs(badV)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare(question, sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$area',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(area)}.' : '대칭인 두 점 사이의 거리는 좌표 절댓값의 2배예요. 바른 답은 ${yo(area)}.',
          '대칭인 점을 직접 좌표로 적은 다음 길이를 좌표의 차로 구해요.', '대칭인 점의 좌표를 먼저 적어 두면 도형의 변이 좌표축에 평행해져서 길이를 좌표의 차로 셀 수 있어요.'));
}

ElemAdvancedItem m1CoordLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Quad(r),
      1 => _lv2Area(r),
      2 => _lv2Sym(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Const(Random r) {
  if (r.nextBool()) {
    final p = _nz(r, -6, 6), q = _nz(r, -9, 9), rr = retry(() => _nz(r, -8, 8), (int v) => v != p);
    final a = qn(q, p);
    final k = qmul(a, qn(rr));
    return m1QAns(r, 'y = ax의 그래프가 점 ${_pt(p, q)}를 지날 때, 이 그래프 위의 점 (${mn(rr)}, k)에 대하여 k의 값은?'.replaceFirst('${_pt(p, q)}를', '${_pt(p, q)}${m1Bat(mn(q)) ? '을' : '를'}'),
        k, [qneg(k), qmul(qn(p, q), qn(rr)), qadd(k, qn(1))],
        trig('${mn(q)} = a × ${pn(p)}에서 a = ${yo(qs(a))}. 그래서 k = ${qs(a)} × ${pn(rr)} = ${yo(qs(k))}.', '그래프가 지나는 점을 대입해 상수를 먼저 구해요.', '그래프는 식을 만족하는 점을 모두 모은 것이라, 그래프 위의 점을 대입하면 식이 성립해야 해요.'));
  }
  final p = _nz(r, -6, 6), q = _nz(r, -9, 9);
  final a = qn(q, p), b = p * q;
  final v = qadd(a, qn(b));
  return m1QAns(r, '정비례 y = ax의 그래프와 반비례 y = {b/x}의 그래프가 점 ${_pt(p, q)}에서 만날 때, 상수 a, b에 대하여 a + b의 값은?', v, [qsub(qn(b), a), qneg(v), qadd(qn(q, p), qn(-b))],
      trig('두 그래프가 모두 점 ${_pt(p, q)}${m1Bat(mn(q)) ? '을' : '를'} 지나요. y = ax에 넣으면 ${mn(q)} = a × ${pn(p)}라서 a = ${qs(a)}, y = {b/x}에 넣으면 b = ${pn(p)} × ${pn(q)} = ${yo(mn(b))}. 그래서 a + b = ${yo(qs(v))}.',
          '교점은 두 그래프 위에 모두 있으니 두 식에 각각 대입해요.', '교점은 두 그래프에 모두 있는 점이라 두 식을 모두 만족해요. 그래서 각각에 대입한 식을 세울 수 있어요.'));
}

ElemAdvancedItem _lv3IntPts(Random r) {
  final k = pick(r, const [6, 8, 10, 12, 15, 16, 18, 20, 24, 28, 30, 36, 40, 42, 45, 48, 60, 72]);
  final neg = r.nextBool();
  final nat = r.nextBool();
  final d = ndiv(k);
  final ans = nat ? (neg ? 0 : d) : 2 * d;
  if (nat && neg) return _lv3IntPts(r);
  return m1Num('반비례 y = ${_inv(neg ? -k : k)}의 그래프 위의 점 중 x좌표와 y좌표가 모두 ${nat ? '자연수' : '정수'}인 점의 개수는?', ans,
      trig('xy = ${neg ? '−' : ''}$k이니 x는 $k의 약수${nat ? '' : '이거나 약수에 −를 붙인 수'}여야 해요. $k의 약수는 $d개라서 ${nat ? '$ans개예요' : '양수 · 음수를 합쳐 $d × 2 = $ans개예요'}.',
          '반비례 그래프 위의 정수 좌표는 「xy = a」에서 a의 약수로 셀 수 있어요.', 'y = {a/x}의 양변에 x를 곱하면 xy = a라서 정수 좌표는 곱이 a가 되는 정수 쌍과 같아요.'));
}

ElemAdvancedItem _lv3Rect(Random r) {
  final s = rnd(r, 2, 30);
  final second = r.nextBool();
  final tri = r.nextBool();
  final ans = (tri ? 2 * s : s) * (second ? -1 : 1);
  final quad = second ? '제2사분면과 제4사분면' : '제1사분면과 제3사분면';
  final cond = tri ? '점 P에서 x축에 내린 수선의 발을 H라 하면 삼각형 OPH의 넓이가 $s이다' : '점 P에서 x축, y축에 각각 수선을 그어 생긴 직사각형의 넓이가 $s이다';
  return m1IntChoice(r, '원점 O와 반비례 y = {a/x}의 그래프 위의 한 점 P에 대하여, 그래프는 $quad을 지나고 $cond. 상수 a의 값은?', ans,
      [-ans, (tri ? s : 2 * s) * (second ? -1 : 1), ans + (second ? -1 : 1)],
      trig('점 P(p, q)라 하면 pq = a이고 ${tri ? '삼각형 넓이는 {1/2}|a|' : '직사각형 넓이는 |a|'}예요. 그래서 |a| = ${tri ? 2 * s : s}이고, $quad을 지나니 a ${second ? '< 0' : '> 0'}이라 a = ${yo(mn(ans))}.',
          '반비례 그래프 위의 어느 점에서 만들어도 직사각형 넓이는 |a|로 일정해요.', '점 (p, q)에서 만든 직사각형의 넓이는 |p| × |q| = |pq|이고, 반비례 위에서는 pq가 늘 a예요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final k = _nz(r, -24, 24) * 1;
  if (k.abs() < 4) return _lv3Hap(r);
  final makers = <HapStmt Function(bool)>[
    (t) {
      final ds = [for (var d = 1; d <= k.abs(); d++) if (k.abs() % d == 0) d];
      final p = pick(r, ds) * (r.nextBool() ? 1 : -1);
      final q = k ~/ p;
      final say = t ? q : q + pick<int>(r, const [-2, -1, 1, 2]);
      return (text: 'y = ${_inv(k)}의 그래프는 점 ${_pt(p, say)}를 지난다.'.replaceFirst('${_pt(p, say)}를', '${_pt(p, say)}${m1Bat(mn(say)) ? '을' : '를'}'),
          truth: t, why: 'x = ${m1Eul(mn(p))} 넣으면 y = ${yo(mn(q))}.');
    },
    (t) {
      final pos = k > 0;
      final say = t == pos ? '제1사분면과 제3사분면' : '제2사분면과 제4사분면';
      return (text: 'y = ${_inv(k)}의 그래프는 $say을 지난다.', truth: t, why: 'a ${pos ? '> 0' : '< 0'}이라 ${pos ? '제1사분면과 제3사분면' : '제2사분면과 제4사분면'}을 지나요.');
    },
    (t) {
      final inc = k < 0;
      return (text: 'x > 0일 때, y = ${_inv(k)}에서 x의 값이 증가하면 y의 값도 ${t == inc ? '증가' : '감소'}한다.', truth: t, why: 'a ${inc ? '< 0이라 x > 0에서 y는 증가' : '> 0이라 x > 0에서 y는 감소'}해요.');
    },
    (t) {
      final area = k.abs();
      final say = t ? area : pick(r, [2 * area, area + 2]);
      return (text: '그래프 위의 한 점에서 x축, y축에 수선을 그어 만든 직사각형의 넓이는 항상 $say이다.', truth: t, why: '넓이는 |xy| = ${yo(area)}.');
    },
  ];
  return m1Hap('반비례 y = ${_inv(k)}의 그래프에 대하여', m1HapStmts(r, makers), '반비례 y = {a/x}는 a의 부호로 사분면을, xy = a로 점과 넓이를 판단해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final k = pick(r, const [6, 8, 10, 12, 15, 18, 20, 24, 28, 30, 36, 40]);
  final d = ndiv(k);
  final neg = r.nextBool();
  final good1 = 'xy = ${neg ? '−' : ''}$k이므로 x는 $k의 약수이거나 약수에 −를 붙인 수이다. 약수가 $d개이므로 ${2 * d}개이다. 따라서 답은 ${2 * d}이다.';
  final good2 = '제${neg ? '2' : '1'}사분면에 $d개, 원점에 대하여 대칭인 제${neg ? '4' : '3'}사분면에도 $d개가 있으므로 ${2 * d}개이다. 따라서 답은 ${2 * d}이다.';
  final bad = 'xy = ${neg ? '−' : ''}$k이므로 x는 $k의 약수이다. 약수가 $d개이므로 $d개이다. 따라서 답은 $d이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('반비례 y = ${_inv(neg ? -k : k)}의 그래프 위의 점 중 x좌표와 y좌표가 모두 정수인 점의 개수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '${2 * d}',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${2 * d}개예요.' : '음의 정수도 정수예요. 약수에 −를 붙인 경우까지 세야 해서 바른 답은 ${2 * d}개예요.',
          '반비례 그래프는 원점에 대하여 대칭이라 한쪽에서 센 개수의 2배예요.', '점 (p, q)가 반비례 그래프 위에 있으면 (−p, −q)도 곱이 같아서 그래프 위에 있어요. 그래서 원점 대칭이에요.'));
}

ElemAdvancedItem m1CoordLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Const(r),
      1 => _lv3IntPts(r),
      2 => _lv3Rect(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Bisect(Random r) {
  if (r.nextBool()) {
    final p = rnd(r, 2, 9), q = rnd(r, 2, 12);
    final a = qn(q, 2 * p);
    return m1QAns(r, '세 점 O(0, 0), A($p, 0), ${m1Eul('B($p, $q)')} 꼭짓점으로 하는 삼각형 OAB의 넓이를 정비례 y = ax의 그래프가 이등분할 때, 상수 a의 값은?', a, [qn(q, p), qn(q, 4 * p), qn(2 * q, p)],
        trig('${'직선이 변 AB와 만나는 점을 ($p, ${p}a)라 하면 아래쪽 삼각형의 넓이는 {1/2} × $p × ${p}a예요. 이것이 전체 {1/2} × $p × $q의 절반이어야 하니 ${p}a = {$q/2}'.replaceAll('{$q/2}', fr(q, 2))}, a = ${yo(qs(a))}.',
            '원점을 지나는 직선이 삼각형을 이등분하면 마주 보는 변의 중점을 지나요.', '삼각형에서 꼭짓점과 마주 보는 변의 중점을 이은 선분은 밑변을 반으로 나눠서, 높이가 같은 두 삼각형의 넓이가 같아요.'));
  }
  final p = rnd(r, 0, 6), w = rnd(r, 2, 8), q = rnd(r, 2, 12);
  final rr = p + w;
  final a = qn(q, p + rr);
  return m1QAns(r, '네 점 ($p, 0), ($rr, 0), ($rr, $q), ${m1Eul('($p, $q)')} 꼭짓점으로 하는 직사각형의 넓이를 정비례 y = ax의 그래프가 이등분할 때, 상수 a의 값은?', a, [qn(2 * q, p + rr), qn(q, rr), qn(q, 2 * (p + rr))],
      trig('직사각형의 넓이를 이등분하는 직선은 직사각형의 두 대각선의 교점 (${qs(qn(p + rr, 2))}, ${qs(qn(q, 2))})을 지나요. 그래서 a = ${qs(qn(q, 2))} ÷ ${qs(qn(p + rr, 2))} = ${yo(qs(a))}.'
          .replaceFirst('${qs(qn(q, 2))})을', '${qs(qn(q, 2))})${m1Bat(qs(qn(q, 2))) ? '을' : '를'}'),
          '직사각형 · 평행사변형은 대각선의 교점을 지나는 직선이면 넓이를 이등분해요.', '직사각형과 평행사변형은 대각선의 교점에 대하여 점대칭이라, 그 점을 지나는 직선으로 자르면 두 조각이 포개져요.'));
}

ElemAdvancedItem _lv4Hyper(Random r) {
  final (p, q) = retry(() => (rnd(r, 1, 6), rnd(r, 2, 9)), ((int, int) v) => v.$1 < v.$2);
  final k = lcm(p, q) * rnd(r, 1, 3);
  final ya = k ~/ p, yb = k ~/ q;
  final area = qn((ya + yb) * (q - p), 2);
  return m1QAns(r, '원점 O와 반비례 y = {$k/x}의 그래프 위의 두 점 A, B에 대하여 A, B의 x좌표가 각각 $p, $q일 때, 삼각형 OAB의 넓이는?', area,
      [qn(ya * yb, 2), qn((ya - yb) * (q - p), 2), qn(k, 2)],
      trig('A($p, $ya), B($q, $yb)예요. A, B에서 x축에 수선을 그으면 두 직각삼각형의 넓이는 모두 {1/2} × $k로 같아서, 삼각형 OAB의 넓이는 사다리꼴의 넓이 {1/2} × ($ya + $yb) × ${q - p} = ${yo(qs(area))}.'
          .replaceAll('{1/2} × $k로', m1Ro(qs(qn(k, 2)))),
          '반비례 그래프 위의 점이 만드는 직각삼각형은 넓이가 모두 같아서 서로 지워져요.', '반비례 위의 점과 원점, 수선의 발이 만드는 직각삼각형은 넓이가 모두 {|a|/2}로 같아서 더하고 빼면 서로 지워져요.'));
}

ElemAdvancedItem _lv4Lattice(Random r) {
  if (r.nextBool()) {
    final (pp, qq) = pick(r, const [(2, 3), (3, 4), (4, 3), (3, 2), (5, 2), (2, 5), (4, 5), (5, 3), (3, 5), (5, 4)]);
    final neg = r.nextBool();
    final nn = rnd(r, 10, 60);
    var cnt = 0;
    for (var x = -nn; x <= nn; x++) {
      if (x % pp == 0) cnt++;
    }
    return m1Num('정비례 y = ${neg ? '−' : ''}{$qq/$pp}x의 그래프 위의 점 중 x좌표와 y좌표가 모두 정수이고 −$nn ≤ x ≤ $nn인 점의 개수는?', cnt,
        trig('y가 정수이려면 x가 $pp의 배수여야 해요. −$nn부터 $nn까지 $pp의 배수는 0을 포함해 $cnt개예요.', '분수 계수 그래프의 정수 좌표는 분모의 배수인 x에서만 생겨요.', 'y가 정수가 되려면 분수 계수의 분모가 약분되어 사라져야 해서 x가 분모의 배수여야 해요.'));
  }
  final x1 = rnd(r, -6, 2), y1 = rnd(r, -6, 2), w = rnd(r, 2, 9), h = rnd(r, 2, 9);
  final x2 = x1 + w, y2 = y1 + h;
  final ans = (w - 1) * (h - 1);
  return m1Num('네 점 A${_pt(x1, y1)}, B${_pt(x2, y1)}, C${_pt(x2, y2)}, D${_pt(x1, y2)}를 꼭짓점으로 하는 직사각형이 있다. 변 위의 점은 제외할 때, 직사각형의 내부에 있는 점 중 x좌표와 y좌표가 모두 정수인 점의 개수는?'
          .replaceFirst('${_pt(x1, y2)}를', '${_pt(x1, y2)}${m1Bat(mn(y2)) ? '을' : '를'}'),
      ans, trig('내부의 x좌표는 ${mn(x1 + 1)}부터 ${mn(x2 - 1)}까지 ${w - 1}개, y좌표는 ${mn(y1 + 1)}부터 ${mn(y2 - 1)}까지 ${h - 1}개예요. 곱하면 ${yo(ans)}.', '내부 점은 가로 · 세로 정수 개수를 따로 세어 곱해요.', '직사각형 안의 정수 좌표는 x좌표 고르기와 y좌표 고르기가 따로따로라서 곱의 법칙으로 세요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final p = _nz(r, -6, 6), q = _nz(r, -8, 8);
  final makers = <HapStmt Function(bool)>[
    (t) {
      final o = t ? _pt(-p, -q) : retry(() => pick(r, [_pt(-p, q), _pt(p, -q), _pt(q, p), _pt(-q, -p)]), (String v) => v != _pt(-p, -q));
      return (text: '두 그래프가 만나는 다른 한 점은 $o이다.', truth: t, why: '두 그래프는 모두 원점에 대하여 대칭이라 다른 교점은 ${yo(_pt(-p, -q))}.');
    },
    (t) {
      final a = qn(q, p);
      final shown = t ? a : qneg(a);
      return (text: 'a = ${qs(shown)}이다.', truth: qeq(shown, a), why: '${mn(q)} = a × ${pn(p)}이라 a = ${yo(qs(a))}.');
    },
    (t) {
      final b = p * q;
      final shown = t ? b : b + pick<int>(r, const [-2, 2, 1]);
      return (text: 'b = ${mn(shown)}이다.', truth: shown == b, why: 'b = xy = ${pn(p)} × ${pn(q)} = ${yo(mn(b))}.');
    },
    (t) {
      final area = (2 * p.abs()) * (2 * q.abs()) ~/ 2;
      final shown = t ? area : area * 2;
      return (text: '두 교점과 점 ${_pt(p, -q)}를 꼭짓점으로 하는 삼각형의 넓이는 $shown이다.'.replaceFirst('${_pt(p, -q)}를', '${_pt(p, -q)}${m1Bat(mn(-q)) ? '을' : '를'}'),
          truth: t, why: '세 점은 가로 ${2 * p.abs()}, 세로 ${2 * q.abs()}인 직사각형의 세 꼭짓점이라 넓이는 ${yo(area)}.');
    },
  ];
  return m1Hap('정비례 y = ax의 그래프와 반비례 y = {b/x}의 그래프가 점 ${_pt(p, q)}에서 만날 때,', m1HapStmts(r, makers), '두 그래프는 모두 원점에 대하여 대칭이에요. 한 교점을 알면 다른 교점도 알 수 있어요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final p = rnd(r, 1, 6), w = rnd(r, 2, 8), q = rnd(r, 2, 12);
  final rr = p + w;
  final a = qn(q, p + rr);
  final bad = qn(2 * q, p + rr);
  final good1 = '넓이를 이등분하는 직선은 대각선의 교점 (${qs(qn(p + rr, 2))}, ${qs(qn(q, 2))})을 지나므로 a = ${qs(a)}이다. 따라서 답은 ${qs(a)}이다.'
      .replaceFirst('${qs(qn(q, 2))})을', '${qs(qn(q, 2))})${m1Bat(qs(qn(q, 2))) ? '을' : '를'}');
  final good2 = '직선이 x = $p, x = $rr에서 만나는 점의 y좌표는 ${term(p, 'a')}, ${term(rr, 'a')}이고, 아래쪽 사다리꼴의 넓이 ${m1I('{1/2}(${term(p, 'a')} + ${term(rr, 'a')}) × $w')} ${q * w}의 절반이므로 a = ${qs(a)}이다. 따라서 답은 ${qs(a)}이다.'
      .replaceAll('(0a + ', '(').replaceAll(' 0a, ', ' 0, ');
  final badS = '직선이 윗변의 중점 (${qs(qn(p + rr, 2))}, $q)를 지나야 하므로 a = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.'.replaceFirst(', $q)를', ', $q)${m1Bat(q) ? '을' : '를'}');
  final sound = rnd(r, 0, 2);
  return m1Compare('네 점 ($p, 0), ($rr, 0), ($rr, $q), ${m1Eul('($p, $q)')} 꼭짓점으로 하는 직사각형의 넓이를 정비례 y = ax의 그래프가 이등분할 때, 상수 a의 값은?',
      sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(a),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(a))}.' : '윗변의 중점을 지나는 직선은 넓이를 이등분하지 않아요. 바른 답은 ${yo(qs(a))}.',
          '직사각형을 이등분하는 직선은 반드시 대각선의 교점(중심)을 지나요.', '직사각형의 중심을 지나는 직선은 대칭으로 자르기 때문에 넓이를 정확히 반으로 나눠요.'));
}

ElemAdvancedItem m1CoordLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Bisect(r),
      1 => _lv4Hyper(r),
      2 => _lv4Lattice(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1CoordLadder = ElemAdvancedLadder(
  unitId: 'm1-coord',
  treeId: '중1-좌표-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '사분면 판단 · 좌표평면 위의 넓이 · 대칭인 점',
      summary: '부호로 점이 있는 사분면을 정하고, 좌표축에 평행한 변으로 넓이를 구하고, 대칭인 점의 좌표를 이용해요.',
      typeTitles: const ['사분면 판단', '삼각형의 넓이', '대칭인 점', '〈보기〉 정비례 그래프', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m1CoordLv2,
      guideSource: m1CoordGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '그래프 위의 점 · 반비례와 정수 좌표 · 반비례와 넓이',
      summary: '지나는 점으로 상수를 구하고, 반비례 그래프 위의 정수 좌표를 약수로 세고, 반비례 그래프가 만드는 넓이가 일정함을 이용해요.',
      typeTitles: const ['그래프와 상수', '정수 좌표 세기', '반비례와 넓이', '〈보기〉 반비례 그래프', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m1CoordLv3,
      guideSource: m1CoordGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '넓이를 이등분하는 직선 · 반비례와 삼각형 · 격자점',
      summary: '원점을 지나는 직선으로 도형의 넓이를 이등분하고, 반비례 그래프 위 두 점이 만드는 삼각형의 넓이를 구하고, 정수 좌표를 체계적으로 세요.',
      typeTitles: const ['넓이 이등분', '반비례와 삼각형', '정수 좌표 세기', '〈보기〉 두 그래프의 교점', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m1CoordLv4,
      guideSource: m1CoordGuideLv4,
    ),
  ],
);
