/// 중2 「일차함수와 일차방정식」(대단원 `m2-fneq`, 저장 기준 `중2-함수방정식-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 일차방정식의 그래프(기울기 · 절편), 좌표축에 평행한 직선으로 둘러싸인 넓이, 두 그래프의 교점, 〈보기〉(그래프의 성질), 풀이 비교(기울기의 부호).
/// - Lv 3 심화: 해가 없거나 무수히 많을 조건, 두 직선과 x축이 만드는 삼각형, 세 직선이 한 점에서 만날 조건, 〈보기〉(해와 그래프), 풀이 비교(삼각형의 높이).
/// - Lv 4 최상위: 삼각형이 생기지 않을 조건, 교점이 제1사분면에 있을 조건, 절편으로 계수 구하기, 〈보기〉(세 직선), 풀이 비교(빠뜨린 경우).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_fneq_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// ax + by + c = 0 글.
String _g(int a, int b, int c) => '${poly([(a, 'x'), (b, 'y'), (c, '')])} = 0';

/// ax + by = c 글.
String _e(int a, int b, int c) => '${poly([(a, 'x'), (b, 'y')])} = ${mn(c)}';

String _pt(Q x, Q y) => '(${qs(x)}, ${qs(y)})';

ElemAdvancedItem _ans(Random r, String prompt, Q v, String exp) =>
    m1QAns(r, prompt, v, [qadd(v, qn(1)), qsub(v, qn(1)), qneg(v), qmul(v, qn(2)), qadd(v, (1, 2))], exp);

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

const List<String> _quads = ['제1사분면', '제2사분면', '제3사분면', '제4사분면'];

int _missQ(Q a, Q b) => a.$1 > 0 ? (b.$1 > 0 ? 4 : 2) : (b.$1 > 0 ? 3 : 1);

