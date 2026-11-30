import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

import 'mid2_geo_test_kit.dart';

// 중2 사각형의 성질: 화면 글의 수만 읽어 사각형을 좌표로 직접 만들고, 각 · 길이 · 넓이를 재서 정답을 대조한다.
// (생성기의 공식을 쓰지 않는다. 평행사변형이 되는지는 대변이 평행한지 직접 잰다.)

/// 평행사변형: B(0, 0), C(w, 0), ∠B = th°, AB = s.
Map<String, V> _para(num th, num w, num s) {
  final a = polar(s, th);
  return {'A': a, 'B': (0.0, 0.0), 'C': (w.toDouble(), 0.0), 'D': vAdd(a, (w.toDouble(), 0.0))};
}

Map<String, V> _withO(Map<String, V> q) => q..['O'] = meetSeg(q['A']!, q['C']!, q['B']!, q['D']!);

/// 마름모(대각선 p, q, 교점 원점).
Map<String, V> _rhombusDiag(num p, num q) => {'A': (-p / 2, 0.0), 'B': (0.0, -q / 2), 'C': (p / 2, 0.0), 'D': (0.0, q / 2), 'O': (0.0, 0.0)};

List<V> _mids(Map<String, V> q) => [
      vMid(q['A']!, q['B']!), vMid(q['B']!, q['C']!), vMid(q['C']!, q['D']!), vMid(q['D']!, q['A']!),
    ];

List<V> _quad(Map<String, V> q) => [q['A']!, q['B']!, q['C']!, q['D']!];

/// 등변사다리꼴(AD // BC, 밑각 b°, 다리 l, 아랫변 w).
Map<String, V> _isoTrap(num b, num l, num w) {
  final a = polar(l, b);
  return {'A': a, 'B': (0.0, 0.0), 'C': (w.toDouble(), 0.0), 'D': (w - a.$1, a.$2)};
}

int _n(String s) => int.parse(s);

/// 볼록사각형인지(네 꼭짓점에서 꺾이는 방향이 모두 같다).
bool _convex(Map<String, V> q) {
  final ps = _quad(q);
  final signs = <bool>{};
  for (var i = 0; i < 4; i++) {
    final a = ps[i], b = ps[(i + 1) % 4], c = ps[(i + 2) % 4];
    final cr = (b.$1 - a.$1) * (c.$2 - b.$2) - (b.$2 - a.$2) * (c.$1 - b.$1);
    if (cr.abs() < 1e-9) return false;
    signs.add(cr > 0);
  }
  return signs.length == 1;
}

/// 사각형 분류(직접 잰 변 · 각으로).
String _kind(Map<String, V> q) {
  if (!isParallelogram(q)) return '평행사변형 아님';
  final right = near(angOf(q, 'ABC'), 90, 1e-6), eq = near(len(q['A']!, q['B']!), len(q['B']!, q['C']!), 1e-6);
  return right && eq ? '정사각형' : right ? '직사각형' : eq ? '마름모' : '평행사변형';
}

