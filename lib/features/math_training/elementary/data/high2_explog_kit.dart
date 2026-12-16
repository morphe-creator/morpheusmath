/// 고2 「지수함수와 로그함수」 단원 공용 도구: 거듭제곱 · 거듭제곱근 · 로그 글, 받침 조사, 유리수 지수 계산.
///
/// 표기 규칙(고2 「미분」 · 「적분」 [high2_integ_kit]과 같음)
/// - 정수 지수는 진짜 위첨자 글자로 쓴다(`2³`, `2⁻³`, `a⁰`). 식 · 분수 지수만 `2^{x+1}` · `8^{2/3}`처럼 `^{…}`로 쓰고
///   화면([elemMathText])에서는 위첨자로, 지수 안 분수는 작게 쌓아 그린다.
/// - 거듭제곱근은 `³√{8}` · `⁴√{16}`(근호 앞 위첨자 지수), 제곱근은 `√{2}`.
/// - 로그는 `log_{2} 8` · `log_{1/2} x` · `log_{3}(x − 1)`, 상용로그는 밑 없이 `log 2`.
/// - 분수는 쌓은 분수 `{분자/분모}`(지수 · 밑 안에서만 `2/3`), 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「진수 조건」 · 「밑 조건」 · 「y축에 대하여 대칭」처럼 교과서 용어만 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show hasBatchim;
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

// ───────────────────────── 글 ─────────────────────────

/// 정수 지수 위첨자: supZ(3) → ³, supZ(−2) → ⁻².
String supZ(int n) => sup(n);

/// 밑 글: 음수 · 분수 밑은 괄호로 묶는다(base(−2) → (−2), baseFr(Fr(1, 2)) → ({1/2})).
String baseOf(Object b) {
  if (b is Fr) return b.isInt && b.n >= 0 ? '${b.n}' : '(${b.text})';
  if (b is int) return b < 0 ? '(${numText(b)})' : '$b';
  return '$b';
}

/// 지수 안 분수 글(쌓지 않은 2/3): expText(Fr(2, 3)) → 2/3, expText(Fr(−1, 2)) → −1/2.
String expText(Fr e) => e.isInt ? numText(e.n) : '${e.n < 0 ? '−' : ''}${e.n.abs()}/${e.d}';

/// 거듭제곱 글: 정수 지수는 위첨자(pw(2, 3) → 2³), 식 지수는 `^{…}`(pw(2, 'x+1') → 2^{x+1}).
String pw(Object b, Object e) {
  final bt = baseOf(b);
  if (e is int) return e == 1 ? bt : '$bt${supZ(e)}';
  if (e is Fr) return e.isInt ? pw(b, e.n) : '$bt^{${expText(e)}}';
  return '$bt^{$e}';
}

/// 거듭제곱근 글: nrt(3, '8') → ³√{8}, nrt(2, '5') → √{5}.
String nrt(int n, String a) => n == 2 ? '√{$a}' : '${sup(n)}√{$a}';

/// 로그 밑 글(분수 밑은 쌓지 않은 1/2).
String logBase(Object b) => b is Fr ? (b.isInt ? '${b.n}' : expText(b)) : '$b';

