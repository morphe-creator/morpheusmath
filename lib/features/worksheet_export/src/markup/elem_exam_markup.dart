/// Converts the elementary math bank's stacked fractions and root notation
/// into the common Word/PDF inline math format. Ordinary set braces remain literal.
String elemExamMarkup(String source) {
  int endBrace(String s, int start) {
    var depth = 0;
    for (var i = start; i < s.length; i++) {
      if (s[i] == '{') depth++;
      if (s[i] == '}' && --depth == 0) return i;
    }
    return -1;
  }

  int topSlash(String s) {
    var depth = 0;
    for (var i = 0; i < s.length; i++) {
      final c = s[i];
      if (c == '{' || c == '(') depth++;
      if (c == '}' || c == ')') depth--;
      if (c == '/' && depth == 0) return i;
    }
    return -1;
  }

  String visit(String s, bool inMath) {
    final out = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final root = s.startsWith('√{', i);
      final open = root ? i + 1 : i;
      if (s[open] != '{') {
        out.write(s[i]);
        continue;
      }
      final end = endBrace(s, open);
      if (end < 0) {
        out.write(s[i]);
        continue;
      }
      final inner = s.substring(open + 1, end);
      final slash = topSlash(inner);
      String? token;
      if (root) {
        token = r'\sqrt{' + visit(inner, true) + '}';
      } else if (slash >= 0 && !inner.contains('|')) {
        token = r'\frac{' + visit(inner.substring(0, slash).trim(), true) +
            '}{' + visit(inner.substring(slash + 1).trim(), true) + '}';
      }
      if (token != null) {
        if (!inMath) out.write(r'$');
        out.write(token);
        if (!inMath) out.write(r'$');
      } else {
        out.write('{');
        out.write(visit(inner, inMath));
        out.write('}');
      }
      i = end;
    }
    return out.toString();
  }

  // The bank may include pre-rendered Unicode powers. Both exporters keep them.
  return visit(source, false);
}
