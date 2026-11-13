/// 선분·반직선·직선 표준 기호 토큰.
///
/// - `SEG{AB}` 선분(위쪽 바)
/// - `RAY{AB}` 반직선(한쪽 화살)
/// - `LINE{AB}` 직선(양쪽 화살)
class GeometryNotationTokens {
  GeometryNotationTokens._();

  static final tokenPattern = RegExp(
    r'(SEG|RAY|LINE)\{([^}]+)\}',
  );

  /// 점 두 글자(+ 프라임). AB, AP, B′C, AB′
  static final pairPattern = RegExp(
    r"[A-Z](?:′|')?[A-Z](?:′|')?",
  );

  static const _ops = {':', '=', '+', '＋', '−', '-', '/', '÷', '×', '·'};

  static String normalize(String raw) {
    var s = raw;
    final saved = <String>[];
    s = s.replaceAllMapped(tokenPattern, (m) {
      saved.add(m[0]!);
      return '\u0000${saved.length - 1}\u0001';
    });

    s = s.replaceAllMapped(
      RegExp(r'(선분|반직선|직선)[ \t]*(' + pairPattern.pattern + r')'),
      (m) {
        final kind = switch (m[1]) {
          '반직선' => 'RAY',
          '직선' => 'LINE',
          _ => 'SEG',
        };
        return '${m[1]} $kind{${_prime(m[2]!)}}';
      },
    );

    s = _wrapBarePairs(s);

    for (var i = 0; i < saved.length; i++) {
      s = s.replaceAll('\u0000$i\u0001', saved[i]);
    }
    return s;
  }

  static String _prime(String name) => name.replaceAll("'", '′');

  static String _wrapBarePairs(String s) {
    final buf = StringBuffer();
    var i = 0;
    while (i < s.length) {
      if (s[i] == '\u0000') {
        final end = s.indexOf('\u0001', i);
        if (end < 0) {
          buf.write(s.substring(i));
          break;
        }
        buf.write(s.substring(i, end + 1));
        i = end + 1;
        continue;
      }
      final m = pairPattern.matchAsPrefix(s, i);
      if (m != null && _shouldWrapPair(s, m.start, m.end)) {
        buf.write('SEG{${_prime(m[0]!)}}');
        i = m.end;
        continue;
      }
      buf.write(s[i]);
      i++;
    }
    return buf.toString();
  }

  static bool _shouldWrapPair(String s, int start, int end) {
    if (start > 0) {
      final prev = s[start - 1];
      if (RegExp(r"[A-Za-z{′']").hasMatch(prev)) return false;
    }
    if (end < s.length) {
      final next = s[end];
      if (RegExp(r"[A-Za-z}′']").hasMatch(next)) return false;
    }
    return _hasGeometryOperatorNearby(s, start, end);
  }

  static bool _hasGeometryOperatorNearby(String s, int start, int end) {
    var i = start - 1;
    while (i >= 0 && s[i] == ' ') {
      i--;
    }
    if (i >= 0 && _ops.contains(s[i])) return true;

    var j = end;
    while (j < s.length && s[j] == ' ') {
      j++;
    }
    if (j < s.length && _ops.contains(s[j])) return true;
    if (j < s.length && s.startsWith('의', j)) return true;
    return false;
  }
}