/// 로그 글: lg(2, '8') → log_{2} 8, lg(3, '(x − 1)') → log_{3}(x − 1), lg(Fr(1, 2), 'x') → log_{1/2} x.
String lg(Object b, String arg) => 'log_{${logBase(b)}}${arg.startsWith('(') ? '' : ' '}$arg';

/// 상용로그 글: lgc('2') → log 2.
String lgc(String arg) => 'log${arg.startsWith('(') ? '' : ' '}$arg';

/// 계수가 붙은 로그 글: cLg(2, 3, '5') → 2log_{3} 5, cLg(1, …) → log_{3} 5, cLg(−1, …) → −log_{3} 5.
String cLg(int c, Object b, String arg) => '${c == 1 ? '' : (c == -1 ? '−' : numText(c))}${lg(b, arg)}';

/// 진수 글: 음수 · 분수는 쌓은 분수 그대로, 식이면 괄호.
String argOf(Object v) {
  if (v is Fr) return v.text;
  if (v is int) return numText(v);
  final s = '$v';
  return s.contains(' ') ? '($s)' : s;
}

/// 「n제곱근」 이름: 2 → 제곱근, 3 → 세제곱근, 4 → 네제곱근, 그 밖은 「5제곱근」.
String rootName(int n) => switch (n) { 2 => '제곱근', 3 => '세제곱근', 4 => '네제곱근', _ => '$n제곱근' };

/// 유리수 대소 비교(분모는 늘 양수).
extension FrOrder on Fr {
  int compareTo(Fr o) => (n * o.d).compareTo(o.n * d);
  bool operator <(Fr o) => compareTo(o) < 0;
  bool operator >(Fr o) => compareTo(o) > 0;
  bool operator <=(Fr o) => compareTo(o) <= 0;
  bool operator >=(Fr o) => compareTo(o) >= 0;
}

// ───────────────────────── 받침 조사 ─────────────────────────

/// 받침 판정(읽는 소리): 위첨자 지수 · `^{…}`로 끝나면 「…제곱」(받침 있음), 그 밖은 [fnBatchim].
bool elBatchim(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return false;
  const sups = '⁰¹²³⁴⁵⁶⁷⁸⁹ⁿᵐ';
  if (sups.contains(t[t.length - 1])) return true;
  if (RegExp(r'\^\{[^{}]+\}$').hasMatch(t)) return true;
  // 소수(0.3010)는 끝 숫자로 읽는다.
  if (RegExp(r'\d\.\d+$').hasMatch(t)) return hasBatchim(t.substring(t.length - 1));
  return fnBatchim(t);
}

String eyo(Object w) => '$w${elBatchim(w) ? '이에요' : '예요'}';
String een(Object w) => '$w${elBatchim(w) ? '은' : '는'}';
String ega(Object w) => '$w${elBatchim(w) ? '이' : '가'}';
String eeul(Object w) => '$w${elBatchim(w) ? '을' : '를'}';
String ewa(Object w) => '$w${elBatchim(w) ? '과' : '와'}';
/// 식 · 수 뒤의 이라 · 이라서 · 이면 · 이고는 받침과 관계없이 온전한 꼴로 써요(x = 2이면). 한글 낱말 뒤만 줄여 써요.
bool _fullCopula(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return true;
  final c = t.codeUnitAt(t.length - 1);
  final hangul = c >= 0xAC00 && c <= 0xD7A3;
  return !hangul || elBatchim(w);
}

String eira(Object w) => '$w${_fullCopula(w) ? '이라' : '라'}';
String eraseo(Object w) => '$w${_fullCopula(w) ? '이라서' : '라서'}';
String emyeon(Object w) => '$w${_fullCopula(w) ? '이면' : '면'}';
String ego(Object w) => '$w${_fullCopula(w) ? '이고' : '고'}';
String ero(Object w) {
  final t = '$w'.trimRight();
  // ㄹ 받침(1 · 7 · 8)과 받침 없음은 「로」.
  if (RegExp(r'[178]$').hasMatch(t)) return '$w로';
  return '$w${elBatchim(w) ? '으로' : '로'}';
}

// ───────────────────────── 수 ─────────────────────────

/// 유리수 거듭제곱(정수 지수).
Fr frPow(Fr b, int e) {
  var v = fi(1);
  final base = e < 0 ? fi(1) / b : b;
  for (var i = 0; i < e.abs(); i++) {
    v = v * base;
  }
  return v;
}

/// 정수 [n]이 [b]의 몇 제곱인지(아니면 null). b ≥ 2.
int? logInt(int b, int n) {
  if (n < 1) return null;
  var e = 0, v = 1;
  while (v < n) {
    v *= b;
    e++;
  }
  return v == n ? e : null;
}

/// 정수의 거듭제곱 [b]ᵉ (e ≥ 0).
int ip(int b, int e) => powInt(b, e);

/// a, b 중 하나를 고른 값과 다른 값.
(int, int) twoOf(Random r, List<int> xs) {
  final a = pick(r, xs);
  final b = pick(r, [for (final x in xs) if (x != a) x]);
  return (a, b);
}

/// 소수 넷째 자리 글(상용로그 값): dec4(3010) → 0.3010, dec4(−4622) → −0.4622, dec4(15378) → 1.5378.
String dec4(int v) {
  final neg = v < 0;
  final a = v.abs();
  final s = '${a ~/ 10000}.${(a % 10000).toString().padLeft(4, '0')}';
  return neg ? '−$s' : s;
}

/// 문자열 답 5지선다(보기 중복 · 빈 값은 건너뛴다).
ElemProblem strChoice(Random r, String prompt, String answer, Iterable<String> wrong, String why) => h1Choice(r, prompt, answer, wrong, why);

/// 진수 · 괄호 글: xArg(0) → x, xArg(2) → (x − 2).
String xArg(int p) => p == 0 ? 'x' : '(${xm(p)})';

/// 두 일차식의 곱 글: xProd(0, 3) → x(x − 3), xProd(1, 3) → (x − 1)(x − 3).
String xProd(int p, int q) => p == 0 ? 'x${xArg(q)}' : (q == 0 ? 'x${xArg(p)}' : '${xArg(p)}${xArg(q)}');
