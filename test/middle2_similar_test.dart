import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid2_geo_test_kit.dart';

// 중2 도형의 닮음: 화면 글의 수만 읽어 도형을 좌표로 직접 만들고(모르는 길이 · 각은 이분법으로 맞춘다),
// 길이 · 넓이 · 부피를 재서 정답을 대조한다. 닮음의 공식(비례식)을 쓰지 않는다.

int _n(String s) => int.parse(s);

/// 밑변 BC = [base], ∠B = [b]°, ∠C = [c]° 인 삼각형(두 반직선의 교점).
Map<String, V> _tri(num b, num c, {num base = 10}) =>
    {'A': meet((0, 0), polar(1, b), (base.toDouble(), 0), polar(1, 180 - c)), 'B': (0.0, 0.0), 'C': (base.toDouble(), 0.0)};

Map<String, V> _scale(Map<String, V> t, num k) => {for (final e in t.entries) e.key: vMul(e.value, k)};

double _l(Map<String, V> t, String s) => len(t[s[0]]!, t[s[1]]!);

double _perim(Map<String, V> t) => _l(t, 'AB') + _l(t, 'BC') + _l(t, 'CA');

List<V> _abc(Map<String, V> t) => [t['A']!, t['B']!, t['C']!];

/// 무게중심: 두 중선의 교점.
V _g(Map<String, V> t) => meetSeg(t['A']!, vMid(t['B']!, t['C']!), t['B']!, vMid(t['C']!, t['A']!));

/// f(x) = 0 인 x (구간 안 부호 바뀜).
double _solve(double Function(double) f, double lo, double hi) {
  if (f(lo) * f(hi) > 0) throw StateError('부호가 안 바뀜');
  for (var k = 0; k < 200; k++) {
    final m = (lo + hi) / 2;
    if (f(lo) * f(m) <= 0) {
      hi = m;
    } else {
      lo = m;
    }
  }
  return (lo + hi) / 2;
}

/// 실수 비 a : b 를 가장 간단한 자연수의 비로(뒤 항 5000 이하에서 찾는다).
String _reduce(num a, num b) {
  for (var q = 1; q <= 5000; q++) {
    final pp = a / b * q;
    if ((pp - pp.round()).abs() < 1e-6 && pp.round() > 0) return _reduceInt(pp.round(), q);
  }
  return '?';
}

String _reduceInt(int ai, int bi) {
  int gcd(int x, int y) => y == 0 ? x : gcd(y, x % y);
  final g = gcd(ai, bi);
  return '${ai ~/ g} : ${bi ~/ g}';
}

/// 상자 부피(세 모서리).
double _box(List<double> e) => e[0] * e[1] * e[2];
double _boxArea(List<double> e) => 2 * (e[0] * e[1] + e[1] * e[2] + e[2] * e[0]);

double _r6(double v) => double.parse(v.toStringAsFixed(6));

