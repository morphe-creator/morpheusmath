/// 고3 「확률과 통계」 2단원 「확률」 공용 도구: 확률 기호 글, 조합 글, 받침 조사, 확률 상황(장면)과 문항 꼴.
///
/// 표기 규칙(고2 「지수함수와 로그함수」 [high2_explog_kit]과 같음)
/// - 확률은 `P(A)`, 여사건은 `Aᶜ`, 합사건 · 곱사건은 `A ∪ B` · `A ∩ B`, 조건부확률은 `P(B|A)`로 쓴다.
/// - 조합은 진짜 아래첨자 `₅C₂`, 거듭제곱은 진짜 위첨자 `({1/6})²`로 쓴다.
/// - 분수는 쌓은 분수 `{분자/분모}`, 분수가 답인 객관식은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 수능 꼴 「확률은 {q/p}이다. p + q의 값은? (단, p와 q는 서로소인 자연수이다.)」는 자연수 답으로 입력한다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「배반사건」 · 「여사건」 · 「조건부확률」 · 「독립시행」처럼 교과서 용어만 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show hasBatchim;
import 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart' show sub;
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_set_kit.dart' show sub;
export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

// ───────────────────────── 글 ─────────────────────────

/// 확률 글: pP('A ∩ B') → P(A ∩ B).
String pP(String e) => 'P($e)';

/// 조건부확률 글: pC('B', 'A') → P(B|A).
String pC(String b, String a) => 'P($b|$a)';

/// 조합 글: cText(5, 2) → ₅C₂.
String cText(int n, int r) => '${sub(n)}C${sub(r)}';

/// 조합의 수 ₙCᵣ.
int comb(int n, int r) {
  if (r < 0 || r > n) return 0;
  var v = 1;
  for (var i = 0; i < r; i++) {
    v = v * (n - i) ~/ (i + 1);
  }
  return v;
}

/// 거듭제곱 글(밑은 확률): pwF(Fr(1, 6), 2) → ({1/6})², 지수 1이면 ({1/6}), 0이면 빈 글.
String pwF(Fr b, int e) {
  if (e == 0) return '';
  final base = b.isInt ? numText(b.n) : '(${b.text})';
  return e == 1 ? base : '$base${sup(e)}';
}

/// 유리수 거듭제곱.
Fr frPowP(Fr b, int e) {
  var v = fi(1);
  for (var i = 0; i < e; i++) {
    v = v * b;
  }
  return v;
}

/// 독립시행 확률 식 글: ₙCₖ({p})ᵏ({1 − p})ⁿ⁻ᵏ.
String binText(int n, int k, Fr p) => '${cText(n, k)}${pwF(p, k)}${pwF(fi(1) - p, n - k)}';

/// 독립시행 확률 값.
Fr binP(int n, int k, Fr p) => Fr(comb(n, k)) * frPowP(p, k) * frPowP(fi(1) - p, n - k);

/// 확률 글(기약분수 · 0 · 1).
String pr(Fr v) => v.text;

// ───────────────────────── 받침 조사 ─────────────────────────

const String _subDigits = '₀₁₂₃₄₅₆₇₈₉';

/// 읽을 때 마지막 소리가 나는 부분: 분수 {q/p}는 분자, 괄호로 끝나면 괄호 안.
String _tailOf(String w) {
  final t = w.trimRight();
  if (t.isEmpty) return t;
  final last = t[t.length - 1];
  if (last == '}') {
    var depth = 0, i = t.length - 1;
    for (; i >= 0; i--) {
      if (t[i] == '}') depth++;
      if (t[i] == '{') depth--;
      if (depth == 0) break;
    }
    final inner = t.substring(i + 1, t.length - 1);
    var d = 0;
    for (var j = 0; j < inner.length; j++) {
      final c = inner[j];
      if (c == '{') d++;
      if (c == '}') d--;
      if (c == '/' && d == 0) return _tailOf(inner.substring(0, j));
    }
    return _tailOf(inner);
  }
  if (last == ')') return _tailOf(t.substring(0, t.length - 1));
  return t;
}

