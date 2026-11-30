import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

// 중2 일차함수와 일차방정식: 화면 글(과 그림)을 그대로 읽어 다시 푸는 독립 검산.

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

// ═════════════════ 일차함수와 일차방정식 검산 ═════════════════

/// 일차방정식 한 개 → (x의 계수, y의 계수, 상수항)  (ax + by + c = 0).
(Q, Q, Q) _abc(String e) {
  final l = _linear(_eqs(e).single, ['x', 'y'])!;
  return (l.$1[0], l.$1[1], l.$2);
}

/// 두 직선의 위치: 0 한 점, 1 평행, 2 일치.
int _relation(String e1, String e2) {
  final (a1, b1, c1) = _abc(e1);
  final (a2, b2, c2) = _abc(e2);
  if (!(a1 * b2 - a2 * b1).isZero) return 0;
  final same = (a1 * c2 - a2 * c1).isZero && (b1 * c2 - b2 * c1).isZero;
  return same ? 2 : 1;
}

/// 두 식의 교점.
(Q, Q) _meet(String e1, String e2) => _solve2([..._eqs(e1), ..._eqs(e2)])!;

/// `E1, E2` 를 두 식으로(쉼표 뒤 공백 기준).
(String, String) _two(String s) {
  final parts = s.split(', ');
  if (parts.length != 2) throw FormatException('두 식 아님: $s');
  return (parts[0], parts[1]);
}

/// 상수 [v] 를 [lo]~[hi] 에서 다 넣어 보아 [ok] 인 값이 하나뿐이면 그 값.
int? _only(int lo, int hi, bool Function(int) ok) {
  final xs = [for (var t = lo; t <= hi; t++) if (ok(t)) t];
  return xs.length == 1 ? xs.single : null;
}

(Q, Q)? _solText(String c) {
  final m = RegExp(r'^x = (−?\d+), y = (−?\d+)$').firstMatch(c);
  return m == null ? null : (_q(m[1]!), _q(m[2]!));
}

/// 그림 직선들이 식들과 같은 직선인지(그림 (a, b) ↔ 식 y = ax + b).
bool _figMatches(ElemFigure? f, List<String> eqs) {
  if (f is! ElemPlaneFigure || f.lines.length != eqs.length) return false;
  for (var i = 0; i < eqs.length; i++) {
    final (a, b, c) = _abc(eqs[i]);
    if (b.isZero) return false;
    final slope = Q(0) - a / b, icpt = Q(0) - c / b;
    if (_rat(f.lines[i].$1) != slope || _rat(f.lines[i].$2) != icpt) return false;
  }
  return true;
}

const _sol = ['해가 한 쌍뿐이다', '해가 없다', '해가 무수히 많다'];
const _pos = ['한 점에서 만난다', '평행하다', '일치한다'];

