/// 중2 「일차함수와 그래프」(대단원 `m2-linfn`, 저장 기준 `중2-일차함수-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 두 점을 지나는 직선, 좌표축과 만드는 삼각형, 평행이동, 〈보기〉(그래프의 성질), 풀이 비교(기울기).
/// - Lv 3 심화: 한 직선 위의 세 점, 부호로 정하는 그래프의 모양, 활용(물통 · 양초 · 기온), 〈보기〉(평행과 일치), 풀이 비교(남은 양).
/// - Lv 4 최상위: 선분과 만나는 직선의 기울기 범위, 함숫값 조건, 따라잡기, 〈보기〉(함숫값과 그래프), 풀이 비교(먼저 출발한 거리).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_linfn_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

String _pt(int x, int y) => '(${mn(x)}, ${mn(y)})';

ElemAdvancedItem _ans(Random r, String prompt, Q v, String exp) =>
    m1QAns(r, prompt, v, [qadd(v, qn(1)), qsub(v, qn(1)), qneg(v), qmul(v, qn(2)), qadd(v, (1, 2))], exp);

/// 지나지 않는 사분면(a, b ≠ 0).
int _missQ(int a, int b) => a > 0 ? (b > 0 ? 4 : 2) : (b > 0 ? 3 : 1);

const List<String> _quads = ['제1사분면', '제2사분면', '제3사분면', '제4사분면'];

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Two(Random r) {
  final a = _nz(r, -4, 4), b = rnd(r, -8, 8);
  final x1 = rnd(r, -4, 3), x2 = rnd(r, x1 + 1, x1 + 5);
  final (y1, y2) = (a * x1 + b, a * x2 + b);
  final (what, v) = r.nextBool() ? ('a + b', a + b) : ('ab', a * b);
  return _ans(r, '두 점 ${_pt(x1, y1)}, ${m1Eul(_pt(x2, y2))} 지나는 일차함수 y = ax + b의 그래프에서 상수 a, b에 대하여 $what의 값은?', qn(v),
      trig('기울기 a = (${mn(y2)} − ${pn(y1)}) ÷ (${mn(x2)} − ${pn(x1)}) = ${yo(mn(a))}. 점 ${m1Eul(_pt(x1, y1))} 넣으면 b = ${yo(mn(b))}. 그래서 $what = ${yo(mn(v))}.',
          '기울기는 (y의 값의 증가량) ÷ (x의 값의 증가량)이에요.', '일차함수는 x가 늘어나는 만큼 y가 일정한 비율로 늘어나서, 두 점으로 계산한 증가량의 비가 기울기예요.'));
}

ElemAdvancedItem _lv2Area(Random r) {
  final a = pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3, 4]), b = _nz(r, -9, 9);
  final xi = simp(-b, a);
  final area = qmul(qmul(qn(b.abs()), qabs(xi)), (1, 2));
  return _ans(r, '일차함수 y = ${lin(a, b)}의 그래프와 x축, y축으로 둘러싸인 도형의 넓이는?', area,
      trig('x절편은 ${qs(xi)}, y절편은 ${yo(mn(b))}. 넓이는 {1/2} × ${qs(qabs(xi))} × ${b.abs()} = ${yo(qs(area))}.', '좌표축과 만드는 삼각형은 x절편과 y절편의 절댓값이 밑변과 높이예요.', '좌표축은 직각으로 만나서 원점, x절편, y절편이 직각삼각형을 만들고, 두 절편까지의 거리가 밑변과 높이예요.'));
}