/// 두 직선 ax + by = c 의 교점.
(Q, Q)? _meet((int, int, int) l1, (int, int, int) l2) {
  final det = l1.$1 * l2.$2 - l1.$2 * l2.$1;
  if (det == 0) return null;
  return (simp(l1.$3 * l2.$2 - l1.$2 * l2.$3, det), simp(l1.$1 * l2.$3 - l1.$3 * l2.$1, det));
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Slope(Random r) {
  final a = _nz(r, -6, 6), b = _nz(r, -5, 5), c = _nz(r, -9, 9);
  final m = simp(-a, b), k = simp(-c, b);
  final v = qadd(m, k);
  return _ans(r, '일차방정식 ${_g(a, b, c)}의 그래프의 기울기와 y절편의 합은?', v,
      trig('y에 대하여 풀면 ${yo('y = ${linFr(-a, b, -c, b)}')}. 기울기는 ${qs(m)}, y절편은 ${m2Raseo(qs(k))} 합은 ${yo(qs(v))}.', '일차방정식은 y = (기울기)x + (y절편) 꼴로 고쳐 읽어요.', 'ax + by + c = 0을 y에 대하여 푼 식은 같은 등식을 이항한 것이라 그래프가 같은 직선이에요.'));
}

ElemAdvancedItem _lv2Rect(Random r) {
  final x1 = rnd(r, -5, 2), x2 = rnd(r, x1 + 1, x1 + 6), y1 = rnd(r, -5, 2), y2 = rnd(r, y1 + 1, y1 + 6);
  String vx(int v) {
    final k = pick<int>(r, const [1, 2, 3]);
    return k == 1 ? 'x = ${mn(v)}' : _g(k, 0, -k * v);
  }

  String vy(int v) {
    final k = pick<int>(r, const [1, 2, 3]);
    return k == 1 ? 'y = ${mn(v)}' : _g(0, k, -k * v);
  }

  final area = (x2 - x1) * (y2 - y1);
  return m1Num('네 일차방정식 ${vx(x1)}, ${vx(x2)}, ${vy(y1)}, ${vy(y2)}의 그래프로 둘러싸인 도형의 넓이는?', area,
      trig('각 식을 정리하면 x = ${mn(x1)}, x = ${mn(x2)}, y = ${mn(y1)}, y = ${yo(mn(y2))}. 가로 ${x2 - x1}, 세로 ${y2 - y1}인 직사각형이라 넓이는 ${yo(area)}.', 'x = p는 y축에 평행한 직선, y = q는 x축에 평행한 직선이에요.', 'x = p는 y가 무엇이든 x좌표가 p인 점을 모은 것이라 세로로 곧은 직선이에요.'));
}

ElemAdvancedItem _lv2Meet(Random r) {
  final x0 = rnd(r, -4, 5), y0 = rnd(r, -4, 5);
  final (l1, l2) = retry(() {
    final a = _nz(r, -3, 4), b = _nz(r, -3, 3), c = _nz(r, -3, 4), d = _nz(r, -3, 3);
    return ((a, b, a * x0 + b * y0), (c, d, c * x0 + d * y0));
  }, (((int, int, int), (int, int, int)) v) => v.$1.$1 * v.$2.$2 != v.$1.$2 * v.$2.$1);
  final (w, v) = r.nextBool() ? ('p + q', x0 + y0) : ('pq', x0 * y0);
  return _ans(r, '두 일차방정식 ${_e(l1.$1, l1.$2, l1.$3)}, ${_e(l2.$1, l2.$2, l2.$3)}의 그래프의 교점의 좌표가 (p, q)일 때, $w의 값은?', qn(v),
      trig('교점의 좌표는 두 식을 연립한 해예요. 풀면 x = ${mn(x0)}, y = ${m2Raseo(mn(y0))} $w = ${yo(mn(v))}.', '그래프의 교점 = 연립방정식의 해예요.', '교점은 두 직선 위에 모두 있으니 두 방정식을 동시에 만족하는 해예요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  final (a, b, c) = retry(() => (_nz(r, -5, 5), _nz(r, -4, 4), _nz(r, -9, 9)), ((int, int, int) v) => true);
  final m = simp(-a, b), k = simp(-c, b), xi = simp(-c, a);
  final makers = <HapStmt Function(bool)>[
    (t) => (text: '기울기는 ${qs(t ? m : qneg(m))}이다.', truth: t, why: '${m2Raseo('y = ${linFr(-a, b, -c, b)}')} 기울기는 ${yo(qs(m))}'),
    (t) => (text: 'x절편은 ${qs(t ? xi : qneg(xi))}이다.', truth: t, why: 'y = 0을 넣으면 x = ${yo(qs(xi))}'),
    (t) {
      final miss = _missQ(m, k), shown = t ? miss : (miss % 4) + 1;
      return (text: '${m1Eul(_quads[shown - 1])} 지나지 않는다.', truth: t, why: '기울기 ${qs(m)}, y절편 ${m2Raseo(qs(k))} ${m1Eul(_quads[miss - 1])} 지나지 않아요');
    },
    (t) => (text: 'y축과 만나는 점의 y좌표는 ${qs(t ? k : qadd(k, qn(1)))}이다.', truth: t, why: 'x = 0을 넣으면 y = ${yo(qs(k))}'),
  ];
  return m1Hap('일차방정식 ${_g(a, b, c)}의 그래프에 대하여', _uniq(r, makers), '일차방정식은 y에 대하여 풀어 기울기와 y절편을 읽어요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = _nz(r, -6, 6), b = _nz(r, -5, 5), c = rnd(r, -9, 9);
  final good = simp(-a, b), bad = simp(a, b);
  final good1 = 'by를 남기고 이항하면 ${term(b, 'y')} = ${poly([(-a, 'x'), (-c, '')])}이므로 기울기는 ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final good2 = '그래프 위의 두 점 (0, ${qs(simp(-c, b))}), (${b.abs()}, ${qs(qadd(simp(-c, b), qmul(good, qn(b.abs()))))})으로 기울기를 구하면 ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
  final badS = 'x의 계수를 y의 계수로 나누어 ${pn(a)} ÷ ${pn(b)} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('일차방정식 ${_g(a, b, c)}의 그래프의 기울기는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(good),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(good))}.' : 'ax항을 오른쪽으로 옮기면 부호가 바뀌어요. 기울기는 −(x의 계수) ÷ (y의 계수)예요. 바른 답은 ${yo(qs(good))}.',
          'ax + by + c = 0의 기울기는 −a ÷ b예요.', 'ax + by + c = 0을 y에 대하여 풀면 y = −{a/b}x − {c/b}라서 기울기는 −a ÷ b예요.'));
}

