/// 경우의 수(고3 확률과 통계) 기호를 읽는 말로 바꾼다. [elemSpeechText]가 앞부분에서 한 번 부른다.
///
/// - `₅C₂` → 「5 씨 2」, `₅P₂` → 「5 피 2」, `₃Π₄` → 「3 파이 4」, `₃H₄` → 「3 에이치 4」, `ₙCᵣ` → 「엔 씨 알」, `ₙ₊ᵣ₋₁Cᵣ` → 「엔 플러스 알 마이너스 1 씨 알」
/// - `5!` · `n!` · `(n − 1)!` → 「5 팩토리얼」 · 「엔 팩토리얼」 · 「(n − 1) 팩토리얼」
/// - 기호가 든 글에서만 위첨자 거듭제곱 `3⁴` · `(a + b)⁶` · `aⁿ⁻ʳ` → 「3의 4제곱」 · 「(a + b)의 6제곱」 · 「a의 n − r제곱」(다른 단원의 읽기는 그대로 둔다)
library;

const String _subs = '₀₁₂₃₄₅₆₇₈₉';
const String _sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';

/// 아래 첨자 한 덩이를 읽는 말로.
String _readSub(String s) {
  final out = StringBuffer();
  for (final ch in s.split('')) {
    final d = _subs.indexOf(ch);
    if (d >= 0) {
      out.write(d);
      continue;
    }
    out.write(switch (ch) { 'ₙ' => ' 엔 ', 'ᵣ' => ' 알 ', 'ₖ' => ' 케이 ', 'ₘ' => ' 엠 ', '₊' => ' 플러스 ', '₋' => ' 마이너스 ', '□' => ' 네모 ', _ => ch });
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// 위첨자 한 덩이를 읽는 말로(숫자 · n · r · 빼기).
String _readSup(String s) {
  final out = StringBuffer();
  for (final ch in s.split('')) {
    final d = _sups.indexOf(ch);
    if (d >= 0) {
      out.write(d);
      continue;
    }
    out.write(switch (ch) { 'ⁿ' => ' 엔 ', 'ʳ' => ' 알 ', 'ᵐ' => ' 엠 ', 'ᵏ' => ' 케이 ', '⁻' => ' 마이너스 ', '⁺' => ' 플러스 ', _ => ch });
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

final RegExp _symbol = RegExp('([$_subs' 'ₙᵣₖₘ₊₋□]+)([PCΠH])([$_subs' 'ₙᵣₖₘ₊₋□]+)');
final RegExp _hasComb = RegExp('[$_subs' 'ₙ□][PCΠH]|[PCΠH][$_subs' 'ᵣ□]|[0-9nr)]!|이항|전개식|중복조합|중복순열|원순열');

String elemCombSpoken(String s) {
  if (!_hasComb.hasMatch(s)) return s;
  const names = {'P': '피', 'C': '씨', 'Π': '파이', 'H': '에이치'};
  var t = s.replaceAllMapped(_symbol, (m) => ' ${_readSub(m[1]!)} ${names[m[2]]} ${_readSub(m[3]!)} ');
  // 계승: 수 · 문자 · 괄호 뒤의 「!」.
  t = t.replaceAllMapped(RegExp(r'(\d+|[nr]|\))!'), (m) => '${m[1]} 팩토리얼 ');
  // 거듭제곱(위첨자): 밑이 수 · 문자 · 괄호.
  t = t.replaceAllMapped(RegExp('([0-9A-Za-z)])([$_sups' 'ⁿʳᵐᵏ⁻⁺]+)'), (m) => '${m[1]}의 ${_readSup(m[2]!)}제곱 ');
  return t.replaceAll(RegExp(r' {2,}'), ' ');
}
