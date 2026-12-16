/// 중1 심화 사다리(Lv 2~4) 생성기 공용 도구.
///
/// 고1 · 고2 사다리와 같은 틀을 쓴다.
/// - 단답은 0 이상의 정수만 숫자판으로 받는다. 음수 · 분수 · 식 · π 답은 5지선다로 고른다.
/// - 분수 정답 문항은 문제 끝에 `(기약분수로)`를 붙이고, 분수는 `{a/b}`, 음수는 `−`(U+2212), 거듭제곱은 위첨자(`2³`, `x²`)로 쓴다.
/// - 〈보기〉 ㄱ·ㄴ·ㄷ 합답형([hapQ])과 「풀이 1 vs 풀이 2」 비교([m1Compare])를 레벨마다 섞는다.
/// - 모든 풀이 끝에 「발상 트리거」 한 줄을 붙인다. 문제 · 보기는 `~다.` · `~은?`, 풀이는 해요체.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart'
    show rnd, pick, sup, numText, pickDistinct, gcd, lcm, isPrime, divisorsOf, primesUpTo, hapQ, HapStmt, kHapTargets, h1Batchim;

ElemAdvancedItem m1Item(ElemProblem p) => ElemAdvancedItem(p);

/// 합답형 목표 참 · 거짓 조합.
List<bool> m1Target(Random r) => pick(r, kHapTargets);

// ───────────────────────── 조사 ─────────────────────────

/// 받침 판단: 위첨자로 끝나면 「제곱」으로 읽으니 받침이 있다. 그 밖은 고1 도구([h1Batchim])와 같다
/// (분수 {a/b}는 「b분의 a」로 읽어 분자 끝소리, 수는 한국어 읽기).
bool m1Bat(Object w) {
  final t = '$w'.replaceAll(RegExp(r'[})\s]+$'), '');
  if (t.isNotEmpty && '⁰¹²³⁴⁵⁶⁷⁸⁹'.contains(t[t.length - 1])) return true;
  if (t.endsWith('π')) return false;
  // 분수 {분자/분모}는 「분모분의 분자」로 읽으니 분자의 끝소리.
  final f = RegExp(r'\{([^{}/]*)/[^{}]*\}\s*$').firstMatch('$w');
  if (f != null && '$w'.trimRight().endsWith('}')) return m1Bat(f.group(1)!);
  // 문자: x 엑스 · y 와이 · a 에이 · b 비는 받침 없음, n 엔 · m 엠 · l 엘은 받침 있음.
  if (t.isNotEmpty && 'nml'.contains(t[t.length - 1])) return true;
  if (t.isNotEmpty && 'xyabcdkpq'.contains(t[t.length - 1])) return false;
  return h1Batchim(w);
}

String m1Eun(Object w) => '$w${m1Bat(w) ? '은' : '는'}';
String m1I(Object w) => '$w${m1Bat(w) ? '이' : '가'}';
String m1Eul(Object w) => '$w${m1Bat(w) ? '을' : '를'}';
String m1Wa(Object w) => '$w${m1Bat(w) ? '과' : '와'}';

/// 「~예요/이에요」.
String yo(Object w) => '$w${m1Bat(w) ? '이에요' : '예요'}';

/// 으로/로(ㄹ 받침 · 1 · 7 · 8은 「로」).
String m1Ro(Object w) {
  final s = '$w';
  final t = s.replaceAll(RegExp(r'[})\s]+$'), '');
  final last = t.isEmpty ? '' : t[t.length - 1];
  final rieul = const {'1', '7', '8', '¹', '⁷', '⁸'}.contains(last) ||
      (last.isNotEmpty && last.codeUnitAt(0) >= 0xAC00 && last.codeUnitAt(0) <= 0xD7A3 && (last.codeUnitAt(0) - 0xAC00) % 28 == 8);
  return '$s${m1Bat(s) && !rieul ? '으로' : '로'}';
}

// ───────────────────────── 수 · 식 표기 ─────────────────────────

/// 음수는 −로.
String mn(int v) => numText(v);

