import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

// ═════════════════ 독립 검산기: 화면 글을 그대로 읽어 다항식으로 계산한다 ═════════════════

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

int _int(String s) => int.parse(s.replaceAll('−', '-'));

// ───────── 부등식 ─────────

const _flipOp = {'<': '>', '>': '<', '≤': '≥', '≥': '≤'};

(P, String, P) _ineq(String s) {
  final m = RegExp(r'^(.+?) ([<>≤≥]) (.+)$').firstMatch(s.trim())!;
  return (_p(m[1]!), m[2]!, _p(m[3]!));
}

bool _holds(Q l, String op, Q r) => switch (op) { '<' => l.v < r.v, '>' => l.v > r.v, '≤' => l.v <= r.v, _ => l.v >= r.v };

/// 일차부등식(문자 x)을 풀어 (부등호, 경계).
(String, Q) _solve(String s) {
  final (l, op, r) = _ineq(s);
  final d = l - r;
  if (!d.t.keys.every((k) => k == '' || k == 'x:1')) throw StateError('일차가 아님: $s');
  final a = d.coef('x:1'), b = d.coef('');
  if (a.isZero) throw StateError('x가 없음: $s');
  return (a.v > 0 ? op : _flipOp[op]!, (Q(0) - b) / a);
}

/// 수직선 그림이 나타내는 해(한쪽이 열린 해만): (부등호, 경계).
(String, Q) _readLine(ElemIneqLineFigure f) {
  if (f.from != null && f.to != null) throw StateError('두 경계');
  if (f.from != null) return (f.fromClosed ? '≥' : '>', Q(f.from!));
  return (f.toClosed ? '≤' : '<', Q(f.to!));
}

(String, Q) _readSol(String s) {
  final m = RegExp(r'^x ([<>≤≥]) (−?[\d.]+)$').firstMatch(s)!;
  return (m[1]!, _p(m[2]!).coef(''));
}

/// 괄호 뒤 조사(교과서식) 검사: 괄호 안 마지막 글자를 읽은 소리의 받침을 따른다. 맞으면 null.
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

// ═════════════════ 문항 꼴마다 검산 ═════════════════