ElemAdvancedItem _lv2Shift(Random r) {
  final a = _nz(r, -4, 4), b = rnd(r, -6, 6), k = _nz(r, -7, 7), p = _nz(r, -3, 4);
  final q = a * p + b + k;
  return _ans(r, '일차함수 y = ${lin(a, b)}의 그래프를 y축의 방향으로 k만큼 평행이동한 그래프가 점 ${m1Eul(_pt(p, q))} 지날 때, k의 값은?', qn(k),
      trig('평행이동한 식은 y = ${lin(a, b)} + k예요. 점을 넣으면 ${mn(q)} = ${mn(a * p + b)} + k라 k = ${yo(mn(k))}.', 'y축 방향 평행이동은 식 끝에 더하기만 하면 돼요. 기울기는 그대로예요.', 'y축 방향으로 옮기면 모든 점의 y좌표가 같은 만큼 바뀌니 식 끝에 더하고, 기울어진 정도는 그대로예요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  final a = pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3, 4]), b = _nz(r, -8, 8);
  final makers = <HapStmt Function(bool)>[
    (t) {
      final xi = simp(-b, a);
      return (text: 'x절편은 ${qs(t ? xi : qneg(xi))}이다.', truth: t, why: 'y = 0을 넣으면 x절편은 ${yo(qs(xi))}');
    },
    (t) {
      final m = _missQ(a, b);
      final shown = t ? m : (m % 4) + 1;
      return (text: '${m1Eul(_quads[shown - 1])} 지나지 않는다.', truth: t, why: '기울기와 y절편의 부호로 보면 ${m1Eul(_quads[m - 1])} 지나지 않아요');
    },
    (t) {
      final dx = rnd(r, 2, 4), dy = a * dx;
      final shown = t ? dy : -dy;
      return (text: 'x의 값이 $dx만큼 증가하면 y의 값은 ${shown.abs()}만큼 ${shown > 0 ? '증가' : '감소'}한다.', truth: t, why: '기울기가 ${m2Raseo(mn(a))} y는 ${mn(a)} × $dx = ${yo(mn(dy))}');
    },
    (t) {
      final p = _nz(r, -3, 3);
      final q = a * p + b + (t ? 0 : pick<int>(r, const [-2, -1, 1, 2]));
      return (text: '점 ${m1Eul(_pt(p, q))} 지난다.', truth: t, why: 'x = ${mn(p)}일 때 y = ${yo(mn(a * p + b))}');
    },
  ];
  final st = retry(() => _uniq(r, makers), (List<HapStmt> v) => v.every((e) => e.text.isNotEmpty));
  return m1Hap('일차함수 y = ${lin(a, b)}의 그래프에 대하여', st, '기울기의 부호는 방향, y절편의 부호는 위아래 위치를 알려 줘요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  return retry(() {
    final x1 = rnd(r, -4, 3), x2 = rnd(r, x1 + 1, x1 + 6), y1 = rnd(r, -6, 6), y2 = retry(() => rnd(r, -8, 8), (int v) => v != y1);
    final good = simp(y2 - y1, x2 - x1), bad = simp(x2 - x1, y2 - y1);
    if (qeq(good, bad)) return null;
    final good1 = '기울기는 (y의 값의 증가량) ÷ (x의 값의 증가량)이므로 (${mn(y2)} − ${pn(y1)}) ÷ (${mn(x2)} − ${pn(x1)}) = ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
    final good2 = '두 점의 순서를 바꾸어 (${mn(y1)} − ${pn(y2)}) ÷ (${mn(x1)} − ${pn(x2)})로 계산해도 ${qs(good)}이다. 따라서 답은 ${qs(good)}이다.';
    final badS = '(x의 값의 증가량) ÷ (y의 값의 증가량)으로 ${x2 - x1} ÷ ${pn(y2 - y1)} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
    final sound = rnd(r, 0, 2);
    return m1Compare('두 점 ${_pt(x1, y1)}, ${m1Eul(_pt(x2, y2))} 지나는 직선의 기울기는?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, qs(good),
        trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(qs(good))}.' : '기울기는 y의 증가량이 분자예요. 바른 답은 ${yo(qs(good))}.', '기울기 = (y 증가량) ÷ (x 증가량)이에요. 순서만 맞추면 어느 점부터 빼도 같아요.', '두 점의 순서를 바꾸면 분자와 분모의 부호가 함께 바뀌어서 기울기는 같아요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem m2LinfnLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Two(r),
      1 => _lv2Area(r),
      2 => _lv2Shift(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Collinear(Random r) {
  final a = _nz(r, -3, 3), b = rnd(r, -5, 5);
  final x1 = rnd(r, -3, 1), x2 = rnd(r, x1 + 1, x1 + 3), k = retry(() => rnd(r, -6, 8), (int v) => v != x1 && v != x2);
  final yk = a * k + b;
  return _ans(r, '세 점 ${_pt(x1, a * x1 + b)}, ${_pt(x2, a * x2 + b)}, ${m1I('(k, ${mn(yk)})')} 한 직선 위에 있을 때, k의 값은?', qn(k),
      trig('앞의 두 점으로 기울기는 ${yo(mn(a))}. 세 번째 점까지의 기울기도 같아야 하므로 (${mn(yk)} − ${pn(a * x1 + b)}) ÷ (k − ${pn(x1)}) = ${mn(a)}에서 k = ${yo(mn(k))}.',
          '세 점이 한 직선 위에 있으면 어느 두 점으로 구한 기울기도 같아요.', '직선의 기울기는 어디서 재도 일정하니, 세 점이 한 직선 위에 있으려면 두 쌍으로 구한 기울기가 같아야 해요.'));
}

ElemAdvancedItem _lv3Sign(Random r) {
  final sa = r.nextBool(), sb = r.nextBool(); // true면 양수
  const ps = ['a', '−a', 'b', '−b', 'ab', '−ab'];
  final pIdx = rnd(r, 0, 5), qIdx = rnd(r, 0, 3);
  int sg(int i) => switch (i) {
        0 => sa ? 1 : -1,
        1 => sa ? -1 : 1,
        2 => sb ? 1 : -1,
        3 => sb ? -1 : 1,
        4 => sa == sb ? 1 : -1,
        _ => sa == sb ? -1 : 1,
      };
  final slope = sg(pIdx), icpt = sg(qIdx);
  final qText = ps[qIdx];
  final expr = 'y = ${ps[pIdx]}x ${qText.startsWith('−') ? '− ${qText.substring(1)}' : '+ $qText'}';
  final miss = _missQ(slope, icpt);
  return m1Fixed('a ${sa ? '>' : '<'} 0, b ${sb ? '>' : '<'} 0일 때, 일차함수 $expr의 그래프가 지나지 않는 사분면은?', _quads[miss - 1], [..._quads, '모든 사분면을 지난다.'],
      trig('기울기 ${m1Eun(ps[pIdx])} ${slope > 0 ? '양수' : '음수'}, y절편 ${m1Eun(qText)} ${icpt > 0 ? '양수' : '음수'}예요. 그래서 그래프는 ${m1Eul(_quads[miss - 1])} 지나지 않아요.',
          '기울기 부호로 오른쪽 위 · 아래 방향을, y절편 부호로 위 · 아래 위치를 정해요.', '기울기가 양수면 오른쪽 위로, 음수면 오른쪽 아래로 가고, y절편이 시작 높이를 정해서 지나는 사분면이 정해져요.'));
}

ElemAdvancedItem _lv3Word(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final rate = rnd(r, 2, 9), tt = rnd(r, 5, 30), rest = rnd(r, 10, 80);
      final full = rest + rate * tt;
      return m1Num('물 $full L가 들어 있는 물통에서 1분에 $rate L씩 물이 빠져나간다. 물통에 남은 물이 $rest L가 되는 것은 물이 빠지기 시작한 지 몇 분 후인가?', tt,
          trig('x분 후 남은 물을 y L라 하면 y = $full − ${rate}x예요. y = ${m1Eul(rest)} 넣으면 x = ${yo(tt)}.', '처음 양에서 「시간 × 빠지는 양」을 빼요.', '1분마다 같은 양이 빠지니 x분 동안 빠진 양은 (1분 동안 빠지는 양) × x예요.'));
    case 1:
      final len = rnd(r, 15, 40), rate = pick<int>(r, const [1, 2, 3]);
      final tt = rnd(r, 2, (len - 2) ~/ rate);
      final h = len - rate * tt;
      return m1Num('길이가 $len cm인 양초에 불을 붙이면 1분에 $rate cm씩 짧아진다. 양초의 길이가 $h cm가 되는 것은 불을 붙인 지 몇 분 후인가?', tt,
          trig('x분 후 길이를 y cm라 하면 y = $len − ${term(rate, 'x')}예요. y = ${m1Eul(h)} 넣으면 x = ${yo(tt)}.', '줄어드는 양은 「분당 줄어드는 길이 × 시간」이에요.', '타는 속도가 일정하면 줄어든 길이는 시간에 정비례해서 (1분 동안 줄어드는 길이) × (시간)이에요.'));
    default:
      final t0 = rnd(r, 15, 30), km = rnd(r, 1, 5);
      final t1 = t0 - 6 * km;
      return m1Num('지면의 기온이 $t0 °C이고, 지면에서 1 km 높아질 때마다 기온이 6 °C씩 내려간다. 기온이 ${mn(t1)} °C인 곳의 높이는 지면에서 몇 km인가?', km,
          trig('높이 x km에서 기온을 y °C라 하면 y = $t0 − 6x예요. y = ${m1Eul(mn(t1))} 넣으면 x = ${yo(km)}.', '「~마다 일정하게」 변하면 일차함수 식을 세워요.', '일정한 간격마다 같은 양씩 변하면 변화량이 기울기, 처음 값이 y절편인 일차함수예요.'));
  }
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt rel(bool t) {
    final a = _nz(r, -4, 4), b = rnd(r, -6, 6);
    final kind = r.nextInt(3); // 0 평행, 1 일치, 2 한 점
    final (c, d) = switch (kind) {
      0 => (a, b + pick<int>(r, const [-3, -2, 2, 3])),
      1 => (a, b),
      _ => (a + pick<int>(r, const [-1, 1, 2]), b),
    };
    if (c == 0) return rel(t);
    const w = ['서로 평행하다', '일치한다', '한 점에서 만난다'];
    const why = ['기울기가 같고 y절편이 달라 평행해요', '기울기와 y절편이 모두 같아 일치해요', '기울기가 달라 한 점에서 만나요'];
    final claim = t ? kind : (kind + rnd(r, 1, 2)) % 3;
    final e2 = kind == 1 ? '2y = ${lin(2 * c, 2 * d)}' : 'y = ${lin(c, d)}';
    return (text: '직선 ${m1Wa('y = ${lin(a, b)}')} 직선 ${m1Eun(e2)} ${w[claim]}.', truth: t, why: why[kind]);
  }

  HapStmt par(bool t) {
    final a = _nz(r, -4, 4), b = rnd(r, -6, 6), p = _nz(r, -3, 3), q = rnd(r, -6, 6);
    final icpt = q - a * p;
    final shown = t ? icpt : icpt + pick<int>(r, const [-2, -1, 1, 2]);
    return (text: '일차함수 y = ${lin(a, b)}의 그래프와 기울기가 같고 점 ${m1Eul(_pt(p, q))} 지나는 직선의 y절편은 ${mn(shown)}이다.', truth: t, why: '기울기 ${mn(a)}로 점을 지나면 y절편은 ${yo(mn(icpt))}');
  }

  return m1Hap('다음에 대하여', _uniq(r, [rel, rel, par]), '평행하면 기울기가 같고, 일치하면 y절편까지 같아요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  return retry(() {
    final rate = rnd(r, 2, 9), tt = rnd(r, 5, 30), rest = rate * rnd(r, 2, 15);
    final full = rest + rate * tt, bad = rest ~/ rate;
    if (bad == tt) return null;
    final good1 = 'x분 후 남은 물은 $full − ${rate}x이므로 $full − ${rate}x = $rest에서 x = $tt이다. 따라서 답은 $tt이다.';
    final good2 = '빠져나가야 할 물은 $full − $rest = ${full - rest} L이고 1분에 $rate L씩 빠지므로 ${full - rest} ÷ $rate = $tt이다. 따라서 답은 $tt이다.';
    final badS = '남은 물 $rest L를 1분에 빠지는 양 $rate L로 나누어 $rest ÷ $rate = $bad이다. 따라서 답은 $bad이다.';
    final sound = rnd(r, 0, 2);
    return m1Compare('물 $full L가 들어 있는 물통에서 1분에 $rate L씩 물이 빠져나간다. 물통에 남은 물이 $rest L가 되는 것은 물이 빠지기 시작한 지 몇 분 후인가?',
        sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$tt',
        trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(tt)}.' : '나누어야 하는 것은 남은 양이 아니라 빠져나간 양이에요. 바른 답은 ${yo(tt)}.', '변한 양 ÷ 1분 동안 변하는 양 = 걸린 시간이에요.', '일정하게 변하는 양은 (변한 양) ÷ (1분 동안 변하는 양)으로 걸린 시간을 구할 수 있어요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem m2LinfnLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Collinear(r),
      1 => _lv3Sign(r),
      2 => _lv3Word(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Segment(Random r) {
  final c = rnd(r, -3, 3);
  final (p1, q1) = (rnd(r, 1, 4), rnd(r, -5, 7));
  final (p2, q2) = retry(() => (rnd(r, 1, 6), rnd(r, -5, 7)), ((int, int) v) => v != (p1, q1) && (v.$2 - c) * p1 != (q1 - c) * v.$1);
  final s1 = simp(q1 - c, p1), s2 = simp(q2 - c, p2);
  final sum = qadd(s1, s2);
  final fx = c == 0 ? 'ax' : 'ax ${c < 0 ? '−' : '+'} ${c.abs()}';
  return _ans(r, '일차함수 y = $fx의 그래프가 두 점 A${_pt(p1, q1)}, B${m1Eul(_pt(p2, q2))} 잇는 선분 AB와 만나도록 하는 상수 a의 값 중 가장 큰 값과 가장 작은 값의 합은?', sum,
      trig('이 직선은 항상 점 ${m1Eul(_pt(0, c))} 지나요. 점 A를 지날 때 기울기는 ${qs(s1)}, 점 B를 지날 때 ${yo(qs(s2))}. 그 사이에서만 선분과 만나므로 합은 ${yo(qs(sum))}.',
          'y절편이 고정된 직선은 그 점을 중심으로 돌아요. 선분의 양 끝을 지날 때가 기울기의 끝값이에요.', 'y절편이 고정되면 그 점을 지나는 직선만 생각하면 되고, 직선을 돌릴 때 선분과 처음과 마지막으로 만나는 순간이 양 끝을 지날 때예요.'));
}

ElemAdvancedItem _lv4Values(Random r) {
  final a = _nz(r, -4, 4), b = rnd(r, -6, 6);
  int f(int x) => a * x + b;
  final (x1, x2) = (rnd(r, -2, 1), rnd(r, 2, 4));
  final x3 = retry(() => rnd(r, -4, 7), (int v) => v != x1 && v != x2);
  return _ans(r, '일차함수 f(x) = ax + b에서 f(${mn(x1)}) = ${mn(f(x1))}, f($x2) = ${mn(f(x2))}일 때, f(${mn(x3)})의 값은?', qn(f(x3)),
      trig('a = (${mn(f(x2))} − ${pn(f(x1))}) ÷ ($x2 − ${pn(x1)}) = ${mn(a)}, b = ${yo(mn(b))}. 그래서 f(${mn(x3)}) = ${yo(mn(f(x3)))}.', '함숫값 두 개는 그래프 위의 두 점이에요.', 'f(p) = q는 그래프가 점 (p, q)를 지난다는 뜻이라 두 함숫값으로 두 점을 알고 기울기를 구할 수 있어요.'));
}

ElemAdvancedItem _lv4Chase(Random r) {
  return retry(() {
    final v1 = rnd(r, 4, 9) * 10, v2 = rnd(r, v1 ~/ 10 + 1, 15) * 10, t = rnd(r, 3, 20);
    if ((v1 * t) % (v2 - v1) != 0) return null;
    final x = v1 * t ~/ (v2 - v1);
    if (x > 60) return null;
    return m1Num('동생이 집에서 분속 $v1 m로 출발한 지 $t분 후에 형이 같은 길을 분속 $v2 m로 따라갔다. 형이 출발한 지 몇 분 후에 동생을 만나는가?', x,
        trig('형이 출발한 지 x분 후 형은 ${v2}x m, 동생은 $v1($t + x) m를 갔어요. 같다고 놓으면 ${v2 - v1}x = ${v1 * t}, x = ${yo(x)}.', '따라잡을 때는 두 사람이 간 거리가 같아요.', '따라잡는 순간 두 사람은 같은 곳에 있으니 출발점에서 간 거리가 같아요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem _lv4Hap(Random r) {
  final a = pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3, 4]), b = _nz(r, -8, 8);
  int f(int x) => a * x + b;
  final (x1, x2) = (rnd(r, -2, 0), rnd(r, 1, 3));
  final makers = <HapStmt Function(bool)>[
    (t) {
      final k = retry(() => rnd(r, -4, 6), (int v) => v != x1 && v != x2);
      return (text: 'f(${mn(k)}) = ${mn(t ? f(k) : f(k) + pick<int>(r, const [-2, -1, 1, 2]))}이다.', truth: t, why: 'f(x) = ${m2Raseo(lin(a, b))} f(${mn(k)}) = ${yo(mn(f(k)))}');
    },
    (t) {
      final m = _missQ(a, b), shown = t ? m : (m % 4) + 1;
      return (text: 'y = f(x)의 그래프는 ${m1Eul(_quads[shown - 1])} 지나지 않는다.', truth: t, why: '기울기 ${mn(a)}, y절편 ${m2Raseo(mn(b))} ${m1Eul(_quads[m - 1])} 지나지 않아요');
    },
    (t) {
      final k = rnd(r, 1, 5);
      return (text: 'f(${k + 1}) − f($k) = ${mn(t ? a : -a)}이다.', truth: t, why: 'x가 1 증가할 때 y는 기울기 ${mn(a)}만큼 변해요');
    },
    (t) {
      final xi = simp(-b, a);
      final shown = t ? xi : qadd(xi, qn(1));
      return (text: 'y = f(x)의 그래프의 x절편은 ${qs(shown)}이다.', truth: t, why: 'f(x) = 0에서 x = ${yo(qs(xi))}');
    },
  ];
  return m1Hap('f(${mn(x1)}) = ${mn(f(x1))}, f($x2) = ${mn(f(x2))}인 일차함수 f(x) = ax + b에 대하여', _uniq(r, makers), '먼저 두 함숫값으로 a, b를 구해 식을 완성해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  return retry(() {
    final v1 = rnd(r, 4, 9) * 10, v2 = rnd(r, v1 ~/ 10 + 1, 15) * 10, t = rnd(r, 3, 20);
    if ((v1 * t) % (v2 - v1) != 0 || (v1 * t) % v2 != 0) return null;
    final x = v1 * t ~/ (v2 - v1), bad = v1 * t ~/ v2;
    if (x > 60 || bad == x) return null;
    final good1 = '동생이 먼저 간 거리는 $v1 × $t = ${v1 * t} m이고 1분에 ${v2 - v1} m씩 줄어들므로 ${v1 * t} ÷ ${v2 - v1} = $x이다. 따라서 답은 $x이다.';
    final good2 = '${v2}x = $v1($t + x)를 풀면 x = $x이다. 따라서 답은 $x이다.';
    final badS = '동생이 먼저 간 ${v1 * t} m를 형의 분속 $v2 m로 나누어 ${v1 * t} ÷ $v2 = $bad이다. 따라서 답은 $bad이다.';
    final sound = rnd(r, 0, 2);
    return m1Compare('동생이 집에서 분속 $v1 m로 출발한 지 $t분 후에 형이 같은 길을 분속 $v2 m로 따라갔다. 형이 출발한 지 몇 분 후에 동생을 만나는가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$x',
        trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(x)}.' : '형이 가는 동안 동생도 계속 가요. 줄어드는 속도는 두 분속의 차예요. 바른 답은 ${yo(x)}.', '따라잡기는 「거리 차 ÷ 속력 차」예요.', '1분마다 두 사람 사이 거리가 (속력의 차)만큼 줄어드니 처음 거리 ÷ 속력의 차가 걸리는 시간이에요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem m2LinfnLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Segment(r),
      1 => _lv4Values(r),
      2 => _lv4Chase(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2LinfnLadder = ElemAdvancedLadder(
  unitId: 'm2-linfn',
  treeId: '중2-일차함수-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '두 점을 지나는 직선 · 좌표축과 삼각형 · 평행이동',
      summary: '두 점으로 일차함수 식을 구하고, 좌표축과 만드는 삼각형의 넓이를 구하고, 평행이동한 그래프를 다뤄요.',
      typeTitles: const ['두 점을 지나는 직선', '좌표축과 만드는 삼각형', '평행이동', '〈보기〉 그래프의 성질', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2LinfnLv2,
      guideSource: m2LinfnGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '한 직선 위의 세 점 · 부호와 그래프 · 생활 속 일차함수',
      summary: '세 점이 한 직선 위에 있을 조건을 쓰고, 계수의 부호로 그래프가 지나는 사분면을 정하고, 물통 · 양초 · 기온 문제를 풀어요.',
      typeTitles: const ['한 직선 위의 세 점', '부호와 사분면', '물통 · 양초 · 기온', '〈보기〉 평행과 일치', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2LinfnLv3,
      guideSource: m2LinfnGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '선분과 만나는 직선 · 함숫값 조건 · 따라잡기',
      summary: '고정된 점을 지나는 직선이 선분과 만나는 기울기 범위, 함숫값으로 식 구하기, 따라잡기 문제를 풀어요.',
      typeTitles: const ['선분과 만나는 직선', '함숫값 조건', '따라잡기', '〈보기〉 함숫값과 그래프', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2LinfnLv4,
      guideSource: m2LinfnGuideLv4,
    ),
  ],
);