/// 조건 글에 맞는 사각형을 만든다. [counter] 면 조건을 만족하되 되도록 평행사변형이 아닌 예를 찾는다.
Map<String, V>? _fromCond(String c, {required bool counter}) {
  RegExpMatch? m(String re) => RegExp(re).firstMatch(c);
  RegExpMatch? x;
  if ((x = m(r'^□ABCD에서 AB = (\d+) cm, BC = (\d+) cm, CD = (\d+) cm, DA = (\d+) cm$')) != null) {
    final ab = _n(x![1]!), bc = _n(x[2]!), cd = _n(x[3]!), da = _n(x[4]!);
    // ∠B 를 바꿔 가며 D 를 두 원의 교점으로 잡는다(볼록한 것 중 평행사변형 아닌 것을 먼저).
    Map<String, V>? found;
    for (var th = 20; th < 170; th += 5) {
      final a = polar(ab, th), cc = (bc.toDouble(), 0.0);
      final dd = len(a, cc);
      if (dd >= cd + da || dd <= (cd - da).abs()) continue;
      final k = (da * da - cd * cd + dd * dd) / (2 * dd), h = sqrt(max(0, da * da - k * k));
      final u = unit(vSub(cc, a));
      for (final sgn in [1, -1]) {
        final d = vAdd(vAdd(a, vMul(u, k)), vMul((-u.$2, u.$1), sgn * h));
        final q = {'A': a, 'B': (0.0, 0.0), 'C': cc, 'D': d};
        if (!near(len(q['A']!, q['D']!), da, 1e-6) || !near(len(q['C']!, q['D']!), cd, 1e-6)) continue;
        if (!_convex(q)) continue;
        if (!counter) return q;
        if (!isParallelogram(q)) return q;
        found ??= q;
      }
    }
    return found;
  }
  if ((x = m(r'^□ABCD에서 ∠A = (\d+)°, ∠B = (\d+)°, ∠C = (\d+)°, ∠D = (\d+)°$')) != null) {
    final a = _n(x![1]!), b = _n(x[2]!), cc = _n(x[3]!), d = _n(x[4]!);
    if (a + b + cc + d != 360) return null;
    Map<String, V>? found;
    // B(0, 0), C(10, 0), BA 방향 ∠B, CD 방향 180 − ∠C. 길이 AB 를 바꿔 ∠A 가 맞는 것을 찾는다.
    for (var ab = 2.0; ab < 30; ab += 0.5) {
      final pa = polar(ab, b);
      final dpt = meet(pa, polar(1, b - 180 + a), (10.0, 0.0), polar(1, 180 - cc));
      final q = {'A': pa, 'B': (0.0, 0.0), 'C': (10.0, 0.0), 'D': dpt};
      if (_convex(q) && near(angOf(q, 'DAB'), a, 1e-6) && near(angOf(q, 'BCD'), cc, 1e-6) && near(angOf(q, 'CDA'), d, 1e-6)) {
        if (!counter || !isParallelogram(q)) return q;
        found ??= q;
      }
    }
    return found;
  }
  if ((x = m(r'^□ABCD의 두 대각선의 교점 O에 대하여 OA = (\d+) cm, OB = (\d+) cm, OC = (\d+) cm, OD = (\d+) cm$')) != null) {
    final oa = _n(x![1]!), ob = _n(x[2]!), oc = _n(x[3]!), od = _n(x[4]!);
    final u = polar(1, 180), w = polar(1, 250);
    return {'A': vMul(u, oa), 'B': vMul(w, ob), 'C': vMul(u, -oc), 'D': vMul(w, -od)};
  }
  if ((x = m(r'^□ABCD에서 AD // BC이고 AD = (\d+) cm, BC = (\d+) cm$')) != null) {
    final ad = _n(x![1]!), bc = _n(x[2]!);
    final a = polar(5, 65);
    return {'A': a, 'B': (0.0, 0.0), 'C': (bc.toDouble(), 0.0), 'D': vAdd(a, (ad.toDouble(), 0.0))};
  }
  if ((x = m(r'^□ABCD에서 AD // BC이고 AB = (\d+) cm, CD = (\d+) cm$')) != null) {
    final ab = _n(x![1]!), cd = _n(x[2]!);
    if (ab != cd) return null;
    return counter ? _isoTrap(65, ab, ab + 6) : _para(65, ab + 6, ab);
  }
  return null;
}