String? _verify(ElemProblem p) {
  final s = p.prompt;
  RegExpMatch? m(String re) => RegExp(re).firstMatch(s);
  // 답은 자연수 또는 기약분수 `a/b`.
  double ans() {
    final f = RegExp(r'^(\d+)/(\d+)$').firstMatch(p.answer);
    return f == null ? double.parse(p.answer) : int.parse(f[1]!) / int.parse(f[2]!);
  }
  String? numIs(num v) => (v - ans()).abs() < 1e-6 ? null : '계산 $v';
  String? strIs(String v) => p.answer == v ? null : '판별 $v';
  RegExpMatch? x;

  // ── 닮음비
  if ((x = m(r'^△ABC ∽ △DEF이고 닮음비가 (\d+) : (\d+)일 때, AB = (\d+) cm이면 DE의 길이는')) != null) {
    final t = _tri(62, 47);
    final abc = _scale(t, _n(x![3]!) / _l(t, 'AB')), def = _scale(abc, _n(x[2]!) / _n(x[1]!));
    if (!near(_l(abc, 'BC') / _l(def, 'BC'), _n(x[1]!) / _n(x[2]!))) return '닮음비 불일치';
    return numIs(_l(def, 'AB'));
  }
  if ((x = m(r'^△ABC ∽ △DEF이고 BC = (\d+) cm, EF = (\d+) cm일 때, △ABC와 △DEF의 닮음비를 가장 간단한')) != null) {
    final t = _tri(62, 47, base: _n(x![1]!));
    final def = _scale(t, _n(x[2]!) / _n(x[1]!));
    return strIs(_reduce(_l(t, 'AB') * 1e6, _l(def, 'AB') * 1e6));
  }
  if ((x = m(r'^△ABC ∽ △DEF이고 ∠A = (\d+)°, ∠B = (\d+)°일 때, ∠F의 크기는')) != null) {
    final a = _n(x![1]!), b = _n(x[2]!);
    final t = _tri(b, 180 - a - b);
    if (!near(angOf(t, 'CAB'), a)) return '∠A 불일치';
    return numIs(angOf(_scale(t, 1.7), 'BCA'));
  }
  if ((x = m(r'^△ABC ∽ △DEF이고 닮음비가 (\d+) : (\d+)(?:이에요|예요)\. △ABC의 둘레의 길이가 (\d+) cm일 때, △DEF의 둘레의 길이는')) != null) {
    final t = _tri(58, 66);
    final abc = _scale(t, _n(x![3]!) / _perim(t)), def = _scale(abc, _n(x[2]!) / _n(x[1]!));
    return numIs(_perim(def));
  }
  if ((x = m(r'^닮음비가 (\d+) : (\d+)인 두 닮은 삼각형에서 작은 삼각형의 넓이가 (\d+) cm²일 때, 큰 삼각형의 넓이는')) != null) {
    final t = _tri(58, 66);
    final small = _scale(t, sqrt(_n(x![3]!) / area(_abc(t))));
    return numIs(_r6(area(_abc(_scale(small, _n(x[2]!) / _n(x[1]!))))));
  }
  if ((x = m(r'^두 닮은 삼각형의 넓이의 비가 (\d+) : (\d+)일 때, 닮음비는')) != null) {
    // 넓이의 비가 그렇게 되도록 큰 삼각형을 키워 가며(이분법) 맞춘 뒤 변의 비를 잰다.
    final t = _tri(58, 66), target = _n(x![2]!) / _n(x[1]!);
    final k = _solve((k) => area(_abc(_scale(t, k))) / area(_abc(t)) - target, 1, 100);
    return strIs(_reduce(1e6, k * 1e6));
  }
  if ((x = m(r'^닮음비가 (\d+) : (\d+)인 두 닮은 직육면체에서 작은 직육면체의 부피가 (\d+) cm³일 때, 큰 직육면체의 부피는')) != null) {
    final v = _n(x![3]!), k = _n(x[2]!) / _n(x[1]!);
    final small = [1.0, 2.0, v / 2];
    return numIs(_r6(_box([for (final e in small) e * k])));
  }
  if ((x = m(r'^한 모서리의 길이가 각각 (\d+) cm, (\d+) cm인 두 정육면체의 (부피|겉넓이)의 비를')) != null) {
    final a = _n(x![1]!).toDouble(), b = _n(x[2]!).toDouble();
    return x[3] == '부피' ? strIs(_reduce(_box([a, a, a]), _box([b, b, b]))) : strIs(_reduce(_boxArea([a, a, a]), _boxArea([b, b, b])));
  }

  // ── 닮음 조건
  if ((x = m(r'^△ABC와 △DEF에서 (.*)일 때, 두 삼각형이 닮음인 조건은')) != null) {
    final c = x![1]!;
    final sides = {for (final g in RegExp(r'([A-F]{2}) = (\d+) cm').allMatches(c)) g[1]!: _n(g[2]!)};
    final angs = {for (final g in RegExp(r'∠([A-F]) = (\d+)°').allMatches(c)) g[1]!: _n(g[2]!)};
    if (sides.length == 6) {
      // 두 삼각형을 세 변으로 만들어 세 각을 비교한다.
      Map<String, V> by(int a, int b, int cc) {
        final px = (cc * cc + a * a - b * b) / (2 * a);
        return {'A': (px, sqrt(cc * cc - px * px)), 'B': (0.0, 0.0), 'C': (a.toDouble(), 0.0)};
      }

      final t1 = by(sides['BC']!, sides['CA']!, sides['AB']!), t2 = by(sides['EF']!, sides['FD']!, sides['DE']!);
      final same = ['CAB', 'ABC', 'BCA'].every((n) => near(angOf(t1, n), angOf(t2, n), 1e-6));
      return strIs(same ? 'SSS 닮음' : '닮음이라고 할 수 없다');
    }
    final both = RegExp(r'∠B와 ∠E가 모두 (\d+)°').firstMatch(c);
    if (sides.length == 4 && both != null) {
      final ang = _n(both[1]!);
      final t1 = {'A': polar(sides['AB']!, ang), 'B': (0.0, 0.0), 'C': (sides['BC']!.toDouble(), 0.0)};
      final t2 = {'A': polar(sides['DE']!, ang), 'B': (0.0, 0.0), 'C': (sides['EF']!.toDouble(), 0.0)};
      final same = ['CAB', 'ABC', 'BCA'].every((n) => near(angOf(t1, n), angOf(t2, n), 1e-6));
      return strIs(same ? 'SAS 닮음' : '닮음이라고 할 수 없다');
    }
    if (angs.length == 4) {
      final t1 = _tri(angs['B']!, 180 - angs['A']! - angs['B']!), t2 = _tri(angs['E']!, 180 - angs['D']! - angs['E']!, base: 7);
      final same = ['CAB', 'ABC', 'BCA'].every((n) => near(angOf(t1, n), angOf(t2, n), 1e-6));
      return strIs(same ? 'AA 닮음' : '닮음이라고 할 수 없다');
    }
    return '모르는 조건';
  }
  if ((x = m(r'^△ABC의 변 AB 위에 ∠ACD와 ∠ABC의 크기가 같도록 점 D를 잡았어요\. AC = (\d+) cm, AD = (\d+) cm일 때, AB의 길이는')) != null) {
    final ac = _n(x![1]!), ad = _n(x[2]!);
    // A 원점, AC 는 x축, AB 는 65° 방향. AB 길이 L 을 바꿔 ∠ACD = ∠ABC 가 되는 L 을 찾는다.
    double f(double l) {
      final t = {'A': (0.0, 0.0), 'C': (ac.toDouble(), 0.0), 'B': polar(l, 65), 'D': polar(ad, 65)};
      return angOf(t, 'ACD') - angOf(t, 'ABC');
    }

    return numIs(_r6(_solve(f, ad + 1e-6, 500)));
  }
  if ((x = m(r'^△ABC에서 AB = (\d+) cm, AC = (\d+) cm이고, 변 AB 위의 점 D와 변 AC 위의 점 E에 대하여 AD = (\d+) cm, AE = (\d+) cm예요\. DE = (\d+) cm일 때, BC의 길이는')) != null) {
    final ab = _n(x![1]!), ac = _n(x[2]!), ad = _n(x[3]!), ae = _n(x[4]!), de = _n(x[5]!);
    if (ad >= ab || ae >= ac) return '점이 변 위에 없음';
    double f(double th) => len(polar(ad, 0), polar(ae, th)) - de;
    final th = _solve(f, 1e-6, 180 - 1e-6);
    return numIs(_r6(len(polar(ab, 0), polar(ac, th))));
  }
  if ((x = m(r'^∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, BD = (\d+) cm, CD = (\d+) cm이면 AD의 길이는')) != null) {
    final bd = _n(x![1]!).toDouble(), cd = _n(x[2]!).toDouble();
    final h = _solve((h) => angAt((0, 0), (bd, h), (bd + cd, 0)) - 90, 1e-6, 1e4);
    return numIs(_r6(h));
  }
  if ((x = m(r'^∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, BD = (\d+) cm, BC = (\d+) cm이면 AB의 길이는')) != null) {
    final bd = _n(x![1]!).toDouble(), bc = _n(x[2]!).toDouble();
    final h = _solve((h) => angAt((0, 0), (bd, h), (bc, 0)) - 90, 1e-6, 1e4);
    return numIs(_r6(len((0, 0), (bd, h))));
  }
  if ((x = m(r'^∠A = 90°인 직각삼각형 ABC의 꼭짓점 A에서 변 BC에 내린 수선의 발을 D라 할 때, AC = (\d+) cm, BC = (\d+) cm이면 CD의 길이는')) != null) {
    final ac = _n(x![1]!).toDouble(), bc = _n(x[2]!).toDouble();
    // A 는 BC 를 지름으로 하는 원 위(∠A = 90°)이면서 C 에서 거리 ac: 각으로 찾는다.
    double f(double t) => len(vAdd((bc / 2, 0), polar(bc / 2, t)), (bc, 0)) - ac;
    final t = _solve(f, 1e-6, 180 - 1e-6);
    final a = vAdd((bc / 2, 0), polar(bc / 2, t));
    if (!near(angAt((0, 0), a, (bc, 0)), 90)) return '직각 아님';
    return numIs(_r6(bc - a.$1));
  }
  if ((x = m(r'^같은 시각에 높이가 (\d+) m인 막대의 그림자의 길이는 (\d+) m이고, 나무의 그림자의 길이는 (\d+) m예요\. 나무의 높이는')) != null) {
    final h = _n(x![1]!), sh = _n(x[2]!), big = _n(x[3]!);
    final sun = angAt((0, h.toDouble()), (sh.toDouble(), 0), (0, 0)); // 햇빛이 땅과 이루는 각
    return numIs(_r6(big * tan(sun * deg)));
  }
  if ((x = m(r'^축척이 1 : 50000인 지도에서 두 지점 사이의 거리가 (\d+) cm일 때, 실제 거리는 몇 km')) != null) {
    return numIs(_n(x![1]!) * 50000 / 100000);
  }

  // ── 평행선과 선분의 길이의 비 (∠A = 60°, AC 길이를 이분법으로 맞춘다)
  if ((x = m(r'^△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE // BC이고 AD = (\d+) cm, DB = (\d+) cm, AE = (\d+) cm일 때, EC의 길이는')) != null) {
    final ad = _n(x![1]!), ab = ad + _n(x[2]!), ae = _n(x[3]!);
    V eOf(double ac) {
      final b = polar(ab, 0), c = polar(ac, 60), d = polar(ad, 0);
      return meet(d, vSub(c, b), (0, 0), c);
    }

    final ac = _solve((ac) => len((0, 0), eOf(ac)) - ae, ae.toDouble(), 1e4);
    return numIs(_r6(len(eOf(ac), polar(ac, 60))));
  }
  if ((x = m(r'^△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE // BC이고 AD = (\d+) cm, AB = (\d+) cm, DE = (\d+) cm일 때, BC의 길이는')) != null) {
    final ad = _n(x![1]!), ab = _n(x[2]!), de = _n(x[3]!);
    // AC 를 정해 두고 ∠A 를 바꿔 DE 가 주어진 길이가 되게 한다(그런 삼각형이 있도록 AC 를 고른다).
    final r = de / ad, ac = ab * (r > 0.5 ? r : 1.0);
    double deOf(double th) {
      final b = polar(ab, 0), c = polar(ac, th), d = polar(ad, 0);
      return len(d, meet(d, vSub(c, b), (0, 0), c));
    }

    final th = _solve((th) => deOf(th) - de, 1e-6, 180 - 1e-6);
    return numIs(_r6(len(polar(ab, 0), polar(ac, th))));
  }
  if ((x = m(r'^△ABC에서 변 AB, AC 위의 점 D, E에 대하여 AD = (\d+) cm, DB = (\d+) cm, AE = (\d+) cm, EC = (\d+) cm일 때, DE와 BC는 평행할까요')) != null) {
    final ad = _n(x![1]!), db = _n(x[2]!), ae = _n(x[3]!), ec = _n(x[4]!);
    final b = polar(ad + db, 0), c = polar(ae + ec, 60);
    return strIs(parallel(polar(ad, 0), polar(ae, 60), b, c) ? '평행하다' : '평행하지 않다');
  }
  if ((x = m(r'^평행한 세 직선 l, m, n이 두 직선과 만나는 점을 그림과 같이 A, B, C와 D, E, F라 해요\. AB = (\d+) cm, BC = (\d+) cm, DE = (\d+) cm일 때, EF의 길이는')) != null) {
    final a = _n(x![1]!).toDouble(), b = _n(x[2]!).toDouble(), c = _n(x[3]!).toDouble();
    // 첫 직선은 72° 기울기. 세 평행선은 A, B, C 를 지나는 가로선. 둘째 직선은 DE = c 가 되도록 기울인다.
    final u = polar(1, -72);
    final pa = (0.0, 0.0), pb = vMul(u, a), pc = vMul(u, a + b);
    final gap = -pb.$2;
    if (gap > c) {
      // 둘째 직선을 세워도 c 보다 길면 첫 직선을 더 눕힌다.
      final th = asin(c / a) / deg;
      final u2 = polar(1, -th);
      final b2 = vMul(u2, a), c2 = vMul(u2, a + b);
      return numIs(_r6(-(c2.$2 - b2.$2)));
    }
    final phi = asin(gap / c) / deg;
    final w = polar(1, -phi);
    final d = (5.0, pa.$2), e = vAdd(d, vMul(w, c));
    final f = meet(e, w, pc, (1, 0));
    if (!near(e.$2, pb.$2)) return 'E가 둘째 평행선 위에 없음';
    return numIs(_r6(len(e, f)));
  }

  // ── 중점연결
  if ((x = m(r'^△ABC에서 두 변 AB, AC의 중점을 각각 M, N이라 할 때, BC = (\d+) cm이면 MN의 길이는')) != null) {
    final t = _tri(57, 71, base: _n(x![1]!));
    return numIs(_r6(len(vMid(t['A']!, t['B']!), vMid(t['A']!, t['C']!))));
  }
  if ((x = m(r'^△ABC에서 변 AB의 중점 M을 지나고 변 BC에 평행한 직선이 변 AC와 만나는 점을 N이라 할 때, AC = (\d+) cm이면 AN의 길이는')) != null) {
    final t0 = _tri(57, 71);
    final t = _scale(t0, _n(x![1]!) / _l(t0, 'AC'));
    final mm = vMid(t['A']!, t['B']!);
    return numIs(_r6(len(t['A']!, meet(mm, (1, 0), t['A']!, vSub(t['C']!, t['A']!)))));
  }
  if ((x = m(r'^두 대각선의 길이가 각각 (\d+) cm, (\d+) cm인 □ABCD의 네 변의 중점을 차례로 이어 만든 사각형의 둘레의 길이는')) != null) {
    final p = _n(x![1]!).toDouble(), q = _n(x[2]!).toDouble();
    final got = <double>{};
    for (final (ang, t, u) in [(70.0, 0.4, 0.3), (110.0, 0.55, 0.6), (40.0, 0.3, 0.5)]) {
      final o = (p * t, 0.0), dir = polar(1, ang);
      final a = (0.0, 0.0), c = (p, 0.0), b = vSub(o, vMul(dir, q * u)), d = vAdd(o, vMul(dir, q * (1 - u)));
      final ms = [vMid(a, b), vMid(b, c), vMid(c, d), vMid(d, a)];
      var per = 0.0;
      for (var i = 0; i < 4; i++) {
        per += len(ms[i], ms[(i + 1) % 4]);
      }
      got.add(_r6(per));
    }
    if (got.length != 1) return '모양에 따라 다름 $got';
    return numIs(got.single);
  }
  if ((x = m(r'^세 변의 길이가 각각 (\d+) cm, (\d+) cm, (\d+) cm인 삼각형의 세 변의 중점을 이어 만든 삼각형의 둘레의 길이는')) != null) {
    final a = _n(x![1]!).toDouble(), b = _n(x[2]!).toDouble(), c = _n(x[3]!).toDouble();
    final px = (c * c + a * a - b * b) / (2 * a);
    final t = {'A': (px, sqrt(c * c - px * px)), 'B': (0.0, 0.0), 'C': (a, 0.0)};
    final d = vMid(t['B']!, t['C']!), e = vMid(t['C']!, t['A']!), f = vMid(t['A']!, t['B']!);
    return numIs(_r6(len(d, e) + len(e, f) + len(f, d)));
  }

  // ── 무게중심
  final t0 = _tri(63, 52);
  if ((x = m(r'^△ABC의 무게중심을 G, 중선을 AD라 할 때, (AD|AG|GD) = (\d+) cm이면 (AD|AG|GD)의 길이는')) != null) {
    final g = _g(t0), d = vMid(t0['B']!, t0['C']!);
    final seg = {'AD': len(t0['A']!, d), 'AG': len(t0['A']!, g), 'GD': len(g, d)};
    return numIs(_r6(seg[x![3]]! * _n(x[2]!) / seg[x[1]]!));
  }
  if ((x = m(r'^△ABC의 무게중심을 G, 변 AC의 중점을 E라 할 때, BG = (\d+) cm이면 GE의 길이는')) != null) {
    final g = _g(t0), e = vMid(t0['A']!, t0['C']!);
    return numIs(_r6(len(g, e) * _n(x![1]!) / len(t0['B']!, g)));
  }
  if ((x = m(r'^△ABC의 무게중심 G를 지나고 변 BC에 평행한 직선이 두 변 AB, AC와 만나는 점을 각각 P, Q라 할 때, BC = (\d+) cm이면 PQ의 길이는')) != null) {
    final t = _scale(t0, _n(x![1]!) / 10), g = _g(t);
    final pp = meet(g, (1, 0), t['A']!, vSub(t['B']!, t['A']!)), qq = meet(g, (1, 0), t['A']!, vSub(t['C']!, t['A']!));
    return numIs(_r6(len(pp, qq)));
  }
  Map<String, V> ofArea(int sv) => _scale(t0, sqrt(sv / area(_abc(t0))));
  if ((x = m(r'^넓이가 (\d+) cm²인 △ABC의 무게중심을 G라 할 때, △GAB의 넓이는')) != null) {
    final t = ofArea(_n(x![1]!));
    return numIs(_r6(area([_g(t), t['A']!, t['B']!])));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 △ABC의 무게중심을 G, 변 BC의 중점을 D라 할 때, △GBD의 넓이는')) != null) {
    final t = ofArea(_n(x![1]!));
    return numIs(_r6(area([_g(t), t['B']!, vMid(t['B']!, t['C']!)])));
  }
  if ((x = m(r'^△ABC의 무게중심을 G라 할 때, △GBC의 넓이가 (\d+) cm²이면 △ABC의 넓이는')) != null) {
    final k = sqrt(_n(x![1]!) / area([_g(t0), t0['B']!, t0['C']!]));
    return numIs(_r6(area(_abc(_scale(t0, k)))));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 △ABC의 무게중심을 G, 두 변 BC, CA의 중점을 각각 D, E라 할 때, □GDCE의 넓이는')) != null) {
    final t = ofArea(_n(x![1]!));
    return numIs(_r6(area([_g(t), vMid(t['B']!, t['C']!), t['C']!, vMid(t['C']!, t['A']!)])));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 △ABC의 두 중선 AD, BE의 교점을 G라 할 때, △GDE의 넓이는')) != null) {
    final t = ofArea(_n(x![1]!));
    final d = vMid(t['B']!, t['C']!), e = vMid(t['C']!, t['A']!);
    return numIs(_r6(area([meetSeg(t['A']!, d, t['B']!, e), d, e])));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 △ABC의 무게중심 G를 지나고 변 BC에 평행한 직선이 두 변 AB, AC와 만나는 점을 각각 P, Q라 할 때, △APQ의 넓이는')) != null) {
    final t = ofArea(_n(x![1]!)), g = _g(t);
    final pp = meet(g, (1, 0), t['A']!, vSub(t['B']!, t['A']!)), qq = meet(g, (1, 0), t['A']!, vSub(t['C']!, t['A']!));
    return numIs(_r6(area([t['A']!, pp, qq])));
  }

  // ── 응용: △GBC 의 무게중심 G′ (M-GEO-83)
  if ((x = m(r'^△ABC의 무게중심을 G, 변 BC의 중점을 M이라 하고, △GBC의 무게중심을 G′이라 할 때, (AM|G′M) = (\d+) cm이면 (AG′|GG′|AM)의 길이는')) != null) {
    final g = _g(t0), mm = vMid(t0['B']!, t0['C']!);
    final g2 = _g({'A': g, 'B': t0['B']!, 'C': t0['C']!});
    final seg = {'AM': len(t0['A']!, mm), 'G′M': len(g2, mm), 'AG′': len(t0['A']!, g2), 'GG′': len(g, g2)};
    return numIs(_r6(seg[x![3]]! * _n(x[2]!) / seg[x[1]]!));
  }
  // ── 응용: 중점연결 MN 과 중선 AD (M-GEO-83)
  if ((x = m(r'^△ABC에서 두 변 AB, AC의 중점을 각각 M, N이라 하고, 중선 AD와 MN이 만나는 점을 P, △ABC의 무게중심을 G라 할 때, ')) != null) {
    final rest = s.substring(x!.end);
    final d = vMid(t0['B']!, t0['C']!), mN = vMid(t0['A']!, t0['B']!), nN = vMid(t0['A']!, t0['C']!);
    final pp = meetSeg(t0['A']!, d, mN, nN), g = _g(t0);
    final seg = {'AD': len(t0['A']!, d), 'PG': len(pp, g)};
    RegExpMatch? y;
    if ((y = RegExp(r'^(AD|PG) = (\d+) cm이면 (AD|PG)의 길이는').firstMatch(rest)) != null) {
      return numIs(_r6(seg[y![3]]! * _n(y[2]!) / seg[y[1]]!));
    }
    if ((y = RegExp(r'^BC = (\d+) cm, AD = (\d+) cm이면 MN과 PG의 길이의 합은').firstMatch(rest)) != null) {
      final mn = len(mN, nN) * _n(y![1]!) / len(t0['B']!, t0['C']!);
      return numIs(_r6(mn + seg['PG']! * _n(y[2]!) / seg['AD']!));
    }
    return '모르는 중점연결 문제';
  }

  // ── 응용
  if ((x = m(r'^△ABC에서 변 AB, AC 위의 점 D, E에 대하여 DE // BC이고 AD와 DB의 길이의 비가 (\d+) : (\d+), BC = (\d+) cm일 때, DE = □ cm')) != null) {
    final mm = _n(x![1]!), nn = _n(x[2]!);
    final t = _tri(57, 71, base: _n(x[3]!));
    final d = vLerp(t['A']!, t['B']!, mm / (mm + nn));
    final e = meet(d, (1, 0), t['A']!, vSub(t['C']!, t['A']!));
    return numIs(_r6(len(d, e)));
  }
  if ((x = m(r'^두 닮은 직육면체의 겉넓이의 비가 (\d+) : (\d+)이고 작은 직육면체의 부피가 (\d+) cm³일 때, 큰 직육면체의 부피는')) != null) {
    final small = [1.0, 2.0, _n(x![3]!) / 2];
    final k = _solve((k) => _boxArea([for (final e in small) e * k]) / _boxArea(small) - _n(x![2]!) / _n(x[1]!), 1, 100);
    return numIs(_r6(_box([for (final e in small) e * k])));
  }
  if ((x = m(r'^두 닮은 직육면체의 부피의 비가 (\d+) : (\d+)이고 작은 직육면체의 겉넓이가 (\d+) cm²일 때, 큰 직육면체의 겉넓이는')) != null) {
    final base = [1.0, 2.0, 3.0];
    final small = [for (final e in base) e * sqrt(_n(x![3]!) / _boxArea(base))];
    final k = _solve((k) => _box([for (final e in small) e * k]) / _box(small) - _n(x![2]!) / _n(x[1]!), 1, 100);
    return numIs(_r6(_boxArea([for (final e in small) e * k])));
  }
  if ((x = m(r'^AD // BC인 사다리꼴 ABCD에서 변 AB, DC 위의 점 E, F에 대하여 AD // EF이고 AE와 EB의 길이의 비가 (\d+) : (\d+)(?:이에요|예요)\. AD = (\d+) cm, BC = (\d+) cm일 때, EF의 길이는')) != null) {
    final mm = _n(x![1]!), nn = _n(x[2]!), ad = _n(x[3]!), bc = _n(x[4]!);
    final a = (1.7, 5.0), b = (0.0, 0.0), c = (bc.toDouble(), 0.0), d = (1.7 + ad, 5.0);
    final e = vLerp(a, b, mm / (mm + nn));
    final f = meet(e, (1, 0), d, vSub(c, d));
    return numIs(_r6(len(e, f)));
  }
  return '모르는 문항';
}

