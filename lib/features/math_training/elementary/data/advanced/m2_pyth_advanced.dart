/// 중2 「피타고라스 정리」(대단원 `m2-pyth`, 저장 기준 `중2-피타고라스-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 직각삼각형의 넓이, 예각 · 둔각삼각형이 되는 조건, 세 변 위의 정사각형, 〈보기〉(삼각형의 모양), 풀이 비교(직각인 경우를 넣은 실수).
/// - Lv 3 심화: 직육면체의 겉면을 따라가는 최단 거리, 등변사다리꼴의 넓이, 빗변에 내린 수선, 〈보기〉(입체와 평면), 풀이 비교(직육면체의 대각선).
/// - Lv 4 최상위: 두 점 사이의 거리, 직사각형 접기, 히포크라테스의 초승달, 〈보기〉(거리 · 접기 · 초승달), 풀이 비교(가능한 값을 빠뜨린 경우).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_pyth_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _ans(Random r, String prompt, Q v, String exp) =>
    m1QAns(r, prompt, v, [qadd(v, qn(1)), qsub(v, (1, 2)), qmul(v, qn(2)), qadd(v, (1, 2)), qadd(v, qn(2))], exp);

const List<(int, int, int)> _triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (20, 21, 29), (9, 40, 41), (12, 35, 37)];

(int, int, int) _tri(Random r) {
  final t = pick(r, _triples), k = t.$3 > 20 ? 1 : rnd(r, 1, 3);
  return r.nextBool() ? (t.$1 * k, t.$2 * k, t.$3 * k) : (t.$2 * k, t.$1 * k, t.$3 * k);
}

