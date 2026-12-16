// 중3 2학기 도형(삼각비 · 원의 성질) 검산기: 생성기 코드를 쓰지 않고 화면 글과 그림 좌표만으로 정답을 다시 구한다.
// - 글의 길이 · 각 · 삼각비 값이 그림에서 잰 값과 맞는지(글과 그림이 같은 도형인지) 먼저 확인하고,
// - 묻는 양(길이 · 각 · 삼각비 · 넓이 · 둘레 · 반지름 · 호의 길이 · □)을 그림에서 재거나 식을 계산해 정답과 대조한다.
// - 고르기는 맞는 보기가 정확히 하나인지 본다.
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

import 'mid2_geo_test_kit.dart';
import 'mid3_test_kit.dart';

double _trig(String f, double d) => switch (f) {
      'sin' => sin(d * deg),
      'cos' => cos(d * deg),
      _ => (d - 90).abs() < 1e-9 ? double.infinity : tan(d * deg),
    };

/// sin 30° 같은 삼각비 값을 수로 바꾸고 cm · ° 등을 지운 뒤 계산한다.
double evalG(String e, [Map<String, double> env = const {}]) {
  var t = e.replaceAllMapped(RegExp(r'(sin|cos|tan) (\d+)°'), (m) => '(${_trig(m[1]!, double.parse(m[2]!)).toStringAsFixed(15)})');
  t = t.replaceAll(RegExp(r'\s*(cm²|cm|m)\b'), '').replaceAll('°', '');
  return ev(t, env);
}

bool _close(double a, double b) => (a - b).abs() < 1e-3 * (1 + b.abs());

/// 그림 정보.
class _G {
  _G(this.f) : pts = {for (final (n, x, y) in f.points) n: (x, y)};
  final ElemGeoFigure f;
  final Map<String, V> pts;

  bool has(String s) => s.split('').every(pts.containsKey);
  double seg(String s) => len(pts[s[0]]!, pts[s[1]]!);
  double ang3(String s) => angOf(pts, s);

  /// ∠X: 다각형에서 X 의 이웃 두 점으로 잰다.
  double? angAt1(String x) {
    final poly = f.polygon;
    final k = poly.indexOf(x);
    if (k < 0) return null;
    final a = poly[(k + poly.length - 1) % poly.length], b = poly[(k + 1) % poly.length];
    return angAt(pts[a]!, pts[x]!, pts[b]!);
  }

  double? angle(String name) => name.length == 3 ? (has(name) ? ang3(name) : null) : (name.length == 1 ? angAt1(name) : null);

  /// 'x' 로 표시한 각.
  double? xAngle() {
    for (final (a, b, c, l) in f.angles) {
      if (l == 'x') return ang3('$a$b$c');
    }
    return null;
  }

  String? xSide() {
    for (final (a, b, l) in f.sideLabels) {
      if (RegExp(r'^x( cm| m)?$').hasMatch(l)) return '$a$b';
    }
    return null;
  }

  double get polyArea => area([for (final n in f.polygon) pts[n]!]);
  double get perimeter => [for (var k = 0; k < f.polygon.length; k++) len(pts[f.polygon[k]]!, pts[f.polygon[(k + 1) % f.polygon.length]]!)].reduce((a, b) => a + b);
}

/// 글에 나온 「XY = 값 cm」 · 「길이가 값 cm인 현 XY」 들.
List<(String, double)> _lengths(String q) {
  final out = <(String, double)>[];
  const val = r'(\d+(?:\.\d+)?|\d*√\{\d+\})';
  for (final m in RegExp('([A-Z]{2}) = $val (cm|m)(?!²)').allMatches(q)) {
    out.add((m[1]!, evalG(m[2]!)));
  }
  for (final m in RegExp('길이가 $val (cm|m)인 현 ([A-Z]{2})').allMatches(q)) {
    out.add((m[3]!, evalG(m[1]!)));
  }
  for (final m in RegExp('거리 ([A-Z]{2})이 $val (cm|m)').allMatches(q)) {
    out.add((m[1]!, evalG(m[2]!)));
  }
  // 「AB = AC = 6 cm」의 앞쪽 AB 도.
  for (final m in RegExp('([A-Z]{2}) = ([A-Z]{2}) = $val (cm|m)').allMatches(q)) {
    out.add((m[1]!, evalG(m[3]!)));
  }
  return out;
}

