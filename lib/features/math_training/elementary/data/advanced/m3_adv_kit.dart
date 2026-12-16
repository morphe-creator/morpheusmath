/// 중3 심화 사다리(Lv 2~4) 공용 도구.
///
/// 중1 · 중2 도구([m1Num] · [m1Choice] · [m1Hap] · [m1Compare] · 분수 Q · 위첨자 [m2Sup])를 그대로 다시 내보내고,
/// 중3에서 쓰는 근호 표기를 더한다.
/// - 근호는 언제나 `√{…}`(가로 막대)로 쓰고, 답 · 보기는 가장 간단한 꼴(근호 안에 제곱인수 없음, 계수 1은 생략, 분모에 근호 없음)이다.
/// - 근호가 든 분수는 쌓은 분수 `{√{3}/2}` · `{1 + √{5}/2}`로 쓴다.
/// - 조사는 읽는 끝소리로 고른다(√{5}는 「루트 5」, {√{3}/2}는 「2분의 루트 3」, x²은 「x의 제곱」, 30°는 「30도」).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

export 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';

// ───────────────────────── 조사(읽는 끝소리) ─────────────────────────

const String _sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';
const String _subs = '₀₁₂₃₄₅₆₇₈₉';

/// 식 [w]를 읽을 때 끝소리에 받침이 있는지.
bool m3Bat(Object w) {
  var t = '$w'.trimRight();
  while (t.endsWith(')')) {
    t = t.substring(0, t.length - 1).trimRight();
  }
  if (t.isEmpty) return false;
  final last = t[t.length - 1];
  if (_sups.contains(last)) return true;
  final si = _subs.indexOf(last);
  if (si >= 0) return m3Bat('$si');
  if (last == '}') {
    var depth = 0, i = t.length - 1;
    for (; i >= 0; i--) {
      if (t[i] == '}') depth++;
      if (t[i] == '{') {
        depth--;
        if (depth == 0) break;
      }
    }
    final inner = t.substring(i + 1, t.length - 1);
    if (i > 0 && t[i - 1] == '√') return m3Bat(inner);
    var d = 0;
    for (var k = 0; k < inner.length; k++) {
      if (inner[k] == '{') d++;
      if (inner[k] == '}') d--;
      if (inner[k] == '/' && d == 0) return m3Bat(inner.substring(0, k));
    }
    return m3Bat(inner);
  }
  if (last == 'π' || last == '°' || last == 'i') return false;
  if (RegExp(r'[\d}] ?(cm|mm|km|m|kg|g|L|mL)$').hasMatch(t)) return false;
  if (RegExp(r'[A-Z]$').hasMatch(t)) return 'LMNR'.contains(last);
  return m1Bat(t);
}

String m3Eun(Object w) => '$w${m3Bat(w) ? '은' : '는'}';
String m3I(Object w) => '$w${m3Bat(w) ? '이' : '가'}';
String m3Eul(Object w) => '$w${m3Bat(w) ? '을' : '를'}';
String m3Wa(Object w) => '$w${m3Bat(w) ? '과' : '와'}';
String m3Yo(Object w) => '$w${m3Bat(w) ? '이에요' : '예요'}';
String m3Myeon(Object w) => '$w${m3Bat(w) ? '이면' : '면'}';
String m3Raseo(Object w) => '$w${m3Bat(w) ? '이라서' : '라서'}';

// ───────────────────────── 근호 ─────────────────────────

bool m3IsSq(int n) {
  if (n < 0) return false;
  final s = sqrt(n).round();
  return s * s == n;
}

int m3Isqrt(int n) {
  var s = sqrt(n).floor();
  while (s * s > n) {
    s--;
  }
  while ((s + 1) * (s + 1) <= n) {
    s++;
  }
  return s;
}

/// n = k² × s (s는 제곱인수가 없는 수)의 (k, s).
(int, int) m3SqParts(int n) {
  var k = 1, s = n;
  for (var p = 2; p * p <= s; p++) {
    while (s % (p * p) == 0) {
      s ~/= p * p;
      k *= p;
    }
  }
  return (k, s);
}

bool m3SqFree(int n) => n > 1 && m3SqParts(n).$1 == 1;

/// 근호 글(정수 계수): k√{n}을 가장 간단한 꼴로. (1, 12) → 2√{3}, (−1, 5) → −√{5}, (3, 4) → 6.
String m3Rad(int k, int n) {
  final (p, s) = m3SqParts(n);
  final c = k * p;
  if (s == 1) return mn(c);
  if (c == 0) return '0';
  return '${c < 0 ? '−' : ''}${c.abs() == 1 ? '' : '${c.abs()}'}√{$s}';
}

/// 근호를 간단히 하지 않은 원래 글: √{n}.
String m3Root(int n) => '√{$n}';

/// a + b√s (a, b는 유리수, s는 제곱인수가 없는 2 이상의 수 또는 1).
class Sd {
  const Sd._(this.a, this.b, this.s);
  final Q a;
  final Q b;
  final int s;

  /// 정규화: √s 안의 제곱인수를 밖으로, s = 1이면 유리수로.
  factory Sd(Q a, [Q b = (0, 1), int s = 1]) {
    if (s < 1) throw ArgumentError('근호 안은 1 이상');
    final (k, f) = m3SqParts(s);
    final bb = qmul(b, qn(k));
    if (f == 1 || bb.$1 == 0) return Sd._(qadd(a, f == 1 ? bb : qn(0)), qn(0), 1);
    return Sd._(simp(a.$1, a.$2), bb, f);
  }

  factory Sd.i(int a, [int b = 0, int s = 1]) => Sd(qn(a), qn(b), s);

  bool get isRational => b.$1 == 0;
  double get value => a.$1 / a.$2 + b.$1 / b.$2 * sqrt(s);

