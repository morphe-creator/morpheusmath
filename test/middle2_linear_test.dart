import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

// 중2 연립일차방정식 · 일차함수와 그래프: 화면 글을 그대로 읽어 다시 푸는 독립 검산.

/// 유리수.
class Q {
  Q(int n, [int d = 1]) : this._norm(n, d);
  Q._norm(int n, int d)
      : n = (d < 0 ? -n : n) ~/ _g(n, d),
        d = d.abs() ~/ _g(n, d);
  final int n, d;
  static int _g(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a == 0 ? 1 : a;
  }

  Q operator +(Q o) => Q(n * o.d + o.n * d, d * o.d);
  Q operator -(Q o) => Q(n * o.d - o.n * d, d * o.d);
  Q operator *(Q o) => Q(n * o.n, d * o.d);
  Q operator /(Q o) => Q(n * o.d, d * o.n);
  bool get isZero => n == 0;
  double get v => n / d;
  @override
  bool operator ==(Object o) => o is Q && o.n == n && o.d == d;
  @override
  int get hashCode => Object.hash(n, d);
  @override
  String toString() => d == 1 ? '$n' : '$n/$d';
}

/// 다항식(음의 지수 허용): 단항식 키 `a:2,b:-1` → 계수.
class P {
  P(Map<String, Q> m) : t = {for (final e in m.entries) if (!e.value.isZero) e.key: e.value};
  final Map<String, Q> t;
  static P c(Q q) => P({'': q});
  static P v(String x) => P({'$x:1': Q(1)});
  static Map<String, int> _exp(String k) => {
        if (k.isNotEmpty)
          for (final part in k.split(',')) part.split(':')[0]: int.parse(part.split(':')[1]),
      };
  static String _key(Map<String, int> e) {
    final ks = e.keys.where((k) => e[k] != 0).toList()..sort();
    return ks.map((k) => '$k:${e[k]}').join(',');
  }

  P operator +(P o) {
    final m = Map<String, Q>.from(t);
    o.t.forEach((k, q) => m[k] = (m[k] ?? Q(0)) + q);
    return P(m);
  }

  P operator -() => P({for (final e in t.entries) e.key: Q(0) - e.value});
  P operator -(P o) => this + (-o);
  P operator *(P o) {
    var out = P({});
    for (final a in t.entries) {
      for (final b in o.t.entries) {
        final ea = _exp(a.key), eb = _exp(b.key);
        final e = {for (final k in {...ea.keys, ...eb.keys}) k: (ea[k] ?? 0) + (eb[k] ?? 0)};
        out = out + P({_key(e): a.value * b.value});
      }
    }
    return out;
  }

  P pow(int n) {
    var out = P.c(Q(1));
    for (var i = 0; i < n; i++) {
      out = out * this;
    }
    return out;
  }

  P operator /(P o) {
    if (o.t.length != 1) throw StateError('단항식이 아닌 식으로 나눔: $o');
    final e = o.t.entries.first;
    final inv = P({_key({for (final x in _exp(e.key).entries) x.key: -x.value}): Q(1) / e.value});
    return this * inv;
  }

  Q coef(String key) => t[key] ?? Q(0);
  bool get polynomial => t.keys.every((k) => _exp(k).values.every((x) => x >= 0));
  int degIn(String x) => t.keys.map((k) => _exp(k)[x] ?? 0).fold(0, max);
  Q at(Map<String, int> vals) {
    var s = Q(0);
    for (final e in t.entries) {
      var term = e.value;
      for (final x in _exp(e.key).entries) {
        for (var i = 0; i < x.value.abs(); i++) {
          term = x.value > 0 ? term * Q(vals[x.key]!) : term / Q(vals[x.key]!);
        }
      }
      s = s + term;
    }
    return s;
  }

  @override
  bool operator ==(Object o) => o is P && o.t.length == t.length && t.entries.every((e) => o.t[e.key] == e.value);
  @override
  int get hashCode => t.length;
  @override
  String toString() => t.toString();
}

/// 화면 글 수식 파서: 덧셈 · 뺄셈 < 곱셈 · 나눗셈 < 붙여 쓴 곱(계수와 문자) < 거듭제곱.
class _Parser {
  _Parser(String src) : s = src.replaceAll(' ', '').replaceAll('-', '−');
  final String s;
  var i = 0;

  static P parse(String src) {
    final p = _Parser(src);
    final r = p._expr();
    if (p.i != p.s.length) throw FormatException('남은 글: ${p.s.substring(p.i)} in $src');
    return r;
  }

  bool _at(String c) => i < s.length && s[i] == c;