/// 받침 판정(읽는 소리): 분수 {q/p}는 분자, P(…)는 괄호 안 끝 글자, 아래첨자 숫자는 그 숫자,
/// 위첨자(제곱)는 「곱」, ᶜ는 「씨」, 영문자는 L · M · N · R(엘 · 엠 · 엔 · 알)만 받침이 있다.
bool pb(Object w) {
  final t = _tailOf('$w');
  if (t.isEmpty) return false;
  final last = t[t.length - 1];
  if ('⁰¹²³⁴⁵⁶⁷⁸⁹ⁿᵏ'.contains(last)) return true;
  if (_subDigits.contains(last)) return hasBatchim('${_subDigits.indexOf(last)}');
  if (last == 'ᶜ' || last == '%') return false;
  if (RegExp(r'[A-Za-z]').hasMatch(last)) return 'LMNRlmnr'.contains(last);
  return hasBatchim(t);
}

/// ㄹ 받침(「로」를 쓰는 끝소리)인지.
bool _rieul(String w) {
  final s = _tailOf(w);
  if (s.isEmpty) return false;
  final last = s[s.length - 1];
  if (RegExp(r'[178]$').hasMatch(s)) return true;
  if ('LRlr'.contains(last)) return true;
  final c = s.codeUnitAt(s.length - 1);
  return c >= 0xAC00 && c <= 0xD7A3 && (c - 0xAC00) % 28 == 8;
}

String pyo(Object w) => '$w${pb(w) ? '이에요' : '예요'}';
String peun(Object w) => '$w${pb(w) ? '은' : '는'}';
String pga(Object w) => '$w${pb(w) ? '이' : '가'}';
String peul(Object w) => '$w${pb(w) ? '을' : '를'}';
String pwa(Object w) => '$w${pb(w) ? '과' : '와'}';
String pro(Object w) => '$w${pb(w) && !_rieul('$w') ? '으로' : '로'}';

/// 식 · 수 뒤의 이라 · 이고 · 이면은 온전한 꼴(P(A) = {1/3}이고), 한글 낱말 뒤만 줄여 쓴다.
bool _fullP(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return true;
  final c = t.codeUnitAt(t.length - 1);
  final hangul = c >= 0xAC00 && c <= 0xD7A3;
  return !hangul || pb(w);
}

String pira(Object w) => '$w${_fullP(w) ? '이라' : '라'}';
String pgo(Object w) => '$w${_fullP(w) ? '이고' : '고'}';
String pmyeon(Object w) => '$w${_fullP(w) ? '이면' : '면'}';

// ───────────────────────── 사건(한 개의 수) ─────────────────────────

/// 1 … [n] 중 한 수를 고르는 시행의 사건: 이름(「짝수」 · 「3의 배수」 · 「6의 약수」 · 「4 이하의 수」 · 「소수」)과 원소.
typedef NumEv = ({String name, Set<int> set});

bool _isPrime(int v) {
  if (v < 2) return false;
  for (var d = 2; d * d <= v; d++) {
    if (v % d == 0) return false;
  }
  return true;
}

/// 1 … [n]에서 쓸 수 있는 사건 목록(공사건 · 전사건 제외, 이름이 다른 같은 집합도 함께 둔다).
List<NumEv> numEvents(int n) {
  final all = [for (var v = 1; v <= n; v++) v];
  final out = <NumEv>[
    (name: '짝수', set: {for (final v in all) if (v.isEven) v}),
    (name: '홀수', set: {for (final v in all) if (v.isOdd) v}),
    (name: '소수', set: {for (final v in all) if (_isPrime(v)) v}),
    for (final k in [3, 4, 5])
      if (k <= n) (name: '$k의 배수', set: {for (final v in all) if (v % k == 0) v}),
    for (final k in [n, if (n % 2 == 0) n ~/ 2, 12, 8])
      if (k <= n * 2 && k > 2) (name: '$k의 약수', set: {for (final v in all) if (k % v == 0) v}),
    for (final k in [2, 3, 4, n - 2])
      if (k >= 1 && k < n) (name: '$k 이하의 수', set: {for (final v in all) if (v <= k) v}),
    for (final k in [3, 4, 5, n - 1])
      if (k > 1 && k <= n) (name: '$k 이상의 수', set: {for (final v in all) if (v >= k) v}),
  ];
  final seen = <String>{};
  return [
    for (final e in out)
      if (e.set.isNotEmpty && e.set.length < n && seen.add(e.name)) e,
  ];
}

