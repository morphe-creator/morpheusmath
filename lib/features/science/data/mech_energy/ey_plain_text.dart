/// `EyMathText` 표기(`^{}`, `_{}`, `\frac{}{}`, `\sqrt{}`, `\vec{}`)를 수식 조판이 없는
/// 화면(과학 모의시험)에서 읽을 수 있는 글자로 바꾼다.
///
/// 위 첨자는 ⁰¹²³…, 아래 첨자는 ₀₁₂…(없는 글자는 그대로 붙임), 분수는 a/b,
/// 근호는 √x 또는 √(…)로 적는다.
abstract final class EyPlainText {
  EyPlainText._();

  static const _sup = {
    '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶',
    '7': '⁷', '8': '⁸', '9': '⁹', '+': '⁺', '-': '⁻', '−': '⁻', '(': '⁽',
    ')': '⁾', '=': '⁼', 'n': 'ⁿ', 'i': 'ⁱ',
  };

  static const _sub = {
    '0': '₀', '1': '₁', '2': '₂', '3': '₃', '4': '₄', '5': '₅', '6': '₆',
    '7': '₇', '8': '₈', '9': '₉', '+': '₊', '-': '₋', 'a': 'ₐ', 'e': 'ₑ',
    'o': 'ₒ', 'x': 'ₓ', 'h': 'ₕ', 'k': 'ₖ', 'l': 'ₗ', 'm': 'ₘ', 'n': 'ₙ',
    'p': 'ₚ', 's': 'ₛ', 't': 'ₜ', 'r': 'ᵣ', 'i': 'ᵢ', 'u': 'ᵤ', 'v': 'ᵥ',
  };

  static String of(String s) {
    final out = StringBuffer();
    var i = 0;
    while (i < s.length) {
      if (s.startsWith(r'\frac{', i)) {
        final a = _group(s, i + 5);
        final b = a == null ? null : _group(s, a.end);
        if (a != null && b != null) {
          out
            ..write(_wrapTerm(of(a.body)))
            ..write('/')
            ..write(_wrapTerm(of(b.body)));
          i = b.end;
          continue;
        }
      }
      if (s.startsWith(r'\sqrt{', i)) {
        final a = _group(s, i + 5);
        if (a != null) {
          out
            ..write('√')
            ..write(_wrap(of(a.body)));
          i = a.end;
          continue;
        }
      }
      if (s.startsWith(r'\vec{', i)) {
        final a = _group(s, i + 4);
        if (a != null) {
          out
            ..write(of(a.body))
            ..write('\u20d7');
          i = a.end;
          continue;
        }
      }
      final c = s[i];
      if ((c == '^' || c == '_') && i + 1 < s.length && s[i + 1] == '{') {
        final a = _group(s, i + 1);
        if (a != null) {
          final body = of(a.body);
          final map = c == '^' ? _sup : _sub;
          if (c == '^' && !body.split('').every(map.containsKey)) {
            out.write('^(${body.replaceAll(' ', '')})');
          } else {
            for (final ch in body.split('')) {
              out.write(map[ch] ?? ch);
            }
          }
          i = a.end;
          continue;
        }
      }
      if (c == '{' || c == '}') {
        i += 1;
        continue;
      }
      out.write(c);
      i += 1;
    }
    return out.toString();
  }

  /// 근호 안: 숫자 하나나 글자 하나(첨자 포함)가 아니면 괄호로 감싼다.
  static String _wrap(String s) {
    final t = s.trim();
    if (t.length <= 1 || RegExp(r'^[0-9.]+$').hasMatch(t) ||
        RegExp(r'^[A-Za-zα-ωΑ-Ω][₀-₉ₐ-ₜᵢ-ᵥ]*$').hasMatch(t)) {
      return t;
    }
    return '($t)';
  }

  /// 분자·분모: 덧셈·뺄셈·나눗셈·곱셈·띄어쓰기가 있으면 괄호로 감싼다.
  static String _wrapTerm(String s) {
    final t = s.trim();
    if (RegExp(r'[+\-−/·× \u00a0]').hasMatch(t)) return '($t)';
    return t;
  }

  static ({String body, int end})? _group(String s, int open) {
    if (open >= s.length || s[open] != '{') return null;
    var depth = 0;
    for (var j = open; j < s.length; j++) {
      if (s[j] == '{') depth += 1;
      if (s[j] == '}') {
        depth -= 1;
        if (depth == 0) return (body: s.substring(open + 1, j), end: j + 1);
      }
    }
    return null;
  }
}
