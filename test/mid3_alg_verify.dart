// 중3 다항식 · 이차방정식 검산기: 화면 글의 식을 직접 계산해 정답을 다시 구한다(생성기 코드를 쓰지 않는다).
// 고르기는 보기마다 조건을 따져, 정답만 맞고 나머지는 모두 틀려야 한다.
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

import 'mid3_test_kit.dart';

const _pts = [(-1.7, 0.6), (0.3, -2.2), (1.9, 1.3), (2.6, -0.8), (-3.1, 2.4)];

double _e(String s, [Map<String, double> env = const {}]) => Calc.eval(s, env);

/// 두 식이 x, y 의 여러 값에서 같은지.
bool sameExpr(String a, String b, [Map<String, double> extra = const {}]) {
  for (final (x, y) in _pts) {
    final env = {...extra, 'x': x, 'y': y, 'n': x};
    if (!near(_e(a, env), _e(b, env))) return false;
  }
  return true;
}

/// f 의 계수 [a, b, c] (f 는 이차 이하인지 확인, 아니면 null).
List<double>? coefs(double Function(double) f) {
  final c = f(0), p = f(1), m = f(-1);
  final a = (p + m) / 2 - c, b = (p - m) / 2;
  for (final t in [2.0, -3.0, 0.5]) {
    if (!near(f(t), a * t * t + b * t + c)) return null;
  }
  return [a, b, c];
}

double Function(double) _side(String l, String r, [Map<String, double> env = const {}]) =>
    (x) => _e(l, {...env, 'x': x, 'n': x}) - _e(r, {...env, 'x': x, 'n': x});

/// 방정식의 실근(중근은 두 번). 이차가 아니면 null.
List<double>? eqRoots(String l, String r, [Map<String, double> env = const {}]) {
  final c = coefs(_side(l, r, env));
  if (c == null || c[0].abs() < 1e-9) return null;
  final d = c[1] * c[1] - 4 * c[0] * c[2];
  if (d < -1e-9) return [];
  final s = sqrt(max(0, d));
  return [(-c[1] - s) / (2 * c[0]), (-c[1] + s) / (2 * c[0])]..sort();
}

/// 해 글(x = … 또는 x = … · (중근) · ±)의 값들.
List<double>? answerRoots(String a, [String v = 'x']) {
  final out = <double>[];
  for (final part in a.split(' 또는 ')) {
    var t = part.trim();
    if (!t.startsWith('$v = ')) return null;
    t = t.substring(v.length + 3);
    var mult = 1;
    if (t.endsWith(' (중근)')) {
      t = t.substring(0, t.length - 5);
      mult = 2;
    }
    if (t.contains('±')) {
      if (mult == 2) return null;
      out.add(_e(t.replaceFirst('±', '+')));
      out.add(_e(t.replaceFirst('±', '−')));
    } else {
      for (var i = 0; i < mult; i++) {
        out.add(_e(t));
      }
    }
  }
  return out..sort();
}

bool sameList(List<double>? a, List<double>? b) {
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!near(a[i], b[i])) return false;
  }
  return true;
}

/// 인수분해 결과가 곱 꼴이고, 괄호 안 일차식마다 계수의 최대공약수가 1인지(끝까지 인수분해).
bool fullyFactored(String a) {
  final m = RegExp(r'^(−?\d*x?)((?:\([^()]+\))+)(\^\{2\})?$').firstMatch(a);
  if (m == null) return false;
  final parts = RegExp(r'\(([^()]+)\)').allMatches(m[2]!).map((e) => e[1]!).toList();
  for (final p in parts) {
    final c = coefs((x) => _e(p, {'x': x}));
    if (c == null || c[0].abs() > 1e-9 || c[1].abs() < 1e-9) return false;
    final b = c[1].round(), k = c[2].round();
    int g(int u, int w) => w == 0 ? u.abs() : g(w, u % w);
    if (g(b, k) != 1) return false;
  }
  return true;
}

