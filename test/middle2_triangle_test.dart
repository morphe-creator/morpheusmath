import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

// 중2 삼각형의 성질: 화면 글의 수만 읽어 좌표로 삼각형을 직접 만들고, 각과 길이를 재서 정답을 대조한다.
// (생성기의 공식을 쓰지 않는다. 외심은 수직이등분선 연립, 내심은 두 각의 이등분선 교점으로 따로 구한다.)

typedef V = (double, double);

const double _d = pi / 180;
V _sub(V a, V b) => (a.$1 - b.$1, a.$2 - b.$2);
double _len(V a, V b) => sqrt(pow(a.$1 - b.$1, 2) + pow(a.$2 - b.$2, 2));

/// 꼭짓점 [v] 에서 잰 ∠PVQ (도, 0~180).
double _ang(V p, V v, V q) {
  final a = _sub(p, v), b = _sub(q, v);
  return atan2((a.$1 * b.$2 - a.$2 * b.$1).abs(), a.$1 * b.$1 + a.$2 * b.$2) / _d;
}

/// 두 직선 p + t·u, q + s·w 의 교점.
V _meet(V p, V u, V q, V w) {
  final det = u.$1 * (-w.$2) - u.$2 * (-w.$1);
  final rx = q.$1 - p.$1, ry = q.$2 - p.$2;
  final t = (rx * (-w.$2) - ry * (-w.$1)) / det;
  return (p.$1 + t * u.$1, p.$2 + t * u.$2);
}

V _unit(V a) {
  final l = sqrt(a.$1 * a.$1 + a.$2 * a.$2);
  return (a.$1 / l, a.$2 / l);
}

/// 수직이등분선 두 개의 교점.
V _circumcenter(V a, V b, V c) {
  V mid(V p, V q) => ((p.$1 + q.$1) / 2, (p.$2 + q.$2) / 2);
  V perp(V p, V q) => (-(q.$2 - p.$2), q.$1 - p.$1);
  return _meet(mid(a, b), perp(a, b), mid(b, c), perp(b, c));
}

/// 두 각의 이등분선의 교점.
V _incenter(V a, V b, V c) {
  V bis(V v, V p, V q) {
    final u = _unit(_sub(p, v)), w = _unit(_sub(q, v));
    return (u.$1 + w.$1, u.$2 + w.$2);
  }

  return _meet(a, bis(a, b, c), b, bis(b, a, c));
}

double _distLine(V p, V a, V b) {
  final u = _sub(b, a), w = _sub(p, a);
  return (u.$1 * w.$2 - u.$2 * w.$1).abs() / _len(a, b);
}

/// 밑변 BC 위에 ∠B, ∠C 를 실제로 그어 만든 삼각형 (두 반직선의 교점).
Map<String, V> _tri(num b, num c) {
  const bb = (0.0, 0.0), cc = (1.0, 0.0);
  final a = _meet(bb, (cos(b * _d), sin(b * _d)), cc, (-cos(c * _d), sin(c * _d)));
  return {'A': a, 'B': bb, 'C': cc};
}

/// 정수 각 삼각형 전부(∠B, ∠C)와 외심 · 내심.
final List<(int, int, Map<String, V>)> _all = () {
  final out = <(int, int, Map<String, V>)>[];
  for (var b = 1; b < 179; b++) {
    for (var c = 1; b + c < 180; c++) {
      final t = _tri(b, c);
      t['O'] = _circumcenter(t['A']!, t['B']!, t['C']!);
      t['I'] = _incenter(t['A']!, t['B']!, t['C']!);
      out.add((b, c, t));
    }
  }
  return out;
}();

double _m(Map<String, V> t, String name) => _ang(t[name[0]]!, t[name[1]]!, t[name[2]]!);

/// 조건에 맞는 모든 정수 각 삼각형에서 [ask] 를 재어 하나로 정해지면 그 값.
int _search(Map<String, int> given, String ask, {bool acute = false}) {
  final got = <int>{};
  for (final (b, c, t) in _all) {
    if (acute && (b >= 90 || c >= 90 || b + c <= 90)) continue;
    if (given.entries.every((e) => (_m(t, e.key) - e.value).abs() < 1e-6)) got.add(_m(t, ask).round());
  }
  if (got.length != 1) throw StateError('해가 하나가 아님 $given → $got');
  return got.single;
}

