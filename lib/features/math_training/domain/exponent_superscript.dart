/// 학생 화면에 보이는 지수(거듭제곱)를 유니코드 위첨자로 바꾸는 도우미.
///
/// 생성기·뱅크 문자열에서 `x^2` 같은 캐럿(^) 표기를 쓰지 않고 `x²`처럼 쓰기 위해 사용한다.
/// - 숫자, + − = ( ) 와 소문자(q 제외), 대문자 T 는 위첨자로 바꾼다. 공백은 무시한다.
/// - 위첨자가 없는 글자(분수 `/` 등)가 섞이면 `^{...}` 꼴을 그대로 돌려줘,
///   화면의 수식 렌더러(MathExpressionDisplay)가 지수로 그리도록 한다.
String mmSup(Object? value) {
  final s = '$value'.replaceAll(' ', '');
  if (s.isEmpty) return '';
  final buf = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    final m = _toSup[ch];
    if (m == null) return '^{$s}';
    buf.write(m);
  }
  return buf.toString();
}

/// 위첨자 숫자 → 일반 숫자 (예: `²³` → `23`). 오답 보기에서 지수를 숫자로 잘못 읽은 꼴을 만들 때 쓴다.
String mmUnsup(String s) {
  final buf = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    buf.write(_fromSup[ch] ?? ch);
  }
  return buf.toString();
}

const Map<String, String> _toSup = {
  '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴',
  '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹',
  '+': '⁺', '-': '⁻', '−': '⁻', '=': '⁼', '(': '⁽', ')': '⁾',
  'a': 'ᵃ', 'b': 'ᵇ', 'c': 'ᶜ', 'd': 'ᵈ', 'e': 'ᵉ', 'f': 'ᶠ', 'g': 'ᵍ',
  'h': 'ʰ', 'i': 'ⁱ', 'j': 'ʲ', 'k': 'ᵏ', 'l': 'ˡ', 'm': 'ᵐ', 'n': 'ⁿ',
  'o': 'ᵒ', 'p': 'ᵖ', 'r': 'ʳ', 's': 'ˢ', 't': 'ᵗ', 'u': 'ᵘ', 'v': 'ᵛ',
  'w': 'ʷ', 'x': 'ˣ', 'y': 'ʸ', 'z': 'ᶻ', 'T': 'ᵀ',
};

const Map<String, String> _fromSup = {
  '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4',
  '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9',
};