ElemAdvancedItem m2FneqLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Slope(r),
      1 => _lv2Rect(r),
      2 => _lv2Meet(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Kinds(Random r) {
  final p = rnd(r, 1, 4), q = _nz(r, -4, 4), rr = _nz(r, -8, 8), k = pick<int>(r, const [2, 3, -2]);
  if (r.nextBool()) {
    // ax + qy = rr, (kp)x + (kq)y = b 가 무수히 많음 → a = p, b = k rr
    final ans = p + k * rr;
    return _ans(r, '연립방정식 ax ${q < 0 ? '−' : '+'} ${term(q.abs(), 'y')} = ${mn(rr)}, ${poly([(k * p, 'x'), (k * q, 'y')])} = b의 해가 무수히 많을 때, 상수 a, b에 대하여 a + b의 값은?', qn(ans),
        trig('해가 무수히 많으면 두 그래프가 일치해요. y의 계수를 보면 둘째 식은 첫째 식의 ${mn(k)}배라서 모든 계수가 ${mn(k)}배여야 해요. 그래서 a = ${mn(p)}, b = ${mn(k * rr)}이고 a + b = ${yo(mn(ans))}.',
            '해가 무수히 많다 ⇔ 두 직선이 일치 ⇔ x, y의 계수와 상수항의 비가 모두 같아요.', '계수의 비가 모두 같으면 한 식이 다른 식의 몇 배라서 같은 직선이고, 모든 점이 공통이라 해가 무수히 많아요.'));
  }
  final s = k * rr + pick<int>(r, const [-3, -1, 1, 2]);
  return _ans(r, '연립방정식 ax ${q < 0 ? '−' : '+'} ${term(q.abs(), 'y')} = ${mn(rr)}, ${_e(k * p, k * q, s)}의 해가 없을 때, 상수 a의 값은?', qn(p),
      trig('해가 없으면 두 그래프가 평행해요. y의 계수를 보면 둘째 식은 첫째 식의 ${mn(k)}배라서 x의 계수도 ${mn(k)}배여야 하므로 a = ${yo(p)}. 상수항은 ${m1I(mn(k * rr))} 아니라 ${m2Raseo(mn(s))} 평행이 맞아요.',
          '해가 없다 ⇔ 두 직선이 평행 ⇔ x, y의 계수 비는 같고 상수항의 비만 달라요.', 'x, y의 계수 비가 같으면 기울기가 같고, 상수항의 비가 다르면 y절편이 달라 두 직선이 평행해서 만나지 않아요.'));
}

ElemAdvancedItem _lv3Tri(Random r) {
  return retry(() {
    final m1 = _nz(r, -3, 3), m2 = retry(() => _nz(r, -3, 3), (int v) => v != m1);
    final x0 = rnd(r, -3, 3), y0 = _nz(r, -6, 6);
    final b1 = y0 - m1 * x0, b2 = y0 - m2 * x0;
    final xi1 = simp(-b1, m1), xi2 = simp(-b2, m2);
    final base = qabs(qsub(xi1, xi2));
    if (base.$1 == 0) return null;
    final area = qmul(qmul(base, qn(y0.abs())), (1, 2));
    return _ans(r, '두 직선 y = ${lin(m1, b1)}, y = ${m1Wa(lin(m2, b2))} x축으로 둘러싸인 삼각형의 넓이는?', area,
        trig('두 직선의 x절편은 ${qs(xi1)}, ${m2Raseo(qs(xi2))} 밑변은 ${yo(qs(base))}. 두 직선의 교점은 ${m2Raseo(_pt(qn(x0), qn(y0)))} 높이는 ${yo(y0.abs())}. 넓이는 ${yo(qs(area))}.',
            '밑변은 x축 위 두 절편 사이, 높이는 교점의 y좌표의 절댓값이에요.', '밑변이 x축 위에 있으니 높이는 꼭대기 꼭짓점인 교점에서 x축까지의 거리, 곧 y좌표의 절댓값이에요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem _lv3Concur(Random r) {
  final x0 = _nz(r, -4, 4), y0 = rnd(r, -5, 5);
  final (l1, l2) = retry(() {
    final a = _nz(r, -3, 4), b = _nz(r, -3, 3), c = _nz(r, -3, 4), d = _nz(r, -3, 3);
    return ((a, b, a * x0 + b * y0), (c, d, c * x0 + d * y0));
  }, (((int, int, int), (int, int, int)) v) => v.$1.$1 * v.$2.$2 != v.$1.$2 * v.$2.$1);
  final a = _nz(r, -4, 4), k = pick<int>(r, const [1, 2, -1]);
  final c = a * x0 + k * y0;
  return _ans(r, '세 직선 ${_e(l1.$1, l1.$2, l1.$3)}, ${_e(l2.$1, l2.$2, l2.$3)}, ax ${k < 0 ? '−' : '+'} ${term(k.abs(), 'y')} = ${m1I(mn(c))} 한 점에서 만날 때, 상수 a의 값은?', qn(a),
      trig('앞의 두 직선의 교점은 ${m2Raseo(_pt(qn(x0), qn(y0)))} 세 번째 직선도 이 점을 지나야 해요. 넣으면 ${term(x0, 'a')} ${k * y0 < 0 ? '−' : '+'} ${(k * y0).abs()} = ${mn(c)}, a = ${yo(mn(a))}.',
          '세 직선이 한 점에서 만나면 두 직선의 교점을 나머지 직선이 지나요.', '세 직선이 한 점을 지나면 두 직선의 교점이 세 번째 직선 위에도 있어서 대입할 수 있어요.'));
}

const Map<String, bool> _facts = {
  '두 그래프가 평행하면 연립방정식의 해가 없다.': true,
  '연립방정식의 해가 무수히 많으면 두 그래프는 일치한다.': true,
  '연립방정식의 해가 한 쌍뿐이면 두 그래프는 평행하다.': false,
  '연립방정식의 해가 없으면 두 그래프는 한 점에서 만난다.': false,
};

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final e = pick(r, [for (final f in _facts.entries) if (f.value == t) f.key]);
      return (text: e, truth: t, why: t ? '그래프의 위치 관계와 해의 개수가 맞게 짝지어졌어요' : '해가 한 쌍이면 한 점에서 만나고, 해가 없으면 평행해요');
    },
    (t) {
      final v = _nz(r, -6, 6);
      final axisX = r.nextBool();
      final par = t ? (axisX ? 'y축' : 'x축') : (axisX ? 'x축' : 'y축');
      return (text: '일차방정식 ${axisX ? 'x' : 'y'} = ${mn(v)}의 그래프는 $par에 평행하다.', truth: t, why: axisX ? '${m1Eun('x = ${mn(v)}')} y축에 평행한 직선이에요' : '${m1Eun('y = ${mn(v)}')} x축에 평행한 직선이에요');
    },
    (t) {
      final p = rnd(r, 1, 3), q = _nz(r, -3, 3), c = _nz(r, -6, 6), k = rnd(r, 2, 3);
      final kind = r.nextInt(2);
      final d = kind == 0 ? k * c + pick<int>(r, const [1, -1, 2]) : k * c;
      final real = kind == 0; // 만나지 않음
      final claimMeetNot = t ? real : !real;
      return (text: '두 일차방정식 ${_e(p, q, c)}, ${_e(k * p, k * q, d)}의 그래프는 ${claimMeetNot ? '만나지 않는다' : '무수히 많은 점에서 만난다'}.', truth: t,
          why: real ? '계수의 비는 같고 상수항의 비가 달라 평행해요' : '모든 계수의 비가 같아 일치해요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '연립방정식의 해의 개수는 두 그래프의 교점의 개수와 같아요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  return retry(() {
    final m1 = pick<int>(r, const [1, 2, 3]), m2 = pick<int>(r, const [-1, -2, -3]);
    final x0 = rnd(r, -2, 3), y0 = rnd(r, 2, 6);
    final b1 = y0 - m1 * x0, b2 = y0 - m2 * x0;
    if (b1 == y0) return null;
    final xi1 = simp(-b1, m1), xi2 = simp(-b2, m2);
    final base = qabs(qsub(xi1, xi2));
    final area = qmul(qmul(base, qn(y0)), (1, 2)), bad = qmul(qmul(base, qn(b1.abs())), (1, 2));
    if (qeq(area, bad)) return null;
    final good1 = '밑변은 두 x절편 사이의 거리 ${qs(base)}, 높이는 교점 ${_pt(qn(x0), qn(y0))}의 y좌표 $y0이므로 넓이는 ${qs(area)}이다. 따라서 답은 ${qs(area)}이다.';
    final good2 = '교점의 y좌표 ${m1Eul(y0)} 높이로 하여 {1/2} × ${qs(base)} × $y0 = ${qs(area)}이다. 따라서 답은 ${qs(area)}이다.';
    final badS = '높이를 첫 직선의 y절편 ${m1Ro(b1.abs())} 하여 {1/2} × ${qs(base)} × ${b1.abs()} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
    final sound = rnd(r, 0, 2);
    return m1Compare('두 직선 y = ${lin(m1, b1)}, y = ${m1Wa(lin(m2, b2))} x축으로 둘러싸인 삼각형의 넓이는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(area),
        trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(area))}.' : '삼각형의 꼭짓점은 두 x절편과 두 직선의 교점이에요. 높이는 교점의 y좌표예요. 바른 답은 ${yo(qs(area))}.',
            '꼭짓점 세 개를 먼저 모두 구한 뒤 밑변과 높이를 정해요.', '세 꼭짓점을 모두 알아야 어느 변을 밑변으로 잡을지, 높이가 얼마인지 정확히 정할 수 있어요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem m2FneqLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Kinds(r),
      1 => _lv3Tri(r),
      2 => _lv3Concur(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// 삼각형이 생기지 않게 하는 a 값들(ax + y = c 와 l1, l2).
(List<Q>, (int, int, int), (int, int, int), int) _noTri(Random r) => retry(() {
      final x0 = _nz(r, -3, 3), y0 = rnd(r, -4, 4);
      final a1 = _nz(r, -3, 3), b1 = pick<int>(r, const [1, -1]);
      final a2 = retry(() => _nz(r, -3, 3), (int v) => v * b1 != a1), b2 = pick<int>(r, const [1, -1, 2]);
      final l1 = (a1, b1, a1 * x0 + b1 * y0), l2 = (a2, b2, a2 * x0 + b2 * y0);
      final c = rnd(r, -5, 5);
      final vals = <Q>[simp(a1, b1), simp(a2, b2), simp(c - y0, x0)];
      final uniq = <Q>[];
      for (final v in vals) {
        if (!uniq.any((u) => qeq(u, v))) uniq.add(v);
      }
      return (uniq, l1, l2, c);
    }, ((List<Q>, (int, int, int), (int, int, int), int) v) => v.$1.length == 3 && _meet(v.$2, v.$3) != null);

String _l3(int c) => 'ax + y = ${mn(c)}';

ElemAdvancedItem _lv4NoTri(Random r) {
  final (vals, l1, l2, c) = _noTri(r);
  final sum = vals.fold<Q>(qn(0), qadd);
  final (x0, y0) = _meet(l1, l2)!;
  return _ans(r, '세 직선 ${_e(l1.$1, l1.$2, l1.$3)}, ${_e(l2.$1, l2.$2, l2.$3)}, ${m1I(_l3(c))} 삼각형을 만들지 않도록 하는 모든 상수 a의 값의 합은?', sum,
      trig('삼각형이 안 생기는 경우는 세 가지예요. 첫 직선과 평행하면 a = ${qs(vals[0])}, 둘째 직선과 평행하면 a = ${qs(vals[1])}, 두 직선의 교점 ${m1Eul(_pt(x0, y0))} 지나면 a = ${yo(qs(vals[2]))}. 합은 ${yo(qs(sum))}.',
          '세 직선이 삼각형을 못 만드는 경우: 두 직선이 평행하거나, 세 직선이 한 점에서 만나요.', '삼각형에는 서로 다른 교점이 세 개 필요해요. 평행하면 교점이 하나 빠지고, 한 점에서 만나면 세 교점이 겹쳐요.'));
}

ElemAdvancedItem _lv4Quad(Random r) {
  final p = rnd(r, 1, 3), q = rnd(r, 2, 9), m = rnd(r, 1, 3);
  // y = −px + q, y = mx + k : 교점이 제1사분면 ⇔ −mq/p < k < q
  final lo = simp(-m * q, p);
  var cnt = 0;
  for (var k = -100; k < q; k++) {
    if (qcmp(qn(k), lo) > 0) cnt++;
  }
  return m1Num('두 직선 y = ${lin(-p, q)}, y = ${term(m, 'x')} + k의 교점이 제1사분면 위에 있도록 하는 정수 k의 개수는?', cnt,
      trig('교점의 x좌표는 ($q − k) ÷ ${m + p}, y좌표는 (${m * q} + ${term(p, 'k')}) ÷ ${yo(m + p)}. 둘 다 양수여야 해서 ${qs(lo)} < k < ${yo(q)}. 정수 k는 $cnt개예요.',
          '교점을 문자로 구한 뒤 「x > 0, y > 0」 두 조건을 모두 세워요.', '제1사분면의 점은 x좌표와 y좌표가 모두 양수라서 두 부등식을 동시에 만족해야 해요.'));
}

ElemAdvancedItem _lv4Intercept(Random r) {
  final p = _nz(r, -6, 6), q = _nz(r, -6, 6);
  final c = lcm(p.abs(), q.abs()) * pick<int>(r, const [1, 2, -1]);
  final a = c ~/ p, b = c ~/ q;
  return _ans(r, '일차방정식 ax + by = ${mn(c)}의 그래프의 x절편이 ${mn(p)}, y절편이 ${mn(q)}일 때, 상수 a, b에 대하여 a + b의 값은?', qn(a + b),
      trig('x절편이 ${m2Raseo(mn(p))} 점 (${mn(p)}, 0)을 넣으면 ${term(p, 'a')} = ${mn(c)}, a = ${yo(mn(a))}. 점 ${m1Eul('(0, ${mn(q)})')} 넣으면 b = ${yo(mn(b))}. 합은 ${yo(mn(a + b))}.',
          'x절편 p는 점 (p, 0), y절편 q는 점 (0, q)를 지난다는 뜻이에요.', '절편은 그래프가 축과 만나는 점의 좌표라서 x절편이면 y = 0, y절편이면 x = 0인 점을 지나요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt concur(bool t) {
    final x0 = _nz(r, -3, 3), y0 = rnd(r, -3, 3);
    (int, int, int) mk() => retry(() {
          final a = _nz(r, -3, 3), b = _nz(r, -2, 3);
          return (a, b, a * x0 + b * y0);
        }, ((int, int, int) v) => true);
    final l1 = mk(), l2 = retry(mk, ((int, int, int) v) => v.$1 * l1.$2 != v.$2 * l1.$1);
    var l3 = retry(mk, ((int, int, int) v) => v.$1 * l1.$2 != v.$2 * l1.$1 && v.$1 * l2.$2 != v.$2 * l2.$1);
    if (!t) l3 = (l3.$1, l3.$2, l3.$3 + pick<int>(r, const [-2, -1, 1, 2]));
    return (text: '세 직선 ${_e(l1.$1, l1.$2, l1.$3)}, ${_e(l2.$1, l2.$2, l2.$3)}, ${m1Eun(_e(l3.$1, l3.$2, l3.$3))} 한 점에서 만난다.', truth: t,
        why: t ? '세 직선 모두 점 ${m1Eul(_pt(qn(x0), qn(y0)))} 지나요' : '앞의 두 직선의 교점을 세 번째 직선이 지나지 않아요');
  }

  HapStmt meet(bool t) {
    final x0 = rnd(r, -4, 4), y0 = rnd(r, -4, 4);
    final a = _nz(r, -3, 3), b = _nz(r, -3, 3), c = _nz(r, -3, 3), d = retry(() => _nz(r, -3, 3), (int v) => a * v != b * c);
    final (sx, sy) = t ? (x0, y0) : (y0 == x0 ? (x0 + 1, y0) : (y0, x0));
    return (text: '두 직선 ${_e(a, b, a * x0 + b * y0)}, ${_e(c, d, c * x0 + d * y0)}의 교점의 좌표는 (${mn(sx)}, ${mn(sy)})이다.', truth: t, why: '연립하면 교점은 (${mn(x0)}, ${mn(y0)})예요');
  }

  return m1Hap('다음에 대하여', _uniq(r, [concur, concur, meet]), '세 직선이 한 점에서 만나는지는 두 직선의 교점을 세 번째 식에 넣어 봐요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (vals, l1, l2, c) = _noTri(r);
  final sum = vals.fold<Q>(qn(0), qadd), bad = qadd(vals[0], vals[1]);
  if (qeq(sum, bad)) return _lv4Compare(r);
  final good1 = '평행한 경우 a = ${qs(vals[0])}, a = ${qs(vals[1])}이고 세 직선이 한 점에서 만나는 경우 a = ${qs(vals[2])}이므로 합은 ${qs(sum)}이다. 따라서 답은 ${qs(sum)}이다.';
  final good2 = '세 번째 직선이 두 직선 중 하나와 평행하거나 두 직선의 교점을 지나면 삼각형이 생기지 않으므로 세 값을 모두 더해 ${qs(sum)}이다. 따라서 답은 ${qs(sum)}이다.';
  final badS = '세 번째 직선이 두 직선 중 하나와 평행할 때만 삼각형이 생기지 않으므로 ${qs(vals[0])} + ${qp(vals[1])} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('세 직선 ${_e(l1.$1, l1.$2, l1.$3)}, ${_e(l2.$1, l2.$2, l2.$3)}, ${m1I(_l3(c))} 삼각형을 만들지 않도록 하는 모든 상수 a의 값의 합은?',
      sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(sum),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(sum))}.' : '세 직선이 한 점에서 만나는 경우도 삼각형이 생기지 않아요. 바른 답은 ${yo(qs(sum))}.', '평행 두 가지 + 한 점에서 만나는 경우 한 가지를 모두 따져요.', '삼각형이 안 되는 경우는 평행 두 가지와 한 점에서 만나는 경우가 모두 있어서 하나라도 빠뜨리면 개수가 틀려요.'));
}

ElemAdvancedItem m2FneqLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4NoTri(r),
      1 => _lv4Quad(r),
      2 => _lv4Intercept(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2FneqLadder = ElemAdvancedLadder(
  unitId: 'm2-fneq',
  treeId: '중2-함수방정식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '일차방정식의 그래프 · 축에 평행한 직선 · 교점',
      summary: '일차방정식을 일차함수 꼴로 고쳐 기울기와 절편을 읽고, 축에 평행한 직선으로 둘러싸인 넓이와 두 그래프의 교점을 구해요.',
      typeTitles: const ['기울기와 y절편', '축에 평행한 직선의 넓이', '두 그래프의 교점', '〈보기〉 그래프의 성질', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2FneqLv2,
      guideSource: m2FneqGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '해의 개수와 그래프 · 두 직선과 x축 · 세 직선의 교점',
      summary: '해가 없거나 무수히 많을 계수 조건을 찾고, 두 직선과 x축이 만드는 삼각형의 넓이, 세 직선이 한 점에서 만날 조건을 다뤄요.',
      typeTitles: const ['해가 없거나 무수히 많을 조건', '두 직선과 x축의 삼각형', '세 직선이 한 점에서', '〈보기〉 해와 그래프', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2FneqLv3,
      guideSource: m2FneqGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '삼각형이 생기지 않을 조건 · 사분면 조건 · 절편과 계수',
      summary: '세 직선이 삼각형을 만들지 않는 모든 경우를 찾고, 교점이 제1사분면에 있을 조건과 절편에서 계수를 구해요.',
      typeTitles: const ['삼각형이 생기지 않을 조건', '교점이 제1사분면에', '절편으로 계수 구하기', '〈보기〉 세 직선', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2FneqLv4,
      guideSource: m2FneqGuideLv4,
    ),
  ],
);