int _n(String s) => int.parse(s);

/// 화면 글만 보고 다시 푼다. 맞으면 null, 다르면 이유.
String? _verify(ElemProblem p) {
  final s = p.prompt;
  RegExpMatch? m(String re) => RegExp(re).firstMatch(s);
  String? numIs(num v) => (v - double.parse(p.answer)).abs() < 1e-6 ? null : '계산 $v';
  RegExpMatch? x;

  // ── 이등변삼각형
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC에서 ∠A = (\d+)°일 때, ∠([BC])의 크기는')) != null) {
    final a = _n(x![1]!);
    final t = {'A': (0.0, 1 / tan(a / 2 * _d)), 'B': (-1.0, 0.0), 'C': (1.0, 0.0)};
    return numIs(_m(t, x[2] == 'B' ? 'ABC' : 'ACB'));
  }
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC에서 ∠B = (\d+)°일 때, ∠A의 크기는')) != null) {
    final b = _n(x![1]!);
    final t = {'A': (0.0, tan(b * _d)), 'B': (-1.0, 0.0), 'C': (1.0, 0.0)};
    return numIs(_m(t, 'BAC'));
  }
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC에서 ∠A = (\d+)°이고, 변 BC의 연장선 위에 점 D를 잡았어요. ∠ACD의 크기는')) != null) {
    final a = _n(x![1]!);
    final t = {'A': (0.0, 1 / tan(a / 2 * _d)), 'B': (-1.0, 0.0), 'C': (1.0, 0.0), 'D': (3.0, 0.0)};
    return numIs(_m(t, 'ACD'));
  }
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC에서 ∠A의 이등분선이 변 BC와 만나는 점을 D라 할 때, ∠B = (\d+)°이면 ∠BAD의 크기는')) != null) {
    final b = _n(x![1]!);
    final t = {'A': (0.0, tan(b * _d)), 'B': (-1.0, 0.0), 'C': (1.0, 0.0)};
    final u = _unit(_sub(t['B']!, t['A']!)), w = _unit(_sub(t['C']!, t['A']!));
    t['D'] = _meet(t['A']!, (u.$1 + w.$1, u.$2 + w.$2), t['B']!, (1, 0));
    return numIs(_m(t, 'BAD'));
  }
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC에서 ∠A = (\d+)°이고, ∠A의 이등분선이 변 BC와 만나는 점을 D라 해요. BC = (\d+) cm일 때, BD의 길이는')) != null) {
    final a = _n(x![1]!), bc = _n(x[2]!);
    final t = {'A': (0.0, bc / 2 / tan(a / 2 * _d)), 'B': (-bc / 2, 0.0), 'C': (bc / 2, 0.0)};
    final u = _unit(_sub(t['B']!, t['A']!)), w = _unit(_sub(t['C']!, t['A']!));
    final dd = _meet(t['A']!, (u.$1 + w.$1, u.$2 + w.$2), t['B']!, (1, 0));
    return numIs(_len(t['B']!, dd));
  }
  if ((x = m(r'^∠B와 ∠C의 크기가 같은 삼각형 ABC에서 변 AB의 길이는 (\d*)x ([+−]) (\d+), 변 AC의 길이는 (\d*)x ([+−]) (\d+)일 때, x의 값은')) != null) {
    int k(String g) => g.isEmpty ? 1 : _n(g);
    final a = k(x![1]!), b = (x[2] == '−' ? -1 : 1) * _n(x[3]!), c = k(x[4]!), d = (x[5] == '−' ? -1 : 1) * _n(x[6]!);
    final v = (d - b) / (a - c);
    if (a * v + b <= 0) return '변의 길이가 양수가 아님';
    return numIs(v);
  }
  if ((x = m(r'^∠A = (\d+)°, ∠B = (\d+)°인 삼각형 ABC는 어떤 삼각형일까요')) != null) {
    final a = _n(x![1]!), b = _n(x[2]!);
    final t = _tri(b, 180 - a - b);
    final ab = _len(t['A']!, t['B']!), bc = _len(t['B']!, t['C']!), ca = _len(t['C']!, t['A']!);
    bool eq(double u, double v) => (u - v).abs() < 1e-9;
    final want = eq(ab, ca) ? 'AB = AC인 이등변삼각형' : eq(ab, bc) ? 'BA = BC인 이등변삼각형' : eq(ca, bc) ? 'CA = CB인 이등변삼각형' : '?';
    return p.answer == want ? null : '판별 $want';
  }
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC의 둘레의 길이가 (\d+) cm이고 BC = (\d+) cm일 때, AB의 길이는')) != null) {
    final per = _n(x![1]!), bc = _n(x[2]!);
    final ab = (per - bc) / 2;
    if (2 * ab <= bc) return '삼각형이 안 됨';
    return numIs(ab);
  }
  // ── 직각삼각형의 합동
  if ((x = m(r'^∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 (.+)\. 두 삼각형은 어떤 조건으로 합동일까요')) != null) {
    final g = x![1]!;
    final hyp = RegExp(r'AB = (\d+) cm, DE = (\d+) cm').firstMatch(g);
    final leg = RegExp(r'(AC|BC) = (\d+) cm, (DF|EF) = (\d+) cm').allMatches(g).toList();
    final acute = RegExp(r'∠A = (\d+)°, ∠D = (\d+)°').firstMatch(g);
    String want;
    if (hyp != null && hyp[1] == hyp[2] && acute != null && acute[1] == acute[2]) {
      want = 'RHA 합동';
    } else if (hyp != null && hyp[1] == hyp[2] && leg.length == 1 && leg[0][2] == leg[0][4]) {
      want = 'RHS 합동';
    } else if (hyp == null && leg.length == 2 && leg.every((l) => l[2] == l[4])) {
      want = 'SAS 합동';
    } else if (!g.contains('cm')) {
      want = '합동이라고 할 수 없다';
    } else {
      return '조건 해석 실패';
    }
    return p.answer == want ? null : '판별 $want';
  }
  if ((x = m(r'^∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 AB와 DE의 길이가 같고, (∠B와 ∠E의 크기가 같아요|AC와 DF의 길이가 같아요)\. (BC|AC) = (\d+) cm일 때, (EF|DF)의 길이는')) != null) {
    if (x![2] == 'AC' && x[1]!.startsWith('AC')) return '이미 같다고 한 변';
    final pair = {'BC': 'EF', 'AC': 'DF'}[x[2]];
    return pair == x[4] ? numIs(_n(x[3]!)) : '대응변 아님';
  }
  if ((x = m(r'^∠C와 ∠F가 직각인 두 직각삼각형 ABC와 DEF에서 AB와 DE의 길이가 같고, AC와 DF의 길이가 같아요\. ∠A = (\d+)°일 때, ∠E의 크기는')) != null) {
    final a = _n(x![1]!);
    final t = {'C': (0.0, 0.0), 'A': (0.0, 1.0), 'B': (tan(a * _d), 0.0)};
    return numIs(_m(t, 'ABC'));
  }
  if ((x = m(r'^∠([ABC]) = 90°인 직각삼각형 ABC에서 AB = (\d+) cm, BC = (\d+) cm, CA = (\d+) cm일 때, 빗변의 길이는')) != null) {
    final l = {'AB': _n(x![2]!), 'BC': _n(x[3]!), 'CA': _n(x[4]!)};
    final hyp = l.entries.firstWhere((e) => !e.key.contains(x![1]!));
    final legs = l.entries.where((e) => e.key.contains(x![1]!)).map((e) => e.value).toList();
    if (legs[0] * legs[0] + legs[1] * legs[1] != hyp.value * hyp.value) return '직각삼각형이 아님';
    return numIs(hyp.value);
  }
  // ── 각의 이등분선
  if ((x = m(r'^크기가 (\d+)°인 ∠XOY의 이등분선 위의 점 P에서 두 변 OX, OY에 내린 수선의 발을 각각 A, B라 할 때, PA = (\d+) cm이면 PB의 길이는')) != null) {
    final h = _n(x![1]!) / 2, pa = _n(x[2]!);
    final pp = (pa / tan(h * _d), pa.toDouble());
    return numIs(_distLine(pp, (0, 0), (cos(2 * h * _d), sin(2 * h * _d))));
  }
  if ((x = m(r'^크기가 (\d+)°인 ∠XOY의 이등분선 위의 점 P에서 변 OX에 내린 수선의 발을 A라 할 때, ∠OPA의 크기는')) != null) {
    final h = _n(x![1]!) / 2;
    final pp = (cos(h * _d), sin(h * _d));
    return numIs(_ang((0, 0), pp, (pp.$1, 0)));
  }
  if ((x = m(r'^∠XOY의 내부의 점 P에서 두 변 OX, OY에 내린 수선의 발을 각각 A, B라 하면 PA와 PB의 길이가 같아요\. ∠AOP = (\d+)°일 때, ∠XOY의 크기는')) != null) {
    final a = _n(x![1]!);
    final pp = (cos(a * _d), sin(a * _d));
    final got = [for (var th = 1; th < 180; th++) if ((_distLine(pp, (0, 0), (cos(th * _d), sin(th * _d))) - pp.$2).abs() < 1e-9 && th != 0) th];
    return got.length == 1 ? numIs(got.single) : '해 $got';
  }
  if ((x = m(r'^∠XOY의 이등분선 위의 점 P에서 두 변 OX, OY에 내린 수선의 발을 각각 A, B라 할 때, PA = (\d+) cm, OA = (\d+) cm이면 사각형 OAPB의 넓이는')) != null) {
    final pa = _n(x![1]!).toDouble(), oa = _n(x[2]!).toDouble();
    // B 는 A 를 직선 OP 에 대해 뒤집은 점.
    final u = _unit((oa, pa));
    final dot = oa * u.$1;
    final b = (2 * dot * u.$1 - oa, 2 * dot * u.$2);
    final poly = [(0.0, 0.0), (oa, 0.0), (oa, pa), b];
    var area = 0.0;
    for (var k = 0; k < 4; k++) {
      final (x1, y1) = poly[k];
      final (x2, y2) = poly[(k + 1) % 4];
      area += x1 * y2 - x2 * y1;
    }
    return numIs(area.abs() / 2);
  }
  // ── 외심
  if ((x = m(r'^점 O가 △ABC의 외심이고 OA = (\d+) cm일 때, 두 선분 OB와 OC의 길이의 합은')) != null) {
    final t = _tri(60, 70);
    final o = _circumcenter(t['A']!, t['B']!, t['C']!);
    final k = _n(x![1]!) / _len(o, t['A']!);
    return numIs((_len(o, t['B']!) + _len(o, t['C']!)) * k);
  }
  if ((x = m(r'^∠C = 90°인 직각삼각형 ABC에서 AB = (\d+) cm일 때, △ABC의 외접원의 반지름의 길이는')) != null) {
    final ab = _n(x![1]!);
    final t = {'C': (0.0, 0.0), 'A': (0.0, ab * sin(35 * _d)), 'B': (ab * cos(35 * _d), 0.0)};
    return numIs(_len(_circumcenter(t['A']!, t['B']!, t['C']!), t['C']!));
  }
  if ((x = m(r'^세 내각의 크기가 각각 (\d+)°, (\d+)°, (\d+)°인 삼각형의 외심은')) != null) {
    final a = _n(x![1]!), b = _n(x[2]!), c = _n(x[3]!);
    if (a + b + c != 180) return '세 각의 합';
    final t = _tri(b, c);
    final o = _circumcenter(t['A']!, t['B']!, t['C']!);
    V mid(V u, V v) => ((u.$1 + v.$1) / 2, (u.$2 + v.$2) / 2);
    final onSide = [mid(t['A']!, t['B']!), mid(t['B']!, t['C']!), mid(t['C']!, t['A']!)].any((q) => _len(o, q) < 1e-9);
    final where = onSide ? '빗변의 중점' : (_inside(o, t) ? '삼각형의 내부' : '삼각형의 외부');
    return p.answer == where ? null : '위치 $where';
  }
  final angs = <String, int>{
    for (final g in RegExp(r'∠([A-Z]{1,3}) = (\d+)°').allMatches(s.split('일 때')[0])) g[1]!.length == 1 ? 'CAB ABC BCA'.split(' ')['ABC'.indexOf(g[1]!)] : g[1]!: _n(g[2]!),
  };
  final ask = RegExp(r'∠([A-Z]{1,3})의 크기는').firstMatch(s)?[1];
  String full(String a) => a.length == 1 ? 'CAB ABC BCA'.split(' ')['ABC'.indexOf(a)] : a;
  if (s.startsWith('점 O가 △ABC의 외심이고') || s.startsWith('점 I가 △ABC의 내심이고') || s.startsWith('점 O와 점 I가 각각') || s.contains('외심이고 ∠A')) {
    if (s.contains('□')) {
      final target = RegExp(r'∠([A-Z]{3}) = □°').firstMatch(s)![1]!;
      return numIs(_search(angs, target, acute: target == 'BOC'));
    }
    if (ask != null && angs.isNotEmpty) {
      final usesO = angs.keys.any((k) => k.contains('O')) || ask.contains('O');
      return numIs(_search(angs, full(ask), acute: usesO));
    }
  }
  // ── 내접원
  if ((x = m(r'^∠C = 90°인 직각삼각형 ABC에서 BC = (\d+) cm, CA = (\d+) cm, AB = (\d+) cm일 때, 내접원의 반지름의 길이는')) != null) {
    final a = _n(x![1]!), b = _n(x[2]!), c = _n(x[3]!);
    if (a * a + b * b != c * c) return '직각 아님';
    final t = {'C': (0.0, 0.0), 'B': (a.toDouble(), 0.0), 'A': (0.0, b.toDouble())};
    final i = _incenter(t['A']!, t['B']!, t['C']!);
    return numIs(_distLine(i, t['A']!, t['B']!));
  }
  if ((x = m(r'^점 I가 △ABC의 내심이고 내접원의 반지름의 길이가 (\d+) cm, △ABC의 둘레의 길이가 (\d+) cm일 때, △ABC의 넓이는')) != null) {
    // 같은 반지름 · 둘레의 직각삼각형을 찾아 넓이를 직접 잰다(세 변이 정수).
    final r = _n(x![1]!), per = _n(x[2]!);
    for (var a = 1; a < per; a++) {
      for (var b = 1; a + b < per; b++) {
        final c = per - a - b;
        if (a * a + b * b != c * c) continue;
        final t = {'C': (0.0, 0.0), 'B': (a.toDouble(), 0.0), 'A': (0.0, b.toDouble())};
        if ((_distLine(_incenter(t['A']!, t['B']!, t['C']!), t['A']!, t['B']!) - r).abs() < 1e-9) return numIs(a * b / 2);
      }
    }
    return '그런 삼각형 없음';
  }
  if ((x = m(r'^점 I가 △ABC의 내심이고 △ABC의 넓이가 (\d+) cm², 둘레의 길이가 (\d+) cm일 때, 내접원의 반지름의 길이는')) != null) {
    final area = _n(x![1]!), per = _n(x[2]!);
    for (var a = 1; a < per; a++) {
      for (var b = 1; a + b < per; b++) {
        final c = per - a - b;
        if (a * a + b * b != c * c || a * b != 2 * area) continue;
        final t = {'C': (0.0, 0.0), 'B': (a.toDouble(), 0.0), 'A': (0.0, b.toDouble())};
        return numIs(_distLine(_incenter(t['A']!, t['B']!, t['C']!), t['A']!, t['B']!));
      }
    }
    return '그런 삼각형 없음';
  }
  if ((x = m(r'^△ABC의 내접원이 세 변 AB, BC, CA와 만나는 점을 각각 D, E, F라 할 때, AB = (\d+) cm, BC = (\d+) cm, CA = (\d+) cm이면 (AD|BE|CF)의 길이는')) != null) {
    final c = _n(x![1]!).toDouble(), a = _n(x[2]!).toDouble(), b = _n(x[3]!).toDouble();
    final px = (c * c + a * a - b * b) / (2 * a);
    final t = {'A': (px, sqrt(c * c - px * px)), 'B': (0.0, 0.0), 'C': (a, 0.0)};
    final i = _incenter(t['A']!, t['B']!, t['C']!);
    V foot(V q, V u, V v) {
      final d = _unit(_sub(v, u));
      final k = (q.$1 - u.$1) * d.$1 + (q.$2 - u.$2) * d.$2;
      return (u.$1 + k * d.$1, u.$2 + k * d.$2);
    }

    final len = switch (x[4]) {
      'AD' => _len(t['A']!, foot(i, t['A']!, t['B']!)),
      'BE' => _len(t['B']!, foot(i, t['B']!, t['C']!)),
      _ => _len(t['C']!, foot(i, t['C']!, t['A']!)),
    };
    return numIs(len);
  }
  // ── 응용
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC에서 변 BC의 연장선 위에 CD의 길이가 CA의 길이와 같도록 점 D를 잡았어요\. ∠B = (\d+)°일 때, ∠ADC의 크기는')) != null) {
    final b = _n(x![1]!);
    final t = {'A': (0.0, tan(b * _d)), 'B': (-1.0, 0.0), 'C': (1.0, 0.0)};
    t['D'] = (1 + _len(t['A']!, t['C']!), 0);
    return numIs(_m(t, 'ADC'));
  }
  if ((x = m(r'^AB = AC인 이등변삼각형 ABC의 변 AC 위에 BD의 길이가 BC의 길이와 같도록 점 D를 잡았어요\. ∠A = (\d+)°일 때, ∠ABD의 크기는')) != null) {
    final a = _n(x![1]!);
    final t = {'A': (0.0, 1 / tan(a / 2 * _d)), 'B': (-1.0, 0.0), 'C': (1.0, 0.0)};
    // 직선 AC 위에서 B 까지의 거리가 BC(=2)인 점 중 C 가 아닌 것(이분법).
    final ac = _sub(t['A']!, t['C']!);
    double f(double k) => _len(t['B']!, (1 + k * ac.$1, k * ac.$2)) - 2;
    var lo = 1e-6, hi = 1.0;
    if (f(lo) * f(hi) > 0) return 'D가 변 AC 위에 없음';
    for (var k = 0; k < 200; k++) {
      final mid = (lo + hi) / 2;
      if (f(lo) * f(mid) <= 0) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    t['D'] = (1 + lo * ac.$1, lo * ac.$2);
    return numIs(_m(t, 'ABD'));
  }
  if ((x = m(r'^∠C = 90°인 직각삼각형 ABC에서 BC = (\d+) cm, CA = (\d+) cm, AB = (\d+) cm이고 점 O가 외심일 때, △OBC의 넓이는')) != null) {
    final a = _n(x![1]!).toDouble(), b = _n(x[2]!).toDouble();
    final o = _circumcenter((0, b), (a, 0), (0, 0));
    return numIs(a * o.$2 / 2);
  }
  if ((x = m(r'^∠C = 90°인 직각삼각형 ABC에서 BC = (\d+) cm, CA = (\d+) cm, AB = (\d+) cm일 때, 외접원의 반지름의 길이와 내접원의 반지름의 길이의 합은')) != null) {
    final a = _n(x![1]!).toDouble(), b = _n(x[2]!).toDouble();
    final A = (0.0, b), B = (a, 0.0), C = (0.0, 0.0);
    return numIs(_len(_circumcenter(A, B, C), C) + _distLine(_incenter(A, B, C), A, B));
  }
  return '모르는 문항';
}