String _kind(int a, int b, int c) {
  final s = [a, b, c]..sort();
  final d = s[2] * s[2] - s[0] * s[0] - s[1] * s[1];
  return d == 0 ? '직각삼각형' : (d > 0 ? '둔각삼각형' : '예각삼각형');
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Area(Random r) {
  final (a, b, c) = _tri(r);
  final v = simp(a * b, 2);
  return _ans(r, '빗변의 길이가 $c cm이고 다른 한 변의 길이가 $a cm인 직각삼각형의 넓이는 몇 cm²인가?', v,
      trig('나머지 한 변을 x cm라 하면 $a² + x² = ${m2Raseo('$c²')} x² = ${c * c - a * a}이고 x = ${yo(b)}. 넓이는 {1/2} × $a × $b = ${yo(qs(v))}.', '빗변² = (다른 두 변의 제곱의 합)으로 모르는 변을 먼저 구해요.', '한 변이 a + b인 정사각형 안에 직각삼각형 4개를 놓으면 가운데 정사각형의 넓이로 a² + b² = c²이 나와요.', '구한 세 변이 피타고라스 정리를 만족하는지 확인해요.'));
}

(int, int) _ab(Random r) => retry(() => (rnd(r, 2, 12), rnd(r, 2, 12)), ((int, int) v) => v.$1 <= v.$2);

int _count(int a, int b, bool obtuse) {
  var n = 0;
  for (var x = b + 1; x < a + b; x++) {
    final d = x * x - a * a - b * b;
    if (obtuse ? d > 0 : d < 0) n++;
  }
  return n;
}

ElemAdvancedItem _lv2Cond(Random r) {
  final (a, b) = _ab(r);
  final obtuse = r.nextBool();
  final n = _count(a, b, obtuse);
  return m1Num('세 변의 길이가 $a cm, $b cm, x cm인 삼각형에서 x가 다른 두 변의 길이보다 각각 클 때, 이 삼각형이 ${obtuse ? '둔각삼각형' : '예각삼각형'}이 되도록 하는 자연수 x의 개수는?', n,
      trig('x가 다른 두 변보다 길어서 x > $b이고, 삼각형이 되려면 x < $a + $b = ${a + b}이어야 해요. ${obtuse ? '둔각삼각형은 x² > $a² + $b² = ${a * a + b * b}' : '예각삼각형은 x² < $a² + $b² = ${a * a + b * b}'}라서 조건에 맞는 자연수는 $n개예요.',
          '가장 긴 변 c에 대하여 c² < a² + b²이면 예각, c² > a² + b²이면 둔각삼각형이에요. 삼각형이 될 조건도 함께 봐요.', '두 변을 고정하고 끼인각을 키우면 마주 보는 변이 길어져요. 그래서 c²이 직각일 때의 값 a² + b²보다 크면 둔각, 작으면 예각이에요.'));
}

ElemAdvancedItem _lv2Sq(Random r) {
  final (a, b, c) = _tri(r);
  if (r.nextBool()) {
    return m1Num('∠A = 90°인 직각삼각형 ABC에서 변 AB, BC를 각각 한 변으로 하는 정사각형의 넓이가 ${a * a} cm², ${c * c} cm²일 때, 변 CA를 한 변으로 하는 정사각형의 넓이는 몇 cm²인가?', b * b,
        trig('빗변은 BC라서 BC² = AB² + CA²이에요. CA² = ${c * c} − ${a * a} = ${yo(b * b)}.', '세 변 위의 정사각형에서 빗변 위의 정사각형 넓이 = 나머지 둘의 합이에요.', '정사각형의 넓이는 한 변의 제곱이라 피타고라스 정리를 넓이로 읽으면 빗변 위 정사각형이 나머지 둘의 합이에요.'));
  }
  return m1Num('∠A = 90°인 직각삼각형 ABC에서 변 AB, BC를 각각 한 변으로 하는 정사각형의 넓이가 ${a * a} cm², ${c * c} cm²일 때, 변 CA의 길이는 몇 cm인가?', b,
      trig('CA² = BC² − AB² = ${c * c} − ${a * a} = ${b * b}이고 CA = $b cm예요.', '정사각형의 넓이는 변의 길이의 제곱이에요.', '한 변이 a인 정사각형의 넓이는 a²이라서 넓이를 알면 변의 제곱을 바로 쓸 수 있어요.'));
}

(int, int, int) _sidesOf(Random r, String kind) => retry(() {
      final s = [rnd(r, 2, 15), rnd(r, 2, 15), rnd(r, 2, 15)]..sort();
      return (s[0], s[1], s[2]);
    }, ((int, int, int) v) => v.$3 < v.$1 + v.$2 && _kind(v.$1, v.$2, v.$3) == kind);

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt mk(String kind, bool t) {
    final real = t ? kind : pick(r, [for (final k in const ['예각삼각형', '직각삼각형', '둔각삼각형']) if (k != kind) k]);
    final (a, b, c) = real == '직각삼각형' ? (() {
        final x = _tri(r);
        return x.$1 < x.$2 ? x : (x.$2, x.$1, x.$3);
      })() : _sidesOf(r, real);
    return (text: '세 변의 길이가 $a cm, $b cm, $c cm인 삼각형은 $kind이다.', truth: t, why: '$c² ${c * c == a * a + b * b ? '=' : (c * c > a * a + b * b ? '>' : '<')} ${m2Raseo('$a² + $b²')} ${yo(real)}');
  }

  return m1Hap('다음에 대하여', _uniq(r, [(t) => mk('예각삼각형', t), (t) => mk('직각삼각형', t), (t) => mk('둔각삼각형', t)]),
      '가장 긴 변의 제곱과 나머지 두 변의 제곱의 합을 비교해요.');
}

String _xs(int lo, int hi) => lo == hi ? 'x = $lo' : (hi == lo + 1 ? 'x = $lo, $hi' : 'x = $lo, …, $hi');

const List<(int, int)> _legs = [(3, 4), (6, 8), (5, 12), (9, 12), (8, 15), (12, 16), (4, 3), (8, 6), (12, 5), (12, 9)];

ElemAdvancedItem _lv2Compare(Random r) {
  final (a0, b0) = pick(r, _legs);
  final a = min(a0, b0), b = max(a0, b0);
  final good = _count(a, b, true), right = (sqrt(a * a + b * b)).round();
  final bad = good + 1;
  final good1 = '$b < x < ${a + b}이고 x² > ${a * a + b * b}이므로 ${_xs(right + 1, a + b - 1)}이고 개수는 $good이다. 따라서 답은 $good이다.';
  final good2 = 'x = $right이면 직각삼각형이므로 빼고, x는 ${right + 1}부터 ${a + b - 1}까지라서 $good개다. 따라서 답은 $good이다.';
  final badS = 'x² ≥ ${a * a + b * b}이고 x < ${a + b}이므로 ${_xs(right, a + b - 1)}이고 개수는 $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('세 변의 길이가 $a cm, $b cm, x cm인 삼각형에서 x가 다른 두 변의 길이보다 각각 클 때, 이 삼각형이 둔각삼각형이 되도록 하는 자연수 x의 개수는?', sound == 1 ? badS : good1, sound != 1,
      sound == 2 ? badS : good2, sound != 2, '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : 'x = ${m1I(right)} 되면 x² = ${m2Raseo('$a² + $b²')} 직각삼각형이에요. 둔각삼각형은 등호가 없어서 바른 답은 ${yo(good)}.',
          '예각 · 직각 · 둔각의 경계(등호)를 꼭 따로 확인해요.', 'c² = a² + b²이면 정확히 직각이라 예각에도 둔각에도 들어가지 않아요.'));
}