/// 화면 글만 보고 다시 푼다. 맞으면 null, 다르면 이유.
String? _verify(ElemProblem p) {
  final s = p.prompt;
  RegExpMatch? m(String re) => RegExp(re).firstMatch(s);
  String? numIs(num v) => (v - double.parse(p.answer)).abs() < 1e-6 ? null : '계산 $v';
  RegExpMatch? x;

  // ── 일차식 (변 · 대각선의 길이가 같아야 한다)
  final lins = RegExp(linRe).allMatches(s).toList();
  if (lins.length == 2 && s.contains('x의 값은')) {
    final (a, b) = readLin(lins[0][1]!, lins[0][2]!, lins[0][3]!);
    final (c, d) = readLin(lins[1][1]!, lins[1][2]!, lins[1][3]!);
    // 길이가 같아야 하는 두 대상이 실제로 대변 · 대각선의 두 조각인지 글에서 확인한다.
    final pair = RegExp(r'(AB|OA)의 길이는 .*?, (?:변 )?(DC|OC)의 길이는').firstMatch(s);
    if (pair == null) return '대응 쌍 없음';
    final v = (d - b) / (a - c);
    if (a * v + b <= 0) return '길이가 양수가 아님';
    // 평행사변형 하나를 그 길이로 만들어 다시 잰다.
    if (pair[1] == 'AB') {
      final q = _para(60, 10, a * v + b);
      return near(len(q['D']!, q['C']!), c * v + d) ? numIs(v) : '대변 길이 불일치';
    }
    return numIs(v);
  }
  if (lins.length == 4 && s.contains('x + y의 값은')) {
    final e = [for (final g in lins) readLin(g[1]!, g[2]!, g[3]!)];
    final xv = (e[1].$2 - e[0].$2) / (e[0].$1 - e[1].$1), yv = (e[3].$2 - e[2].$2) / (e[2].$1 - e[3].$1);
    final ab = e[0].$1 * xv + e[0].$2, dc = e[1].$1 * xv + e[1].$2, ad = e[2].$1 * yv + e[2].$2, bc = e[3].$1 * yv + e[3].$2;
    if ([ab, dc, ad, bc].any((v) => v <= 0)) return '길이가 양수가 아님';
    final q = _fromCond('□ABCD에서 AB = ${ab.round()} cm, BC = ${bc.round()} cm, CD = ${dc.round()} cm, DA = ${ad.round()} cm', counter: false);
    if (q == null || !isParallelogram(q)) return '평행사변형이 안 됨';
    return numIs(xv + yv);
  }

  // ── 평행사변형의 각
  if ((x = m(r'^평행사변형 ABCD에서 ∠A = (\d+)°일 때, ∠B의 크기는')) != null) {
    return numIs(angOf(_para(180 - _n(x![1]!), 10, 6), 'ABC'));
  }
  if ((x = m(r'^평행사변형 ABCD에서 ∠B = (\d+)°일 때, ∠D의 크기는')) != null) {
    return numIs(angOf(_para(_n(x![1]!), 10, 6), 'CDA'));
  }
  if ((x = m(r'^평행사변형 ABCD에서 AB = (\d+) cm, BC = (\d+) cm일 때, 둘레의 길이는')) != null) {
    final q = _para(63, _n(x![2]!), _n(x[1]!));
    return numIs(len(q['A']!, q['B']!) + len(q['B']!, q['C']!) + len(q['C']!, q['D']!) + len(q['D']!, q['A']!));
  }
  if ((x = m(r'^(평행사변형|직사각형) ABCD의 두 대각선의 교점을 O라 할 때, (OA|OB) = (\d+) cm이면 (AC|BD)의 길이는')) != null) {
    final q = _withO(x![1] == '평행사변형' ? _para(63, 10, 7) : {'A': (0.0, 5.0), 'B': (0.0, 0.0), 'C': (8.0, 0.0), 'D': (8.0, 5.0)});
    final half = x[2]!, whole = x[4]!;
    final k = _n(x[3]!) / len(q[half[0]]!, q[half[1]]!);
    return numIs(k * len(q[whole[0]]!, q[whole[1]]!));
  }
  if ((x = m(r'^평행사변형 ABCD에서 AB = (\d+) cm, BC = (\d+) cm이고 ∠A의 이등분선이 변 BC와 만나는 점을 E라 할 때, EC의 길이는')) != null) {
    final q = _para(58, _n(x![2]!), _n(x[1]!));
    final e = meet(q['A']!, bisectDir(q['A']!, q['B']!, q['D']!), q['B']!, (1, 0));
    if (e.$1 < 0 || e.$1 > _n(x[2]!)) return 'E가 변 위에 없음';
    return numIs(len(e, q['C']!));
  }
  if ((x = m(r'^평행사변형 ABCD에서 ∠A : ∠B = (\d+) : (\d+)일 때, ∠([CD])의 크기는')) != null) {
    final mm = _n(x![1]!), nn = _n(x[2]!);
    for (var th = 1; th < 180; th++) {
      final q = _para(th, 10, 6);
      if (near(angOf(q, 'DAB') * nn, angOf(q, 'ABC') * mm, 1e-6)) return numIs(angOf(q, x[3] == 'C' ? 'BCD' : 'CDA'));
    }
    return '정수 각 없음';
  }
  if ((x = m(r'^평행사변형 ABCD에서 ∠BAC = (\d+)°, ∠ACB = (\d+)°일 때, ∠D의 크기는')) != null) {
    final pa = _n(x![1]!), qa = _n(x[2]!);
    final a = meet((0, 0), polar(1, 180 - pa - qa), (10, 0), polar(1, 180 - qa));
    final q = {'A': a, 'B': (0.0, 0.0), 'C': (10.0, 0.0), 'D': vAdd(a, (10.0, 0.0))};
    if (!near(angOf(q, 'BAC'), pa)) return '∠BAC 불일치';
    return numIs(angOf(q, 'CDA'));
  }

  // ── 평행사변형이 되는 조건
  if ((x = m(r'^(.*)일 때, □ABCD는 평행사변형일까요\?$')) != null) {
    final yes = _fromCond(x![1]!, counter: false), no = _fromCond(x[1]!, counter: true);
    if (yes == null || no == null) return '사각형을 못 만듦 ${x[1]}';
    final want = isParallelogram(no) ? '평행사변형이다' : '평행사변형이라고 할 수 없다';
    return p.answer == want ? null : '판별 $want';
  }
  if ((x = m(r'^(.*)예요\. □ABCD가 평행사변형인 까닭으로 알맞은 것은')) != null) {
    final c = x![1]!;
    final q = _fromCond(c, counter: true);
    if (q == null || !isParallelogram(q)) return '평행사변형이 아님';
    final want = c.contains('AD // BC')
        ? '한 쌍의 대변이 평행하고 그 길이가 같다'
        : c.contains('대각선')
            ? '두 대각선이 서로 다른 것을 이등분한다'
            : c.contains('∠')
                ? '두 쌍의 대각의 크기가 각각 같다'
                : '두 쌍의 대변의 길이가 각각 같다';
    return p.answer == want ? null : '까닭 $want';
  }
  if ((x = m(r'^□ABCD에서 AB // DC이고 .*x의 값은')) != null) return '위에서 처리';
  if ((x = m(r'^평행사변형 ABCD의 대각선 BD 위에 BE와 DF의 길이가 같도록 두 점 E, F를 잡았어요\. AE = (\d+) cm, AF = (\d+) cm일 때, □AECF의 둘레의 길이는')) != null) {
    // 여러 모양에서 CF = AE, CE = AF 인지 잰 다음 둘레를 구한다.
    for (final (th, t) in [(55, 0.2), (70, 0.3), (80, 0.15)]) {
      final q = _para(th, 10, 7);
      final e = vLerp(q['B']!, q['D']!, t), f = vLerp(q['B']!, q['D']!, 1 - t);
      if (!near(len(q['C']!, f), len(q['A']!, e)) || !near(len(q['C']!, e), len(q['A']!, f))) return '□AECF가 평행사변형이 아님';
    }
    return numIs(2 * (_n(x![1]!) + _n(x[2]!)));
  }
  if ((x = m(r'^평행사변형 ABCD에서 변 AD, BC의 중점을 각각 M, N이라 할 때, AN = (\d+) cm, AM = (\d+) cm이면 □ANCM의 둘레의 길이는')) != null) {
    final q = _para(63, 10, 7);
    final mm = vMid(q['A']!, q['D']!), nn = vMid(q['B']!, q['C']!);
    if (!near(len(q['C']!, mm), len(q['A']!, nn)) || !near(len(nn, q['C']!), len(q['A']!, mm))) return '□ANCM이 평행사변형이 아님';
    return numIs(2 * (_n(x![1]!) + _n(x[2]!)));
  }
  if ((x = m(r'^평행사변형 ABCD에서 ∠B와 ∠D의 이등분선이 변 AD, BC와 만나는 점을 각각 E, F라 할 때, AB = (\d+) cm, BC = (\d+) cm이면 ED의 길이는')) != null) {
    final q = _para(62, _n(x![2]!), _n(x[1]!));
    final e = meet(q['B']!, bisectDir(q['B']!, q['A']!, q['C']!), q['A']!, (1, 0));
    if (e.$1 < q['A']!.$1 || e.$1 > q['D']!.$1) return 'E가 변 위에 없음';
    return numIs(len(e, q['D']!));
  }

  // ── 여러 가지 사각형
  if ((x = m(r'^직사각형 ABCD의 두 대각선의 교점을 O라 할 때, ∠OAB = (\d+)°이면 ∠AOB의 크기는')) != null) {
    final a = _n(x![1]!);
    final q = _withO({'A': (0.0, 1.0), 'B': (0.0, 0.0), 'C': (tan(a * deg), 0.0), 'D': (tan(a * deg), 1.0)});
    return numIs(angOf(q, 'AOB'));
  }
  if ((x = m(r'^마름모 ABCD에서 ∠ABC = (\d+)°일 때, ∠(BAC|ABD)의 크기는')) != null) {
    final a = polar(1, _n(x![1]!));
    final q = {'A': a, 'B': (0.0, 0.0), 'C': (1.0, 0.0), 'D': vAdd(a, (1.0, 0.0))};
    return numIs(angOf(q, x[2]!));
  }
  if ((x = m(r'^두 대각선의 길이가 각각 (\d+) cm, (\d+) cm인 마름모의 넓이는')) != null) {
    return numIs(area(_quad(_rhombusDiag(_n(x![1]!), _n(x[2]!)))));
  }
  if ((x = m(r'^두 대각선의 길이가 각각 (\d+) cm, (\d+) cm인 마름모의 네 변의 중점을 차례로 이어 만든 사각형의 넓이는')) != null) {
    return numIs(area(_mids(_rhombusDiag(_n(x![1]!), _n(x[2]!)))));
  }
  if ((x = m(r'^가로 (\d+) cm, 세로 (\d+) cm인 직사각형의 네 변의 중점을 차례로 이어 만든 사각형의 넓이는')) != null) {
    final w = _n(x![1]!).toDouble(), h = _n(x[2]!).toDouble();
    return numIs(area(_mids({'A': (0, h), 'B': (0, 0), 'C': (w, 0), 'D': (w, h)})));
  }
  if ((x = m(r'^정사각형 ABCD의 대각선 BD 위에 ∠BAP의 크기가 (\d+)°가 되도록 점 P를 잡을 때, ∠APD의 크기는')) != null) {
    final a = _n(x![1]!);
    final q = {'A': (0.0, 1.0), 'B': (0.0, 0.0), 'C': (1.0, 0.0), 'D': (1.0, 1.0)};
    q['P'] = meet(q['A']!, polar(1, -90 + a), q['B']!, (1, 1));
    return numIs(angOf(q, 'APD'));
  }
  if ((x = m(r'^정사각형 ABCD의 대각선 AC의 길이가 (\d+) cm일 때, 정사각형의 넓이는')) != null) {
    final side = _n(x![1]!) / sqrt2;
    return numIs(double.parse((side * side).toStringAsFixed(6)));
  }
  if ((x = m(r'^AD // BC인 등변사다리꼴 ABCD에서 ∠B = (\d+)°일 때, ∠([CD])의 크기는')) != null) {
    final q = _isoTrap(_n(x![1]!), 3, 12);
    return numIs(angOf(q, x[2] == 'C' ? 'BCD' : 'CDA'));
  }
  if ((x = m(r'^AD // BC인 등변사다리꼴 ABCD에서 ∠DBC = (\d+)°일 때, ∠ACB의 크기는')) != null) {
    final a = _n(x![1]!);
    final d = polar(10, a);
    final q = {'A': (12 - d.$1, d.$2), 'B': (0.0, 0.0), 'C': (12.0, 0.0), 'D': d};
    if (!near(len(q['A']!, q['B']!), len(q['D']!, q['C']!))) return '등변 아님';
    return numIs(angOf(q, 'ACB'));
  }

  // ── 사각형 사이의 관계
  if ((x = m(r'^(.*)일 때, □ABCD는 어떤 사각형일까요')) != null) {
    final c = x![1]!;
    RegExpMatch? cm(String re) => RegExp(re).firstMatch(c);
    RegExpMatch? y;
    Map<String, V>? q;
    if ((y = cm(r'^평행사변형 ABCD에서 AB = (\d+) cm, BC = (\d+) cm$')) != null) q = _para(70, _n(y![2]!), _n(y[1]!));
    if ((y = cm(r'^평행사변형 ABCD에서 AC = (\d+) cm, BD = (\d+) cm$')) != null) {
      // 대각선이 서로 이등분(평행사변형)하고 길이가 주어진 대로: 사이각 70°.
      final u = polar(1, 0), w = polar(1, 110);
      q = {'A': vMul(u, _n(y![1]!) / 2), 'C': vMul(u, -_n(y[1]!) / 2), 'B': vMul(w, _n(y[2]!) / 2), 'D': vMul(w, -_n(y[2]!) / 2)};
      final b = q['B']!;
      q = {for (final e in q.entries) e.key: vSub(e.value, b)};
    }
    if ((y = cm(r'^평행사변형 ABCD에서 AB = (\d+) cm, BC = (\d+) cm이고 ∠A = 90°$')) != null) q = _para(90, _n(y![2]!), _n(y[1]!));
    if ((y = cm(r'^평행사변형 ABCD의 두 대각선이 서로 수직이고 AB = (\d+) cm$')) != null) {
      final h = _n(y![1]!) * sin(35 * deg), w = _n(y[1]!) * cos(35 * deg);
      q = {'A': (-w, 0.0), 'B': (0.0, -h), 'C': (w, 0.0), 'D': (0.0, h)};
    }
    if ((y = cm(r'^직사각형 ABCD에서 AB = (\d+) cm, BC = (\d+) cm$')) != null) q = _para(90, _n(y![2]!), _n(y[1]!));
    if ((y = cm(r'^마름모 ABCD에서 AC = (\d+) cm, BD = (\d+) cm$')) != null) q = _rhombusDiag(_n(y![1]!), _n(y[2]!));
    if ((y = cm(r'^마름모 ABCD에서 AB = (\d+) cm이고 ∠A = 90°$')) != null) q = _para(90, _n(y![1]!), _n(y[1]!));
    if (q == null) return '모르는 조건 $c';
    final k = _kind(q);
    return p.answer == k ? null : '분류 $k';
  }

  // ── 넓이
  if ((x = m(r'^AD // BC인 사다리꼴 ABCD에서 △ABC의 넓이가 (\d+) cm²일 때, △DBC의 넓이는')) != null) {
    final sv = _n(x![1]!);
    final h = 2 * sv / 10;
    final q = {'A': (2.0, h), 'B': (0.0, 0.0), 'C': (10.0, 0.0), 'D': (7.0, h)};
    if (!near(area([q['A']!, q['B']!, q['C']!]), sv)) return '넓이 불일치';
    return numIs(area([q['D']!, q['B']!, q['C']!]));
  }
  if ((x = m(r'^AD // BC인 사다리꼴 ABCD의 두 대각선의 교점을 O라 할 때, △ABC의 넓이가 (\d+) cm², △OBC의 넓이가 (\d+) cm²이면 △DOC의 넓이는')) != null) {
    final sv = _n(x![1]!), tv = _n(x[2]!);
    // BC = 10, 높이 h 로 △ABC = sv. AD 길이를 이분법으로 맞춰 △OBC = tv 가 되게 한다.
    final h = 2 * sv / 10;
    Map<String, V> mk(double ad) => _withO({'A': (1.0, h), 'B': (0.0, 0.0), 'C': (10.0, 0.0), 'D': (1 + ad, h)});
    double f(double ad) => area([mk(ad)['O']!, (0.0, 0.0), (10.0, 0.0)]) - tv;
    var lo = 1e-6, hi = 1e4;
    if (f(lo) * f(hi) > 0) return '그런 사다리꼴 없음';
    for (var k = 0; k < 200; k++) {
      final mid = (lo + hi) / 2;
      if (f(lo) * f(mid) <= 0) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    final q = mk(lo);
    return numIs(double.parse(area([q['D']!, q['O']!, q['C']!]).toStringAsFixed(6)));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 평행사변형 ABCD의 내부의 한 점 P에 대하여 △PAB의 넓이가 (\d+) cm²일 때, △PCD의 넓이는')) != null) {
    final sv = _n(x![1]!), tv = _n(x[2]!);
    // 밑변 BC = 10, 높이 sv/10 인 평행사변형. P 는 AB 에서 거리 2tv/AB 인 안쪽 점.
    final q = _para(90, 10, sv / 10); // 직사각형 모양으로 두면 AB 는 세로
    final ab = len(q['A']!, q['B']!);
    final pt = (2 * tv / ab, ab * 0.37);
    if (pt.$1 >= 10) return 'P가 안쪽에 없음';
    if (!near(area([pt, q['A']!, q['B']!]), tv)) return '넓이 불일치';
    return numIs(double.parse(area([pt, q['C']!, q['D']!]).toStringAsFixed(6)));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 평행사변형 ABCD의 두 대각선의 교점을 O라 할 때, (△ABC|△OBC)의 넓이는')) != null) {
    final sv = _n(x![1]!);
    final q = _withO(_para(60, 10, sv / (10 * sin(60 * deg))));
    if (!near(area(_quad(q)), sv)) return '넓이 불일치';
    final t = x[2] == '△ABC' ? [q['A']!, q['B']!, q['C']!] : [q['O']!, q['B']!, q['C']!];
    return numIs(double.parse(area(t).toStringAsFixed(6)));
  }

  // ── 응용
  if ((x = m(r'^마름모 ABCD에서 ∠BAC = (\d+)°일 때, ∠ABC = □°예요')) != null) {
    final a = _n(x![1]!);
    final q = _rhombusDiag(cos(a * deg), sin(a * deg));
    if (!near(angOf(q, 'BAC'), a)) return '∠BAC 불일치';
    return numIs(angOf(q, 'ABC'));
  }
  if ((x = m(r'^정사각형 ABCD의 변 BC 위에 ∠BAE의 크기가 (\d+)°가 되도록 점 E를 잡을 때, ∠AEC의 크기는')) != null) {
    final q = {'A': (0.0, 1.0), 'B': (0.0, 0.0), 'C': (1.0, 0.0), 'D': (1.0, 1.0)};
    q['E'] = meet(q['A']!, polar(1, -90 + _n(x![1]!)), q['B']!, (1, 0));
    return numIs(angOf(q, 'AEC'));
  }
  if ((x = m(r'^평행사변형 ABCD에서 ∠A = (\d+)°이고 ∠D의 이등분선이 변 BC와 만나는 점을 E라 할 때, ∠DEC의 크기는')) != null) {
    final q = _para(180 - _n(x![1]!), 12, 5);
    q['E'] = meet(q['D']!, bisectDir(q['D']!, q['A']!, q['C']!), q['B']!, (1, 0));
    if (q['E']!.$1 < 0 || q['E']!.$1 > 12) return 'E가 변 위에 없음';
    return numIs(angOf(q, 'DEC'));
  }
  if ((x = m(r'^넓이가 (\d+) cm²인 평행사변형 ABCD의 변 BC 위에 BE와 EC의 길이의 비가 (\d+) : (\d+)[이가] 되도록 점 E를 잡을 때, △ABE의 넓이는')) != null) {
    final sv = _n(x![1]!), mm = _n(x[2]!), nn = _n(x[3]!);
    final q = _para(65, 10, sv / (10 * sin(65 * deg)));
    final e = vLerp(q['B']!, q['C']!, mm / (mm + nn));
    return numIs(double.parse(area([q['A']!, q['B']!, e]).toStringAsFixed(6)));
  }
  if ((x = m(r'^AD // BC인 사다리꼴 ABCD에서 AD = (\d+) cm, BC = (\d+) cm이고 높이가 (\d+) cm일 때, △DBC의 넓이는')) != null) {
    final ad = _n(x![1]!), bc = _n(x[2]!), h = _n(x[3]!).toDouble();
    final q = {'A': (1.0, h), 'B': (0.0, 0.0), 'C': (bc.toDouble(), 0.0), 'D': (1.0 + ad, h)};
    return numIs(area([q['D']!, q['B']!, q['C']!]));
  }
  return '모르는 문항';
}

dynamic _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<Object>().first;

void main() {
  test('사각형의 성질: 단원 · 트리 · 성취기준 · 기존 레벨 연결', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    final u = units['m2-quad']!;
    expect(u.title, '사각형의 성질');
    expect(u.term, 2);
    expect(u.trees.map((t) => t.id), ['중2-사각형-01', '중2-사각형-02', '중2-사각형-03', '중2-사각형-04']);
    expect(u.applied.id, '중2-사각형-응용');
    expect(u.achievementCodes, ['9수03-11']);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), {'M-GEO-42', 'M-GEO-43', 'M-GEO-44', 'M-GEO-45', 'M-GEO-46', 'M-GEO-80'});
    expect(mine.toSet().length, mine.length);
    final others = {
      for (final g in [7, 8])
        for (final o in ElemCourses.forGrade(g)!.units)
          if (o.id != 'm2-quad') for (final t in o.allTrees) ...t.legacyLevelIds
    };
    expect(mine.where(others.contains), isEmpty);
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
      expect(t.screens.length, inInclusiveRange(4, 8), reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf('m2-quad').map((e) => e.label), ['중2 삼각형의 성질', '중1 기본 도형']);
  });

  test('정답 전수 대조: 화면 글의 수로 사각형을 직접 만들어 잰다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in unitProblems('m2-quad', 4)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer));
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
      } else {
        expect(RegExp(r'^\d{1,4}$').hasMatch(p.answer), isTrue, reason: '${s.id} 자연수 답 ${p.answer}');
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

  test('평행사변형이 되는 조건: 「할 수 없다」 문항은 실제로 평행사변형이 아닌 예가 있다', () {
    var yes = 0, no = 0;
    for (final (_, p) in unitProblems('m2-quad', 6)) {
      final m = RegExp(r'^(.*)일 때, □ABCD는 평행사변형일까요\?$').firstMatch(p.prompt);
      if (m == null) continue;
      final q = _fromCond(m[1]!, counter: true);
      expect(q, isNotNull, reason: p.prompt);
      if (q == null) continue;
      // 만든 사각형이 글의 조건을 정말 만족하는지는 _fromCond 안에서 잰다. 여기서는 판별이 반반 섞였는지 본다.
      if (isParallelogram(q)) {
        yes++;
      } else {
        no++;
      }
    }
    expect(yes, greaterThan(20));
    expect(no, greaterThan(20));
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-quad');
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

  test('수는 깔끔하게: 정수 각 · 정수 길이, 화면 글과 조사', () {
    for (final (s, p) in unitProblems('m2-quad', 3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\d\.\d').hasMatch(all), isFalse, reason: '${s.id}: $all');
      expect(RegExp(r'(?<![\d])0°|−\d+°').hasMatch(p.prompt), isFalse, reason: '${s.id} 0° 또는 음수 각: ${p.prompt}');
      for (final t in shown) {
        expect(numJosa(t), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
      expect(RegExp(r'M-GEO|M2-QUAD|중2-사각형').hasMatch(all), isFalse, reason: '내부 코드');
    }
  });

  test('그림: 고르기 · 시간 단축 말고는 모두 그림이 있고, 그림의 각 · 길이가 실제 모양과 맞는다', () {
    var n = 0;
    for (final (s, p) in unitProblems('m2-quad', 3)) {
      final textOnly = p.isChoice || s.id.endsWith('speed');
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
    expect(n, greaterThan(800));
  });

  test('개념 원고: 트리마다 왜 그런지 대화 · 오개념 · 확인 문제 · 그림이 모두 맞는다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-quad');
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

  test('읽어주기: 기호를 우리말로, 어색한 기호 없이', () {
    expect(elemSpeechText('□ABCD에서 AD // BC이고'), '사각형 ABCD에서 AD 평행 BC이고');
    expect(elemSpeechText('l // m // n'), '엘 평행 엠 평행 엔');
    expect(elemSpeechText('AD ⊥ BC'), 'AD 수직 BC');
    expect(elemSpeechText('□ = 3'), '네모는 3'); // 빈칸 □ 는 그대로 「네모」
    final weird = RegExp(r'[\\{}^…/=<>≤≥∠△°□]|  |,\s*,');
    final bad = <String>[];
    for (final (_, p) in unitProblems('m2-quad', 2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (weird.hasMatch(spoken)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });
}