bool _inside(V p, Map<String, V> t) {
  double cr(V a, V b, V c) => (b.$1 - a.$1) * (c.$2 - a.$2) - (b.$2 - a.$2) * (c.$1 - a.$1);
  final a = t['A']!, b = t['B']!, c = t['C']!;
  final s1 = cr(a, b, p), s2 = cr(b, c, p), s3 = cr(c, a, p);
  return (s1 > 0 && s2 > 0 && s3 > 0) || (s1 < 0 && s2 < 0 && s3 < 0);
}

Iterable<(ElemStage, ElemProblem)> _allProblems(int seeds) sync* {
  final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-triangle');
  for (final t in u.allTrees) {
    for (final s in t.stages) {
      for (var seed = 0; seed < seeds; seed++) {
        for (final p in s.buildSet(Random(seed * 13 + 5), count: 30)) {
          yield (s, p);
        }
      }
    }
  }
}

dynamic _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<Object>().first;

/// 그림이 실제 모양과 맞는지: 각 표시 · 직각 표시 · 같은 길이 표시 · 길이 비율 · 외접원/내접원.
String? _figureProblem(ElemGeoFigure f) {
  final pts = {for (final (n, x, y) in f.points) n: (x, y)};
  for (final n in [...f.polygon, for (final s in f.segments) ...[s.$1, s.$2], for (final s in f.dashed) ...[s.$1, s.$2], ...f.dots]) {
    if (!pts.containsKey(n)) return '없는 점 $n';
  }
  double ang(String a, String b, String c) => _ang(pts[a]!, pts[b]!, pts[c]!);
  for (final (a, b, c, label) in f.angles) {
    final m = RegExp(r'^(\d+)°$').firstMatch(label);
    if (m != null && (ang(a, b, c) - int.parse(m[1]!)).abs() > 0.6) return '∠$a$b$c 표시 $label, 실제 ${ang(a, b, c).toStringAsFixed(1)}';
  }
  for (final (a, b, c) in f.rightAngles) {
    if ((ang(a, b, c) - 90).abs() > 0.6) return '직각 표시 ∠$a$b$c 실제 ${ang(a, b, c).toStringAsFixed(1)}';
  }
  final byCount = <int, List<double>>{};
  for (final (a, b, k) in f.ticks) {
    byCount.putIfAbsent(k, () => []).add(_len(pts[a]!, pts[b]!));
  }
  for (final e in byCount.entries) {
    final l = e.value;
    if (l.any((v) => (v - l.first).abs() > l.first * 0.01)) return '같은 길이 표시 ${e.key}: $l';
  }
  final ratios = <double>[];
  for (final (a, b, label) in f.sideLabels) {
    final m = RegExp(r'^(\d+) cm$').firstMatch(label);
    if (m != null) ratios.add(int.parse(m[1]!) / _len(pts[a]!, pts[b]!));
  }
  if (ratios.length >= 2 && ratios.any((r) => (r - ratios.first).abs() > ratios.first * 0.02)) return '길이 비율이 다름 $ratios';
  if (f.polygon.length == 3) {
    final [a, b, c] = [for (final n in f.polygon) pts[n]!];
    final shared = f.circles.map((c) => c.$1).toSet().length < f.circles.length; // 한 중심에 두 원(정삼각형)
    for (final (center, r) in f.circles) {
      final o = pts[center]!;
      final outer = [a, b, c].every((v) => (_len(o, v) - r).abs() < 0.02 * r);
      final inner = [(a, b), (b, c), (c, a)].every((e) => (_distLine(o, e.$1, e.$2) - r).abs() < 0.02 * r);
      if (!outer && !inner) return '원 $center 이 외접원도 내접원도 아님';
      if (shared) continue;
      if (center == 'O' && !outer) return '외심 원이 꼭짓점을 지나지 않음';
      if (center == 'I' && !inner) return '내심 원이 세 변에 접하지 않음';
    }
    if (pts.containsKey('O') && f.dots.contains('O') && f.polygon.join() == 'ABC') {
      final o = _circumcenter(a, b, c);
      if (_len(o, pts['O']!) > 0.05) return '점 O가 외심이 아님';
    }
    if (pts.containsKey('I') && f.dots.contains('I') && f.polygon.join() == 'ABC') {
      final i = _incenter(a, b, c);
      if (_len(i, pts['I']!) > 0.05) return '점 I가 내심이 아님';
    }
  }
  return null;
}