ElemAdvancedItem m2PythLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Area(r),
      1 => _lv2Cond(r),
      2 => _lv2Sq(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Path(Random r) {
  final (a, b, c) = retry(() => (rnd(r, 1, 12), rnd(r, 1, 12), rnd(r, 1, 12)), ((int, int, int) v) => {v.$1, v.$2, v.$3}.length == 3);
  final s = [a, b, c]..sort();
  final v = (s[0] + s[1]) * (s[0] + s[1]) + s[2] * s[2];
  return m1Num('가로, 세로, 높이가 각각 $a cm, $b cm, $c cm인 직육면체의 한 꼭짓점에서 겉면을 따라 가장 먼 꼭짓점까지 가는 최단 거리를 l cm라 할 때, l²의 값은?', v,
      trig('두 면을 펼쳐 한 평면에 놓으면 최단 거리는 직각삼각형의 빗변이에요. 펼치는 방법은 세 가지이고 (${s[0]} + ${s[1]})² + ${s[2]}² = ${m2Raseo(v)} 가장 짧아요.',
          '가장 긴 모서리를 한 변으로 두고 나머지 두 모서리의 합을 다른 변으로 펼칠 때가 최단이에요.', '겉면의 최단 경로는 전개도에서 선분이 되고, 펼치는 방법에 따라 직각삼각형의 두 변이 달라져서 모두 비교해야 해요.'));
}

ElemAdvancedItem _lv3Trap(Random r) {
  final (p, h, s) = _tri(r);
  final d = rnd(r, 2, 12), e = d + 2 * p;
  final v = simp((d + e) * h, 2);
  return _ans(r, 'AD ∥ BC인 등변사다리꼴 ABCD에서 AD = $d cm, BC = $e cm, AB = DC = $s cm일 때, 사다리꼴 ABCD의 넓이는 몇 cm²인가?', v,
      trig('A, D에서 BC에 수선을 내리면 양쪽에 밑변이 ($e − $d) ÷ 2 = $p인 직각삼각형이 생겨요. 높이를 h라 하면 h² = $s² − $p² = ${h * h}, h = ${yo(h)}. 넓이는 ($d + $e) × $h ÷ 2 = ${yo(qs(v))}.',
          '등변사다리꼴은 양 끝에 같은 직각삼각형 두 개를 만들어 높이를 구해요.', '등변사다리꼴은 좌우가 대칭이라 수선을 내리면 양쪽 직각삼각형이 합동이고, 밑변은 (아랫변 − 윗변) ÷ 2예요.'));
}

ElemAdvancedItem _lv3Alt(Random r) {
  final (a, b, c) = _tri(r);
  final v = simp(a * b, c);
  return _ans(r, '∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, CA = $b cm일 때, 점 C에서 빗변 AB에 내린 수선의 길이는 몇 cm인가?', v,
      trig('AB² = $a² + $b² = ${c * c}라서 AB = ${yo(c)}. 넓이를 두 가지로 쓰면 $a × $b = $c × h라서 h = ${yo(qs(v))}.', '직각삼각형의 넓이 = {1/2} × (두 다리) = {1/2} × (빗변) × (높이)예요.', '같은 직각삼각형의 넓이를 두 가지로 쓰면 같아야 해서, 빗변에 대한 높이를 구할 수 있어요.'));
}


/// M2-PYTH-L3-NESTED-RIGHT-01: shared right angle, not a shared hypotenuse.
ElemAdvancedItem _lv3NestedRight(Random r) {
  const cases = [(12, 5, 13, 9, 15), (12, 9, 15, 16, 20),
    (15, 8, 17, 20, 25), (24, 7, 25, 10, 26), (40, 9, 41, 30, 50)];
  final (base, inner, slope, outer, answer) = pick(r, cases);
  final scale = rnd(r, 1, 4);
  final ab = base * scale, ac = inner * scale, bc = slope * scale;
  final ad = outer * scale, cd = ad - ac, bd = answer * scale;
  return m1Item(ElemProblem(
    prompt: '공원 안내도에서 지점 C는 선분 AD 위에 있고 ∠BAD = 90°예요. AB = $ab m, BC = $bc m, CD = $cd m일 때, 두 지점 B와 D 사이의 직선 거리는 몇 m인가요?',
    answer: '$bd',
    explanation: trig(
      '작은 △ABC에서 AC² = $bc² − $ab² = ${ac * ac}이므로 AC = $ac m예요. AD = AC + CD = $ac + $cd = $ad m예요. 이제 큰 △ABD에서 BD² = $ab² + $ad² = ${bd * bd}이므로 BD = $bd m예요.',
      '같은 직각을 쓰더라도 빗변은 달라요. 작은 삼각형에서 뺄셈, 이어진 변은 덧셈, 큰 삼각형에서 제곱의 합 순서예요.',
      '직각이 공통인 두 삼각형이 겹쳐 있어요. 작은 삼각형에서 구한 AC를 CD와 이어야 큰 삼각형의 직각변 AD가 돼요.',
    ),
    figure: geoFig(
      {'A': (0, 0), 'B': (0, ab.toDouble()), 'C': (ac.toDouble(), 0),
        'D': (ad.toDouble(), 0)},
      poly: 'ABD',
      seg: const ['BC'],
      right: const ['BAD'],
    ),
  ));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 1, 9), v = a * a + b * b + c * c;
      final shown = t ? v : (a + b + c) * (a + b + c) == v ? v + 1 : (a + b + c) * (a + b + c);
      return (text: '가로, 세로, 높이가 각각 $a cm, $b cm, $c cm인 직육면체의 대각선의 길이를 l cm라 하면 l² = $shown이다.', truth: t, why: 'l² = $a² + $b² + $c² = ${yo(v)}');
    },
    (t) {
      final (a, b, c) = _tri(r);
      final v = simp(a * b, c), w = simp(a * b, 2 * c);
      final shown = t ? v : w;
      return (text: '∠C = 90°이고 BC = $a cm, CA = $b cm인 직각삼각형 ABC에서 C에서 빗변에 내린 수선의 길이는 ${qs(shown)} cm이다.', truth: t, why: '$a × $b ÷ $c = ${qs(v)} cm예요');
    },
    (t) {
      final (a, b, c) = _tri(r);
      final shown = t ? c : c + pick<int>(r, const [1, 2, -1]);
      return (text: '직각을 낀 두 변의 길이가 $a cm, $b cm인 직각삼각형의 빗변의 길이는 $shown cm이다.', truth: t, why: '$a² + $b² = ${c * c} = ${m2Raseo('$c²')} 빗변은 $c cm예요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '입체의 대각선은 피타고라스 정리를 두 번, 수선은 넓이를 두 번 쓰면 돼요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 1, 9);
  final good = a * a + b * b + c * c, bad = a * a + b * b;
  final good1 = '밑면의 대각선의 길이의 제곱은 ${a * a + b * b}이고 높이와 직각삼각형을 이루므로 l² = ${a * a + b * b} + ${c * c} = $good이다. 따라서 답은 $good이다.';
  final good2 = '직육면체의 대각선의 길이는 l² = $a² + $b² + $c²이므로 $good이다. 따라서 답은 $good이다.';
  final badS = '대각선은 밑면의 대각선과 같으므로 l² = $a² + $b² = $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('가로, 세로, 높이가 각각 $a cm, $b cm, $c cm인 직육면체의 대각선의 길이를 l cm라 할 때, l²의 값은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$good',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(good)}.' : '밑면의 대각선과 높이가 다시 직각삼각형을 만들어요. 높이까지 더하면 바른 답은 ${yo(good)}.', '직육면체의 대각선² = 가로² + 세로² + 높이²이에요.', '밑면의 대각선을 먼저 구하고 그 대각선과 높이로 또 직각삼각형을 만들면 피타고라스 정리를 두 번 쓰게 돼요.'));
}

