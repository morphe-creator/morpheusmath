/// 중3 「원의 성질」(대단원 `m3-circle`, 저장 기준 `중3-원의성질-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 중심에서 현까지의 거리와 현의 길이, 접선의 길이, 원주각과 중심각, 〈보기〉(현 · 접선 · 지름의 원주각), 풀이 비교(작은 호 위의 원주각).
/// - Lv 3 심화: 원에 내접하는 사각형, 접선과 현이 이루는 각, 두 접선과 원주각, 〈보기〉(내접사각형 · 접선과 현 · 두 접선), 풀이 비교(두 접선이 만드는 각).
/// - Lv 4 최상위: 현과 높이로 반지름, 두 원의 공통현, 호의 길이의 비와 원주각, 〈보기〉(반지름 · 공통현 · 호의 비), 풀이 비교(중심에서 현까지의 거리).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_circle_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 2√(n)을 Sd로.
Sd _twoRoot(int n) => Sd(qn(0), qn(2), n);

Sd _root(int n) => Sd(qn(0), qn(1), n);

/// 공통현을 만드는 (반현 c, 중심에서의 거리, 반지름) 묶음.
const _legs = {
  8: [(6, 10), (15, 17)],
  12: [(5, 13), (9, 15), (16, 20)],
  15: [(8, 17), (20, 25), (36, 39)],
  20: [(15, 25), (21, 29), (48, 52)],
  24: [(7, 25), (10, 26), (18, 30), (32, 40)],
};

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Chord(Random r) {
  final (rr, d) = retry(() => (rnd(r, 3, 12), rnd(r, 1, 11)), ((int, int) v) => v.$2 < v.$1);
  final v = _twoRoot(rr * rr - d * d);
  return m3Ans(r, '반지름의 길이가 $rr인 원 O의 중심에서 현 AB까지의 거리가 $d일 때, 현 AB의 길이는?', v, [_root(rr * rr - d * d), _twoRoot(rr * rr + d * d), Sd.i(2 * (rr - d))],
      trig('중심에서 현에 내린 수선은 현을 이등분해요. 현의 절반은 √{${rr * rr} − ${d * d}} = ${m3Raseo(m3Sd(_root(rr * rr - d * d)))} AB = ${m3Yo(m3Sd(v))}.', '중심에서 현에 수선을 그으면 반지름을 빗변으로 하는 직각삼각형이 생겨요.', '중심과 현의 양 끝을 이으면 반지름 두 개로 이등변삼각형이 되고, 꼭짓점에서 내린 수선이 밑변인 현을 이등분해요.'));
}

ElemAdvancedItem _lv2Tangent(Random r) {
  final (rr, p) = retry(() => (rnd(r, 2, 10), rnd(r, 3, 16)), ((int, int) v) => v.$2 > v.$1);
  final v = _root(p * p - rr * rr);
  return m3Ans(r, '원 O 밖의 점 P에서 원 O에 그은 접선의 접점을 T라 하자. 원 O의 반지름의 길이가 $rr, PO = $p일 때, PT의 길이는?', v, [_root(p * p + rr * rr), Sd.i(p - rr), _twoRoot(p * p - rr * rr)],
      trig('접선은 접점을 지나는 반지름과 수직이라서 △OTP는 ∠OTP = 90°인 직각삼각형이에요. PT = √{${p * p} − ${rr * rr}} = ${m3Yo(m3Sd(v))}.', '접선 ⊥ 반지름을 이용해 피타고라스 정리를 써요.', '중심에서 접선까지 가장 짧은 선분이 접점까지의 반지름이라 둘은 수직이고, 그래서 PO를 빗변으로 하는 직각삼각형이 생겨요.'));
}