String? _numJosa(String text) {
  final re = RegExp(r'(\d)(을|를|이|가|은|는|과|와)(?![가-힣])');
  for (final m in re.allMatches(text)) {
    final d = int.parse(m[1]!);
    final jong = const [true, true, false, true, false, false, true, true, true, false][d];
    final j = m[2]!;
    final ok = switch (j) { '을' || '이' || '은' || '과' => jong, _ => !jong };
    if (!ok) return m[0];
  }
  return null;
}

void main() {
  test('삼각형의 성질: 단원 · 트리 · 성취기준 · 기존 레벨 연결', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    final u = units['m2-triangle']!;
    expect(u.title, '삼각형의 성질');
    expect(u.term, 2);
    expect(u.trees.map((t) => t.id), ['중2-삼각형-01', '중2-삼각형-02', '중2-삼각형-03', '중2-삼각형-04']);
    expect(u.applied.id, '중2-삼각형-응용');
    expect(u.achievementCodes, ['9수03-09', '9수03-10']);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), {
      'M-GEO-18', 'M-GEO-19', 'M-GEO-20', 'M-GEO-21', 'M-GEO-15', 'M-GEO-61', //
      'M-GEO-22', 'M-GEO-23', 'M-GEO-24', 'M-GEO-25', 'M-GEO-27', 'M-GEO-28', 'M-GEO-29', 'M-GEO-81',
    });
    expect(mine.toSet().length, mine.length);
    final others = {
      for (final g in [7, 8])
        for (final o in ElemCourses.forGrade(g)!.units)
          if (o.id != 'm2-triangle') for (final t in o.allTrees) ...t.legacyLevelIds
    };
    expect(mine.where(others.contains), isEmpty);
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
      expect(t.screens.length, inInclusiveRange(4, 8), reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf('m2-triangle').map((e) => e.label), ['중1 작도와 합동', '중1 기본 도형']);
  });

  test('정답 전수 대조: 화면 글의 수로 삼각형을 직접 만들어 잰다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in _allProblems(4)) {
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

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-triangle');
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (final n in ElemStage.countOptions) {
          for (var seed = 0; seed < 8; seed++) {
            final set = s.buildSet(Random(seed * 31 + n), count: n);
            expect(set.length, n, reason: '${s.id} $n문제');
            expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            // 그림만 다르고 글이 같은 문항도 없게.
            expect(set.map((p) => '${p.prompt}|${p.choices}').toSet().length, n, reason: '${s.id} $n문제 글 중복');
          }
        }
      }
    }
  });

  test('수는 깔끔하게: 정수 각 · 정수 길이, 화면 글과 조사', () {
    for (final (s, p) in _allProblems(3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\d\.\d').hasMatch(all), isFalse, reason: '${s.id}: $all');
      expect(RegExp(r'(?<![\d])0°|−\d+°').hasMatch(p.prompt), isFalse, reason: '${s.id} 0° 또는 음수 각: ${p.prompt}');
      for (final t in shown) {
        expect(_numJosa(t), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
      expect(RegExp(r'M-GEO|M2-TRI|중2-삼각형').hasMatch(all), isFalse, reason: '내부 코드');
    }
  });

  test('그림: 위치 판별 · 시간 단축 말고는 모두 그림이 있고, 그림의 각 · 길이 · 원이 실제 모양과 맞는다', () {
    var n = 0;
    for (final (s, p) in _allProblems(3)) {
      final textOnly = p.prompt.startsWith('세 내각의 크기가 각각') || s.id.endsWith('speed');
      expect(p.figure != null, !textOnly, reason: '${s.id} ${p.prompt}');
      final f = p.figure;
      if (f == null) continue;
      expect(f, isA<ElemGeoFigure>());
      final why = _figureProblem(f as ElemGeoFigure);
      expect(why, isNull, reason: '${s.id} ${p.prompt}');
      // 답을 그림에 미리 적어 두지 않는다.
      if (!p.isChoice) {
        expect(f.angles.any((a) => a.$4 == '${p.answer}°' && !p.prompt.contains('${p.answer}°')), isFalse, reason: '${s.id} 답이 그림에: ${p.prompt}');
      }
      n++;
    }
    expect(n, greaterThan(1000));
  });

  test('개념 원고: 트리마다 왜 그런지 대화 · 오개념 · 확인 문제 · 그림이 모두 맞는다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-triangle');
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
          expect(_figureProblem(f), isNull, reason: '${t.id} ${st.title}');
        }
        expect(st.beats.where((b) => b.prompt != null).length, 1, reason: '${t.id} ${st.title} 확인 문제');
      }
    }
    expect(whys, greaterThanOrEqualTo(10));
  });

  test('읽어주기: 기호를 우리말로, 어색한 기호 없이', () {
    expect(elemSpeechText('점 O가 △ABC의 외심이고 ∠A = 70°일 때, ∠BOC의 크기는?'), '점 O가 삼각형 ABC의 외심이고 각 A가 70 도일 때, 각 BOC의 크기는?');
    final weird = RegExp(r'[\\{}^…/=<>≤≥∠△°□]|  |,\s*,');
    final bad = <String>[];
    for (final (_, p) in _allProblems(2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (weird.hasMatch(spoken)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });
}
