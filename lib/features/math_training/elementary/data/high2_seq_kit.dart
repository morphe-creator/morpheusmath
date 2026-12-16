/// 고2 「수열」 단원 공용 도구: 항 · 합 글(아래첨자), 합의 기호 ∑ 글, 받침 조사, 수열 계산.
///
/// 표기 규칙(고2 「지수함수와 로그함수」 [high2_explog_kit]과 같음)
/// - 항은 진짜 아래첨자 글자로 쓴다(`a₁`, `a₁₀`, `aₙ`, `aₙ₊₁`, `a₂ₙ`, `Sₙ`). 수열은 `{aₙ}`.
/// - 거듭제곱은 진짜 위첨자(`r²`, `k³`, `2ⁿ`), 식 지수만 `r^{n−1}`처럼 `^{…}`로 쓴다.
/// - 합의 기호는 `∑_{k=1}{n}(2k − 1)` · `∑_{k=1}{10} k²`: 첫 중괄호가 아래(k = 1), 둘째 중괄호가 위(n)이고,
///   화면([elemMathText])에서는 ∑ 위 · 아래에 작은 글씨로 쌓는다(정적분 `∫_{a}{b}`와 같은 꼴).
/// - 분수는 쌓은 분수 `{분자/분모}`, 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「공차」 · 「공비」 · 「등차중항」 · 「등비중항」 · 「귀납적 정의」처럼 교과서 용어만 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show hasBatchim;
import 'package:morpheusmath/features/math_training/elementary/data/high2_explog_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_explog_kit.dart';

// ───────────────────────── 글 ─────────────────────────

const Map<String, String> _subOf = {
  '0': '₀', '1': '₁', '2': '₂', '3': '₃', '4': '₄', '5': '₅', '6': '₆', '7': '₇', '8': '₈', '9': '₉',
  'n': 'ₙ', 'k': 'ₖ', 'm': 'ₘ', 'i': 'ᵢ', '+': '₊', '−': '₋', '-': '₋',
};

/// 아래첨자 글: subs(10) → ₁₀, subs('n+1') → ₙ₊₁, subs('2n') → ₂ₙ.
String subs(Object idx) => [for (final c in '$idx'.replaceAll(' ', '').split('')) _subOf[c] ?? (throw ArgumentError('아래첨자 불가: $idx'))].join();

/// 항 글: tm(3) → a₃, tm('n+1') → aₙ₊₁, tm(5, 'b') → b₅.
String tm(Object idx, [String a = 'a']) => '$a${subs(idx)}';

/// 합 글: sn(10) → S₁₀, sn('n') → Sₙ.
String sn(Object idx) => tm(idx, 'S');

/// 수열 이름: {aₙ}.
String seqOf([String a = 'a']) => '{$a${subs('n')}}';

/// 수열 글: seqText([1, 4, 7, 10]) → 1, 4, 7, 10, …
String seqText(List<Object> xs) => '${[for (final x in xs) x is int ? numText(x) : x is Fr ? x.text : '$x'].join(', ')}, …';

/// 깊이 0에 + · − 가 있는(괄호로 묶어야 하는) 식인지.
bool _needsParen(String e) {
  var d = 0;
  for (var i = 0; i < e.length; i++) {
    final c = e[i];
    if (c == '{' || c == '(') d++;
    if (c == '}' || c == ')') d--;
    if (d == 0 && i > 0 && (c == '+' || c == '−') && e[i - 1] == ' ') return true;
  }
  return false;
}

/// 합의 기호 글: sigma(1, 10, '2k − 1') → ∑_{k=1}{10}(2k − 1), sigma(1, 'n', 'k²') → ∑_{k=1}{n} k².
String sigma(Object lo, Object hi, String body, [String v = 'k']) {
  final b = _needsParen(body) ? '($body)' : body;
  final head = '∑_{$v=${lo is int ? numText(lo) : lo}}{${hi is int ? numText(hi) : hi}}';
  return b.startsWith('(') ? '$head$b' : '$head $b';
}

/// 정수 계수 다항식 글(문자 n · k).
String pn(List<int> c, [String v = 'n']) => poly(c, v);

/// 일차식 글 pn + q.
String ln(int p, int q, [String v = 'n']) => lin(p, q, v);

// ───────────────────────── 받침 조사 ─────────────────────────

const String _subChars = '₀₁₂₃₄₅₆₇₈₉ₙₖₘᵢ₊₋';