ElemAdvancedItem _lv2Inscribed(Random r) {
  final a = rnd(r, 10, 80), v = 90 - a;
  return m1Num('원 O에 내접하는 △ABC에서 점 A가 호 BC 중 큰 호 위에 있고 ∠OBC = $a°일 때, ∠BAC의 크기는 몇 도인가?', v,
      trig('OB = OC라서 ∠OCB = $a°, ∠BOC = 180° − ${2 * a}° = ${180 - 2 * a}°예요. 원주각은 중심각의 절반이라서 ∠BAC = $v°예요.', '반지름으로 이등변삼각형을 만들고, 원주각 = 중심각의 절반을 써요.', '중심과 원 위의 점을 이은 선분은 모두 반지름이라 이등변삼각형이 생기고, 그 외각으로 원주각이 중심각의 절반임을 보일 수 있어요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt chord(bool t) {
    final (d, h, rr) = pick(r, const [(3, 4, 5), (6, 8, 10), (5, 12, 13), (8, 6, 10), (4, 3, 5), (9, 12, 15)]);
    return (text: '반지름의 길이가 $rr인 원의 중심에서 거리가 $d인 현의 길이는 ${t ? 2 * h : h}이다.', truth: t, why: '현의 절반이 √{${rr * rr} − ${d * d}} = ${m3Raseo(h)} 현은 ${m3Yo(2 * h)}');
  }

  HapStmt tan2(bool t) {
    final x = retry(() => rnd(r, 3, 17) * 10, (int v) => v != 90);
    final shown = t ? 180 - x : x;
    return (text: '원 밖의 점 P에서 원 O에 그은 두 접선의 접점이 A, B이고 ∠APB = ${m3Myeon('$x°')} ∠AOB = $shown°이다.', truth: t, why: '사각형 APBO에서 ∠OAP = ∠OBP = 90°라서 ∠AOB = ${180 - x}°예요');
  }

  HapStmt diam(bool t) => (text: '지름에 대한 원주각의 크기는 ${t ? 90 : 180}°이다.', truth: t, why: '중심각이 180°라서 원주각은 90°예요');

  return m1Hap('원에 대하여', m3Uniq(r, [chord, tan2, diam]), '현은 수선, 접선은 반지름과 수직, 원주각은 중심각의 절반이에요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final th = rnd(r, 2, 8) * 20, v = 180 - th ~/ 2, bad = th ~/ 2;
  return m3Compare(
      r,
      '원 O에서 ∠AOB = $th°이고 점 P가 호 AB 중 작은 호 위에 있을 때, ∠APB의 크기는 몇 도인가?',
      '점 P가 있는 쪽의 반대편 호 AB에 대한 중심각은 360° − $th° = ${360 - th}°이고 ∠APB는 그 절반이므로 $v°이다. 따라서 답은 $v이다.',
      '큰 호 위에 점 Q를 잡으면 ∠AQB = $bad°이고 사각형 AQBP는 원에 내접하므로 ∠APB = 180° − $bad° = $v°이다. 따라서 답은 $v이다.',
      '원주각은 중심각의 절반이므로 ∠APB = $th° ÷ 2 = $bad°이다. 따라서 답은 $bad이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 $v°예요.' : '점 P가 작은 호 위에 있으면 ∠APB는 큰 호에 대한 원주각이에요. 바른 답은 $v°예요.', '원주각은 그 각이 「마주 보는」 호에 대한 중심각의 절반이에요.', '원주각이 마주 보는 호가 작은 호인지 큰 호인지에 따라 중심각이 달라서 먼저 확인해야 해요.'));
}

ElemAdvancedItem m3CircleLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Chord(r),
      1 => _lv2Tangent(r),
      2 => _lv2Inscribed(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Cyclic(Random r) {
  final (a, b) = retry(() => (rnd(r, 15, 80), rnd(r, 15, 80)), ((int, int) v) => v.$1 + v.$2 < 170 && v.$1 != v.$2);
  final v = a + b;
  return m1Num('원에 내접하는 사각형 ABCD에서 ∠ABD = $a°, ∠ADB = $b°일 때, ∠BCD의 크기는 몇 도인가?', v,
      trig('△ABD에서 ∠BAD = 180° − $a° − $b° = ${180 - a - b}°예요. 원에 내접하는 사각형의 마주 보는 두 각의 합은 180°라서 ∠BCD = $v°예요.', '원에 내접하는 사각형은 대각의 합이 180°예요.', '마주 보는 두 원주각이 바라보는 두 호를 합치면 원 전체라서 중심각의 합 360°의 절반인 180°예요.'));
}

ElemAdvancedItem _lv3TanChord(Random r) {
  final (a, b) = retry(() => (rnd(r, 20, 90), rnd(r, 20, 90)), ((int, int) v) => v.$1 > v.$2 && v.$1 + v.$2 < 170);
  final v = a - b;
  return m1Num('원 O에 내접하는 △ABC의 꼭짓점 A에서 그은 접선 위에 B 쪽으로 점 P, C 쪽으로 점 Q를 잡았더니 ∠PAB = $a°, ∠QAC = $b°였다. ∠ACB − ∠ABC의 크기는 몇 도인가?', v,
      trig('접선과 현이 이루는 각은 그 안의 호에 대한 원주각과 같아요. ∠ACB = ∠PAB = $a°, ∠ABC = ∠QAC = $b°라서 차는 $v°예요.', '접선과 현이 이루는 각 = 그 각 안에 있는 호에 대한 원주각이에요.', '접점을 지나는 지름을 그으면 접선과 지름이 수직이라, 남는 각과 같은 호에 대한 원주각이 같아져요.'));
}

ElemAdvancedItem _lv3TwoTan(Random r) {
  final x = rnd(r, 2, 16) * 10, v = (180 - x) ~/ 2;
  return m1Num('원 밖의 점 P에서 원 O에 그은 두 접선의 접점을 A, B라 하고, 호 AB 중 큰 호 위에 점 C를 잡았다. ∠APB = $x°일 때, ∠ACB의 크기는 몇 도인가?', v,
      trig('∠OAP = ∠OBP = 90°라서 ∠AOB = 180° − $x° = ${180 - x}°예요. ∠ACB는 그 절반인 $v°예요.', '접점과 중심을 이으면 직각 두 개가 생기는 사각형이 보여요.', '접점에서 반지름과 접선이 수직이라 사각형에 직각이 두 개 생기고, 네 각의 합 360°에서 빼면 나머지 두 각의 합이 180°예요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt cyc(bool t) {
    final a = retry(() => rnd(r, 40, 140), (int v) => v != 90);
    return (text: '원에 내접하는 사각형 ABCD에서 ∠A = $a°일 때 ∠C = ${t ? 180 - a : a}°이다.', truth: t, why: '대각의 합이 180°라서 ∠C = ${180 - a}°예요');
  }

  HapStmt tc(bool t) {
    final a = rnd(r, 20, 80);
    return (text: '원 위의 점 A에서의 접선과 현 AB가 이루는 각의 크기가 $a°이면 그 각 안에 있는 호 AB에 대한 중심각의 크기는 ${t ? 2 * a : a}°이다.'.replaceFirst('$a°이면', '$a°일 때'), truth: t, why: '원주각이 $a°라서 중심각은 ${2 * a}°예요');
  }

  HapStmt tt(bool t) {
    final x = rnd(r, 2, 16) * 10;
    return (text: '원 밖의 점 P에서 그은 두 접선의 접점이 A, B이고 ∠APB = $x°일 때, △PAB에서 ∠PAB = ${t ? (180 - x) ~/ 2 : 180 - x}°이다.', truth: t, why: 'PA = PB라서 ∠PAB = (180° − $x°) ÷ 2 = ${(180 - x) ~/ 2}°예요');
  }

  return m1Hap('원에 대하여', m3Uniq(r, [cyc, tc, tt]), '내접사각형의 대각, 접선과 현이 이루는 각, 접선의 길이가 같음을 떠올려요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final x = rnd(r, 2, 16) * 10, v = (180 - x) ~/ 2, bad = 180 - x;
  return m3Compare(
      r,
      '원 밖의 점 P에서 원 O에 그은 두 접선의 접점을 A, B라 하고 호 AB 중 큰 호 위에 점 C를 잡았다. ∠APB = $x°일 때, ∠ACB의 크기는 몇 도인가?',
      '∠AOB = 180° − $x° = $bad°이고 ∠ACB는 그 절반이므로 $v°이다. 따라서 답은 $v이다.',
      'PA = PB이므로 ∠PAB = (180° − $x°) ÷ 2 = $v°이고 접선과 현이 이루는 각이므로 ∠ACB = $v°이다. 따라서 답은 $v이다.',
      '∠AOB = 180° − $x° = $bad°이고 ∠ACB는 ∠AOB와 같으므로 $bad°이다. 따라서 답은 $bad이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 $v°예요.' : '∠ACB는 원주각이라서 중심각 ∠AOB의 절반이에요. 바른 답은 $v°예요.', '같은 호에 대한 원주각은 중심각의 절반이에요.', '같은 호를 바라보는 원주각은 모두 중심각의 절반이라 크기가 같아요.'));
}

ElemAdvancedItem m3CircleLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Cyclic(r),
      1 => _lv3TanChord(r),
      2 => _lv3TwoTan(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Radius(Random r) {
  final a = rnd(r, 2, 12), h = retry(() => rnd(r, 1, 8), (int v) => v < a * 2);
  final v = Sd(qn(a * a + h * h, 2 * h));
  return m3Ans(r, '원의 일부분인 활 모양에서 현 AB의 길이가 ${2 * a}이고, AB의 중점 M에서 호까지의 높이가 $h일 때, 이 원의 반지름의 길이는?', v, [Sd(qn(a * a + h * h, h)), Sd(qn(a * a - h * h, 2 * h)).value > 0 ? Sd(qn(a * a - h * h, 2 * h)) : Sd.i(a + h), Sd.i(a)].where((w) => !w.eq(v)).toList(),
      trig('반지름을 R라 하면 중심에서 현까지의 거리는 R − ${m3Yo(h)}. R² = $a² + (R − $h)²에서 ${2 * h}R = ${m3Raseo(a * a + h * h)} R = ${m3Yo(m3Sd(v))}.'.replaceFirst('${2 * h}R', h == 0 ? 'R' : '${2 * h}R'), '중심을 지나 현에 수직인 직선 위에 반지름을 R로 놓고 직각삼각형을 만들어요.', '현의 수직이등분선은 원의 중심을 지나니 그 위에 중심을 두고 반지름 R, 현의 절반, (R − 높이)로 직각삼각형을 만들 수 있어요.'));
}

ElemAdvancedItem _lv4Common(Random r) {
  final c = pick(r, _legs.keys.toList()), ls = _legs[c]!;
  final i = rnd(r, 0, ls.length - 1), j = retry(() => rnd(r, 0, ls.length - 1), (int v) => v != i);
  final (x, r1) = ls[i];
  final (y, r2) = ls[j];
  return m1Num('반지름의 길이가 각각 $r1, ${m3Wa(r2)}인 두 원의 중심 사이의 거리가 ${x + y}이고 두 원이 두 점 A, B에서 만날 때, 공통현 AB의 길이는?'.replaceFirst('${m3Wa(r2)}인', '$r2인'), 2 * c,
      trig('공통현은 두 중심을 이은 선분과 수직으로 이등분돼요. 현의 절반을 h, 한 중심에서 현까지의 거리를 t라 하면 $r1² = h² + t², $r2² = h² + (${x + y} − t)²이에요. 빼서 풀면 t = ${m3Raseo(x)} h = ${m3Yo(c)}. AB = ${m3Yo(2 * c)}.', '두 중심을 잇는 선분은 공통현을 수직이등분해요. 두 직각삼각형의 높이가 같아요.', '두 중심은 각각 공통현의 양 끝에서 거리가 같아서 공통현의 수직이등분선 위에 있어요. 그래서 두 직각삼각형이 같은 높이를 함께 써요.'));
}

ElemAdvancedItem _lv4Arc(Random r) {
  final (p, q, s) = retry(() => (rnd(r, 1, 9), rnd(r, 1, 9), rnd(r, 1, 9)), ((int, int, int) v) => 180 % (v.$1 + v.$2 + v.$3) == 0 && {v.$1, v.$2, v.$3}.length == 3);
  final unit = 180 ~/ (p + q + s), v = [p, q, s].reduce(max) * unit;
  return m1Num('원에 내접하는 △ABC에서 호 AB, 호 BC, 호 CA(점을 포함하지 않는 호)의 길이의 비가 $p : $q : $s일 때, △ABC의 가장 큰 내각의 크기는 몇 도인가?', v,
      trig('세 호에 대한 원주각의 합은 180°이고 호의 길이에 비례해요. 가장 긴 호에 대한 원주각은 180° × ${[p, q, s].reduce(max)} ÷ ${p + q + s} = $v°예요.', '원주각의 크기는 호의 길이에 정비례해요. 세 원주각의 합은 180°예요.', '호의 길이는 중심각에 정비례하고 원주각은 그 절반이라 원주각도 호의 길이에 정비례하고, 세 호가 원 전체면 합이 180°예요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt rad(bool t) {
    final (a, h) = pick(r, const [(4, 2), (6, 2), (3, 1), (6, 3), (8, 4), (12, 6), (5, 5)]);
    final v = Sd(qn(a * a + h * h, 2 * h));
    return (text: '현의 길이가 ${2 * a}이고 현의 중점에서 호까지의 높이가 $h인 활 모양의 원의 반지름의 길이는 ${m3Sd(t ? v : v + Sd.i(1))}이다.', truth: t, why: 'R² = $a² + (R − $h)²에서 R = ${m3Yo(m3Sd(v))}');
  }

  HapStmt com(bool t) {
    final c = pick(r, const [12, 24]), ls = _legs[c]!;
    final (x, r1) = ls[0];
    final (y, r2) = ls[1];
    return (text: '반지름의 길이가 $r1, $r2이고 중심 사이의 거리가 ${x + y}인 두 원의 공통현의 길이는 ${t ? 2 * c : c}이다.', truth: t, why: '현의 절반이 ${m3Raseo(c)} 공통현은 ${m3Yo(2 * c)}');
  }

  HapStmt arc(bool t) {
    final (p, q, s) = pick(r, const [(1, 2, 3), (2, 3, 4), (3, 4, 5), (1, 3, 5), (2, 3, 5), (1, 4, 5)]);
    final unit = 180 ~/ (p + q + s);
    return (text: '원에 내접하는 삼각형에서 세 호의 길이의 비가 $p : $q : $s이면 가장 작은 내각의 크기는 ${t ? p * unit : p * unit * 2}°이다.'.replaceFirst('$s이면', '$s일 때'), truth: t, why: '180° × $p ÷ ${p + q + s} = ${p * unit}°예요');
  }

  return m1Hap('원에 대하여', m3Uniq(r, [rad, com, arc]), '현의 수직이등분선은 중심을 지나고, 원주각은 호의 길이에 비례해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (rr, a) = retry(() => (rnd(r, 3, 13), rnd(r, 1, 12)), ((int, int) v) => v.$2 < v.$1);
  final v = _root(rr * rr - a * a), bad = Sd.i(rr - a);
  return m3Compare(
      r,
      '반지름의 길이가 $rr인 원 O에서 길이가 ${2 * a}인 현 AB와 중심 O 사이의 거리는?',
      'O에서 AB에 내린 수선의 발을 M이라 하면 AM = $a, OA = ${m3I(rr)}므로 OM = √{${rr * rr} − ${a * a}} = ${m3Sd(v)}이다. 따라서 답은 ${m3Sd(v)}이다.'.replaceFirst('${m3I(rr)}므로', '$rr이므로'),
      '△OAB는 OA = OB인 이등변삼각형이라 꼭짓점 O에서 내린 수선이 AB를 이등분하고, OM² = ${rr * rr} − ${a * a} = ${rr * rr - a * a}이다. 따라서 답은 ${m3Sd(v)}이다.',
      'O에서 AB까지의 거리는 반지름에서 현의 절반을 뺀 것이므로 $rr − $a = ${rr - a}이다. 따라서 답은 ${m3Sd(bad)}이다.',
      m3Sd(v),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(m3Sd(v))}.' : '반지름, 현의 절반, 중심에서의 거리는 직각삼각형을 이뤄요. 뺄셈이 아니라 피타고라스 정리예요. 바른 답은 ${m3Yo(m3Sd(v))}.', '중심에서 현에 내린 수선으로 직각삼각형을 만들어요.', '중심에서 현에 내린 수선은 현을 이등분하니 반지름, 현의 절반, 중심까지의 거리가 직각삼각형을 이뤄요.'));
}

ElemAdvancedItem m3CircleLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Radius(r),
      1 => _lv4Common(r),
      2 => _lv4Arc(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3CircleLadder = ElemAdvancedLadder(
  unitId: 'm3-circle',
  treeId: '중3-원의성질-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '현 · 접선 · 원주각',
      summary: '중심에서 현까지의 거리로 현의 길이를, 접선과 반지름의 수직으로 접선의 길이를 구하고, 원주각과 중심각을 비교해요.',
      typeTitles: const ['중심에서 현까지의 거리와 현의 길이', '접선의 길이', '원주각과 중심각', '〈보기〉 현 · 접선 · 지름의 원주각', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3CircleLv2,
      guideSource: m3CircleGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '내접사각형 · 접선과 현',
      summary: '원에 내접하는 사각형의 대각, 접선과 현이 이루는 각, 두 접선이 만드는 각과 원주각을 함께 다뤄요.',
      typeTitles: const ['원에 내접하는 사각형', '접선과 현이 이루는 각', '두 접선과 원주각', '〈보기〉 내접사각형 · 접선과 현 · 두 접선', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3CircleLv3,
      guideSource: m3CircleGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '반지름 · 공통현 · 호의 비',
      summary: '현과 높이로 반지름을 구하고, 두 원의 공통현의 길이와 호의 길이의 비로 원주각을 구해요.',
      typeTitles: const ['현과 높이로 반지름', '두 원의 공통현', '호의 길이의 비와 원주각', '〈보기〉 반지름 · 공통현 · 호의 비', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3CircleLv4,
      guideSource: m3CircleGuideLv4,
    ),
  ],
);