dynamic _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<Object>().first;

void main() {
  test('도형의 닮음: 단원 · 트리 · 성취기준 · 기존 레벨 연결(M-GEO-83은 잠금이라 연결하지 않음)', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    final u = units['m2-similar']!;
    expect(u.title, '도형의 닮음');
    expect(u.term, 2);
    expect(u.trees.map((t) => t.id), ['중2-닮음-01', '중2-닮음-02', '중2-닮음-03', '중2-닮음-04']);
    expect(u.applied.id, '중2-닮음-응용');
    expect(u.achievementCodes, ['9수03-12', '9수03-13', '9수03-14']);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), {'M-GEO-40', 'M-GEO-39', 'M-GEO-75', 'M-GEO-31', 'M-GEO-30', 'M-GEO-76', 'M-GEO-74'});
    expect(mine, isNot(contains('M-GEO-83')));
    expect(mine.toSet().length, mine.length);
    final others = {
      for (final g in [7, 8])
        for (final o in ElemCourses.forGrade(g)!.units)
          if (o.id != 'm2-similar') for (final t in o.allTrees) ...t.legacyLevelIds
    };
    expect(mine.where(others.contains), isEmpty);
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
      expect(t.screens.length, inInclusiveRange(4, 8), reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf('m2-similar').map((e) => e.label), ['중2 삼각형의 성질', '중1 작도와 합동']);
  });

  test('정답 전수 대조: 화면 글의 수로 도형을 직접 만들어 잰다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in unitProblems('m2-similar', 4)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer));
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
      } else {
        final f = RegExp(r'^(\d{1,3})/(\d{1,2})$').firstMatch(p.answer);
        if (f == null) {
          expect(RegExp(r'^\d{1,4}$').hasMatch(p.answer), isTrue, reason: '${s.id} 자연수 답 ${p.answer}');
        } else {
          // 기약분수 답: 분모 2~9, 분자 50 이하, 약분이 끝난 꼴.
          final a = int.parse(f[1]!), b = int.parse(f[2]!);
          int gcd(int x, int y) => y == 0 ? x : gcd(y, x % y);
          expect(gcd(a, b) == 1 && b >= 2 && b <= 9 && a <= 50, isTrue, reason: '${s.id} 분수 답 ${p.answer}');
        }
      }
      String? why;
      try {
        why = _verify(p);
      } catch (e) {
        why = '검산 오류 $e';
      }
      if (why != null) bad.add('${s.id}: ${p.prompt} => ${p.answer} ($why)');
    }
    expect(count, greaterThan(1300));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(12).join('\n')}');
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-similar');
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (final n in ElemStage.countOptions) {
          for (var seed = 0; seed < 8; seed++) {
            final set = s.buildSet(Random(seed * 31 + n), count: n);
            expect(set.length, n, reason: '${s.id} $n문제');
            expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            expect(set.map((p) => '${p.prompt}|${p.choices}').toSet().length, n, reason: '${s.id} $n문제 글 중복');
          }
        }
      }
    }
  });

  test('수는 깔끔하게: 정수 길이 · 넓이 · 부피, 화면 글과 조사', () {
    for (final (s, p) in unitProblems('m2-similar', 3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\d\.\d').hasMatch(all), isFalse, reason: '${s.id}: $all');
      for (final t in shown) {
        expect(numJosa(t), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
      expect(RegExp(r'M-GEO|M2-SIM|중2-닮음').hasMatch(all), isFalse, reason: '내부 코드');
    }
  });

  test('그림: 고르기(그림 있는 것 제외) · 축척 · 시간 단축 말고는 모두 그림이 있고, 실제 모양과 맞는다', () {
    var n = 0;
    for (final (s, p) in unitProblems('m2-similar', 3)) {
      final textOnly = s.id.endsWith('speed') || p.prompt.startsWith('축척이') || p.prompt.contains('두 삼각형이 닮음인 조건은') || p.prompt.endsWith('평행할까요?');
      expect(p.figure != null, !textOnly, reason: '${s.id} ${p.prompt}');
      final f = p.figure;
      if (f == null) continue;
      expect(f, isA<ElemGeoFigure>());
      expect(geoFigureProblem(f as ElemGeoFigure), isNull, reason: '${s.id} ${p.prompt}');
      if (!p.isChoice) {
        expect(f.angles.any((a) => a.$4 == '${p.answer}°' && !p.prompt.contains('${p.answer}°')), isFalse, reason: '${s.id} 답이 그림에: ${p.prompt}');
        expect(f.sideLabels.any((a) => a.$3 == '${p.answer} cm' && !p.prompt.contains('${p.answer} cm')), isFalse, reason: '${s.id} 답이 그림에: ${p.prompt}');
      }
      n++;
    }
    expect(n, greaterThan(1000));
  });

  test('그림의 길이 표시는 실제 길이에 비례하고, 평행 · 중점 · 무게중심이 실제와 맞는다', () {
    for (final (s, p) in unitProblems('m2-similar', 2)) {
      final f = p.figure;
      if (f is! ElemGeoFigure) continue;
      final pts = {for (final (nm, x, y) in f.points) nm: (x, y)};
      if (f.dots.contains('G') && pts.containsKey('A') && pts.containsKey('B') && pts.containsKey('C')) {
        final g = meetSeg(pts['A']!, vMid(pts['B']!, pts['C']!), pts['B']!, vMid(pts['C']!, pts['A']!));
        expect(len(g, pts['G']!), lessThan(0.01), reason: '${s.id} G가 무게중심이 아님');
      }
      if (p.prompt.contains('DE // BC') && pts.containsKey('D') && pts.containsKey('E')) {
        expect(parallel(pts['D']!, pts['E']!, pts['B']!, pts['C']!) || (pts['D']!.$2 - pts['E']!.$2).abs() < 0.01 || _slopeNear(pts), isTrue, reason: '${s.id} DE // BC 아님');
      }
    }
  });

  test('개념 원고: 트리마다 왜 그런지 대화 · 오개념 · 확인 문제 · 그림이 모두 맞는다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-similar');
    var whys = 0;
    for (final t in u.trees) {
      final steps = [for (final st in _plan(t).steps) st].where((st) => !st.isIntro).toList();
      expect(steps.length, inInclusiveRange(5, 7), reason: t.id);
      final beats = [for (final st in steps) ...st.beats];
      expect(beats.any((b) => b.student == true), isTrue, reason: '${t.id} 대화');
      expect(steps.any((st) => (st.title as String).contains('오개념')), isTrue, reason: t.id);
      whys += steps.where((st) => (st.title as String).contains('왜 그런지')).length;
      for (final st in steps) {
        final figs = [for (final b in st.beats) if (b.figure is ElemGeoFigure) b.figure as ElemGeoFigure];
        expect(figs, isNotEmpty, reason: '${t.id} ${st.title} 그림');
        for (final f in figs) {
          expect(geoFigureProblem(f), isNull, reason: '${t.id} ${st.title}');
        }
        expect(st.beats.where((b) => b.prompt != null).length, 1, reason: '${t.id} ${st.title} 확인 문제');
      }
    }
    expect(whys, greaterThanOrEqualTo(12));
  });

  test('무게중심 심화(M-GEO-83 2 · 3번): 응용 「무게중심과 닮음」에 G′ · 중점연결+중선 문항이 있고, G′은 「G 프라임」으로 읽는다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-similar');
    final s = u.applied.stages.firstWhere((s) => s.title == '무게중심과 닮음');
    final ps = [for (var seed = 0; seed < 40; seed++) ...s.buildSet(Random(seed), count: 30)];
    final g2 = ps.where((p) => p.prompt.contains('△GBC의 무게중심을 G′')).toList();
    final mn = ps.where((p) => p.prompt.contains('중선 AD와 MN이 만나는 점을 P')).toList();
    expect(g2, isNotEmpty);
    expect(mn, isNotEmpty);
    for (final p in [...g2, ...mn]) {
      expect(p.figure, isA<ElemGeoFigure>(), reason: p.prompt);
      expect(int.parse(p.answer), greaterThan(0), reason: p.prompt);
      expect(p.prompt, isNot(contains('좌표')), reason: '좌표로 무게중심 구하기(고1)는 넣지 않는다');
    }
    expect((g2.first.figure as ElemGeoFigure).dots, contains('G′'));
    expect(elemSpeechText('△GBC의 무게중심을 G′이라 할 때, GG′의 길이는'), '삼각형 GBC의 무게중심을 G 프라임이라 할 때, GG 프라임의 길이는');
  });

  test('읽어주기: 닮음 · 비 · 넓이 단위를 우리말로, 어색한 기호 없이', () {
    expect(elemSpeechText('△ABC ∽ △DEF이고 닮음비가 2 : 3일 때'), '삼각형 ABC와 삼각형 DEF가 닮음이고 닮음비가 2 대 3일 때');
    final weird = RegExp(r'[\\{}^…/=<>≤≥∠△°□∽⊥]|  |,\s*,');
    final bad = <String>[];
    for (final (_, p) in unitProblems('m2-similar', 2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (weird.hasMatch(spoken)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });
}

bool _slopeNear(Map<String, V> pts) {
  final u = vSub(pts['E']!, pts['D']!), w = vSub(pts['C']!, pts['B']!);
  return (u.$1 * w.$2 - u.$2 * w.$1).abs() < 0.01 * len(pts['D']!, pts['E']!) * len(pts['B']!, pts['C']!);
}
