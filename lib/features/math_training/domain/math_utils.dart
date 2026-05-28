import 'dart:math' as math;

int gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = b;
    b = a % b;
    a = t;
  }
  return a;
}

int lcm(int a, int b) => (a * b) ~/ gcd(a, b);

String formatDecimal(double value, int fractionDigits) {
  return value.toStringAsFixed(fractionDigits);
}

String fractionString(int numerator, int denominator) {
  return '$numerator/$denominator';
}

String reducedFraction(int numerator, int denominator) {
  if (denominator == 0) return '0';
  if (numerator == 0) return '0';
  final g = gcd(numerator, denominator);
  var n = numerator ~/ g;
  var d = denominator ~/ g;
  if (d < 0) {
    n = -n;
    d = -d;
  }
  if (d == 1) return '$n';
  return '$n/$d';
}

bool fractionsEqual(String a, String b) {
  if (a == b) return true;
  final pa = _parseFraction(a);
  final pb = _parseFraction(b);
  if (pa == null || pb == null) return false;
  return pa.$1 * pb.$2 == pb.$1 * pa.$2;
}

(int, int)? _parseFraction(String value) {
  final trimmed = value.trim();
  if (RegExp(r'^-?\d+$').hasMatch(trimmed)) {
    return (int.parse(trimmed), 1);
  }
  final match = RegExp(r'^(-?\d+)\/(-?\d+)$').firstMatch(trimmed);
  if (match == null) return null;
  return (int.parse(match.group(1)!), int.parse(match.group(2)!));
}

bool numericAnswersEqual(
  String expected,
  String user, {
  String? answerPrefix,
}) {
  final e = _normalizeAnswer(expected, answerPrefix);
  final u = _normalizeAnswer(user, answerPrefix);
  if (e.isEmpty || u.isEmpty) return false;
  if (e == u) return true;
  if (e.contains('R') || u.contains('R')) return e == u;
  if (_isSimpleFraction(e) || _isSimpleFraction(u)) {
    return fractionsEqual(e, u);
  }
  if (_flexibleNumericAnswersEqual(e, u)) return true;
  final ed = double.tryParse(e);
  final ud = double.tryParse(u);
  if (ed != null && ud != null) {
    return (ed - ud).abs() < 0.0001;
  }
  return e == u;
}

bool _isSimpleFraction(String value) =>
    RegExp(r'^-?\d+/-?\d+$').hasMatch(value);

/// '6×6 = 36', '3가지', '3+4 = 7' 등 식·단위 포함 정답과 숫자만 입력한 답 비교
bool _flexibleNumericAnswersEqual(String expected, String user) {
  final eKeys = _answerEquivalenceKeys(expected);
  final uKeys = _answerEquivalenceKeys(user);
  for (final key in eKeys) {
    if (uKeys.contains(key)) return true;
  }
  return false;
}

Set<String> _answerEquivalenceKeys(String normalized) {
  final keys = <String>{};

  void add(String? raw) {
    if (raw == null || raw.isEmpty) return;
    keys.add(raw);
    final n = double.tryParse(raw);
    if (n != null) {
      keys.add(_formatNumericResult(n));
    }
  }

  add(normalized);

  var s = _normalizeMathOperators(normalized);
  add(s);

  final sqrtMatch = RegExp(r'^√(\d+)$').firstMatch(s);
  if (sqrtMatch != null) {
    final n = int.tryParse(sqrtMatch.group(1)!);
    if (n != null) {
      final root = math.sqrt(n);
      if (root == root.roundToDouble()) {
        add(_formatNumericResult(root));
      }
    }
  }

  for (final suffix in ['가지']) {
    if (s.endsWith(suffix)) {
      add(s.substring(0, s.length - suffix.length));
    }
  }

  if (s.contains('=')) {
    for (final part in s.split('=')) {
      final segment = part.trim();
      if (segment.isEmpty) continue;
      add(segment);
      final evaluated = _evalSimpleArithmetic(segment);
      if (evaluated != null) add(_formatNumericResult(evaluated));
    }
  } else {
    final evaluated = _evalSimpleArithmetic(s);
    if (evaluated != null) add(_formatNumericResult(evaluated));
  }

  return keys;
}

String _normalizeMathOperators(String value) {
  return value
      .replaceAll('×', '*')
      .replaceAll('÷', '/')
      .replaceAll('−', '-')
      .replaceAll('–', '-')
      .replaceAll('—', '-')
      .replaceAllMapped(RegExp(r'(\d)[Xx](\d)'), (m) => '${m[1]}*${m[2]}');
}

String _formatNumericResult(double value) {
  if (value == value.roundToDouble()) return '${value.toInt()}';
  return value.toString();
}

double? _evalSimpleArithmetic(String expr) {
  final s = expr.replaceAll(' ', '');
  if (s.isEmpty || !RegExp(r'^[\d+\-*/.]+$').hasMatch(s)) return null;
  try {
    return _SimpleExpressionParser(s).parse();
  } catch (_) {
    return null;
  }
}

class _SimpleExpressionParser {
  _SimpleExpressionParser(this._input);

  final String _input;
  var _pos = 0;

  double parse() {
    final value = _parseExpression();
    if (_pos != _input.length) {
      throw const FormatException('trailing characters');
    }
    return value;
  }

  double _parseExpression() {
    var value = _parseTerm();
    while (_pos < _input.length) {
      final op = _input[_pos];
      if (op != '+' && op != '-') break;
      _pos++;
      final rhs = _parseTerm();
      value = op == '+' ? value + rhs : value - rhs;
    }
    return value;
  }

  double _parseTerm() {
    var value = _parseFactor();
    while (_pos < _input.length) {
      final op = _input[_pos];
      if (op != '*' && op != '/') break;
      _pos++;
      final rhs = _parseFactor();
      value = op == '*' ? value * rhs : value / rhs;
    }
    return value;
  }

  double _parseFactor() {
    if (_pos < _input.length && _input[_pos] == '-') {
      _pos++;
      return -_parseFactor();
    }
    return _parseNumber();
  }

  double _parseNumber() {
    final start = _pos;
    while (_pos < _input.length && _isDigit(_input.codeUnitAt(_pos))) {
      _pos++;
    }
    if (_pos == start) throw const FormatException('expected number');
    return double.parse(_input.substring(start, _pos));
  }

  bool _isDigit(int codeUnit) => codeUnit >= 48 && codeUnit <= 57;
}

String _normalizeAnswer(String value, String? answerPrefix) {
  var normalized = _takeLastArrowSegment(value.trim())
      .replaceAll(' ', '')
      .toUpperCase();
  if (answerPrefix != null && answerPrefix.isNotEmpty) {
    final prefix = answerPrefix.trim().replaceAll(' ', '').toUpperCase();
    if (normalized.startsWith(prefix)) {
      normalized = normalized.substring(prefix.length);
    }
  }
  if (normalized.startsWith('X=')) {
    normalized = normalized.substring(2);
  }
  return normalized;
}

String _takeLastArrowSegment(String value) {
  if (!value.contains('→') && !value.contains('->')) return value;
  final segments = value
      .split(RegExp(r'→|->'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  return segments.isEmpty ? value : segments.last;
}

String circledNumber(int index) {
  const chars = ['①', '②', '③', '④', '⑤'];
  return index < chars.length ? chars[index] : '($index)';
}