/// 주사위 눈 사건 글: 「짝수의 눈이 나오는 사건」 · 「4 이하의 눈이 나오는 사건」.
String dieEv(NumEv e) => '${e.name.replaceAll(' 이하의 수', ' 이하').replaceAll(' 이상의 수', ' 이상')}의 눈이 나오는 사건';

/// 카드 사건 글: 「짝수가 적힌 카드를 꺼내는 사건」.
String cardEv(NumEv e) => '${pga(e.name)} 적힌 카드를 꺼내는 사건';

/// 집합 글 {2, 4, 6}.
String numSet(Iterable<int> s) => '{${(s.toList()..sort()).join(', ')}}';

// ───────────────────────── 확률 문항 꼴 ─────────────────────────

/// 확률을 묻는 장면: [text]는 「…일 확률」까지의 글, [p]는 답, [why]는 풀이(해요체).
typedef PSc = ({String text, Fr p, String why});

/// 확률 답 오답 후보: 0과 1 사이의 다른 값만.
List<Fr> probWrong(Fr p, Iterable<Fr> extra) {
  final out = <Fr>[];
  void add(Fr w) {
    if (w.n > 0 && w.n < w.d && w != p && !out.contains(w)) out.add(w);
  }

  for (final w in extra) {
    add(w);
  }
  add(fi(1) - p);
  for (final k in const [2, 3]) {
    add(p * Fr(k));
    add(p / Fr(k));
  }
  for (final dn in const [1, -1, 2, -2]) {
    add(Fr(p.n + dn, p.d));
    if (p.d + dn > 0) add(Fr(p.n, p.d + dn));
  }
  for (var d = 2; out.length < 8 && d < 40; d++) {
    for (var n = 1; n < d && out.length < 8; n++) {
      add(Fr(n, d));
    }
  }
  return out;
}

/// 확률 답 5지선다: 문제 끝에 「(기약분수로)」. [extra]는 흔한 실수 값.
ElemProblem pChoice(Random r, PSc sc, {Iterable<Fr> extra = const []}) {
  final ws = [for (final w in probWrong(sc.p, extra)) w.text];
  return h1Choice(r, '${sc.text}은? (기약분수로)', sc.p.text, ws, sc.why);
}

/// 수능 꼴 자연수 답: 「…일 확률은 {q/p}이다. p + q의 값은? (단, p와 q는 서로소인 자연수이다.)」
ElemProblem pqQ(PSc sc) {
  if (sc.p.isInt) throw StateError('p + q 꼴에는 분수 확률만: ${sc.text}');
  final v = sc.p.n + sc.p.d;
  return numQ('${sc.text}은 {q/p}이다. p + q의 값은? (단, p와 q는 서로소인 자연수이다.)', v,
      '${sc.why} 그래서 p = ${sc.p.d}, q = ${pira('${sc.p.n}')} p + q = ${pyo('$v')}.');
}

/// 두 꼴 중 하나(자연수 입력 또는 5지선다).
ElemProblem pAny(Random r, PSc sc, {Iterable<Fr> extra = const []}) => r.nextInt(3) == 0 && !sc.p.isInt ? pqQ(sc) : pChoice(r, sc, extra: extra);

/// 확률값 목록에서 하나: 분모가 [dens] 중 하나인 0과 1 사이의 기약분수.
Fr pickProb(Random r, List<int> dens) {
  while (true) {
    final d = pick(r, dens);
    final n = rnd(r, 1, d - 1);
    final f = Fr(n, d);
    if (f.d == d) return f;
  }
}

/// 수 나열 뒤 「~이에요/예요」.
String pList(Iterable<Object> xs) => pyo(xs.map((x) => x is int ? numText(x) : x is Fr ? x.text : '$x').join(', '));