  P _expr() {
    var v = _term();
    while (_at('+') || _at('−')) {
      final op = s[i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  P _term() {
    var v = _seq();
    while (_at('×') || _at('÷')) {
      final op = s[i++];
      final r = _seq();
      v = op == '×' ? v * r : v / r;
    }
    return v;
  }

  P _seq() {
    var neg = false;
    if (_at('−')) {
      neg = true;
      i++;
    }
    var v = _pow();
    while (i < s.length && RegExp(r'[0-9a-z({]').hasMatch(s[i])) {
      v = v * _pow();
    }
    return neg ? -v : v;
  }

  P _pow() {
    final a = _atom();
    if (_at('^')) {
      i++;
      if (!_at('{')) throw FormatException('지수는 중괄호로: $s');
      final end = s.indexOf('}', i);
      final e = int.parse(s.substring(i + 1, end));
      i = end + 1;
      return a.pow(e);
    }
    return a;
  }

  P _atom() {
    if (_at('(')) {
      i++;
      final v = _expr();
      if (!_at(')')) throw FormatException('괄호: $s');
      i++;
      return v;
    }
    if (_at('{')) {
      // 맨 바깥 중괄호 안을 / 로 나눈다(지수 중괄호는 건너뛴다).
      var depth = 0, j = i, slash = -1;
      for (; j < s.length; j++) {
        if (s[j] == '{') depth++;
        if (s[j] == '}') {
          depth--;
          if (depth == 0) break;
        }
        if (s[j] == '/' && depth == 1) slash = j;
      }
      final num = parse(s.substring(i + 1, slash));
      final den = parse(s.substring(slash + 1, j));
      i = j + 1;
      return num / den;
    }
    final m = RegExp(r'\d+(\.\d+)?').matchAsPrefix(s, i);
    if (m != null) {
      i = m.end;
      final t = m[0]!;
      if (t.contains('.')) {
        final dec = t.split('.')[1].length;
        return P.c(Q(int.parse(t.replaceAll('.', '')), pow(10, dec).toInt()));
      }
      return P.c(Q(int.parse(t)));
    }
    if (i < s.length && RegExp('[a-z]').hasMatch(s[i])) return P.v(s[i++]);
    throw FormatException('읽을 수 없는 글자 ${i < s.length ? s[i] : '끝'}: $s');
  }
}

P _p(String e) => _Parser.parse(e);


// ───────── 방정식 · 일차함수 읽기 ─────────

Q _q(String s) {
  final t = s.trim().replaceAll('−', '-');
  final m = RegExp(r'^(-?)(\d+)(?:/(\d+))?$').firstMatch(t);
  if (m != null) return Q(int.parse(m[2]!) * (m[1] == '-' ? -1 : 1), m[3] == null ? 1 : int.parse(m[3]!));
  return _p(s).coef('');
}

/// `L = R` (또는 `A = B = C`)를 (좌변 − 우변 = 0) 꼴 다항식들로.
List<P> _eqs(String e) {
  final parts = e.split(' = ');
  if (parts.length < 2) throw FormatException('등식 아님: $e');
  final last = _p(parts.last);
  if (parts.length == 2) return [_p(parts[0]) - last];
  return [for (final x in parts.take(parts.length - 1)) _p(x) - last];
}

/// 미지수 [vars] 에 대한 일차식인지 보고 (계수들, 상수항).
(List<Q>, Q)? _linear(P d, List<String> vars) {
  for (final k in d.t.keys) {
    if (k != '' && !vars.any((v) => k == '$v:1')) return null;
  }
  return ([for (final v in vars) d.coef('$v:1')], d.coef(''));
}

/// 두 일차식 = 0 을 크라메르로 푼다. 해가 하나가 아니면 null.
(Q, Q)? _solve2(List<P> ds, [List<String> vars = const ['x', 'y']]) {
  if (ds.length != 2) return null;
  final l1 = _linear(ds[0], vars), l2 = _linear(ds[1], vars);
  if (l1 == null || l2 == null) return null;
  final (a, b, c) = (l1.$1[0], l1.$1[1], Q(0) - l1.$2);
  final (d, e, f) = (l2.$1[0], l2.$1[1], Q(0) - l2.$2);
  final det = a * e - b * d;
  if (det.isZero) return null;
  return ((c * e - b * f) / det, (a * f - c * d) / det);
}

/// 연립 `E1, E2` 의 두 식.
List<P> _system(String s) => [for (final e in s.split(', ')) ..._eqs(e)];

/// 글자 바꾸기: 문자 [v] 를 값으로.
String _sub(String e, Map<String, String> vals) {
  var out = e;
  vals.forEach((k, v) => out = out.replaceAll(k, '(${v.replaceAll('-', '−')})'));
  return out;
}

bool _holdsAt(String eqText, Q x, Q y) {
  final ds = _eqs(_sub(eqText, {'x': '$x', 'y': '$y'}).replaceAll('/', '/'));
  return ds.every((d) => d.t.isEmpty);
}

String _qs(Q q) => q.d == 1 ? '${q.n}' : '${q.n}/${q.d}';

(Q, Q) _pt(String s) {
  final m = RegExp(r'^\((−?\d+), (−?\d+)\)$').firstMatch(s.trim())!;
  return (_q(m[1]!), _q(m[2]!));
}

/// `y = rhs` 를 (기울기, y절편)으로. 일차함수가 아니면 null.
(Q, Q)? _fn(String s) {
  final m = RegExp(r'^y = (.+)$').firstMatch(s.trim());
  if (m == null) return null;
  final l = _linear(_p(m[1]!), ['x']);
  if (l == null || l.$1[0].isZero) return null;
  return (l.$1[0], l.$2);
}

/// 그림 직선 (a, b) 를 유리수로(분모 1~6 안에서 찾는다).
Q _rat(double v) {
  for (var d = 1; d <= 6; d++) {
    final n = (v * d).round();
    if ((n / d - v).abs() < 1e-9) return Q(n, d);
  }
  throw StateError('유리수 아님 $v');
}

(Q, Q) _figLine(ElemFigure? f) {
  if (f is! ElemPlaneFigure || f.lines.length != 1) throw StateError('직선 그림 없음');
  return (_rat(f.lines.first.$1), _rat(f.lines.first.$2));
}

/// 지나는 사분면(격자 표본).
Set<int> _quadrants(Q a, Q b) {
  final out = <int>{};
  for (var i = -400; i <= 400; i++) {
    final x = i / 8;
    final y = a.v * x + b.v;
    if (x > 0 && y > 0) out.add(1);
    if (x < 0 && y > 0) out.add(2);
    if (x < 0 && y < 0) out.add(3);
    if (x > 0 && y < 0) out.add(4);
  }
  return out;
}

/// 일차함수 그래프 설명 문장이 참인지(문장 틀마다 직접 계산).
bool _statement(String s, Q a, Q b) {
  RegExpMatch? m;
  if (s == '오른쪽 위로 향하는 직선이에요.') return a.v > 0;
  if (s == '오른쪽 아래로 향하는 직선이에요.') return a.v < 0;
  if ((m = RegExp(r'^y절편은 (.+)(?:이에요|예요)\.$').firstMatch(s)) != null) return _q(m![1]!) == b;
  if ((m = RegExp(r'^x절편은 (.+)(?:이에요|예요)\.$').firstMatch(s)) != null) return _q(m![1]!) == (Q(0) - b) / a;
  if ((m = RegExp(r'^점 (\(.+\))(?:을|를) 지나요\.$').firstMatch(s)) != null) {
    final (x, y) = _pt(m![1]!);
    return a * x + b == y;
  }
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프와 평행해요\.$').firstMatch(s)) != null) {
    final g = _fn(m![1]!)!;
    return g.$1 == a && g.$2 != b;
  }
  throw StateError('모르는 문장: $s');
}

bool _isFunctionPhrase(String s) {
  // 독립 분류: 약수 · 작은 홀수 · 절댓값 · 배수는 x 하나에 y가 여러 개(또는 없음).
  if (RegExp(r'약수|보다 작은 홀수|절댓값이|배수').hasMatch(s)) return false;
  if (RegExp(r'공책 x권의 값|정사각형의 둘레|달린 거리|나눈 나머지|한 명이 받는').hasMatch(s)) return true;
  throw StateError('모르는 대응: $s');
}

// ═════════════════ 문항 꼴마다 검산 ═════════════════

String? _verify(ElemProblem p) {
  final q = p.prompt;
  final a = p.answer;
  final wrongs = [...?p.choices]..remove(a);
  RegExpMatch? m;
  bool allDiffer(bool Function(String) right) => right(a) && wrongs.every((w) => !right(w));
  String? num(Q want) => _q(a) == want ? null : '답 불일치: 계산 ${_qs(want)}';
  Q valueOf(String which, Q x, Q y) => switch (which) { 'x' => x, 'y' => y, _ => x + y };

  // ── 연립일차방정식 ──
  if (q == '다음 중 미지수가 2개인 일차방정식은?') {
    bool ok(String c) {
      if (!c.contains(' = ')) return false;
      final l = _linear(_eqs(c).single, ['x', 'y']);
      return l != null && !l.$1[0].isZero && !l.$1[1].isZero;
    }
    return allDiffer(ok) ? null : '일차방정식 고르기 불일치';
  }
  if ((m = RegExp(r'^x, y가 자연수일 때, 일차방정식 (.+)의 해는 모두 몇 개일까요\?$').firstMatch(q)) != null) {
    var n = 0;
    for (var x = 1; x <= 60; x++) {
      for (var y = 1; y <= 60; y++) {
        if (_holdsAt(m![1]!, Q(x), Q(y))) n++;
      }
    }
    return num(Q(n));
  }
  if ((m = RegExp(r'^다음 중 (?:일차방정식|연립방정식) (.+)의 해인 순서쌍 \(x, y\)는\?$').firstMatch(q)) != null) {
    final eqs = m![1]!.split(', ');
    return allDiffer((c) {
      final (x, y) = _pt(c);
      return eqs.every((e) => _holdsAt(e, x, y));
    })
        ? null
        : '순서쌍 불일치';
  }
  if ((m = RegExp(r'^x = (−?\d+), y = (−?\d+)(?:이|가) 일차방정식 (.+)의 해일 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final d = _eqs(_sub(m![3]!, {'x': m[1]!, 'y': m[2]!})).single;
    final l = _linear(d, ['a'])!;
    return num((Q(0) - l.$2) / l.$1[0]);
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해가 x = (−?\d+), y = (−?\d+)일 때, 상수 (a|a, b에 대하여 a \+ b)의 값은\?$').firstMatch(q)) != null) {
    final ds = _system(_sub(m![1]!, {'x': m[2]!, 'y': m[3]!}));
    if (m[4] == 'a') {
      final d = ds.firstWhere((d) => d.t.keys.contains('a:1'));
      final l = _linear(d, ['a'])!;
      // 다른 식은 상수 없이 참이어야 한다.
      if (!ds.where((e) => e != d).every((e) => e.t.isEmpty)) return '둘째 식이 해를 만족하지 않음';
      return num((Q(0) - l.$2) / l.$1[0]);
    }
    final s = _solve2(ds, ['a', 'b'])!;
    return num(s.$1 + s.$2);
  }
  if ((m = RegExp(r'^일차방정식 (.+)에서 x = (−?\d+)일 때, y의 값은\?$').firstMatch(q)) != null) {
    final l = _linear(_eqs(_sub(m![1]!, {'x': m[2]!})).single, ['y'])!;
    return num((Q(0) - l.$2) / l.$1[0]);
  }
  if ((m = RegExp(r'^(?:연립방정식|방정식) (.+)(?:을|를) 풀었을 때, (x|y|x \+ y)의 값은\?$').firstMatch(q)) != null) {
    final s = _solve2(m![1]!.contains(', ') ? _system(m[1]!) : _eqs(m[1]!))!;
    return num(valueOf(m[2]!, s.$1, s.$2));
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해는\?$').firstMatch(q)) != null) {
    final s = _solve2(_system(m![1]!))!;
    return allDiffer((c) => c == 'x = ${_qs(s.$1).replaceAll('-', '−')}, y = ${_qs(s.$2).replaceAll('-', '−')}') ? null : '해 보기 불일치';
  }
  if ((m = RegExp(r'^합이 (\d+)이고 차가 (\d+)인 두 자연수 중 (큰|작은) 수는\?$').firstMatch(q)) != null) {
    final s = int.parse(m![1]!), d = int.parse(m[2]!);
    for (var big = 1; big < s; big++) {
      final small = s - big;
      if (big - small == d && small > 0) return num(Q(m[3] == '큰' ? big : small));
    }
    return '자연수 해 없음';
  }
  if ((m = RegExp(r'^한 개에 (\d+)원인 사과와 한 개에 (\d+)원인 배를 모두 (\d+)개 사고 (\d+)원을 냈어요\. 사과는 몇 개 샀을까요\?$').firstMatch(q)) != null) {
    final pa = int.parse(m![1]!), pb = int.parse(m[2]!), n = int.parse(m[3]!), t = int.parse(m[4]!);
    final xs = [for (var x = 0; x <= n; x++) if (pa * x + pb * (n - x) == t) x];
    return xs.length == 1 ? num(Q(xs.single)) : '해 개수 ${xs.length}';
  }
  if ((m = RegExp(r'^닭과 토끼가 모두 (\d+)마리 있고, 다리는 모두 (\d+)개예요\. 토끼는 몇 마리일까요\?$').firstMatch(q)) != null) {
    final n = int.parse(m![1]!), legs = int.parse(m[2]!);
    final rs = [for (var r = 0; r <= n; r++) if (2 * (n - r) + 4 * r == legs) r];
    return rs.length == 1 ? num(Q(rs.single)) : '해 개수';
  }
  if ((m = RegExp(r'^한 자루에 (\d+)원인 볼펜과 한 자루에 (\d+)원인 연필을 합하여 (\d+)자루 샀더니 (\d+)원이었어요\. 볼펜을 x자루, 연필을 y자루라 할 때, 이것을 연립방정식으로 나타내면\?$').firstMatch(q)) != null) {
    final pa = int.parse(m![1]!), pb = int.parse(m[2]!), n = int.parse(m[3]!), t = int.parse(m[4]!);
    final xs = [for (var x = 0; x <= n; x++) if (pa * x + pb * (n - x) == t) x];
    if (xs.length != 1) return '실제 해가 하나가 아님';
    final x = Q(xs.single), y = Q(n - xs.single);
    // 맞는 식: 그 해를 만족하고, 개수 식과 금액 식이 그대로 들어 있다.
    bool ok(String c) {
      final es = c.split(', ');
      return es.every((e) => _holdsAt(e, x, y)) && _solve2(_system(c)) != null && es.contains('x + y = $n') && es.contains('${pa}x + ${pb}y = $t');
    }
    return allDiffer(ok) ? null : '식 세우기 불일치';
  }
  if ((m = RegExp(r'^현재 어머니와 아들의 나이의 합은 (\d+)살이에요\. (\d+)년 후에는 어머니의 나이가 아들의 나이의 (\d+)배가 돼요\. 현재 아들은 몇 살일까요\?$').firstMatch(q)) != null) {
    final s = int.parse(m![1]!), k = int.parse(m[2]!), t = int.parse(m[3]!);
    final ys = [for (var y = 1; y < s; y++) if ((s - y) + k == t * (y + k)) y];
    return ys.length == 1 ? num(Q(ys.single)) : '해 개수';
  }
  if ((m = RegExp(r'^집에서 (\d+) km 떨어진 공원까지 가는데, 처음에는 시속 (\d+) km로 걷다가 도중에 시속 (\d+) km로 뛰었더니 모두 (\d+)시간이 걸렸어요\. 걸은 거리는 몇 km일까요\?$').firstMatch(q)) != null) {
    final dist = int.parse(m![1]!), v1 = int.parse(m[2]!), v2 = int.parse(m[3]!), t = int.parse(m[4]!);
    final ws = [for (var w = 0; w <= dist; w++) if (Q(w, v1) + Q(dist - w, v2) == Q(t)) w];
    return ws.length == 1 ? num(Q(ws.single)) : '해 개수';
  }
  if ((m = RegExp(r'^두 자리 자연수가 있어요\. 각 자리의 숫자의 합은 (\d+)이고, 십의 자리 숫자와 일의 자리 숫자를 바꾼 수는 처음 수보다 (\d+)만큼 커요\. 처음 수는\?$').firstMatch(q)) != null) {
    final s = int.parse(m![1]!), d = int.parse(m[2]!);
    final ns = [for (var n = 10; n <= 99; n++) if (n ~/ 10 + n % 10 == s && (n % 10) * 10 + n ~/ 10 - n == d) n];
    return ns.length == 1 ? num(Q(ns.single)) : '해 개수';
  }
  if ((m = RegExp(r'^농구 경기에서 2점 슛과 3점 슛을 합하여 (\d+)개 넣어 (\d+)점을 얻었어요\. 3점 슛은 몇 개 넣었을까요\?$').firstMatch(q)) != null) {
    final n = int.parse(m![1]!), pts = int.parse(m[2]!);
    final ts = [for (var t = 0; t <= n; t++) if (2 * (n - t) + 3 * t == pts) t];
    return ts.length == 1 ? num(Q(ts.single)) : '해 개수';
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해가 x = (\d+)일 때, □에 알맞은 자연수는\?$').firstMatch(q)) != null) {
    final es = m![1]!.split(', ');
    final x = _q(m[2]!);
    final ly = _linear(_eqs(_sub(es[1], {'x': m[2]!})).single, ['y'])!;
    final y = (Q(0) - ly.$2) / ly.$1[0];
    final lb = _linear(_eqs(_sub(es[0].replaceAll('□', 'b'), {'x': '$x', 'y': _qs(y)})).single, ['b'])!;
    return num((Q(0) - lb.$2) / lb.$1[0]);
  }
  if ((m = RegExp(r'^연립방정식 (.+), (.+)의 해가 연립방정식 (.+), (.+)의 해와 같을 때, 상수 a, b에 대하여 a \+ b의 값은\?$').firstMatch(q)) != null) {
    final s = _solve2([..._eqs(m![1]!), ..._eqs(m[3]!)])!;
    final la = _linear(_eqs(_sub(m[2]!, {'x': _qs(s.$1), 'y': _qs(s.$2)})).single, ['a'])!;
    final lb = _linear(_eqs(_sub(m[4]!, {'x': _qs(s.$1), 'y': _qs(s.$2)})).single, ['b'])!;
    return num((Q(0) - la.$2) / la.$1[0] + (Q(0) - lb.$2) / lb.$1[0]);
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해가 (무수히 많을|없을) 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final ds = _system(_sub(m![1]!, {'a': a}));
    final l1 = _linear(ds[0], ['x', 'y'])!, l2 = _linear(ds[1], ['x', 'y'])!;
    final det = l1.$1[0] * l2.$1[1] - l1.$1[1] * l2.$1[0];
    final constOk = (l1.$1[0] * l2.$2 - l2.$1[0] * l1.$2).isZero && (l1.$1[1] * l2.$2 - l2.$1[1] * l1.$2).isZero;
    final many = det.isZero && constOk;
    final none = det.isZero && !constOk;
    // a 에 대해 일차라서 맞는 a 는 하나뿐: 다른 값 몇 개로 조건이 깨지는지도 본다.
    for (final other in [_q(a) + Q(1), _q(a) - Q(1), _q(a) + Q(7)]) {
      final e2 = _system(_sub(m[1]!, {'a': _qs(other)}));
      final k1 = _linear(e2[0], ['x', 'y'])!, k2 = _linear(e2[1], ['x', 'y'])!;
      final dt = k1.$1[0] * k2.$1[1] - k1.$1[1] * k2.$1[0];
      final cOk = (k1.$1[0] * k2.$2 - k2.$1[0] * k1.$2).isZero && (k1.$1[1] * k2.$2 - k2.$1[1] * k1.$2).isZero;
      if (m[2] == '무수히 많을' ? (dt.isZero && cOk) : (dt.isZero && !cOk)) return '다른 a 도 조건을 만족';
    }
    return (m[2] == '무수히 많을' ? many : none) ? null : '해의 개수 조건 불일치';
  }
  if ((m = RegExp(r'^(\d+)% 소금물과 (\d+)% 소금물을 섞어서 (\d+)% 소금물 (\d+) g을 만들었어요\. (\d+)% 소금물은 몇 g 섞었을까요\?$').firstMatch(q)) != null) {
    final pa = int.parse(m![1]!), pb = int.parse(m[2]!), pc = int.parse(m[3]!), w = int.parse(m[4]!);
    if (m[5] != m[1]) return '묻는 소금물';
    final xs = [for (var x = 0; x <= w; x++) if (pa * x + pb * (w - x) == pc * w) x];
    return xs.length == 1 ? num(Q(xs.single)) : '해 개수';
  }

  // ── 일차함수 ──
  if (q == '다음 중 y가 x의 함수가 아닌 것은?') return allDiffer((c) => !_isFunctionPhrase(c)) ? null : '함수 고르기 불일치';
  if ((m = RegExp(r'^함수 f\(x\) = (.+)에 대하여 (.+)의 값은\?$').firstMatch(q)) != null) {
    final f = m![1]!;
    Q at(String v) => _p(_sub(f, {'x': v})).coef('');
    final e = m[2]!.replaceAllMapped(RegExp(r'f\((−?\d+)\)'), (mm) => '(${_qs(at(mm[1]!)).replaceAll('-', '−')})');
    return num(_p(e).coef(''));
  }
  if (q == '다음 중 y가 x에 대한 일차함수인 것은?') return allDiffer((c) => _fn(c) != null) ? null : '일차함수 고르기 불일치';
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프를 y축의 방향으로 (−?\d+)만큼 평행이동한 그래프의 식은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    final want = (f.$1, f.$2 + _q(m[2]!));
    return allDiffer((c) => _fn(c) == want) ? null : '평행이동 불일치';
  }
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프가 점 \((−?\d+), k\)를 지날 때, k의 값은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    return num(f.$1 * _q(m[2]!) + f.$2);
  }
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프를 y축의 방향으로 k만큼 평행이동한 그래프가 점 \((−?\d+), (−?\d+)\)(?:을|를) 지날 때, k의 값은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    return num(_q(m[3]!) - (f.$1 * _q(m[2]!) + f.$2));
  }
  if ((m = RegExp(r'^다음 중 일차함수 (y = .+)의 그래프 위에 있는 점은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    return allDiffer((c) {
      final (x, y) = _pt(c);
      return f.$1 * x + f.$2 == y;
    })
        ? null
        : '그래프 위의 점 불일치';
  }
  (Q, Q)? graph;
  if (q.startsWith('그래프가 다음과 같은 일차함수의')) graph = _figLine(p.figure);
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프의 (x절편은|y절편은|x절편과 y절편의 합은|기울기는)\?$').firstMatch(q)) != null ||
      (m = RegExp(r'^그래프가 다음과 같은 일차함수의 (x절편은|y절편은|기울기는)\?$').firstMatch(q)) != null) {
    final f = graph ?? _fn(m![1]!)!;
    final which = m!.groupCount == 2 ? m[2]! : m[1]!;
    final xi = (Q(0) - f.$2) / f.$1;
    return num(switch (which) { 'x절편은' => xi, 'y절편은' => f.$2, '기울기는' => f.$1, _ => xi + f.$2 });
  }
  if ((m = RegExp(r'^일차함수 (y = .+)에서 x의 값이 (\d+)만큼 증가할 때, y의 값의 증가량은\?$').firstMatch(q)) != null) {
    return num(_fn(m![1]!)!.$1 * _q(m[2]!));
  }
  if ((m = RegExp(r'^일차함수 (y = .+)에서 x의 값이 (−?\d+)에서 (−?\d+)까지 증가할 때, y의 값의 증가량은\?$').firstMatch(q)) != null) {
    return num(_fn(m![1]!)!.$1 * (_q(m[3]!) - _q(m[2]!)));
  }
  if ((m = RegExp(r'^두 점 (\(.+?\)), (\(.+?\))(?:을|를) 지나는 일차함수의 그래프의 기울기는\?$').firstMatch(q)) != null) {
    final (x1, y1) = _pt(m![1]!);
    final (x2, y2) = _pt(m[2]!);
    return num((y2 - y1) / (x2 - x1));
  }
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프에 대한 설명으로 옳은 것은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    return allDiffer((c) => _statement(c, f.$1, f.$2)) ? null : '설명 참거짓 불일치';
  }
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프가 지나지 않는 사분면은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    final on = _quadrants(f.$1, f.$2);
    return allDiffer((c) => !on.contains(int.parse(RegExp(r'\d').firstMatch(c)![0]!))) ? null : '사분면 불일치 $on';
  }
  (Q, Q)? want;
  if ((m = RegExp(r'^기울기가 (.+)이고 y절편이 (.+)인 직선을 그래프로 하는 일차함수의 식은\?$').firstMatch(q)) != null) {
    want = (_p(m![1]!).coef(''), _q(m[2]!));
  } else if ((m = RegExp(r'^기울기가 (.+)이고 점 (\(.+?\))(?:을|를) 지나는 직선을 그래프로 하는 일차함수의 식은\?$').firstMatch(q)) != null) {
    final s = _p(m![1]!).coef('');
    final (x, y) = _pt(m[2]!);
    want = (s, y - s * x);
  } else if ((m = RegExp(r'^두 점 (\(.+?\)), (\(.+?\))(?:을|를) 지나는 직선을 그래프로 하는 일차함수의 식은\?$').firstMatch(q)) != null) {
    final (x1, y1) = _pt(m![1]!);
    final (x2, y2) = _pt(m[2]!);
    final s = (y2 - y1) / (x2 - x1);
    want = (s, y1 - s * x1);
  } else if ((m = RegExp(r'^x절편이 (−?\d+), y절편이 (−?\d+)인 직선을 그래프로 하는 일차함수의 식은\?$').firstMatch(q)) != null) {
    final xi = _q(m![1]!), yi = _q(m[2]!);
    want = ((Q(0) - yi) / xi, yi);
  } else if (q == '그래프가 다음과 같은 일차함수의 식은?') {
    want = graph;
  } else if ((m = RegExp(r'^처음 온도가 (\d+)°C인 물을 데우면 1분에 (\d+)°C씩 온도가 올라가요\. 데우기 시작한 지 x분 후의 물의 온도를 y°C라 할 때, x와 y 사이의 관계식은\?$').firstMatch(q)) != null) {
    want = (_q(m![2]!), _q(m[1]!));
  }
  if (want != null) return allDiffer((c) => _fn(c) == want) ? null : '식 불일치 $want';
  if ((m = RegExp(r'^길이가 (\d+) cm인 용수철에 추를 달면 추의 무게 (\d+) g마다 용수철이 (\d+) cm씩 늘어나요\. 무게가 (\d+) g인 추를 달면 용수철의 길이는 몇 cm일까요\?$').firstMatch(q)) != null) {
    return num(_q(m![1]!) + _q(m[4]!) / _q(m[2]!) * _q(m[3]!));
  }
  if ((m = RegExp(r'^물이 (\d+) L 들어 있는 물통에서 1분에 (\d+) L씩 물이 빠져나가요\. 물을 빼기 시작한 지 몇 분 후에 남은 물의 양이 (\d+) L가 될까요\?$').firstMatch(q)) != null) {
    return num((_q(m![1]!) - _q(m[3]!)) / _q(m[2]!));
  }
  if ((m = RegExp(r'^일차함수 y = □x (.+)의 그래프가 점 \((−?\d+), (−?\d+)\)(?:을|를) 지날 때, □에 알맞은 수는\?$').firstMatch(q)) != null) {
    final l = _linear(_eqs('${m![3]!} = b × (${m[2]!}) ${m[1]!}').single, ['b'])!;
    return num((Q(0) - l.$2) / l.$1[0]);
  }
  if ((m = RegExp(r'^일차함수 y = ax \+ b의 그래프가 일차함수 (y = .+)의 그래프와 평행하고 점 \((−?\d+), (−?\d+)\)(?:을|를) 지날 때, 상수 b의 값은\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    final b = _q(m[3]!) - f.$1 * _q(m[2]!);
    if (b == f.$2) return '같은 직선이 됨';
    return num(b);
  }
  if ((m = RegExp(r'^일차함수 (y = .+)의 그래프와 x축, y축으로 둘러싸인 삼각형의 넓이는\?$').firstMatch(q)) != null) {
    final f = _fn(m![1]!)!;
    final xi = (Q(0) - f.$2) / f.$1;
    final s = xi * f.$2 / Q(2);
    return num(s.v < 0 ? Q(0) - s : s);
  }
  if ((m = RegExp(r'^일차함수 y = ax \+ (\d+)의 그래프와 x축, y축으로 둘러싸인 삼각형의 넓이가 (\d+)이고 x절편이 양수일 때, 이 그래프의 x절편은\?$').firstMatch(q)) != null) {
    return num(Q(2) * _q(m![2]!) / _q(m[1]!));
  }
  if ((m = RegExp(r'^세 점 (\(.+?\)), (\(.+?\)), \((−?\d+), k\)가 한 직선 위에 있을 때, k의 값은\?$').firstMatch(q)) != null) {
    final (x1, y1) = _pt(m![1]!);
    final (x2, y2) = _pt(m[2]!);
    final s = (y2 - y1) / (x2 - x1);
    return num(y1 + s * (_q(m[3]!) - x1));
  }
  return '검산 꼴 없음';
}

const _linearUnits = ['m2-system', 'm2-linfn'];

Iterable<(ElemStage, ElemProblem)> _allProblems(int seeds) sync* {
  for (final id in _linearUnits) {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == id);
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (var seed = 0; seed < seeds; seed++) {
          for (final p in s.buildSet(Random(seed * 7 + 1), count: 30)) {
            yield (s, p);
          }
        }
      }
    }
  }
}

