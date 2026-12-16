/// 고1 · 고2 추가학습 「절댓값 함수」 공용 도구: 절댓값 글, 절댓값이 든 다항식의 값 · 근 · 넓이 계산, 풀이 비교 문항.
///
/// 표기 규칙(고2 「적분」 [high2_integ_kit]과 같음)
/// - 절댓값은 `|x − 2|`처럼 막대를 식에 붙여 쓴다. 구간함수 `cases{식 | 조건 ; …}`의 구분자 ` | `(앞뒤 띄어쓰기)와 겹치지 않는다.
/// - 구간함수는 [pieces](`f(x) = cases{−x + 2 | x < 2 ; x − 2 | x ≥ 2}`), 정적분은 `∫_{a}{b}…dx`로 쓴다.
/// - 분수는 `{a/b}`, 지수는 위첨자(x² · x³ · x⁴)만 쓰고 `^`는 쓰지 않는다. 분수 답은 문제 끝에 「(기약분수로)」.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「y축에 대하여 대칭」 · 「원점에 대하여 대칭」 · 「y값」처럼 교과서 용어만 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

/// 개념 O/X 사실 한 줄: (문장, 참 · 거짓, 까닭).
typedef AbsFact = (String, bool, String);

ElemProblem absFact(Random r, List<AbsFact> facts) {
  final (s, t, why) = pick(r, facts);
  return h1Ox(s, t, why);
}

/// |x − a| 글.
String absX(int a, [String v = 'x']) => '|${xm(a, v)}|';

/// 계수 붙인 절댓값: cAbs(1, 'x − 1') → |x − 1|, cAbs(−1, …) → −|x − 1|, cAbs(2, …) → 2|x − 1|.
String cAbs(int c, String inner) => c == 1 ? '|$inner|' : (c == -1 ? '−|$inner|' : '${numText(c)}|$inner|');

/// 앞 항 뒤에 붙이는 절댓값 항: tAbs(2, 'x − 1') → ' + 2|x − 1|', tAbs(−1, 'x') → ' − |x|'.
String tAbs(int c, String inner) => c == 0 ? '' : (c > 0 ? ' + ${cAbs(c, inner)}' : ' − ${cAbs(-c, inner)}');

/// x² + b|x| + c 글.
String polyAbsX(int b, int c) => 'x²${tAbs(b, 'x')}${tail(c)}';

/// x² + b|x| + c의 x에서의 값.
int polyAbsXAt(int b, int c, int x) => x * x + b * x.abs() + c;

/// 정수 근 p, q를 갖는 이차식 x² − (p + q)x + pq.
List<int> quadPQ(int p, int q) => rootsQuad(p, q);

/// 서로 다른 정수 p < q (간격이 짝수이면 꼭짓점이 정수).
(int, int) evenGap(Random r, {int lo = -4, int hi = 4, int minGap = 2, int maxGap = 6}) {
  while (true) {
    final p = rnd(r, lo, hi), g = 2 * rnd(r, (minGap + 1) ~/ 2, maxGap ~/ 2);
    final q = p + g;
    if (q <= hi + 2) return (p, q);
  }
}

/// 이차식 s(x − p)(x − q)의 |값|이 k인 서로 다른 실근의 개수(꼭짓점 깊이 [depth4] / 4 기준, 4배 정수로 비교).
int quadAbsCount(int p, int q, int k) {
  if (k < 0) return 0;
  if (k == 0) return p == q ? 1 : 2;
  final d4 = (q - p) * (q - p); // 꼭짓점 깊이의 4배
  final k4 = 4 * k;
  final below = k4 < d4 ? 2 : (k4 == d4 ? 1 : 0);
  return 2 + below;
}

/// 풀이 비교 보기(고2 적분 심화와 같은 다섯 줄).
const List<String> kCmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
/// [good] · [bad]는 (풀이 1 글, 풀이 2 글), [whys]는 variant별 해설, [trigger]는 발상 트리거.
ElemProblem cmpProblem(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => kCmpChoices[2], 1 => kCmpChoices[0], 2 => kCmpChoices[1], _ => kCmpChoices[3] };
  return h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, kCmpChoices, '${whys[variant]}\n발상 트리거: $trigger');
}