String? _verify(ElemProblem p) {
  final q = p.prompt;
  final a = p.answer;
  final wrongs = [...?p.choices]..remove(a);
  RegExpMatch? m;

  bool allDiffer(bool Function(String) right) => right(a) && wrongs.every((w) => !right(w));

  // 식의 계산 ───────────────────────────
  if ((m = RegExp(r'^(.+) = (.+)에서 □에 알맞은 수는\?$').firstMatch(q)) != null) {
    final l = m![1]!.replaceAll('□', a), r = m[2]!.replaceAll('□', a);
    return _p(l) == _p(r) ? null : '□ 대입 불일치';
  }
  if ((m = RegExp(r'^(.+)(?:을|를) (?:간단히 하면|전개하면)\?$').firstMatch(q)) != null) {
    final want = _p(m![1]!);
    return allDiffer((c) => _p(c) == want) ? null : '간단히 한 식 불일치';
  }
  if ((m = RegExp(r'^(.+)(?:을|를) 간단히 했을 때, 계수는\?$').firstMatch(q)) != null) {
    final v = _p(m![1]!);
    return v.t.length == 1 && v.t.values.first == Q(_int(a)) ? null : '계수 불일치 $v';
  }
  if ((m = RegExp(r'^(.+)(?:을|를) (?:간단히 했을|전개했을) 때, (.+)의 계수는\?$').firstMatch(q)) != null) {
    final v = _p(m![1]!), term = _p(m[2]!);
    return v.coef(term.t.keys.single) == Q(_int(a)) ? null : '항의 계수 불일치';
  }
  if ((m = RegExp(r'^(.+)(?:을|를) 간단히 했을 때, 상수항은\?$').firstMatch(q)) != null) {
    return _p(m![1]!).coef('') == Q(_int(a)) ? null : '상수항 불일치';
  }
  if ((m = RegExp(r'^([a-z]) = (−?\d+)(?:, ([a-z]) = (−?\d+))?일 때, (.+)의 값은\?$').firstMatch(q)) != null) {
    final vals = {m![1]!: _int(m[2]!), if (m[3] != null) m[3]!: _int(m[4]!)};
    return _p(m[5]!).at(vals) == Q(_int(a)) ? null : '식의 값 불일치';
  }
  if ((m = RegExp(r'^다음 중 ([a-z])에 대한 이차식인 것은\?$').firstMatch(q)) != null) {
    final x = m![1]!;
    bool quad(String c) {
      final v = _p(c);
      return v.polynomial && v.degIn(x) == 2;
    }
    return allDiffer(quad) ? null : '이차식 판별 불일치';
  }
  if ((m = RegExp(r'^□ ([×÷]) (.+) = (.+)일 때, □에 알맞은 식은\?$').firstMatch(q)) != null) {
    bool fits(String c) => _p('($c) ${m![1]} ${m[2]}') == _p(m[3]!);
    return allDiffer(fits) ? null : '어떤 식 불일치';
  }
  if ((m = RegExp(r'^넓이가 (.+)인 직사각형의 가로의 길이가 (.+)일 때, 세로의 길이는\?$').firstMatch(q)) != null) {
    final want = _p(m![1]!) / _p(m[2]!);
    return allDiffer((c) => _p(c) == want) ? null : '세로 불일치';
  }
  if ((m = RegExp(r'^밑변의 길이가 (.+)이고 넓이가 (.+)인 삼각형의 높이는\?$').firstMatch(q)) != null) {
    final want = _p(m![2]!) * P.c(Q(2)) / _p(m[1]!);
    return allDiffer((c) => _p(c) == want) ? null : '높이 불일치';
  }
  if ((m = RegExp(r'^밑면의 가로의 길이가 (.+), 세로의 길이가 (.+)이고 부피가 (.+)인 직육면체의 높이는\?$').firstMatch(q)) != null) {
    final want = _p(m![3]!) / (_p(m[1]!) * _p(m[2]!));
    return allDiffer((c) => _p(c) == want) ? null : '높이 불일치';
  }

  // 일차부등식 ───────────────────────────
  if ((m = RegExp(r'^부등식 □x − (\d+) ([<>≤≥]) (−?\d+)의 해가 (x .+)일 때, □에 알맞은 자연수는\?$').firstMatch(q)) != null) {
    final want = _readSol(m![4]!);
    String sol(int k) {
      final (o, b) = _solve('${k}x − ${m![1]} ${m[2]} ${m[3]}');
      return '$o $b';
    }
    final hits = [for (var k = 1; k <= 30; k++) if (sol(k) == '${want.$1} ${want.$2}') k];
    return hits.length == 1 && hits.single == _int(a) ? null : '□ 계수 불일치 $hits';
  }
  if ((m = RegExp(r'^부등식 (.+)의 해가 (x .+)일 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final s = m![1]!.replaceAll(RegExp(r'(?<![a-z])a(?![a-z])'), '(${a.replaceAll('-', '−')})');
    final got = _solve(s), want = _readSol(m[2]!);
    return got == want ? null : '상수 a 불일치';
  }
  if ((m = RegExp(r'^두 부등식 (.+), (.+)의 해가 서로 같을 때, 상수 a의 값은\?$').firstMatch(q)) != null) {
    final first = _solve(m![1]!);
    final second = _solve(m[2]!.replaceAll(RegExp(r'(?<![a-z])a(?![a-z])'), '(${a.replaceAll('-', '−')})'));
    return first == second ? null : '해가 같지 않음';
  }
  if ((m = RegExp(r'^부등식 (.+)의 해를 수직선 위에 바르게 나타낸 것은\?$').firstMatch(q)) != null) {
    // 그림 객관식: 보기 그림을 직접 읽어 해와 맞는 것이 정답 하나뿐인지 본다.
    final want = _solve(m![1]!);
    final figs = p.choiceFigures;
    if (figs == null || figs.length != p.choices!.length) return '보기 그림 없음';
    final i = p.choices!.indexOf(a);
    for (var j = 0; j < figs.length; j++) {
      final fj = figs[j];
      if (fj is! ElemIneqLineFigure) return '보기 그림 종류';
      final got = _readLine(fj);
      if ((got == want) != (j == i)) return '수직선 그림 불일치 $want / $got';
    }
    return null;
  }
  if ((m = RegExp(r'^다음 중 해를 수직선 위에 나타낸 것이 그림과 같은 부등식은\?$').firstMatch(q)) != null) {
    final f = p.figure;
    if (f is! ElemIneqLineFigure) return '수직선 그림 없음';
    final want = _readLine(f);
    return allDiffer((c) => _solve(c) == want) ? null : '그림의 해 불일치 $want';
  }
  if ((m = RegExp(r'^부등식 (.+)의 해는\?$').firstMatch(q)) != null) {
    final want = _solve(m![1]!);
    return allDiffer((c) => _readSol(c) == want) ? null : '해 불일치 $want';
  }
  if ((m = RegExp(r'^부등식 (.+)(?:을|를) 만족하는 (가장 큰|가장 작은) 정수 x는\?$').firstMatch(q)) != null) {
    final (l, op, r) = _ineq(m![1]!);
    final xs = [for (var x = -300; x <= 300; x++) if (_holds(l.at({'x': x}), op, r.at({'x': x}))) x];
    final want = m[2] == '가장 큰' ? xs.reduce(max) : xs.reduce(min);
    return want == _int(a) && xs.length < 601 ? null : '정수해 불일치 $want';
  }
  if ((m = RegExp(r'^부등식 (.+)(?:을|를) 만족하는 자연수 x의 개수는\?$').firstMatch(q)) != null) {
    final (l, op, r) = _ineq(m![1]!);
    final n = [for (var x = 1; x <= 500; x++) if (_holds(l.at({'x': x}), op, r.at({'x': x}))) x].length;
    return n == _int(a) && n < 400 ? null : '자연수 해 개수 불일치 $n';
  }
  if ((m = RegExp(r'^x의 값이 (.+)일 때, 부등식 (.+)의 해는 모두 몇 개일까요\?$').firstMatch(q)) != null) {
    final xs = m![1]!.split(', ').map(_int);
    final (l, op, r) = _ineq(m[2]!);
    return xs.where((x) => _holds(l.at({'x': x}), op, r.at({'x': x}))).length == _int(a) ? null : '해의 개수 불일치';
  }
  if ((m = RegExp(r'^다음 중 x = (−?\d+)(?:이|가) 해인 부등식은\?$').firstMatch(q)) != null) {
    final x = _int(m![1]!);
    bool t(String c) {
      final (l, op, r) = _ineq(c);
      return _holds(l.at({'x': x}), op, r.at({'x': x}));
    }
    return allDiffer(t) ? null : '참인 부등식 불일치';
  }
  if ((m = RegExp(r'^a ([<>]) b일 때, (.+)(?:와|과) (.+) 중 더 큰 것은\?$').firstMatch(q)) != null) {
    final vals = m![1] == '<' ? {'a': 1, 'b': 2} : {'a': 2, 'b': 1};
    final x = _p(m[2]!).at(vals), y = _p(m[3]!).at(vals);
    final want = x.v > y.v ? m[2]! : m[3]!;
    return allDiffer((c) => c == want) ? null : '더 큰 식 불일치';
  }
  if (q == 'a < b일 때, 다음 중 옳은 것은?') {
    bool t(String c) {
      final (l, op, r) = _ineq(c);
      final r1 = _holds(l.at({'a': 1, 'b': 2}), op, r.at({'a': 1, 'b': 2}));
      final r2 = _holds(l.at({'a': -3, 'b': 5}), op, r.at({'a': -3, 'b': 5}));
      if (r1 != r2) throw StateError('a, b 값에 따라 달라짐: $c');
      return r1;
    }
    return allDiffer(t) ? null : '옳은 것 불일치';
  }
  if ((m = RegExp(r'^x ([<>≤≥]) (−?\d+)일 때, (.+)의 값의 범위는\?$').firstMatch(q)) != null) {
    final e = _p(m![3]!);
    final k = e.coef('x:1');
    final wantOp = k.v > 0 ? m[1]! : _flipOp[m[1]!]!;
    final bound = e.at({'x': _int(m[2]!)});
    bool right(String c) {
      final (l, op, r) = _ineq(c);
      return l == e && op == wantOp && r == P.c(bound);
    }
    return allDiffer(right) ? null : '범위 불일치';
  }
  final phrases = <RegExp, String Function(RegExpMatch)>{
    RegExp(r'^「x는 (\d+)보다 크지 않다」'): (m) => 'x ≤ ${m[1]}',
    RegExp(r'^「x의 (\d+)배는 (\d+) 이상이다」'): (m) => '${m[1]}x ≥ ${m[2]}',
    RegExp(r'^「x에 (\d+)(?:을|를) 더한 수는 (\d+) 미만이다」'): (m) => 'x + ${m[1]} < ${m[2]}',
    RegExp(r'^「x에서 (\d+)(?:을|를) 뺀 수는 (\d+) 초과이다」'): (m) => 'x − ${m[1]} > ${m[2]}',
    RegExp(r'^「x의 (\d+)배에서 (\d+)(?:을|를) 뺀 수는 (\d+)보다 작지 않다」'): (m) => '${m[1]}x − ${m[2]} ≥ ${m[3]}',
  };
  for (final e in phrases.entries) {
    final mm = e.key.firstMatch(q);
    if (mm != null) return allDiffer((c) => c == e.value(mm)) ? null : '부등식 표현 불일치';
  }
  if ((m = RegExp(r'^한 개에 (\d+)원인 사탕 x개와 (\d+)원짜리 상자 하나의 값이 (\d+)원 (이하|미만|이상)예요\. 이것을 부등식으로 나타내면\?$').firstMatch(q)) != null) {
    final op = {'이하': '≤', '미만': '<', '이상': '≥'}[m![4]]!;
    return allDiffer((c) => c == '${m![1]}x + ${m[2]} $op ${m[3]}') ? null : '식 세우기 불일치';
  }
  if ((m = RegExp(r'^한 개에 (\d+)원인 과자를 몇 개 사서 (\d+)원짜리 바구니에 담으려고 해요\. 전체 금액이 (\d+)원 이하가 되게 하려면 과자는 최대 몇 개까지 살 수 있을까요\?$').firstMatch(q)) != null) {
    final p0 = _int(m![1]!), b = _int(m[2]!), t = _int(m[3]!);
    final best = [for (var x = 0; x <= 200; x++) if (p0 * x + b <= t) x].reduce(max);
    return best == _int(a) ? null : '최대 개수 불일치';
  }
  if ((m = RegExp(r'^공책이 동네 문구점에서는 한 권에 (\d+)원, 할인 매장에서는 한 권에 (\d+)원이에요\. 할인 매장에 다녀오려면 교통비가 (\d+)원 들어요\. 할인 매장에서 사는 것이 더 싸려면 공책을 최소 몇 권 사야 할까요\?$').firstMatch(q)) != null) {
    final pp = _int(m![1]!), qq = _int(m[2]!), t = _int(m[3]!);
    final best = [for (var x = 1; x <= 200; x++) if (qq * x + t < pp * x) x].reduce(min);
    return best == _int(a) ? null : '최소 권수 불일치';
  }
  if ((m = RegExp(r'^연속하는 세 자연수의 합이 (\d+)보다 작아요\. 세 수 중 가장 큰 수가 될 수 있는 가장 큰 값은\?$').firstMatch(q)) != null) {
    final s = _int(m![1]!);
    final best = [for (var n = 1; n <= 100; n++) if (n + (n + 1) + (n + 2) < s) n + 2].reduce(max);
    return best == _int(a) ? null : '연속하는 수 불일치';
  }
  if ((m = RegExp(r'^같은 길을 갈 때는 시속 (\d+) km, 올 때는 시속 (\d+) km로 걸어서 다녀오려고 해요\. 전체 걸리는 시간이 (\d+)시간 이내가 되게 하려면 최대 몇 km 떨어진 곳까지 갈 수 있을까요\?$').firstMatch(q)) != null) {
    final x1 = _int(m![1]!), x2 = _int(m[2]!), t = _int(m[3]!);
    final best = [for (var x = 0; x <= 200; x++) if ((Q(x, x1) + Q(x, x2)).v <= t) x].reduce(max);
    return best == _int(a) && (Q(best, x1) + Q(best, x2)) == Q(t) ? null : '거리 불일치';
  }
  if ((m = RegExp(r'^두 번의 수학 시험에서 (\d+)점, (\d+)점을 받았어요\. 세 번의 평균이 (\d+)점 이상이 되려면 세 번째 시험에서 최소 몇 점을 받아야 할까요\?$').firstMatch(q)) != null) {
    final s1 = _int(m![1]!), s2 = _int(m[2]!), avg = _int(m[3]!);
    final best = [for (var x = 0; x <= 100; x++) if (s1 + s2 + x >= 3 * avg) x].reduce(min);
    return best == _int(a) ? null : '평균 불일치';
  }
  return '검사하지 못한 문항 꼴';
}

// ═════════════════ 테스트 ═════════════════

const _algebraUnits = ['m2-expr', 'm2-ineq'];

Iterable<(ElemStage, ElemProblem)> _allProblems(int seeds) sync* {
  for (final u in ElemCourses.forGrade(8)!.units.where((u) => _algebraUnits.contains(u.id))) {
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (var seed = 0; seed < seeds; seed++) {
          for (final p in s.buildSet(Random(seed * 17 + 3), count: 30)) {
            yield (s, p);
          }
        }
      }
    }
  }
}