dynamic _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<Object>().first;

/// 괄호 뒤 조사(교과서식): 괄호 안 마지막 글자를 읽은 소리의 받침을 따른다. 맞으면 null.
String? _parenJosa(String text) {
  final re = RegExp(r'\(([^()]*)\)(으로|로|를|을|는|은|가|이|와|과)(?![가-힣])');
  for (final m in re.allMatches(text)) {
    final inner = m[1]!;
    if (RegExp(r'[가-힣]').hasMatch(inner)) continue;
    final sp = elemSpeechText(inner).trimRight();
    if (sp.isEmpty) continue;
    final c = sp.codeUnitAt(sp.length - 1);
    if (c < 0xAC00 || c > 0xD7A3) continue;
    final jong = (c - 0xAC00) % 28;
    final j = m[2]!;
    final want = switch (j) {
      '으로' || '로' => jong == 0 || jong == 8 ? '로' : '으로',
      '를' || '을' => jong == 0 ? '를' : '을',
      '는' || '은' => jong == 0 ? '는' : '은',
      '가' || '이' => jong == 0 ? '가' : '이',
      _ => jong == 0 ? '와' : '과',
    };
    if (want != j) return '${m[0]} → ($inner)$want';
  }
  return null;
}

void main() {
  test('연립일차방정식 · 일차함수: 단원 · 트리 · 성취기준 · 기존 레벨 연결', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    expect(units['m2-system']!.trees.map((t) => t.id), ['중2-연립-01', '중2-연립-02', '중2-연립-03']);
    expect(units['m2-linfn']!.trees.map((t) => t.id), ['중2-일차함수-01', '중2-일차함수-02', '중2-일차함수-03']);
    expect(units['m2-system']!.applied.id, '중2-연립-응용');
    expect(units['m2-linfn']!.applied.id, '중2-일차함수-응용');
    expect(units['m2-system']!.achievementCodes, ['9수02-13']);
    expect(units['m2-linfn']!.achievementCodes, ['9수02-14', '9수02-15', '9수02-16']);
    final sys = [for (final t in units['m2-system']!.allTrees) ...t.legacyLevelIds];
    final lin = [for (final t in units['m2-linfn']!.allTrees) ...t.legacyLevelIds];
    final mine = [...sys, ...lin];
    final others = {for (final u in units.values) if (!_linearUnits.contains(u.id)) for (final t in u.allTrees) ...t.legacyLevelIds};
    expect(mine.toSet().length, mine.length, reason: '같은 레벨을 두 트리에 겹쳐 잇지 않는다');
    expect(mine.where(others.contains), isEmpty, reason: '다른 단원에 이미 이은 레벨');
    expect(sys.toSet(), {'M-EQ-08', 'M-EQ-16', 'M-EQ-17', 'M-EQ-09', 'M-EQ-10'});
    expect(lin, containsAll(['M-FN-04', 'M-FN-05', 'M-FN-06', 'M-FN-07', 'M-FN-08', 'M-FN-09', 'M-FN-10', 'M-FN-11']));
    // 정비례 · 반비례 복습(중1 범위)과 일차함수와 일차방정식(다음 단원)은 잇지 않는다.
    for (final no in ['M-FN-03', 'M-FN-47', 'M-FN-31', 'M-FN-32', 'M-FN-35', 'M-FN-39', 'M-FN-42']) {
      expect(lin, isNot(contains(no)));
    }
    // 연습 단계: 트리마다 계산 2단계, 응용 5단계.
    for (final id in _linearUnits) {
      for (final t in units[id]!.trees) {
        expect(t.stages.length, 2, reason: t.id);
      }
      expect(units[id]!.applied.stages.length, 5);
    }
  });

  test('아랫단계 연결: 연립 ← 중1 일차방정식 · 문자와 식, 일차함수 ← 중1 좌표평면과 그래프 · 일차방정식', () {
    expect(ElemPrereqMap.lowerOf('m2-system').map((e) => e.label), ['중1 일차방정식', '중1 문자와 식']);
    expect(ElemPrereqMap.lowerOf('m2-linfn').map((e) => e.label), ['중1 좌표평면과 그래프', '중1 일차방정식']);
  });

  test('정답 전수 대조: 화면 글을 다시 풀어 계산한다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in _allProblems(6)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer), reason: '${s.id} ${p.prompt}');
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
        expect(p.choices!.length, greaterThanOrEqualTo(2), reason: '${s.id} ${p.prompt}');
      } else {
        expect(RegExp(r'^-?\d{1,6}(/\d{1,3})?$').hasMatch(p.answer), isTrue, reason: '${s.id} ${p.answer}');
        if (p.answer.startsWith('-')) expect(p.signed || p.isFraction, isTrue, reason: '${s.id} 음수 답은 − 키가 필요');
      }
      String? why;
      try {
        why = _verify(p);
      } catch (e) {
        why = '검산 오류 $e';
      }
      if (why != null) bad.add('${s.id}: ${p.prompt} => ${p.answer} ${p.choices ?? ''} ($why)');
    }
    expect(count, greaterThan(3000));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(10).join('\n')}');
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    for (final id in _linearUnits) {
      final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == id);
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          for (final n in ElemStage.countOptions) {
            for (var seed = 0; seed < 6; seed++) {
              final set = s.buildSet(Random(seed * 29 + n), count: n);
              expect(set.length, n, reason: '${s.id} $n문제');
              expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            }
          }
        }
      }
    }
  });

  test('화면 글: 깔끔한 계수 · 쌓는 분수 · 단위는 수 뒤에만', () {
    for (final (s, p) in _allProblems(3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'\^(?!\{)').hasMatch(all), isFalse, reason: '${s.id} 지수 표기: $all');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\+ −|− −|\*\*|\(\+').hasMatch(all), isFalse, reason: '${s.id}: $all');
      expect(RegExp(r'(?<![\d.{/^])[01][a-z]|\^\{[01]\}').hasMatch(all), isFalse, reason: '${s.id} 계수 1 또는 0: $all');
      expect(RegExp(r'(?<![{\d}])\d+/\d+(?!\d)').hasMatch(shown.join(' ')), isFalse, reason: '${s.id} 분수 표기: $all');
      expect(all.contains('/−'), isFalse, reason: '${s.id} 분모의 음수: $all');
      expect(RegExp(r'[a-z] (km|cm|g|L)(?![a-z가-힣])').hasMatch(all), isFalse, reason: '${s.id} 문자 뒤 단위: $all');
    }
  });

  test('그림은 그래프를 보고 푸는 문항에만, 직선은 눈금 안에서 보인다', () {
    var n = 0;
    for (final (s, p) in _allProblems(3)) {
      final needs = p.prompt.startsWith('그래프가 다음과 같은');
      expect(p.figure != null, needs, reason: '${s.id} ${p.prompt}');
      final f = p.figure;
      if (f is ElemPlaneFigure) {
        n++;
        expect(f.lines.length, 1);
        final (a, b) = f.lines.first;
        expect(b.abs(), lessThanOrEqualTo(f.range - 1), reason: 'y절편이 눈금 안');
        for (final (_, x, y) in f.points) {
          expect(x.abs() <= f.range - 1 && y.abs() <= f.range - 1, isTrue, reason: '이름표 점이 눈금 안 ${f.points}');
          expect((a * x + b - y).abs() < 1e-9, isTrue, reason: '이름표 점이 직선 위');
        }
      }
    }
    expect(n, greaterThan(50));
  });

  test('개념 원고: 트리마다 인트로 · 5단계 이상 · 오개념 대화 · 확인 문제, 일차함수 그래프 그림', () {
    for (final id in _linearUnits) {
      final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == id);
      for (final t in u.trees) {
        final plan = _plan(t);
        final steps = [for (final st in plan.steps) st].where((st) => !st.isIntro).toList();
        expect(steps.length, greaterThanOrEqualTo(5), reason: t.id);
        final beats = [for (final st in steps) ...st.beats];
        expect(beats.any((b) => b.student == true), isTrue, reason: '${t.id} 오개념 대화');
        expect(beats.where((b) => b.prompt != null).length, greaterThanOrEqualTo(3), reason: '${t.id} 확인 문제');
        expect(steps.any((st) => (st.title as String).contains('오개념')), isTrue, reason: t.id);
      }
    }
    final lin = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-linfn');
    final figs = [for (final t in lin.trees) for (final st in _plan(t).steps) for (final b in st.beats) if (b.figure != null) b.figure];
    final planes = figs.whereType<ElemPlaneFigure>().where((f) => f.lines.isNotEmpty).toList();
    expect(planes.length, greaterThanOrEqualTo(5));
  });

  test('개념 원고 표: 중2 모든 표의 줄마다 칸 수가 머리글과 같다(칸 안 쉼표 금지)', () {
    for (final u in ElemCourses.forGrade(8)!.units) {
      for (final t in u.trees) {
        for (final st in _plan(t).steps) {
          for (final b in st.beats) {
            final f = b.figure;
            if (f is! ElemTableFigure) continue;
            for (final row in f.rows) {
              expect(row.length, f.header.length, reason: '${t.id} ${st.title} ${row.join(';')}');
            }
          }
        }
      }
    }
  });

  test('조사: 괄호 뒤 조사는 괄호 안 마지막 글자를 따른다(교과서식)', () {
    final bad = <String>[];
    for (final (s, p) in _allProblems(3)) {
      for (final t in [p.prompt, p.explanation, ...?p.choices]) {
        final why = _parenJosa(t);
        if (why != null) bad.add('${s.id}: $why  [$t]');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });

  test('읽어주기: 기호 · 로마자 없이(점 이름 A, B는 해설에만)', () {
    final bad = <String>[];
    for (final (_, p) in _allProblems(2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (RegExp(r'[\\{}^…/<>≤≥A-Za-z□()]|  |,\s*,').hasMatch(spoken)) bad.add('$t → $spoken');
      }
    }
    for (final id in _linearUnits) {
      final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == id);
      for (final t in u.trees) {
        for (final st in _plan(t).steps) {
          for (final b in st.beats) {
            final spoken = elemSpeechText(b.speech as String);
            if (RegExp(r'[\\{}^…/<>≤≥A-Za-z□]|  ').hasMatch(spoken)) bad.add('${t.id}: ${b.speech} → $spoken');
          }
        }
      }
    }
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(12).join('\n')}');
  });

  group('읽어주기 예시', () {
    const cases = {
      '함수 f(x) = 4x − 9에 대하여 f(−5)의 값은?': '함수 에프 엑스는 4엑스 빼기 9에 대하여 에프 마이너스 5의 값은?',
      '다음 중 일차방정식 −x + 4y = 20의 해인 순서쌍 (x, y)는?': '다음 중 일차방정식 마이너스 엑스 더하기 4와이는 20, 이 방정식의 해인 순서쌍 엑스 콤마 와이는?',
      '일차함수 y = −{3/2}x − 3의 그래프의 x절편은?': '일차함수 와이 이퀄 마이너스 2분의 3엑스 빼기 3의 그래프의 엑스절편은?',
      '연립방정식 −x − y = 7, −x − 4y = 13을 풀었을 때, x의 값은?': '연립방정식 마이너스 엑스 빼기 와이는 7, 마이너스 엑스 빼기 4와이는 13, 이 식을 풀었을 때, 엑스의 값은?',
      '일차함수 y = 2x + 2의 그래프가 점 (−4, k)를 지날 때, k의 값은?': '일차함수 와이 이퀄 2엑스 더하기 2의 그래프가 점 마이너스 4 콤마 케이를 지날 때, 케이의 값은?',
      'x = −4, y = 2': '엑스는 마이너스 4, 와이는 2',
      '3% 소금물 500 g': '3 퍼센트 소금물 500 그램',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(elemSpeechText(e.key), e.value));
    }
  });
}