String _sub(String e, String a) => e.replaceAll('□', '($a)');

double _rv(String s) => _e(s);

/// 한 보기(또는 친 답) [a] 가 문제 [q] 의 조건에 맞는지. 모르는 꼴이면 null.
bool? algOk(String q, String a) {
  RegExpMatch? m;
  bool rx(String p) => (m = RegExp(p).firstMatch(q)) != null;
  String g(int i) => m![i]!;

  // ── 다항식 ──
  if (rx(r'^(.+)[을를] (전개하면|간단히 하면)\?$')) return sameExpr(g(1), a);
  if (rx(r'^(.+)[을를] 인수분해하면\?$')) return sameExpr(g(1), a) && fullyFactored(a);
  if (rx(r'^(.+)[이가] 완전제곱식이 되도록 하는 (양수 |수 )□의 값은\?$')) {
    final v = _rv(a);
    if (g(2) == '양수 ' && v <= 0) return false;
    final c = coefs((x) => _e(_sub(g(1), a), {'x': x}));
    return c != null && c[0] > 0 && near(c[1] * c[1], 4 * c[0] * c[2]);
  }
  if (rx(r'^x = (.+)[가이] 이차방정식 (.+) = (.+)의 해일 때, □ 안에 알맞은 수는\?$')) {
    final x = _rv(g(1));
    return near(_e(_sub(g(2), a), {'x': x}), _e(_sub(g(3), a), {'x': x}));
  }
  if (rx(r'^(.+) = (.+)일 때, □ 안에 알맞은 (수|자연수)는\?$')) {
    if (g(3) == '자연수' && !RegExp(r'^\d+$').hasMatch(a)) return false;
    return sameExpr(_sub(g(1), a), _sub(g(2), a));
  }
  if (rx(r'^x \+ y = (\d+), xy = (\d+)일 때, (.+)의 값은\?$')) {
    final s = _rv(g(1)), p = _rv(g(2));
    final d = sqrt(s * s - 4 * p);
    return near(_e(g(3), {'x': (s + d) / 2, 'y': (s - d) / 2}), _rv(a));
  }
  if (rx(r'^x − y = (\d+), xy = (\d+)일 때, (.+)의 값은\?$')) {
    final dd = _rv(g(1)), p = _rv(g(2));
    final y = (-dd + sqrt(dd * dd + 4 * p)) / 2;
    return near(_e(g(3), {'x': y + dd, 'y': y}), _rv(a));
  }
  if (rx(r'^x \+ \{1/x\} = (\d+)일 때, (.+)의 값은\?$')) {
    final s = _rv(g(1));
    return near(_e(g(2), {'x': (s + sqrt(s * s - 4)) / 2}), _rv(a));
  }
  if (rx(r'^x = ([^,]+), y = (.+)일 때, (.+)의 값은\?$')) return near(_e(g(3), {'x': _rv(g(1)), 'y': _rv(g(2))}), _rv(a));
  if (rx(r'^x = (.+)일 때, (.+)의 값은\?$')) return near(_e(g(2), {'x': _rv(g(1))}), _rv(a));
  if (rx(r'^(?:곱셈 공식을 이용하여 |인수분해 공식을 이용하여 )?([\d^{}×−+ ]+)의 (?:값을 구하면|값은)\?$')) return near(_rv(g(1)), _rv(a));
  if (rx(r'^(.+)[을를] (?:전개했을|간단히 했을) 때 (x의 계수|상수항)[은는]\?$')) {
    final c = coefs((x) => _e(g(1), {'x': x}))!;
    return near(g(2) == '상수항' ? c[2] : c[1], _rv(a));
  }
  if (rx(r'^x\^\{2\} \+ kx \+ (\d+)[이가] \(x \+ a\)\(x \+ b\)로 인수분해될 때, k의 값 중 가장 (큰|작은) 수는\? \(단, a, b는 자연수\)$')) {
    final n = int.parse(g(1));
    final ks = [for (var u = 1; u <= n; u++) if (n % u == 0) u + n ~/ u];
    return _rv(a) == (g(2) == '큰' ? ks.reduce(max) : ks.reduce(min));
  }
  if (rx(r'^(.+) = \(ax − b\)\^\{2\}일 때, a \+ b의 값은\? \(단, a, b는 자연수\)$')) {
    final sums = <int>{};
    for (var u = 1; u <= 30; u++) {
      for (var w = 1; w <= 30; w++) {
        if (sameExpr(g(1), '(${u}x − $w)^{2}')) sums.add(u + w);
      }
    }
    return sums.length == 1 && sums.single == _rv(a);
  }
  if (rx(r'^(.+)[과와] (.+)의 공통인 인수는\?$')) {
    final c = coefs((x) => _e(a, {'x': x}));
    if (c == null || c[0].abs() > 1e-9 || c[1].abs() < 1e-9) return false;
    final r0 = -c[2] / c[1];
    return near(_e(g(1), {'x': r0}), 0) && near(_e(g(2), {'x': r0}), 0);
  }
  if (rx(r'^(.+) = (.+)일 때, a \+ b의 값은\?$')) {
    // a 는 좌변에, b 는 우변의 x 계수로만 들어간다: 상수항으로 a, x = 1 에서 b 를 구한 뒤 항등식인지 본다.
    double fa(double av) => _e(g(1), {'x': 0, 'a': av}) - _e(g(2), {'x': 0, 'b': 0});
    final av = -fa(0) / (fa(1) - fa(0));
    double gb(double bv) => _e(g(1), {'x': 1, 'a': av}) - _e(g(2), {'x': 1, 'b': bv});
    final bv = -gb(0) / (gb(1) - gb(0));
    if (!av.isFinite || !bv.isFinite || !sameExpr(g(1), g(2), {'a': av, 'b': bv})) return false;
    return near(av + bv, _rv(a));
  }
  if (rx(r'^(\{.+\})의 분모를 유리화하면\?$')) return near(_rv(g(1)), _rv(a)) && simplestForm(a) == null;
  if (rx(r'^넓이가 (.+)인 직사각형의 가로의 길이가 (.+)일 때, 세로의 길이는\?$')) return sameExpr(g(1), '(${g(2)})($a)');

  // ── 이차방정식 ──
  if (rx(r'^다음 중 x에 대한 이차방정식인 것은\?$')) {
    final s = a.split(' = ');
    if (s.length != 2) return false;
    final c = coefs(_side(s[0], s[1]));
    return c != null && c[0].abs() > 1e-9;
  }
  if (rx(r'^(.+) = (.+)[이가] x에 대한 이차방정식이 되지 않는 a의 값은\?$')) {
    final c = coefs(_side(g(1), g(2), {'a': _rv(a)}));
    final c2 = coefs(_side(g(1), g(2), {'a': _rv(a) + 1}));
    return c != null && c[0].abs() < 1e-9 && c2 != null && c2[0].abs() > 1e-9;
  }
  if (rx(r'^이차방정식 (.+) = (.+)[을를] x\^\{2\} \+ bx \+ c = 0 꼴로 나타낼 때, ([bc])의 값은\?$')) {
    final c = coefs(_side(g(1), g(2)))!;
    return near(c[0], 1) && near(g(3) == 'b' ? c[1] : c[2], _rv(a));
  }
  if (rx(r'^x의 값이 ([−\d, ]+)일 때, 이차방정식 (.+) = (.+)의 해(를 모두 고르면\?|는 모두 몇 개일까요\?)$')) {
    final xs = g(1).split(', ').map(_rv).where((x) => near(_e(g(2), {'x': x}), _e(g(3), {'x': x}))).toList()..sort();
    if (g(4).contains('몇 개')) return near(xs.length.toDouble(), _rv(a));
    final ar = answerRoots(a);
    return ar != null && sameList(ar.toSet().toList()..sort(), xs) && !a.contains('중근');
  }
  if (rx(r'^다음 중 x = (.+)[를을] 해로 갖는 이차방정식은\?$')) {
    final s = a.split(' = ');
    final x = _rv(g(1));
    return s.length == 2 && near(_e(s[0], {'x': x}), _e(s[1], {'x': x})) && coefs(_side(s[0], s[1]))![0].abs() > 1e-9;
  }
  if (rx(r'^이차방정식 (.+) = (.+)[이가] 중근을 가질 때, 양수 k의 값은\?$')) {
    final k = _rv(a);
    final r = eqRoots(g(1), g(2), {'k': k});
    return k > 0 && r != null && r.length == 2 && near(r[0], r[1]);
  }
  if (rx(r'^이차방정식 (.+) = (.+)[을를] \(x \+ p\)\^\{2\} = q 꼴로 나타낼 때, (q|p \+ q)의 값은\?$')) {
    final c = coefs(_side(g(1), g(2)))!;
    final p = c[1] / (2 * c[0]), qq = p * p - c[2] / c[0];
    return near(g(3) == 'q' ? qq : p + qq, _rv(a));
  }
  if (rx(r'^이차방정식 (.+) = (.+)의 해를 근의 공식으로 구하면 x = (.+)일 때, A의 값은\?$')) {
    final ar = answerRoots('x = ${g(3).replaceAll('A', a)}');
    return sameList(ar, eqRoots(g(1), g(2)));
  }
  if (rx(r'^이차방정식 (.+) = (.+)의 큰 근이 x = a \+ √\{b\}일 때, a \+ b의 값은\? \(단, a, b는 자연수, b는 가장 작은 자연수\)$')) {
    final big = eqRoots(g(1), g(2))!.last;
    final sums = <int>{};
    for (var u = 1; u <= 30; u++) {
      for (var w = 2; w <= 60; w++) {
        if (squareFree(w) && near(u + sqrt(w), big)) sums.add(u + w);
      }
    }
    return sums.length == 1 && sums.single == _rv(a);
  }
  if (rx(r'^이차방정식 (.+) = (.+)의 해는\?$')) return sameList(answerRoots(a), eqRoots(g(1), g(2))) && (a.contains('중근') == (eqRoots(g(1), g(2))!.length == 2 && near(eqRoots(g(1), g(2))![0], eqRoots(g(1), g(2))![1])));
  if (rx(r'^이차방정식 (.+) = (.+)의 두 근 중 (큰|작은|양수인) 근은\?$')) {
    final r = eqRoots(g(1), g(2))!;
    final v = switch (g(3)) { '큰' => r.last, '작은' => r.first, _ => r.where((t) => t > 0).single };
    return near(v, _rv(a));
  }
  if (rx(r'^이차방정식 (.+) = (.+)의 한 근이 x = (.+)일 때, (상수 a의 값|다른 한 근)은\?$')) {
    final x0 = _rv(g(3));
    // a 에 대해 일차: f(a) = L − R at x0.
    double f(double av) => _e(g(1), {'x': x0, 'a': av}) - _e(g(2), {'x': x0, 'a': av});
    final av = -f(0) / (f(1) - f(0));
    if (g(4) == '상수 a의 값') return near(av, _rv(a));
    final r = eqRoots(g(1), g(2), {'a': av})!;
    final other = near(r[0], x0) ? r[1] : r[0];
    return near(other, _rv(a));
  }
  if (rx(r'^두 근이 (.+), (.+)이고 x\^\{2\}의 계수가 (\d+)인 이차방정식을 .+ b \+ c의 값은\?$')) {
    final p = _rv(g(1)), qq = _rv(g(2)), k = _rv(g(3));
    return near(-k * (p + qq) + k * p * qq, _rv(a));
  }
  if (rx(r'^중근 x = (.+)[를을] 갖고 x\^\{2\}의 계수가 (\d+)인 이차방정식을 .+ b \+ c의 값은\?$')) {
    final p = _rv(g(1)), k = _rv(g(2));
    return near(-2 * k * p + k * p * p, _rv(a));
  }
  if (rx(r'^연속하는 두 자연수의 곱이 (\d+)일 때, 두 수 중 작은 수는\?$')) {
    final n = int.parse(g(1));
    return [for (var x = 1; x < 200; x++) if (x * (x + 1) == n) x].join() == a;
  }
  if (rx(r'^연속하는 두 자연수의 제곱의 합이 (\d+)일 때, 두 수 중 큰 수는\?$')) {
    final n = int.parse(g(1));
    return [for (var x = 1; x < 200; x++) if (x * x + (x + 1) * (x + 1) == n) x + 1].join() == a;
  }
  if (rx(r'^대각선의 개수가 (\d+)개인 다각형은 몇 각형일까요\?')) {
    final d = int.parse(g(1));
    return [for (var n = 4; n < 200; n++) if (n * (n - 3) == 2 * d) n].join() == a;
  }
  if (rx(r'^어떤 자연수를 제곱한 것은 그 수의 (\d+)배보다 (\d+)만큼 클 때, 그 자연수는\?$')) {
    final k = int.parse(g(1)), c = int.parse(g(2));
    return [for (var x = 1; x < 200; x++) if (x * x == k * x + c) x].join() == a;
  }
  if (rx(r'^가로의 길이가 세로의 길이보다 (\d+) cm 긴 직사각형의 넓이가 (\d+) cm²일 때, 세로의 길이는 몇 cm일까요\?$')) {
    final k = int.parse(g(1)), s = int.parse(g(2));
    final r = eqRoots('x(x + $k)', '$s')!.where((t) => t > 0).toList();
    return r.length == 1 && near(r.single, _rv(a));
  }
  if (rx(r'^가로 (\d+) m, 세로 (\d+) m인 .+ 넓이가 (\d+) m²가 되었어요\. 길의 폭은 몇 m일까요\?$')) {
    final w = int.parse(g(1)), h = int.parse(g(2)), s = int.parse(g(3));
    final r = eqRoots('($w − x)($h − x)', '$s')!.where((t) => t > 0 && t < h).toList();
    return r.length == 1 && near(r.single, _rv(a));
  }
  if (rx(r'^지면에서 초속 (\d+) m로 쏘아 올린 공의 x초 후의 높이\(m\)는 (.+)(?:이에요|예요)\. 공의 높이가 처음으로 (\d+) m가 되는 것은 몇 초 후일까요\?$')) {
    final r = eqRoots(g(2), g(3))!.where((t) => t > 0).toList();
    return near(r.first, _rv(a));
  }
  if (rx(r'^지면에서 초속 (\d+) m로 쏘아 올린 공의 x초 후의 높이\(m\)는 (.+)(?:이에요|예요)\. 공이 다시 지면에 떨어지는 것은 몇 초 후일까요\?$')) {
    final r = eqRoots(g(2), '0')!.where((t) => t > 1e-9).toList();
    return r.length == 1 && near(r.single, _rv(a));
  }
  return null;
}

/// 정답이 조건에 맞고, 고르기의 다른 보기는 모두 틀린지. 문제가 있으면 까닭, 없으면 null.
String? verifyAlg(ElemProblem p) {
  final a = RegExp(r'^-?\d+/\d+$').hasMatch(p.answer) ? '{${p.answer.replaceAll('-', '−')}}' : p.answer.replaceAll('-', '−');
  final ok = algOk(p.prompt, a);
  if (ok == null) return '모르는 꼴';
  if (!ok) return '정답이 조건에 맞지 않음';
  for (final c in p.choices ?? const <String>[]) {
    if (c == p.answer) continue;
    if (algOk(p.prompt, c) != false) return '다른 보기도 맞음: $c';
  }
  return null;
}