  Sd operator +(Sd o) => _same(o, (x, y) => Sd(qadd(a, o.a), qadd(b, o.b), x));
  Sd operator -(Sd o) => _same(o, (x, y) => Sd(qsub(a, o.a), qsub(b, o.b), x));
  Sd operator -() => Sd(qneg(a), qneg(b), s);
  Sd operator *(Sd o) {
    if (isRational) return Sd(qmul(a, o.a), qmul(a, o.b), o.s);
    if (o.isRational) return Sd(qmul(a, o.a), qmul(b, o.a), s);
    if (s == o.s) return Sd(qadd(qmul(a, o.a), qmul(qmul(b, o.b), qn(s))), qadd(qmul(a, o.b), qmul(b, o.a)), s);
    if (a.$1 == 0 && o.a.$1 == 0) return Sd(qn(0), qmul(b, o.b), s * o.s);
    throw ArgumentError('다른 근호끼리의 합은 곱하지 않아요');
  }

  /// 유리수배.
  Sd scale(Q k) => Sd(qmul(a, k), qmul(b, k), s);

  /// 1 ÷ (a + b√s) = (a − b√s) ÷ (a² − b²s).
  Sd inv() {
    final den = qsub(qmul(a, a), qmul(qmul(b, b), qn(s)));
    if (den.$1 == 0) throw ArgumentError('0으로 나눔');
    final r = qdiv(qn(1), den);
    return Sd(qmul(a, r), qneg(qmul(b, r)), s);
  }

  Sd operator /(Sd o) => this * o.inv();

  Sd _same(Sd o, Sd Function(int, int) f) {
    if (isRational) return f(o.s, 0);
    if (o.isRational || o.s == s) return f(s, 0);
    throw ArgumentError('근호 안이 다른 두 수의 합');
  }

  bool eq(Sd o) => qeq(a, o.a) && qeq(b, o.b) && (isRational || s == o.s);

  @override
  String toString() => m3Sd(this);
}

/// 정수 계수 a + b√s의 글(분모 없이). a = 0이면 b√s만.
String _intSurd(int a, int b, int s) {
  if (b == 0 || s == 1) return mn(a + (s == 1 ? b : 0));
  final r = '${b.abs() == 1 ? '' : '${b.abs()}'}√{$s}';
  if (a == 0) return b < 0 ? '−$r' : r;
  if (a < 0 && b > 0) return '$r − ${-a}';
  return '${mn(a)} ${b < 0 ? '−' : '+'} $r';
}

/// 화면 글: 3 + 2√{5}, {√{3}/2}, {1 + √{5}/2}, −{√{2}/4}.
String m3Sd(Sd x) {
  if (x.isRational) return qs(x.a);
  final l = lcm(x.a.$2, x.b.$2);
  final an = x.a.$1 * (l ~/ x.a.$2), bn = x.b.$1 * (l ~/ x.b.$2);
  if (l == 1) return _intSurd(an, bn, x.s);
  if (an <= 0 && bn < 0) return '−{${_intSurd(-an, -bn, x.s)}/$l}';
  return '{${_intSurd(an, bn, x.s)}/$l}';
}

/// 근호 값 5지선다: 정답 [v]와 서로 다른 오답 값들로 보기를 만든다(값이 같은 보기 없음).
ElemAdvancedItem m3SdChoice(Random r, String prompt, Sd v, List<Sd> wrong, String explanation) {
  final ws = <String>[];
  final seen = <String>{m3Sd(v)};
  final extra = <Sd>[
    ...wrong,
    v + Sd.i(1),
    v - Sd.i(1),
    -v,
    v.scale(qn(2)),
    v + Sd(qn(0), qn(1), v.isRational ? 2 : v.s),
    v - Sd(qn(0), qn(1), v.isRational ? 2 : v.s),
    v + Sd.i(2),
  ];
  for (final w in extra) {
    final t = m3Sd(w);
    if (seen.add(t)) ws.add(t);
  }
  final p = !v.isRational || !m3Sd(v).contains('{') ? prompt : '$prompt (기약분수로)';
  return m1Choice(r, p, m3Sd(v), ws, explanation);
}

/// 답이 근호일 수도, 유리수일 수도 있는 문항: 0 이상의 정수면 단답, 아니면 고르기.
ElemAdvancedItem m3Ans(Random r, String prompt, Sd v, List<Sd> wrong, String explanation) {
  if (v.isRational && qisInt(v.a) && v.a.$1 >= 0) return m1Num(prompt, v.a.$1, explanation);
  return m3SdChoice(r, prompt, v, wrong, explanation);
}

/// 「풀이 1 vs 풀이 2」에서 쓰는 같은 [_uniq] 도우미: 서로 다른 문장 3개.
List<HapStmt> m3Uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

/// 「풀이 1 vs 풀이 2」 묶음: [sound] 0이면 두 풀이 모두 옳고, 1이면 풀이 1이, 2면 풀이 2가 틀린 풀이다.
ElemAdvancedItem m3Compare(Random r, String q, String good1, String good2, String bad, String right, String Function(int sound) exp) {
  final sound = rnd(r, 0, 2);
  return m1Compare(q, sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, right, exp(sound));
}

/// 이차식 ax² + bx + c 글(문자 [v]).
String m3Quad(int a, int b, int c, [String v = 'x']) => poly([(a, '$v²'), (b, v), (c, '')]);

/// (x + p) 글: p = 0이면 x, 음수면 (x − 3).
String m3Lin(int p, [String v = 'x']) => p == 0 ? v : '($v ${p < 0 ? '−' : '+'} ${p.abs()})';

/// 점 글 (2, −3).
String m3Pt(int x, int y) => '(${mn(x)}, ${mn(y)})';