String? verifyGeo3(ElemProblem p) {
  final q = p.prompt;
  final ch = p.choices;
  double val(String s) => evalG(RegExp(r'^-?\d+/\d+$').hasMatch(s) ? '{${s.replaceAll('-', '−')}}' : s.replaceAll('-', '−'));

  /// 목표값과 정답(고르기면 정확히 하나) 대조.
  String? check(double target, [double Function(String c)? of]) {
    final f = of ?? val;
    if (ch != null) {
      final ok = [for (final c in ch) if (_close(f(c), target)) c];
      if (ok.length != 1) return '맞는 보기 $ok (목표 $target)';
      return ok.single == p.answer ? null : '정답 ${p.answer}, 맞는 보기 ${ok.single}';
    }
    final a = f(p.answer);
    return _close(a, target) ? null : '정답 ${p.answer} = $a, 계산 $target';
  }

  final fig = p.figure;
  RegExpMatch? m;

  // ── 그림 없는 삼각비 계산 ──
  if (fig == null) {
    if ((m = RegExp(r'^예각 x에 대하여 (sin|cos|tan) x = (.+?)[을를] 만족하는 x의 크기는 몇 도일까요\?$').firstMatch(q)) != null) {
      final v = evalG(m![2]!);
      final sols = [for (var x = 1; x < 90; x++) if (_close(_trig(m[1]!, x.toDouble()), v)) x];
      if (sols.length != 1) return '해 $sols';
      return check(sols.single.toDouble());
    }
    if ((m = RegExp(r'^예각 A에 대하여 ∠A = x ([+−]) (\d+)°이고 (sin|cos|tan) A = (.+?)일 때, x의 값은\?$').firstMatch(q)) != null) {
      final sh = (m![1] == '+' ? 1 : -1) * int.parse(m[2]!);
      final v = evalG(m[4]!);
      // 예각 A = x + sh 인 자연수 x.
      final sols = [for (var a = 1; a < 90; a++) if (a - sh > 0 && _close(_trig(m[3]!, a.toDouble()), v)) a - sh];
      if (sols.length != 1) return '해 $sols';
      return check(sols.single.toDouble());
    }
    if ((m = RegExp(r'^다음 중 값이 (.+)인 것은\?$').firstMatch(q)) != null) {
      return check(evalG(m![1]!), evalG);
    }
    if ((m = RegExp(r'^(.+)의 값은\?$').firstMatch(q)) != null) {
      return check(evalG(m![1]!));
    }
    return '모르는 글(그림 없음): $q';
  }
  if (fig is! ElemGeoFigure) return '그림 종류 ${fig.runtimeType}';
  final g = _G(fig);
  final circle = fig.circles.isEmpty ? null : fig.circles.first;

  // ── 글과 그림이 같은 도형인지: 축척 ──
  final lens = [for (final (s, v) in _lengths(q)) if (g.has(s)) (s, v)];
  double? scale;
  for (final (s, v) in lens) {
    final k = v / g.seg(s);
    if (scale == null) {
      scale = k;
    } else if (!_close(k, scale)) {
      return '길이 비율이 글과 다름: $s = $v';
    }
  }
  // 그림의 길이 표시로 축척(글에 길이가 없을 때).
  if (scale == null) {
    for (final (a, b, l) in fig.sideLabels) {
      final mm = RegExp(r'^(\d+(?:\.\d+)?|\d*√\{\d+\}) (cm|m)$').firstMatch(l);
      if (mm != null) {
        scale = evalG(mm[1]!) / g.seg('$a$b');
        break;
      }
    }
  }
  // 반지름 · 호의 길이로 축척.
  if (circle != null && (m = RegExp(r'반지름의 길이가 (\d+) cm').firstMatch(q)) != null) {
    final k = int.parse(m![1]!) / circle.$2;
    if (scale != null && !_close(k, scale)) return '반지름 비율이 다름';
    scale ??= k;
  }
  if (circle != null && (m = RegExp(r'호 ([A-Z])([A-Z])의 길이가 (\d+) cm').firstMatch(q)) != null) {
    scale = int.parse(m![3]!) / (circle.$2 * g.ang3('${m[1]}${circle.$1}${m[2]}') * deg);
  }
  // 그림의 길이 표시도 같은 축척인지.
  for (final (a, b, l) in fig.sideLabels) {
    final mm = RegExp(r'^(\d+(?:\.\d+)?|\d*√\{\d+\}) (cm|m)$').firstMatch(l);
    if (mm != null && scale != null && !_close(evalG(mm[1]!), g.seg('$a$b') * scale)) return '그림 길이 표시 $a$b = $l 이 축척과 다름';
  }

  // ── 글의 각 · 삼각비 값이 그림과 맞는지 ──
  for (final mm in RegExp(r'∠([A-Z]{1,3}) = (\d+)°(?! [−+×÷])').allMatches(q)) {
    final a = g.angle(mm[1]!);
    if (a != null && (a - int.parse(mm[2]!)).abs() > 0.6) return '∠${mm[1]} 글 ${mm[2]}°, 그림 ${a.toStringAsFixed(1)}°';
  }
  for (final mm in RegExp(r'(sin|cos|tan) ([A-Z]) = (\{\d+/\d+\}|\d+)').allMatches(q)) {
    final a = g.angle(mm[2]!);
    if (a == null) return '각 ${mm[2]} 없음';
    if (!_close(_trig(mm[1]!, a), evalG(mm[3]!))) return '${mm[0]} 이 그림과 다름';
  }
  for (final mm in RegExp(r'([A-Z]{2}) ⊥ ([A-Z]{2})').allMatches(q)) {
    final s1 = mm[1]!, s2 = mm[2]!;
    if (!g.has(s1 + s2)) continue;
    final u = vSub(g.pts[s1[1]]!, g.pts[s1[0]]!), w = vSub(g.pts[s2[1]]!, g.pts[s2[0]]!);
    final cosv = (u.$1 * w.$1 + u.$2 * w.$2) / (g.seg(s1) * g.seg(s2));
    if (cosv.abs() > 0.005) return '$s1 ⊥ $s2 아님';
  }
  // 원 위의 점(원 밖의 점 P · 외접 사각형의 꼭짓점 · 접선 위의 점은 뺀다).
  if (circle != null && circle.$1 == 'O' && !q.contains('외접')) {
    final o = g.pts['O']!;
    final skip = {'O', 'M', 'N', 'H', 'S', 'T', 'E', if (q.contains('그은')) 'P', if (q.contains('교점')) 'P'};
    for (final n in g.pts.keys) {
      if (skip.contains(n) || !RegExp('[A-DPQ]').hasMatch(n)) continue;
      if ((len(o, g.pts[n]!) - circle.$2).abs() > 5e-3 * (1 + circle.$2)) return '점 $n 이 원 위에 있지 않음';
    }
  }
  // 접선: OA ⊥ PA, OB ⊥ PB / ST ⊥ OA.
  if (q.contains('그은') && q.contains('접선') && g.has('OPA')) {
    if ((g.ang3('OAP') - 90).abs() > 0.1) return '접선 PA가 반지름에 수직이 아님';
    if (g.has('B') && (g.ang3('OBP') - 90).abs() > 0.1) return '접선 PB가 반지름에 수직이 아님';
  }
  if (q.contains('직선 ST는') && g.has('STA') && circle != null) {
    final o = circle.$1;
    if ((distLine(g.pts[o]!, g.pts['S']!, g.pts['T']!) - circle.$2).abs() > 5e-3 * (1 + circle.$2)) return 'ST가 접선이 아님';
  }
  // 외접 사각형 · 내접원: 원의 중심에서 각 변까지의 거리 = 반지름.
  if (circle != null && (q.contains('외접') || q.contains('내접원'))) {
    final c = g.pts[circle.$1]!;
    final poly = fig.polygon;
    for (var k = 0; k < poly.length; k++) {
      final d = distLine(c, g.pts[poly[k]]!, g.pts[poly[(k + 1) % poly.length]]!);
      if ((d - circle.$2).abs() > 5e-3 * (1 + circle.$2)) return '변 ${poly[k]}${poly[(k + 1) % poly.length]}이 원에 접하지 않음';
    }
  }
  // 호의 비 → 원주각의 비.
  if ((m = RegExp(r'호 AB : 호 BC : 호 CA = (\d+) : (\d+) : (\d+)').firstMatch(q)) != null) {
    final ps = [for (var k = 1; k <= 3; k++) int.parse(m![k]!)];
    final as = [g.ang3('ACB'), g.ang3('BAC'), g.ang3('CBA')];
    final n = ps.reduce((a, b) => a + b);
    for (var k = 0; k < 3; k++) {
      if (!_close(as[k], 180 * ps[k] / n)) return '호의 비가 그림과 다름';
    }
  }
  // 두 원주각을 준 호의 길이: 각이 그림과 맞는지는 위에서 보았다.

  T need<T>(T? v, String what) => v ?? (throw StateError('$what 없음'));
  final sc = scale;
  double length(String s) => g.seg(s) * need(sc, '축척');

  // ── 묻는 양 ──
  if ((m = RegExp(r'눈높이가 (\d+(?:\.\d+)?) m인 사람이 건물에서 (\d+) m 떨어진 곳에서 건물의 꼭대기를 올려본각의 크기가 (\d+)°').firstMatch(q)) != null) {
    return check(double.parse(m![1]!) + int.parse(m[2]!) * _trig('tan', double.parse(m[3]!)));
  }
  if (q.contains('□')) {
    // 등식 「… □ … = 값」 또는 「넓이는 …□…예요」 · 「∠XYZ = …□…예요」.
    if ((m = RegExp(r'일 때, (.*□.*) = ([^=]+?)에서 □ 안에').firstMatch(q)) != null) {
      final lhs = m![1]!, rhs = evalG(m[2]!);
      // □ 는 그림의 길이.
      double side(String c) => evalG(lhs, {'□': val(c)});
      return check(rhs, side);
    }
    if ((m = RegExp(r'넓이는 (.*□.*)예요').firstMatch(q)) != null) {
      final e = m![1]!;
      final target = g.polyArea * pow(need(sc, '축척'), 2);
      return check(target, (c) => evalG(e.replaceAll('□', '($c)')));
    }
    if ((m = RegExp(r'(∠[A-Z]{3}) = ([^=]*□[^=]*?)°?예요').firstMatch(q)) != null) {
      final a = g.ang3(m![1]!.substring(1));
      final e = m[2]!;
      return check(a, (c) => evalG(e, {'□': val(c)}));
    }
    if ((m = RegExp(r'(∠[A-Z]{3}) = ([^=]*□[^=]*?)°에서').firstMatch(q)) != null) {
      final a = g.ang3(m![1]!.substring(1));
      final e = m[2]!;
      return check(a, (c) => evalG(e, {'□': val(c)}));
    }
    // 그림에서 □ 로 표시한 각(재어 본 값).
    double? boxAng() {
      for (final (a, b, c, l) in g.f.angles) {
        if (l == '□') return g.ang3('$a$b$c');
      }
      return null;
    }
    // 「… □° = N°예요」: 등식을 풀고, □ 가 그림의 □ 각과 같은지도 본다.
    if ((m = RegExp(r'이니까 ([^=]*□[^=]*?)°? = (\d+)°예요').firstMatch(q)) != null) {
      final e = m![1]!.replaceAll('°', ''), rhs = double.parse(m[2]!);
      final bad = check(rhs, (c) => evalG(e, {'□': val(c)}));
      if (bad != null) return bad;
      final ba = boxAng();
      return ba == null ? null : check(ba);
    }
    // 「∠XYZ = 식 = □°일 때」: 식의 값과 그림에서 잰 각이 모두 □ 와 같은지 본다.
    if ((m = RegExp(r'(∠[A-Z]{3}) = ([^=□]+) = □°일 때').firstMatch(q)) != null) {
      final a = g.ang3(m![1]!.substring(1));
      final bad = check(evalG(m[2]!.replaceAll('°', '')));
      return bad ?? check(a);
    }
    return '모르는 □ 글: $q';
  }
  if ((m = RegExp(r'([A-Z])를 기준각으로 할 때, (높이|밑변)[은는]\?').firstMatch(q)) != null) {
    final x = m![1]!;
    final (ra, rb, rc) = fig.rightAngles.first;
    final r0 = rb;
    final tri = fig.polygon;
    final other = tri.firstWhere((n) => n != x && n != r0);
    final want = m[2] == '높이' ? {r0, other} : {r0, x};
    if (ra.isEmpty || rc.isEmpty) return '직각 없음';
    final ok = [for (final c in ch!) if (c.split('').toSet().containsAll(want) && c.length == 2) c];
    if (ok.length != 1) return '맞는 보기 $ok';
    return ok.single == p.answer ? null : '정답 ${p.answer}, 맞는 보기 ${ok.single}';
  }
  if ((m = RegExp(r'(sin|cos|tan) ([A-Z])를 나타내는 것은\?').firstMatch(q)) != null) {
    final t = _trig(m![1]!, need(g.angle(m[2]!), '각'));
    return check(t, (c) {
      final mm = RegExp(r'^\{([A-Z]{2})/([A-Z]{2})\}$').firstMatch(c)!;
      return g.seg(mm[1]!) / g.seg(mm[2]!);
    });
  }
  if ((m = RegExp(r'(sin|cos|tan) ([A-Zx])의 값은\?').firstMatch(q)) != null) {
    final a = m![2] == 'x' ? g.xAngle() : g.angle(m[2]!);
    return check(_trig(m[1]!, need(a, '각')));
  }
  if ((m = RegExp(r'(∠[A-Z]{1,3})의 크기는 몇 도').firstMatch(q)) != null) {
    return check(need(g.angle(m![1]!.substring(1)), '각 ${m[1]}'));
  }
  if (q.contains('원주각의 크기는 몇 도') && g.xAngle() != null) return check(g.xAngle()!);
  if (RegExp(r'넓이는 몇 cm²').hasMatch(q)) {
    return check(g.polyArea * pow(need(sc, '축척'), 2));
  }
  if (q.contains('둘레의 길이는 몇')) return check(g.perimeter * need(sc, '축척'));
  if ((m = RegExp(r'호 ([A-Z])([A-Z])의 길이는 몇 cm').firstMatch(q)) != null) {
    final c = need(circle, '원');
    return check(c.$2 * g.ang3('${m![1]}${c.$1}${m[2]}') * deg * need(sc, '축척'));
  }
  if ((m = RegExp(r'현 ([A-Z]{2})와 중심 O 사이의 거리는 몇 cm').firstMatch(q)) != null) {
    return check(distLine(g.pts['O']!, g.pts[m![1]![0]]!, g.pts[m[1]![1]]!) * need(sc, '축척'));
  }
  if (q.contains('반지름의 길이는 몇')) return check(need(circle, '원').$2 * need(sc, '축척'));
  if ((m = RegExp(r'([A-Z]{2})(?:의 길이)?는 몇 (cm|m)').firstMatch(q)) != null) {
    return check(length(m![1]!));
  }
  if ((m = RegExp(r'(?:높이|폭|거리) ([A-Z]{2})[은는] 몇').firstMatch(q)) != null) return check(length(m![1]!));
  if (q.contains('x의 값은?')) {
    final s = g.xSide();
    if (s != null) return check(length(s));
  }
  return '모르는 글: $q';
}