String? _verify(ElemProblem p) {
  final q = p.prompt;
  final a = p.answer;
  final wrongs = [...?p.choices]..remove(a);
  RegExpMatch? m;
  bool allDiffer(bool Function(String) right) => right(a) && wrongs.every((w) => !right(w));
  String? num(Q want) => _q(a) == want ? null : '답 불일치: 계산 ${_qs(want)}';
  String? pick(bool Function(String) right) => allDiffer(right) ? null : '보기 판정 불일치';

  // ── 일차방정식의 그래프 ──
  if ((m = RegExp(r'^일차방정식 (.+)의 그래프의 (기울기는|y절편은|x절편은)\?$').firstMatch(q)) != null) {
    final (x, y, c) = _abc(m![1]!);
    return num(switch (m[2]) { '기울기는' => Q(0) - x / y, 'y절편은' => Q(0) - c / y, _ => Q(0) - c / x });
  }
  if ((m = RegExp(r'^일차방정식 (.+)(?:을|를) y에 대하여 풀면\?$').firstMatch(q)) != null) {
    final (x, y, c) = _abc(m![1]!);
    return pick((t) => _fn(t) == (Q(0) - x / y, Q(0) - c / y));
  }
  if ((m = RegExp(r'^일차방정식 (.+)의 그래프가 점 (\(.+?\))(?:을|를) 지날 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final (px, py) = _pt(m![2]!);
    final l = _linear(_eqs(_sub(m[1]!, {'x': _qs(px), 'y': _qs(py)})).single, ['a'])!;
    return num((Q(0) - l.$2) / l.$1[0]);
  }
  if ((m = RegExp(r'^다음 중 일차방정식 (.+)의 그래프 위에 있는 점은\?$').firstMatch(q)) != null) {
    final e = m![1]!;
    return pick((c) {
      final (x, y) = _pt(c);
      return _holdsAt(e, x, y);
    });
  }
  if ((m = RegExp(r'^점 (\(.+?\))(?:을|를) 지나고 (y축|x축)에 평행한 직선의 방정식은\?$').firstMatch(q)) != null) {
    final (x, y) = _pt(m![1]!);
    final want = m[2] == 'y축' ? 'x = ${_qs(x)}' : 'y = ${_qs(y)}';
    return pick((c) => c.replaceAll('−', '-') == want);
  }
  if ((m = RegExp(r'^일차방정식 (.+)의 그래프는\?$').firstMatch(q)) != null) {
    final (x, y, c) = _abc(m![1]!);
    if (!x.isZero && !y.isZero) return '좌표축에 평행하지 않음';
    final onX = y.isZero;
    final v = onX ? Q(0) - c / x : Q(0) - c / y;
    return pick((t) {
      final mm = RegExp(r'^점 \((−?\d+), (−?\d+)\)(?:을|를) 지나고 (x축|y축)에 평행한 직선$').firstMatch(t);
      if (mm == null) return false;
      final (px, py) = (_q(mm[1]!), _q(mm[2]!));
      return onX ? (mm[3] == 'y축' && px == v) : (mm[3] == 'x축' && py == v);
    });
  }
  if (q == '그림의 직선을 그래프로 하는 일차방정식은?') {
    final f = p.figure;
    if (f is! ElemPlaneFigure) return '그림 없음';
    final want = f.verticals.length == 1 && f.lines.isEmpty
        ? 'x = ${_qs(_rat(f.verticals.single))}'
        : (f.lines.length == 1 && f.lines.single.$1 == 0 && f.verticals.isEmpty ? 'y = ${_qs(_rat(f.lines.single.$2))}' : null);
    if (want == null) return '그림 직선 꼴';
    return pick((c) => c.replaceAll('−', '-') == want);
  }
  if ((m = RegExp(r'^두 점 (\(.+?\)), (\(.+?\))(?:을|를) 지나는 직선의 방정식은\?$').firstMatch(q)) != null) {
    final (x1, y1) = _pt(m![1]!);
    final (x2, y2) = _pt(m[2]!);
    final want = x1 == x2 ? 'x = ${_qs(x1)}' : (y1 == y2 ? 'y = ${_qs(y1)}' : null);
    if (want == null) return '좌표축에 평행하지 않음';
    return pick((c) => c.replaceAll('−', '-') == want);
  }
  if ((m = RegExp(r'^네 직선 x = (−?\d+), x = (−?\d+), y = (−?\d+), y = (−?\d+)로 둘러싸인 도형의 넓이는\?$').firstMatch(q)) != null) {
    final w = _q(m![2]!) - _q(m[1]!), h = _q(m[4]!) - _q(m[3]!);
    final s = w * h;
    return num(s.v < 0 ? Q(0) - s : s);
  }

  // ── 연립방정식의 해와 그래프 ──
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점의 좌표는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final s = _meet(e1, e2);
    return pick((c) => _pt(c) == s);
  }
  if ((m = RegExp(r'^그림은 두 일차방정식 (.+)의 그래프예요\. 두 식으로 이루어진 연립방정식의 해는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    if (!_figMatches(p.figure, [e1, e2])) return '그림 직선과 식이 다름';
    final s = _meet(e1, e2);
    return pick((c) => _solText(c) == s);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점의 좌표가 (\(.+?\))일 때, 상수 a, b에 대하여 a \+ b의 값은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final (x, y) = _pt(m[2]!);
    final la = _linear(_eqs(_sub(e1, {'x': _qs(x), 'y': _qs(y)})).single, ['a'])!;
    final lb = _linear(_eqs(_sub(e2, {'x': _qs(x), 'y': _qs(y)})).single, ['b'])!;
    return num((Q(0) - la.$2) / la.$1[0] + (Q(0) - lb.$2) / lb.$1[0]);
  }
  if ((m = RegExp(r'^두 일차함수 (y = .+), (y = .+)의 그래프의 교점의 (x좌표는|y좌표는)\?$').firstMatch(q)) != null) {
    final s = _meet(m![1]!, m[2]!);
    return num(m[3] == 'x좌표는' ? s.$1 : s.$2);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점을 지나고 (y축|x축)에 평행한 직선의 방정식은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final s = _meet(e1, e2);
    final want = m[2] == 'y축' ? 'x = ${_qs(s.$1)}' : 'y = ${_qs(s.$2)}';
    return pick((c) => c.replaceAll('−', '-') == want);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점을 지나고 기울기가 (−?\d+)인 직선의 y절편은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final s = _meet(e1, e2);
    return num(s.$2 - _q(m[2]!) * s.$1);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점의 x좌표가 (−?\d+)일 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final x = _q(m[2]!);
    final withA = e1.contains('a') ? e1 : e2, plain = e1.contains('a') ? e2 : e1;
    final ly = _linear(_eqs(_sub(plain, {'x': _qs(x)})).single, ['y'])!;
    final y = (Q(0) - ly.$2) / ly.$1[0];
    final la = _linear(_eqs(_sub(withA, {'x': _qs(x), 'y': _qs(y)})).single, ['a'])!;
    final av = (Q(0) - la.$2) / la.$1[0];
    // 그 a 에서 두 직선이 한 점에서 만나는지도 본다.
    if (_relation(_sub(withA, {'a': _qs(av)}), plain) != 0) return '한 점에서 만나지 않음';
    return num(av);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점과 원점을 지나는 직선의 기울기는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final s = _meet(e1, e2);
    return num(s.$2 / s.$1);
  }

  // ── 해의 개수와 두 그래프의 위치 ──
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 위치 관계는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final k = _relation(e1, e2);
    return pick((c) => c == _pos[k]);
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해에 대한 설명으로 옳은 것은\?$').firstMatch(q)) != null ||
      (m = RegExp(r'^그림은 두 일차방정식 (.+)의 그래프예요\. 이 연립방정식의 해에 대한 설명으로 옳은 것은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    if (q.startsWith('그림') && !_figMatches(p.figure, [e1, e2])) return '그림 직선과 식이 다름';
    final k = _relation(e1, e2);
    return pick((c) => c == _sol[k]);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프가 서로 평행할 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final v = _only(-30, 30, (t) => _relation(_sub(e1, {'a': '$t'}), _sub(e2, {'a': '$t'})) == 1);
    return v == null ? '평행하게 하는 a 가 하나가 아님' : num(Q(v));
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해가 무수히 많을 때, 상수 a, b에 대하여 (a \+ b|ab)의 값은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final hits = <(int, int)>[];
    for (var x = -40; x <= 40; x++) {
      for (var y = -40; y <= 40; y++) {
        if (_relation(e1, _sub(e2, {'a': '$x', 'b': '$y'})) == 2) hits.add((x, y));
      }
    }
    if (hits.length != 1) return '조건을 만족하는 a, b ${hits.length}쌍';
    final (x, y) = hits.single;
    return num(Q(m[2] == 'ab' ? x * y : x + y));
  }
  if ((m = RegExp(r'^연립방정식 (.+)의 해가 없을 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final v = _only(-30, 30, (t) => _relation(_sub(e1, {'a': '$t'}), _sub(e2, {'a': '$t'})) == 1);
    return v == null ? '해가 없게 하는 a 가 하나가 아님' : num(Q(v));
  }

  // ── 응용 ──
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점의 좌표가 (\(.+?\))일 때, □에 알맞은 자연수는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final (x, y) = _pt(m[2]!);
    if (!_holdsAt(e2, x, y)) return '둘째 식이 교점을 지나지 않음';
    final v = _only(1, 30, (t) => _holdsAt(e1.replaceAll('□', '($t)'), x, y));
    return v == null ? '□ 가 하나가 아님' : num(Q(v));
  }
  if ((m = RegExp(r'^세 직선 (.+)(?:이|가) 한 점에서 만날 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final es = m![1]!.split(', ');
    if (es.length != 3) return '세 식 아님';
    final s = _meet(es[0], es[1]);
    final v = _only(-40, 40, (t) => _holdsAt(_sub(es[2], {'a': '$t'}), s.$1, s.$2));
    return v == null ? 'a 가 하나가 아님' : num(Q(v));
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프와 x축으로 둘러싸인 삼각형의 넓이는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final s = _meet(e1, e2);
    final (a1, _, c1) = _abc(e1);
    final (a2, _, c2) = _abc(e2);
    final base = (Q(0) - c1 / a1) - (Q(0) - c2 / a2);
    final area = Q(1, 2) * base * s.$2;
    return num(area.v < 0 ? Q(0) - area : area);
  }
  if ((m = RegExp(r'^두 일차함수 (y = .+), (y = .+)의 그래프와 y축으로 둘러싸인 삼각형의 넓이는\?$').firstMatch(q)) != null) {
    final s = _meet(m![1]!, m[2]!);
    final b1 = _fn(m[1]!)!.$2, b2 = _fn(m[2]!)!.$2;
    final area = Q(1, 2) * (b1 - b2) * s.$1;
    return num(area.v < 0 ? Q(0) - area : area);
  }
  if ((m = RegExp(r'^두 일차방정식 (.+)의 그래프의 교점을 P, 첫째 직선의 x절편인 점을 A, 둘째 직선의 y절편인 점을 B, 원점을 O라 할 때, 사각형 OAPB의 넓이는\?$').firstMatch(q)) != null) {
    final (e1, e2) = _two(m![1]!);
    final pp = _meet(e1, e2);
    final (a1, _, c1) = _abc(e1);
    final (_, b2, c2) = _abc(e2);
    final ax = Q(0) - c1 / a1, by = Q(0) - c2 / b2;
    // 신발끈 공식 O(0,0) → A(ax,0) → P → B(0,by)
    final area = Q(1, 2) * (ax * pp.$2 + pp.$1 * by);
    if (pp.$1.v <= 0 || pp.$2.v <= 0 || ax.v <= pp.$1.v || by.v <= pp.$2.v) return '볼록 사각형이 아님';
    return num(area);
  }
  return '검산 꼴 없음';
}

const _fneqUnits = ['m2-fneq'];

Iterable<(ElemStage, ElemProblem)> _allProblems(int seeds) sync* {
  for (final id in _fneqUnits) {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == id);
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (var seed = 0; seed < seeds; seed++) {
          for (final p in s.buildSet(Random(seed * 11 + 3), count: 30)) {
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

/// 수 · 식 바로 뒤 조사(받침): `3가`, `= 5를` 같은 어긋남. 맞으면 null.
String? _numJosa(String text) {
  final re = RegExp(r'(\d)(을|를|이|가|은|는|과|와)(?![가-힣])');
  for (final m in re.allMatches(text)) {
    final d = int.parse(m[1]!);
    final jong = const [true, true, false, true, false, false, true, true, true, false][d]; // 영 일 이 삼 사 오 육 칠 팔 구
    final j = m[2]!;
    final ok = switch (j) { '을' || '이' || '은' || '과' => jong, _ => !jong };
    if (!ok) return m[0];
  }
  return null;
}

void main() {
  test('일차함수와 일차방정식: 단원 · 트리 · 성취기준 · 기존 레벨 연결', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    final u = units['m2-fneq']!;
    expect(u.title, '일차함수와 일차방정식');
    expect(u.term, 1);
    expect(u.trees.map((t) => t.id), ['중2-함수방정식-01', '중2-함수방정식-02', '중2-함수방정식-03']);
    expect(u.applied.id, '중2-함수방정식-응용');
    expect(u.achievementCodes, ['9수02-17', '9수02-18']);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), {'M-FN-31', 'M-FN-32', 'M-FN-35', 'M-FN-39', 'M-FN-42'});
    expect(mine.toSet().length, mine.length);
    final others = {for (final o in units.values) if (o.id != 'm2-fneq') for (final t in o.allTrees) ...t.legacyLevelIds};
    expect(mine.where(others.contains), isEmpty, reason: '중2 다른 단원에 이미 이은 레벨');
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf('m2-fneq').map((e) => e.label), ['중2 일차함수와 그래프', '중2 연립일차방정식']);
  });

  test('정답 전수 대조: 화면 글과 그림을 다시 풀어 계산한다', () {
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
    expect(count, greaterThan(1400));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(10).join('\n')}');
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-fneq');
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (final n in ElemStage.countOptions) {
          for (var seed = 0; seed < 8; seed++) {
            final set = s.buildSet(Random(seed * 29 + n), count: n);
            expect(set.length, n, reason: '${s.id} $n문제');
            expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
          }
        }
      }
    }
  });

  test('화면 글: 깔끔한 계수 · 쌓는 분수 · 조사', () {
    for (final (s, p) in _allProblems(3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\+ −|− −|\*\*|\(\+|= \+').hasMatch(all), isFalse, reason: '${s.id}: $all');
      expect(RegExp(r'(?<![\d.{/^])[01][a-z]|\^\{[01]\}').hasMatch(all), isFalse, reason: '${s.id} 계수 1 또는 0: $all');
      expect(RegExp(r'(?<![{\d}])\d+/\d+(?!\d)').hasMatch(shown.join(' ')), isFalse, reason: '${s.id} 분수 표기: $all');
      expect(RegExp(r'[+−] 0(?![\d.]| =)|y = ax [+−] 0').hasMatch(all), isFalse, reason: '${s.id} 0 항: $all');
      for (final t in shown) {
        expect(_parenJosa(t), isNull, reason: '${s.id} 괄호 뒤 조사: $t');
        expect(_numJosa(t), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
    }
  });

  test('그림은 그림을 보고 푸는 문항에만, 직선과 교점은 눈금 안에서 보인다', () {
    var n = 0;
    for (final (s, p) in _allProblems(3)) {
      final needs = p.prompt.startsWith('그림');
      expect(p.figure != null, needs, reason: '${s.id} ${p.prompt}');
      final f = p.figure;
      if (f is ElemPlaneFigure) {
        n++;
        for (final (a, b) in f.lines) {
          expect(b.abs() <= f.range - 1 || a == 0 && b.abs() <= f.range - 1, isTrue, reason: 'y절편이 눈금 안 $a, $b');
        }
        for (final k in f.verticals) {
          expect(k.abs(), lessThanOrEqualTo(f.range - 1));
        }
        if (f.lines.length == 2 && f.lines[0].$1 != f.lines[1].$1) {
          final (a1, b1) = f.lines[0];
          final (a2, b2) = f.lines[1];
          final x = (b2 - b1) / (a1 - a2), y = a1 * x + b1;
          expect(x.abs() <= f.range - 1 && y.abs() <= f.range - 1, isTrue, reason: '교점이 눈금 안 ${p.prompt}');
        }
      }
    }
    expect(n, greaterThan(20));
  });

  test('개념 원고: 트리마다 인트로 · 5단계 · 오개념 대화 · 확인 문제 · 그래프 그림', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-fneq');
    for (final t in u.trees) {
      final plan = _plan(t);
      final steps = [for (final st in plan.steps) st].where((st) => !st.isIntro).toList();
      expect(steps.length, greaterThanOrEqualTo(5), reason: t.id);
      final beats = [for (final st in steps) ...st.beats];
      expect(beats.any((b) => b.student == true), isTrue, reason: '${t.id} 오개념 대화');
      expect(beats.where((b) => b.prompt != null).length, greaterThanOrEqualTo(4), reason: '${t.id} 확인 문제');
      expect(steps.any((st) => (st.title as String).contains('오개념')), isTrue, reason: t.id);
      final planes = [for (final b in beats) if (b.figure is ElemPlaneFigure) b.figure as ElemPlaneFigure];
      expect(planes.length, greaterThanOrEqualTo(2), reason: '${t.id} 그래프 그림');
    }
    // 평행 · 일치 · 좌표축에 평행한 직선을 그림으로 보여 준다.
    final all = [for (final t in u.trees) for (final st in _plan(t).steps) for (final b in st.beats) if (b.figure is ElemPlaneFigure) b.figure as ElemPlaneFigure];
    expect(all.any((f) => f.verticals.isNotEmpty), isTrue);
    expect(all.any((f) => f.lines.length == 2 && f.lines[0].$1 == f.lines[1].$1 && f.lines[0].$2 != f.lines[1].$2), isTrue, reason: '평행');
    expect(all.any((f) => f.lines.length == 2 && f.lines[0].$1 != f.lines[1].$1), isTrue, reason: '교점');
  });

  test('연립방정식의 풀이 개념에 해가 없거나 무수히 많은 경우 Step(호롱 설명 · 오해 대화 · 계수의 비)', () {
    final t = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-system').trees.firstWhere((t) => t.id == '중2-연립-02');
    final st = [for (final s in _plan(t).steps) s].firstWhere((s) => (s.title as String).contains('해가 없거나 무수히 많을 때'));
    final speech = [for (final b in st.beats) b.speech as String].join(' ');
    expect(st.beats.any((b) => b.student == true), isTrue);
    expect(speech, contains('계수의 비'));
    expect(speech, contains('「일차함수와 일차방정식」'));
    final boards = [for (final b in st.beats) '${b.boardExpr ?? ''}'].join(' ');
    expect(boards, contains('1 : 2 = 2 : 4 = 3 : 6'));
  });

  test('읽어주기: 두 식을 이어 이름으로 쓰면 두 식 모두 「이퀄」', () {
    expect(elemSpeechText('두 일차방정식 x + y = 4, x − y = 2의 그래프의 교점의 좌표는?'),
        '두 일차방정식 엑스 더하기 와이 이퀄 4, 엑스 빼기 와이 이퀄 2의 그래프의 교점의 좌표는?');
    expect(elemSpeechText('두 직선 y = 2x + 1, y = −x + 4의 교점'), '두 직선 와이 이퀄 2엑스 더하기 1, 와이 이퀄 마이너스 엑스 더하기 4의 교점');
    // 연립방정식의 해 읽기는 그대로.
    expect(elemSpeechText('연립방정식 x + y = 4, x − y = 2의 해는?'), '연립방정식 엑스 더하기 와이는 4, 엑스 빼기 와이는 2, 이 방정식의 해는?');
    expect(elemSpeechText('일차함수 y = 2x + 1의 그래프'), '일차함수 와이 이퀄 2엑스 더하기 1의 그래프');
  });

  test('읽어주기: 문제와 보기를 어색한 기호 없이 읽는다', () {
    final weird = RegExp(r'[\\{}^…/=<>≤≥]|  |,\s*,|분의 \D');
    final bad = <String>[];
    for (final (_, p) in _allProblems(2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        final cut = spoken.replaceAll(RegExp(r'분의 (에이|네모|비)'), '').replaceAll(RegExp(r'네모\s?'), '');
        if (weird.hasMatch(cut)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });
}