/// 괄호 붙인 수(음수만 괄호): 3, (−3).
String pn(int v) => v < 0 ? '(−${-v})' : '$v';

/// 기약분수 (분모 양수).
(int, int) simp(int n, int d) {
  if (d == 0) throw ArgumentError('분모 0');
  final g = gcd(n.abs(), d.abs());
  var a = n ~/ g, b = d ~/ g;
  if (b < 0) {
    a = -a;
    b = -b;
  }
  return (a, b);
}

/// 화면 분수: {2/3}, −{2/3}, 정수면 정수.
String fr(int n, int d) {
  final (a, b) = simp(n, d);
  if (b == 1) return mn(a);
  return a < 0 ? '−{${-a}/$b}' : '{$a/$b}';
}

/// 괄호 붙인 분수(음수만): (−{2/3}).
String pfr(int n, int d) {
  final s = fr(n, d);
  return s.startsWith('−') ? '($s)' : s;
}

bool isInt(int n, int d) => n % d == 0;

/// 거듭제곱: pw(2, 3) → 2³, 지수 1이면 밑만.
String pw(Object base, int e) => e == 1 ? '$base' : '$base${sup(e)}';

/// 계수 · 문자 항: term(3, 'x') → 3x, term(−1, 'x') → −x, term(1, 'x') → x.
String term(int c, String v) {
  if (v.isEmpty) return mn(c);
  if (c == 1) return v;
  if (c == -1) return '−$v';
  return '${mn(c)}$v';
}

/// 여러 항을 이어 쓴다: [(3, 'x'), (−2, '')] → 3x − 2. 계수 0은 뺀다. 모두 0이면 0.
String poly(List<(int, String)> ts) {
  final b = StringBuffer();
  for (final (c, v) in ts) {
    if (c == 0) continue;
    final body = term(c.abs(), v);
    if (b.isEmpty) {
      b.write(c < 0 ? '−$body' : body);
    } else {
      b.write(c < 0 ? ' − $body' : ' + $body');
    }
  }
  return b.isEmpty ? '0' : b.toString();
}

/// ax + b.
String lin(int a, int b, [String v = 'x']) => poly([(a, v), (b, '')]);

/// 분수 계수 일차식: (an/ad)x + (bn/bd).
String linFr(int an, int ad, int bn, int bd, [String v = 'x']) {
  final (a1, a2) = simp(an, ad);
  final (b1, b2) = simp(bn, bd);
  final parts = <String>[];
  if (a1 != 0) {
    final coef = a2 == 1 ? (a1.abs() == 1 ? '' : '${a1.abs()}') : '{${a1.abs()}/$a2}';
    parts.add('${a1 < 0 ? '−' : ''}$coef$v');
  }
  if (b1 != 0) {
    final c = b2 == 1 ? '${b1.abs()}' : '{${b1.abs()}/$b2}';
    if (parts.isEmpty) {
      parts.add('${b1 < 0 ? '−' : ''}$c');
    } else {
      parts.add('${b1 < 0 ? '− ' : '+ '}$c');
    }
  }
  return parts.isEmpty ? '0' : parts.join(' ');
}

/// 소인수분해 글: 2³ × 3² × 5.
String facText(int n) {
  final out = <String>[];
  var m = n;
  for (var p = 2; p * p <= m; p++) {
    var e = 0;
    while (m % p == 0) {
      m ~/= p;
      e++;
    }
    if (e > 0) out.add(pw(p, e));
  }
  if (m > 1) out.add('$m');
  return out.join(' × ');
}

/// 소인수와 지수.
Map<int, int> factorMap(int n) {
  final out = <int, int>{};
  var m = n;
  for (var p = 2; p * p <= m; p++) {
    while (m % p == 0) {
      m ~/= p;
      out[p] = (out[p] ?? 0) + 1;
    }
  }
  if (m > 1) out[m] = (out[m] ?? 0) + 1;
  return out;
}

int ndiv(int n) => factorMap(n).values.fold(1, (a, e) => a * (e + 1));