/// 받침 판정(읽는 소리): 아래첨자로 끝나면 그 첨자(₁₀ → 십, ₙ → 엔, ₖ → 케이), 그 밖은 [elBatchim].
bool sqBatchim(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return false;
  if (_subChars.contains(t[t.length - 1])) {
    var i = t.length;
    while (i > 0 && _subChars.contains(t[i - 1])) {
      i--;
    }
    final plain = [for (final c in t.substring(i).split('')) '₀₁₂₃₄₅₆₇₈₉'.contains(c) ? '${'₀₁₂₃₄₅₆₇₈₉'.indexOf(c)}' : c].join();
    final last = plain[plain.length - 1];
    if ('nm'.contains(last)) return true;
    if ('ki'.contains(last)) return false;
    final digits = RegExp(r'\d+$').firstMatch(plain)?.group(0);
    if (digits != null) return hasBatchim(digits);
    return false;
  }
  return elBatchim(t);
}

String qyo(Object w) => '$w${sqBatchim(w) ? '이에요' : '예요'}';
String qeun(Object w) => '$w${sqBatchim(w) ? '은' : '는'}';
String qga(Object w) => '$w${sqBatchim(w) ? '이' : '가'}';
String qeul(Object w) => '$w${sqBatchim(w) ? '을' : '를'}';
String qwa(Object w) => '$w${sqBatchim(w) ? '과' : '와'}';

/// 식 · 수 뒤의 이라 · 이고 · 이면은 온전한 꼴(aₙ = 3이면), 한글 낱말 뒤만 줄여 쓴다.
bool _full(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return true;
  final c = t.codeUnitAt(t.length - 1);
  final hangul = c >= 0xAC00 && c <= 0xD7A3;
  return !hangul || sqBatchim(w);
}

String qira(Object w) => '$w${_full(w) ? '이라' : '라'}';
String qraseo(Object w) => '$w${_full(w) ? '이라서' : '라서'}';
String qmyeon(Object w) => '$w${_full(w) ? '이면' : '면'}';
String qgo(Object w) => '$w${_full(w) ? '이고' : '고'}';
String qro(Object w) {
  final t = '$w'.trimRight();
  if (RegExp(r'[178₁₇₈]$').hasMatch(t)) return '$w로';
  return '$w${sqBatchim(w) ? '으로' : '로'}';
}

// ───────────────────────── 수 ─────────────────────────

/// 등차수열 항: a + (n − 1)d.
int arTerm(int a, int d, int n) => a + (n - 1) * d;

/// 등차수열 합: n(2a + (n − 1)d)/2.
int arSum(int a, int d, int n) => n * (2 * a + (n - 1) * d) ~/ 2;

/// 등비수열 항(정수).
int geTerm(int a, int r, int n) => a * powInt(r, n - 1);

/// 등비수열 합(정수 공비).
int geSum(int a, int r, int n) {
  var s = 0, t = a;
  for (var i = 0; i < n; i++) {
    s += t;
    t *= r;
  }
  return s;
}

/// 1 + 2 + … + n.
int sum1(int n) => n * (n + 1) ~/ 2;

/// 1² + 2² + … + n².
int sum2(int n) => n * (n + 1) * (2 * n + 1) ~/ 6;

/// 1³ + 2³ + … + n³.
int sum3(int n) => sum1(n) * sum1(n);

/// 정수 오답 몇 개(5지선다 보기용, 정답과 다른 값).
List<int> nearOf(int v) => [v + 1, v - 1, v + 2, v - 2, v * 2, v + 3, -v];

/// 정수 답 5지선다(보기는 정답 둘레의 정수 + 계산 실수 값).
ElemProblem sqChoice(Random r, String prompt, int ans, List<int> wrong, String why) {
  final ws = <String>[];
  for (final w in [...wrong, ...nearOf(ans)]) {
    if (w != ans) ws.add(numText(w));
  }
  return h1Choice(r, prompt, numText(ans), ws, why);
}

/// 두 수의 합 글: addText(3, −2) → 3 + (−2), addText(3, 0) → 3(+ 0은 쓰지 않는다).
String addText(int a, int b) => b == 0 ? numText(a) : '${numText(a)} + ${par(b)}';

/// 수를 나열한 뒤 「~이에요/예요」: listYo([2, 4, 10]) → 2, 4, 10이에요.
String listYo(Iterable<Object> xs) => qyo(xs.map((x) => x is int ? numText(x) : '$x').join(', '));