void main() {
  test('식의 계산 · 일차부등식: 단원 · 트리 · 기존 레벨 연결', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    expect(units['m2-expr']!.trees.map((t) => t.id), ['중2-식-01', '중2-식-02', '중2-식-03']);
    expect(units['m2-ineq']!.trees.map((t) => t.id), ['중2-부등식-01', '중2-부등식-02', '중2-부등식-03']);
    expect(units['m2-expr']!.applied.id, '중2-식-응용');
    expect(units['m2-ineq']!.applied.id, '중2-부등식-응용');
    // 2022 교육과정 밖(지수 0 · 음의 지수 · 다항식끼리의 곱)은 연결하지 않는다.
    final legacy = [for (final id in _algebraUnits) for (final t in units[id]!.allTrees) ...t.legacyLevelIds];
    for (final no in ['M-EXP-06', 'M-EXP-12', 'M-POLY-10', 'M-INEQ-18', 'M-INEQ-19']) {
      expect(legacy, isNot(contains(no)));
    }
    expect(legacy.toSet().length, legacy.length, reason: '같은 레벨을 두 트리에 겹쳐 잇지 않는다');
    // 수직선(M-INEQ-02)은 일차부등식의 풀이(수직선 문항이 있는 트리)에 잇는다.
    expect(units['m2-ineq']!.trees[1].legacyLevelIds, contains('M-INEQ-02'));
  });

  test('수직선: 개념 Step에 그림이 있고, 그림 객관식 · 그림 보고 고르기 문항이 모두 나온다', () {
    final ineq = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-ineq');
    final t2 = ineq.trees[1];
    final plan = t2.screens.map((s) => s.lessonPlan).whereType<Object>().first as dynamic;
    final figs = [
      for (final st in plan.steps)
        for (final b in st.beats) if (b.figure != null) b.figure,
    ];
    expect(figs.whereType<ElemIneqLineFigure>().length, greaterThanOrEqualTo(3));
    final set = t2.stages.first.buildSet(Random(3), count: 30);
    final pick = set.where((p) => p.choiceFigures != null).toList();
    final see = set.where((p) => p.figure is ElemIneqLineFigure).toList();
    expect(pick, isNotEmpty);
    expect(see, isNotEmpty);
    for (final p in pick) {
      expect(p.choiceFigures!.every((f) => f is ElemIneqLineFigure), isTrue);
      expect(p.choiceFigures!.map(elemFigureKey).toSet().length, p.choices!.length, reason: '보기 그림이 서로 달라야 한다');
    }
    // 글로 설명한 보기(「4에 속이 찬 점, 오른쪽」)는 더 이상 없다.
    for (final (_, p) in _allProblems(2)) {
      expect([...?p.choices].any((c) => c.contains('속이 찬') || c.contains('속이 빈')), isFalse, reason: p.prompt);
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
    for (final id in _algebraUnits) {
      final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == id);
      for (final t in u.trees) {
        final plan = t.screens.map((s) => s.lessonPlan).whereType<Object>().first as dynamic;
        for (final st in [...plan.steps, ...plan.supplements]) {
          for (final b in st.beats) {
            final pr = b.prompt;
            for (final x in [b.speech as String, if (pr != null) ...[pr.question as String, pr.reveal as String, ...(pr.choices as List).cast<String>()]]) {
              final why = _parenJosa(x);
              if (why != null) bad.add('${t.id}: $why  [$x]');
            }
          }
        }
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
    expect(elemSpeechText('(2x + 3y) − (x − 2y)를 간단히 하면?'), '괄호 열고 2엑스 더하기 3와이 괄호 닫고 빼기 괄호 열고 엑스 빼기 2와이를 간단히 하면?');
  });

  test('지수: 음의 지수 꼴 답은 내지 않는다(1/aⁿ 꼴까지)', () {
    for (final (s, p) in _allProblems(3)) {
      for (final t in [p.answer, ...?p.choices]) {
        expect(RegExp(r'\^\{[−-]').hasMatch(t), isFalse, reason: '${s.id}: $t');
      }
    }
    final expr = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-expr');
    final plan = expr.trees.first.screens.map((s) => s.lessonPlan).whereType<Object>().first as dynamic;
    final titles = [for (final st in plan.steps) st.title as String];
    expect(titles.any((t) => t.contains('나누는 식의 지수가 더 크면')), isTrue, reason: '$titles');
    expect(elemSpeechText('a^{−3}'), '에이의 마이너스 3제곱');
  });

  test('아랫단계 연결: 식의 계산 ← 중1 문자와 식 · 소인수분해, 일차부등식 ← 중1 일차방정식 · 정수와 유리수', () {
    expect(ElemPrereqMap.lowerOf('m2-expr').map((e) => e.label), ['중1 문자와 식', '중1 소인수분해']);
    expect(ElemPrereqMap.lowerOf('m2-ineq').map((e) => e.label), ['중1 일차방정식', '중1 정수와 유리수']);
  });

  test('정답 전수 대조: 화면 글을 다항식으로 다시 계산한다', () {
    final bad = <String>[];
    var count = 0;
    final kinds = <String, int>{};
    for (final (s, p) in _allProblems(6)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer), reason: '${s.id} ${p.prompt}');
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
        expect(p.choices!.length, greaterThanOrEqualTo(2), reason: '${s.id} ${p.prompt}');
      } else {
        expect(RegExp(r'^-?\d{1,6}$').hasMatch(p.answer), isTrue, reason: '${s.id} ${p.answer}');
        if (p.answer.startsWith('-')) expect(p.signed, isTrue, reason: '${s.id} 음수 답은 − 키가 필요');
      }
      String? why;
      try {
        why = _verify(p);
      } catch (e) {
        why = '검산 오류 $e';
      }
      kinds[s.id] = (kinds[s.id] ?? 0) + 1;
      if (why != null) bad.add('${s.id}: ${p.prompt} => ${p.answer} ${p.choices ?? ''} ($why)');
    }
    expect(count, greaterThan(3500));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(10).join('\n')}');
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    for (final id in _algebraUnits) {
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

  test('화면 글: 지수는 중괄호 위첨자, 분수는 쌓는 표기, 깔끔한 계수', () {
    for (final (s, p) in _allProblems(3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'\^(?!\{)').hasMatch(all), isFalse, reason: '${s.id} 지수 표기: $all');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\+ −|− −|\*\*').hasMatch(all), isFalse, reason: '${s.id}: $all');
      expect(RegExp(r'(?<![\d.{/^])[01][a-z]|\^\{[01]\}').hasMatch(all), isFalse, reason: '${s.id} 계수·지수 1 또는 0: $all');
      expect(RegExp(r'(?<![{\d}])\d+/\d+(?!\d)').hasMatch(shown.join(' ')), isFalse, reason: '${s.id} 분수 표기: $all');
      expect(all.contains('/−'), isFalse, reason: '${s.id} 분모의 음수: $all');
      if (p.prompt.contains('^{□}')) expect(int.parse(p.answer), greaterThanOrEqualTo(2), reason: '${s.id} 지수 1은 쓰지 않는다: ${p.prompt}');
      // 화면에서 실제로 위첨자 · 분수로 그려지는지(그릴 것이 있으면 elemHasMath).
      for (final t in shown) {
        if (t.contains('^') || RegExp(r'\{[^{}]*/').hasMatch(t)) expect(elemHasMath(t), isTrue, reason: t);
      }
    }
  });

  test('읽어주기: 부등호 · 음수 · 지수를 기호 없이 자연스럽게', () {
    final bad = <String>[];
    for (final (_, p) in _allProblems(2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (RegExp(r'[\\{}^…/<>≤≥A-Za-z□]|  |,\s*,').hasMatch(spoken)) {
          bad.add('$t → $spoken');
        }
      }
    }
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(12).join('\n')}');
  });

  group('읽어주기 예시', () {
    const cases = {
      '부등식 2x − 1 < 5의 해는?': '2엑스 빼기 1은 5보다 작다, 이 부등식의 해는?',
      'x > 3': '엑스는 3보다 크다',
      'x ≥ −2': '엑스는 마이너스 2보다 크거나 같다',
      '−3x + 1 > −5': '마이너스 3엑스 더하기 1은 마이너스 5보다 크다',
      'a < b일 때, −2a와 −2b 중 더 큰 것은?': '에이가 비보다 작을 때, 마이너스 2에이와 마이너스 2비 중 더 큰 것은?',
      '−1 < x ≤ 4': '엑스는 마이너스 1보다 크고 4보다 작거나 같다',
      '부등식 {x/2} − 1 ≥ {x/3}의 해는?': '2분의 엑스 빼기 1은 3분의 엑스보다 크거나 같다, 이 부등식의 해는?',
      '부등식 3(x + 2) ≤ x + 14를 만족하는 자연수 x의 개수는?': '3 괄호 열고 엑스 더하기 2는 엑스 더하기 14보다 작거나 같다, 이 부등식을 만족하는 자연수 엑스의 개수는?',
      'a^{5} × a^{4} = a^{□}에서 □에 알맞은 수는?': '에이의 5제곱 곱하기 에이의 4제곱은 에이의 네모 제곱에서 네모에 알맞은 수는?',
      '3a^{2}b × (−2ab^{3})을 간단히 하면?': '3에이의 제곱 비 곱하기 마이너스 2에이비의 세제곱을 간단히 하면?',
      '(a^{2})^{3}': '괄호 열고 에이의 제곱 괄호 닫은 식의 세제곱',
      '(−2)^{4}': '괄호 열고 마이너스 2 괄호 닫은 식의 4제곱',
      '12a^{5} ÷ 4a^{2}': '12에이의 5제곱 나누기 4에이의 제곱',
      '{1/x^{3}}': '엑스의 세제곱분의 1',
      '6ab': '6에이비',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(elemSpeechText(e.key), e.value));
    }
    test('숫자끼리 비교와 기존 읽기는 그대로', () {
      expect(elemSpeechText('3 > 2'), contains('>'));
      expect(elemSpeechText('(−3) + (−5) = ?'), '마이너스 3 더하기 마이너스 5는 얼마일까요?');
      expect(elemSpeechText('{3/4}'), '4분의 3');
    });
  });

  testWidgets('지수가 든 분수 · 문자 뒤 지수를 위첨자로 그린다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            elemMathText('{12a^{5}/4a^{2}} = 3a^{3}'),
            elemMathText('3a^{2}b^{3}'),
            elemMathText('{3/4}'),
          ],
        ),
      ),
    ));
    expect(find.byKey(const ValueKey('elem-frac-12a^{5}-4a^{2}')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-3-4')), findsOneWidget);
    // 분수 안 2개 + 3a^{3} 1개 + 3a^{2}b^{3} 2개
    expect(find.byType(ElemSuperscript), findsNWidgets(5));
    expect(find.textContaining('^'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