int ipow(int a, int e) {
  var v = 1;
  for (var k = 0; k < e; k++) {
    v *= a;
  }
  return v;
}

// ───────────────────────── 문항 틀 ─────────────────────────

/// 풀이 조립: 「근거:」(공식 · 성질이 왜 성립하는지) → 단계별 계산([body]) → 「검산:」(답 확인 팁) → 끝 「발상 트리거」.
///
/// [why]와 [check]는 비우면 넣지 않는다. 계산은 문장(`요. `)마다 줄을 나눠 단계가 보이게 한다. 모든 줄은 해요체로 끝난다.
String trig(String body, String trigger, [String? why, String? check]) => [
      if (why != null) '근거: $why',
      body.replaceAll('요. ', '요.\n'),
      if (check != null) '검산: $check',
      '발상 트리거: $trigger',
    ].join('\n');

/// 0 이상의 정수 단답.
ElemAdvancedItem m1Num(String prompt, int answer, String explanation) {
  if (answer < 0) throw StateError('단답은 0 이상의 정수만: $prompt → $answer');
  return m1Item(ElemProblem(prompt: prompt, answer: '$answer', explanation: explanation));
}

/// 5지선다(정답 + 서로 다른 오답 4개, 섞음). 오답이 모자라면 예외.
ElemAdvancedItem m1Choice(Random r, String prompt, String answer, Iterable<String> wrong, String explanation) {
  final out = <String>[answer];
  for (final w in wrong) {
    if (out.length >= 5) break;
    if (w.isEmpty || out.contains(w)) continue;
    out.add(w);
  }
  if (out.length < 5) throw StateError('5지선다 보기가 모자라요: $prompt / $out');
  out.shuffle(r);
  return m1Item(ElemProblem(prompt: prompt, answer: answer, explanation: explanation, choices: out));
}

/// 정수 값 5지선다: 정답 근처 정수로 오답을 채운다(음수 답에 쓴다).
ElemAdvancedItem m1IntChoice(Random r, String prompt, int answer, List<int> wrong, String explanation) {
  final ws = <String>[for (final w in wrong) if (w != answer) mn(w)];
  for (final d in const [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6]) {
    ws.add(mn(answer + d));
  }
  return m1Choice(r, prompt, mn(answer), ws, explanation);
}

/// 분수 값 5지선다. 정답이 정수가 아니면 문제 끝에 (기약분수로)를 붙인다.
ElemAdvancedItem m1FrChoice(Random r, String prompt, int n, int d, List<(int, int)> wrong, String explanation) {
  final ans = fr(n, d);
  final ws = <String>[for (final (a, b) in wrong) fr(a, b)];
  final (a0, b0) = simp(n, d);
  for (final k in const [1, -1, 2, -2, 3]) {
    ws.add(fr(a0 + k, b0));
    ws.add(fr(-a0, b0));
    ws.add(fr(a0, b0 + k > 0 ? b0 + k : b0 + 5));
  }
  final p = ans.contains('{') ? '$prompt (기약분수로)' : prompt;
  return m1Choice(r, p, ans, [for (final w in ws) if (w != ans) w], explanation);
}

/// 보기 순서를 고정한 객관식.
ElemAdvancedItem m1Fixed(String prompt, String answer, List<String> choices, String explanation) {
  if (!choices.contains(answer) || choices.toSet().length != choices.length) {
    throw StateError('고정 보기 오류: $prompt / $choices / $answer');
  }
  return m1Item(ElemProblem(prompt: prompt, answer: answer, explanation: explanation, choices: choices));
}

/// 〈보기〉 합답형.
ElemAdvancedItem m1Hap(String lead, List<HapStmt> s, String trigger) {
  final p = hapQ(lead, s);
  return m1Item(ElemProblem(prompt: p.prompt, answer: p.answer, explanation: trig(p.explanation, trigger), choices: p.choices));
}