/// 합답형에 발상 트리거를 붙인다.
ElemProblem hapTrig(String lead, List<HapStmt> stmts, String trigger) {
  final p = hapQ(lead, stmts);
  return ElemProblem(prompt: p.prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger');
}

/// 풀이 끝에 발상 트리거를 붙인 새 문항.
ElemProblem withTrigger(ElemProblem p, String trigger) => ElemProblem(
      prompt: p.prompt,
      answer: p.answer,
      choices: p.choices,
      figure: p.figure,
      ox: p.ox,
      explanation: '${p.explanation}\n발상 트리거: $trigger',
    );

/// 목표 참 · 거짓 조합.
List<bool> hapTarget(Random r) => pick(r, kHapTargets);

/// 「~이다」 앞에 둘 수 글(정수 · 유리수).
String frT(Fr v) => v.text;

/// 막대로 끝나는 글에 조사 붙이기: jw('y = |x − 3|', fwa) → 「y = |x − 3|과」(막대 안 식의 끝소리로 고른다).
String jw(String t, String Function(Object) f) {
  if (t.endsWith('|')) {
    final i = t.lastIndexOf('|', t.length - 2);
    final inner = t.substring(i + 1, t.length - 1);
    return '$t${f(inner).substring(inner.length)}';
  }
  return f(t);
}

/// 내림 나눗셈(음수도 바닥 방향).
int fdiv(int a, int b) => (a / b).floor();

/// 올림 나눗셈.
int cdiv(int a, int b) => (a / b).ceil();

/// x² + bx + c0 = 0의 (양수 근 개수, 0이 근인지).
(int, bool) posRoots(int b, int c0) {
  final d = b * b - 4 * c0;
  if (d < 0) return (0, false);
  if (d == 0) return (b < 0 ? 1 : 0, b == 0);
  if (c0 < 0) return (1, false);
  if (c0 == 0) return (b < 0 ? 1 : 0, true);
  return (b < 0 ? 2 : 0, false);
}

/// 방정식 x² + b|x| + c = k의 서로 다른 실근의 개수.
int wCount(int b, int c, int k) {
  final (pos, zero) = posRoots(b, c - k);
  return 2 * pos + (zero ? 1 : 0);
}

/// 막대 하나: |t − a| = n 글.
String absEval(int t, int a) => '|${numText(t)}${a == 0 ? '' : (a > 0 ? ' − $a' : ' + ${-a}')}| = ${(t - a).abs()}';

// ───────────────────────── 고2: 미분 · 적분 도구 ─────────────────────────

/// 다항식 [c]의 (2u + 1) / 2 에서의 부호(정수 근만 가질 때 단위 구간의 부호).
int signHalf(List<int> c, int u) {
  final n = c.length - 1;
  var s = 0;
  for (var i = 0; i <= n; i++) {
    // c[i]는 차수 n − i. 2ⁿ을 곱하면 c[i] · (2u + 1)^(n − i) · 2^i.
    var term = c[i];
    for (var j = 0; j < n - i; j++) {
      term *= (2 * u + 1);
    }
    for (var j = 0; j < i; j++) {
      term *= 2;
    }
    s += term;
  }
  return s.sign;
}

/// ∫_{a}{b} outer(x) · |inner(x)| dx (inner의 실근이 모두 정수일 때, a < b).
Fr absMulInt(List<int> outer, List<int> inner, int a, int b) {
  final prod = polyMul(outer, inner);
  var s = fi(0);
  for (var u = a; u < b; u++) {
    final v = defInt(prod, u, u + 1);
    s = s + (signHalf(inner, u) < 0 ? -v : v);
  }
  return s;
}

/// 인수 글: fct([(1, 2), (3, 1)]) → (x − 1)²(x − 3). 0은 x로 쓴다.
/// 근 0의 인수(x)는 맨 앞에 둔다: fct([(−1, 1), (0, 1)]) → x(x + 1).
String fct(List<(int, int)> fs) => [
      for (final (r, e) in [...fs.where((f) => f.$1 == 0), ...fs.where((f) => f.$1 != 0)])
        '${r == 0 ? 'x' : '(${xm(r)})'}${e == 1 ? '' : sup(e)}',
    ].join();

/// 인수 목록을 펼친 계수.
List<int> fctPoly(List<(int, int)> fs) {
  var c = [1];
  for (final (r, e) in fs) {
    for (var j = 0; j < e; j++) {
      c = polyMul(c, [1, -r]);
    }
  }
  return c;
}

/// 다항식 미분 계수.
List<int> dPoly(List<int> c) {
  final n = c.length - 1;
  if (n == 0) return [0];
  return [for (var i = 0; i < n; i++) c[i] * (n - i)];
}

/// |x − a|와 일차식의 곱 글: absProd(2, 0) → x|x − 2|, absProd(2, 1) → (x − 1)|x − 2|.
/// 모의고사처럼 다항식 인수를 절댓값 앞에 쓴다(2026-12-03 모의고사형 표기 점검).
String absProd(int a, int b) => b == 0 ? 'x${absX(a)}' : '${xf(b)}${absX(a)}';

/// 곱으로만 된 식인지(맨 바깥에 + · − 항이 없는지). 괄호와 절댓값 안은 건너뛴다.
bool _isProduct(String e) {
  var paren = 0, bar = 0;
  for (var i = 0; i < e.length; i++) {
    final ch = e[i];
    if (ch == '(') paren++;
    if (ch == ')') paren--;
    if (ch == '|') {
      final prev = i == 0 ? ' ' : e[i - 1];
      final opener = bar == 0 || prev == ' ' || prev == '(' || prev == '|' || prev == '−';
      bar += opener ? 1 : -1;
    }
    if (paren == 0 && bar == 0 && i > 0 && (ch == '+' || ch == '−') && e[i - 1] == ' ') return false;
  }
  return true;
}

/// 절댓값 · 인수의 곱을 적분하는 정적분 글: 곱이면 괄호 없이 붙인다.
/// defA(0, 3, '|x − 2|') → ∫_{0}{3}|x − 2|dx, defA(0, 2, 'x|x − 1|') → ∫_{0}{2}x|x − 1|dx, 여러 항이면 defi와 같다.
String defA(Object a, Object b, String e, [String v = 'x']) {
  if (!_isProduct(e) || e.startsWith('−')) return defi(a, b, e, v);
  return e.endsWith(')') || e.endsWith('|') ? '${intHead(a, b)}${e}d$v' : defi(a, b, e, v);
}