ElemAdvancedItem m2PythLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Path(r),
      1 => _lv3Trap(r),
      2 => r.nextInt(3) == 0 ? _lv3NestedRight(r) : _lv3Alt(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// A(x1, y1), B(a, y2), 거리 c: (a − x1)² = c² − (y2 − y1)².
(int, int, int, int, int) _dist(Random r) {
  final (p, q, c) = _tri(r);
  final x1 = rnd(r, -6, 6), y1 = rnd(r, -6, 6), y2 = y1 + (r.nextBool() ? q : -q);
  return (x1, y1, y2, c, p);
}

String _pt(int x, int y) => '(${mn(x)}, ${mn(y)})';

ElemAdvancedItem _lv4Dist(Random r) {
  final (x1, y1, y2, c, p) = _dist(r);
  final v = 2 * x1;
  return _ans(r, '좌표평면 위의 두 점 A${_pt(x1, y1)}, B(a, ${mn(y2)}) 사이의 거리가 ${m2Myeon(c)}, 가능한 모든 a의 값의 합은?', qn(v),
      trig('(a − ${pn(x1)})² + (${mn(y2)} − ${pn(y1)})² = ${m2Raseo('$c²')} (a − ${pn(x1)})² = ${yo(p * p)}. a − ${pn(x1)} = $p 또는 −${m2Raseo(p)} a = ${mn(x1 + p)} 또는 a = ${mn(x1 - p)}이고 합은 ${yo(mn(v))}.',
          '제곱해서 같은 수가 되는 값은 양수, 음수 두 개예요.', '어떤 수를 제곱해서 k가 되는 수는 양수와 음수 두 개라서 좌표가 두 가지 나올 수 있어요.'));
}

ElemAdvancedItem _lv4Fold(Random r) {
  final a = rnd(r, 2, 12), b = rnd(r, a + 1, 20);
  final v = simp(b * b - a * a, 2 * b);
  return _ans(r, 'AB = $a cm, BC = $b cm인 직사각형 ABCD를 대각선 BD를 접는 선으로 하여 접었을 때 점 C가 옮겨진 점을 E, BE와 AD의 교점을 F라 하자. AF의 길이는 몇 cm인가?', v,
      trig('접은 각과 엇각 때문에 △FBD는 FB = FD인 이등변삼각형이에요. FD = x라 하면 AF = $b − x이고 △ABF에서 ($b − x)² + $a² = x²을 풀면 x = ${yo(qs(simp(a * a + b * b, 2 * b)))}. AF = $b − x = ${yo(qs(v))}.',
          '접으면 생기는 이등변삼각형에서 모르는 길이를 x로 두고 피타고라스 정리를 세워요.', '접은 각은 원래 각과 같고 평행선의 엇각도 같아서 두 각이 같은 이등변삼각형이 생겨요. 같은 두 변을 x로 두면 직각삼각형에 피타고라스 정리를 쓸 수 있어요.'));
}

ElemAdvancedItem _lv4Luna(Random r) {
  final (b, c, _) = _tri(r);
  final v = simp(b * c, 2);
  return _ans(r, '∠A = 90°이고 AB = $c cm, AC = $b cm인 직각삼각형 ABC의 세 변을 각각 지름으로 하는 반원을 삼각형의 바깥쪽(빗변은 꼭짓점 A 쪽)으로 그렸을 때, 빗변 위의 반원 밖에 생기는 두 초승달 모양의 넓이의 합은 몇 cm²인가?', v,
      trig('두 작은 반원의 넓이의 합은 빗변 위의 반원의 넓이와 같아요(AB² + AC² = BC²). 그래서 두 초승달의 넓이의 합은 △ABC의 넓이와 같고 {1/2} × $c × $b = ${yo(qs(v))}.',
          '히포크라테스의 초승달: 두 초승달의 넓이의 합 = 직각삼각형의 넓이예요.', '반원의 넓이는 지름의 제곱에 비례해서 두 작은 반원의 합이 큰 반원과 같고, 겹치는 부분을 빼면 초승달의 합이 삼각형 넓이로 남아요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final (x1, y1, y2, c, p) = _dist(r);
      final shown = t ? 2 * x1 : (x1 + p == 2 * x1 ? x1 - p : x1 + p);
      return (text: '두 점 A${_pt(x1, y1)}, B(a, ${mn(y2)}) 사이의 거리가 $c일 때, 가능한 모든 a의 값의 합은 ${mn(shown)}이다.', truth: t, why: 'a = ${mn(x1 + p)} 또는 a = ${m2Raseo(mn(x1 - p))} 합은 ${yo(mn(2 * x1))}');
    },
    (t) {
      final a = rnd(r, 2, 12), b = rnd(r, a + 1, 20), v = simp(b * b - a * a, 2 * b), w = simp(a * a + b * b, 2 * b);
      final shown = t ? v : w;
      return (text: 'AB = $a cm, BC = $b cm인 직사각형 ABCD를 대각선 BD로 접어 C가 옮겨진 점을 E, BE와 AD의 교점을 F라 하면 AF = ${qs(shown)} cm이다.', truth: t, why: 'FD = ${qs(w)} cm라서 AF = ${qs(v)} cm예요');
    },
    (t) {
      final ok = '직각삼각형의 세 변을 지름으로 하는 반원에서 두 초승달 모양의 넓이의 합은 직각삼각형의 넓이와 같다.';
      final no = '직각삼각형의 세 변을 지름으로 하는 반원에서 두 초승달 모양의 넓이의 합은 빗변 위의 반원의 넓이와 같다.';
      return (text: t ? ok : no, truth: t, why: '두 작은 반원의 합이 큰 반원과 같아서 초승달의 합은 삼각형의 넓이예요');
    },
  ];
  return m1Hap('다음에 대하여', _uniq(r, makers), '거리는 두 값, 접기는 이등변삼각형, 초승달은 넓이의 맞바꾸기예요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (x1, y1, y2, c, p) = retry(() => _dist(r), ((int, int, int, int, int) v) => v.$5 != v.$1);
  final good = 2 * x1, bad = x1 + p;
  final good1 = '(a − ${pn(x1)})² = $c² − ${p == 0 ? 0 : (y2 - y1) * (y2 - y1)} = ${p * p}이므로 a = ${mn(x1 + p)} 또는 a = ${mn(x1 - p)}이고 합은 ${mn(good)}이다. 따라서 답은 ${mn(good)}이다.';
  final good2 = '두 값은 x = ${mn(x1)}에 대하여 대칭이므로 합은 2 × ${pn(x1)} = ${mn(good)}이다. 따라서 답은 ${mn(good)}이다.';
  final badS = 'a − ${pn(x1)} = $p이므로 a = ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('좌표평면 위의 두 점 A${_pt(x1, y1)}, B(a, ${mn(y2)}) 사이의 거리가 ${m2Myeon(c)}, 가능한 모든 a의 값의 합은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2,
      mn(good),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(mn(good))}.' : '(a − ${pn(x1)})² = ${yo(p * p)}. 음수 쪽 값 a = ${mn(x1 - p)}도 있어서 바른 답은 ${yo(mn(good))}.', '제곱근을 생각할 때 ±를 모두 챙겨요.', '제곱해서 같은 값이 되는 수는 부호가 다른 두 개라서 하나만 쓰면 답을 빠뜨려요.'));
}

ElemAdvancedItem m2PythLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Dist(r),
      1 => _lv4Fold(r),
      2 => _lv4Luna(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2PythLadder = ElemAdvancedLadder(
  unitId: 'm2-pyth',
  treeId: '중2-피타고라스-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '피타고라스 정리 · 삼각형의 모양 · 세 변 위의 정사각형',
      summary: '모르는 변을 구해 넓이를 내고, 세 변의 길이로 예각 · 직각 · 둔각삼각형을 가르며, 세 변 위의 정사각형의 넓이 관계를 써요.',
      typeTitles: const ['직각삼각형의 넓이', '예각 · 둔각삼각형이 되는 조건', '세 변 위의 정사각형', '〈보기〉 삼각형의 모양', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2PythLv2,
      guideSource: m2PythGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '최단 거리 · 등변사다리꼴 · 겹친 직각삼각형',
      summary: '직육면체의 겉면을 펼쳐 최단 거리를 구하고, 등변사다리꼴의 높이와 빗변에 내린 수선의 길이를 구해요. 직각이 겹친 두 삼각형도 안쪽부터 풀어요.',
      typeTitles: const ['겉면을 따라가는 최단 거리', '등변사다리꼴의 넓이', '빗변의 수선과 겹친 직각삼각형', '〈보기〉 입체와 평면', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2PythLv3,
      guideSource: m2PythGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '두 점 사이의 거리 · 접기 · 히포크라테스의 초승달',
      summary: '좌표평면의 거리 조건에서 가능한 값을 모두 찾고, 직사각형 접기와 초승달 넓이에 피타고라스 정리를 써요.',
      typeTitles: const ['두 점 사이의 거리', '직사각형 접기', '히포크라테스의 초승달', '〈보기〉 거리 · 접기 · 초승달', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2PythLv4,
      guideSource: m2PythGuideLv4,
    ),
  ],
);