/// 목표 참 · 거짓 조합에 맞춰 서로 다른 종류의 문장 3개를 만든다. [makers]는 (참이어야 하는지) → 문장.
/// 같은 문장이 두 번 나오지 않게 다시 뽑는다.
List<HapStmt> m1HapStmts(Random r, List<HapStmt Function(bool truth)> makers) {
  final want = m1Target(r);
  final idx = [for (var k = 0; k < makers.length; k++) k]..shuffle(r);
  final out = <HapStmt>[];
  for (var k = 0; k < 3; k++) {
    final s = makers[idx[k]](want[k]);
    if (s.truth != want[k]) throw StateError('합답형 문장 참 · 거짓이 목표와 달라요: ${s.text}');
    out.add(s);
  }
  return out;
}

/// 「풀이 1 vs 풀이 2」. [question]은 한 줄 문제(「…은?」), 풀이 글은 「… 따라서 답은 V이다.」로 끝난다.
/// [ok1] · [ok2]는 각 풀이가 옳은지, [right]는 바른 답의 화면 글.
ElemAdvancedItem m1Compare(String question, String s1, bool ok1, String s2, bool ok2, String right, String explanation) {
  final choices = [
    '풀이 1만 옳다.',
    '풀이 2만 옳다.',
    '두 풀이 모두 옳고 답은 $right이다.',
    '두 풀이 모두 옳지만 답이 서로 다르다.',
    '두 풀이 모두 옳지 않다.',
  ];
  final answer = ok1 && ok2
      ? choices[2]
      : ok1
          ? choices[0]
          : ok2
              ? choices[1]
              : choices[4];
  return m1Fixed('$question\n두 학생이 다음과 같이 풀었다.\n풀이 1: $s1\n풀이 2: $s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, choices,
      explanation);
}

/// 조건에 맞을 때까지 다시 뽑는다(상한 있음).
T retry<T>(T Function() make, bool Function(T) ok, {int limit = 200}) {
  for (var t = 0; t < limit; t++) {
    final v = make();
    if (ok(v)) return v;
  }
  throw StateError('조건에 맞는 문항을 만들지 못했어요');
}

// ───────────────────────── 유리수 계산(정확한 분수) ─────────────────────────

typedef Q = (int, int);

Q qn(int n, [int d = 1]) => simp(n, d);
Q qadd(Q a, Q b) => simp(a.$1 * b.$2 + b.$1 * a.$2, a.$2 * b.$2);
Q qsub(Q a, Q b) => simp(a.$1 * b.$2 - b.$1 * a.$2, a.$2 * b.$2);
Q qmul(Q a, Q b) => simp(a.$1 * b.$1, a.$2 * b.$2);
Q qdiv(Q a, Q b) => simp(a.$1 * b.$2, a.$2 * b.$1);
Q qneg(Q a) => (-a.$1, a.$2);
Q qabs(Q a) => (a.$1.abs(), a.$2);
Q qpow(Q a, int e) => simp(ipow(a.$1, e), ipow(a.$2, e));
int qcmp(Q a, Q b) => (a.$1 * b.$2 - b.$1 * a.$2).sign;
bool qeq(Q a, Q b) => qcmp(a, b) == 0;
bool qisInt(Q a) => a.$2 == 1;

/// 화면 글.
String qs(Q a) => fr(a.$1, a.$2);

/// 괄호 붙인 화면 글(음수만).
String qp(Q a) => pfr(a.$1, a.$2);

/// 정수 내림 · 올림.
int qfloor(Q a) => (a.$1 / a.$2).floor();
int qceil(Q a) => (a.$1 / a.$2).ceil();

/// 유리수 값 문항: 0 이상의 정수면 단답, 아니면 5지선다(분수면 (기약분수로)).
ElemAdvancedItem m1QAns(Random r, String prompt, Q v, List<Q> wrong, String explanation, {bool forceChoice = false}) {
  if (!forceChoice && qisInt(v) && v.$1 >= 0) return m1Num(prompt, v.$1, explanation);
  return m1FrChoice(r, prompt, v.$1, v.$2, wrong, explanation);
}
