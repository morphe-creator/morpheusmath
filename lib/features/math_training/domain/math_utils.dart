import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/domain/special_equation_answer.dart';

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

/// 정수 곱의 절반을 반올림·버림 없이 표기 (삼각형·사다리꼴 넓이 등).
String formatHalfOf(int product) {
  if (product % 2 == 0) return '${product ~/ 2}';
  return formatDecimal(product / 2, 1);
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

/// 초등 문항의 형식 요구(대분수·가분수·기약분수). 중·고등은 null.
class NumericAnswerFormat {
  const NumericAnswerFormat({
    this.requireMixed = false,
    this.requireImproper = false,
    this.requireReduced = false,
  });

  final bool requireMixed;
  final bool requireImproper;
  final bool requireReduced;

  bool get constrains => requireMixed || requireImproper || requireReduced;
}

NumericAnswerFormat? numericAnswerFormatFromQuestion(String question) {
  final q = question;
  final skipReduce =
      q.contains('약분하기 전') || q.contains('약분하지') || q.contains('약분 전');
  // 「대분수로」·「(대분수)」처럼 답의 꼴을 요구할 때만. 「대분수 2 1/6을 …」처럼
  // 주어진 수를 소개하는 말은 꼴 요구가 아니다.
  final mixed = q.contains('대분수로') || q.contains('(대분수)');
  final improper = q.contains('가분수') && !mixed;
  final reduced =
      !skipReduce && (q.contains('기약분수') || q.contains('가장 간단한 분수'));
  if (!mixed && !improper && !reduced) return null;
  return NumericAnswerFormat(
    requireMixed: mixed,
    requireImproper: improper,
    requireReduced: reduced,
  );
}

bool numericAnswersEqual(
  String expected,
  String user, {
  String? answerPrefix,
  NumericAnswerFormat? format,
}) {
  final eRem = _parseRemainderAnswer(expected);
  final uRem = _parseRemainderAnswer(user);
  if (eRem != null || uRem != null) {
    return eRem != null && uRem != null && eRem == uRem;
  }

  if (specialEquationAnswersEqual(expected, user)) return true;
  if (isSpecialEquationAnswer(expected) || isSpecialEquationAnswer(user)) {
    return false;
  }

  final eRat = _parseRationalAnswer(expected);
  final uRat = _parseRationalAnswer(user);
  if (eRat != null && uRat != null) {
    final same = eRat.$1 * uRat.$2 == uRat.$1 * eRat.$2;
    if (!same) return false;
    if (format != null && format.constrains) {
      // 모범답안과 같은 글자는 꼴 검사로 틀리게 하지 않는다.
      if (_collapseSpaces(user) == _collapseSpaces(expected)) return true;
      return _matchesAnswerFormat(user, uRat, format);
    }
    return true;
  }

  final e = _normalizeAnswer(expected, answerPrefix);
  final u = _normalizeAnswer(user, answerPrefix);
  if (e.isEmpty || u.isEmpty) return false;
  if (e == u) return true;
  if (plusMinusPairEqual(e, u)) return true;
  if (_setBraceAnswersEqual(e, u)) return true;
  // 호도법 라디안 답안 지원: "π/2", "2π/3", "π" 등 정확 문자열 비교 (normalize 후 π 기호 통일)
  if (e.contains('π') || u.contains('π')) {
    final en = e.replaceAll(' ', '');
    final un = u.replaceAll(' ', '');
    if (en == un) return true;
  }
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

String _collapseSpaces(String raw) =>
    raw.trim().replaceAll('−', '-').replaceAll(RegExp(r'\s+'), ' ');

bool _isMixedNumberLiteral(String raw) =>
    RegExp(r'^-?\d+\s+\d+\s*/\s*\d+$').hasMatch(raw.trim());

(int, int)? _parseRemainderAnswer(String raw) {
  final t = raw.trim();
  if (t.contains('/') || t.contains('{') || t.contains('π')) return null;
  final compact = t.replaceAll(' ', '').replaceAll('−', '-');
  final r = RegExp(r'^(-?\d+)[Rr](-?\d+)$').firstMatch(compact);
  if (r != null) {
    return (int.parse(r.group(1)!), int.parse(r.group(2)!));
  }
  final dotted = compact.replaceAll('…', '...');
  final d = RegExp(r'^(-?\d+)\.{2,}(-?\d+)$').firstMatch(dotted);
  if (d != null) {
    return (int.parse(d.group(1)!), int.parse(d.group(2)!));
  }
  final k = RegExp(
    r'^(-?\d+)\s*나머지\s*(-?\d+)$',
  ).firstMatch(t.replaceAll('−', '-'));
  if (k != null) {
    return (int.parse(k.group(1)!), int.parse(k.group(2)!));
  }
  return null;
}

(int, int)? _parseRationalAnswer(String raw) {
  final s = raw.trim().replaceAll('−', '-');
  if (s.isEmpty) return null;
  if (s.contains('{') ||
      s.contains('π') ||
      s.contains('√') ||
      s.contains('루트') ||
      s.contains('R') ||
      s.contains('r')) {
    return null;
  }
  final mixed = RegExp(r'^(-?\d+)\s+(\d+)\s*/\s*(\d+)$').firstMatch(s);
  if (mixed != null) {
    final w = int.parse(mixed.group(1)!);
    final n = int.parse(mixed.group(2)!);
    final d = int.parse(mixed.group(3)!);
    if (d == 0 || n < 0) return null;
    final sign = w < 0 ? -1 : 1;
    return (sign * (w.abs() * d + n), d);
  }
  final compact = s.replaceAll(' ', '');
  final thou = RegExp(r'^-?\d{1,3}(,\d{3})+$').firstMatch(compact);
  if (thou != null) {
    return (int.parse(compact.replaceAll(',', '')), 1);
  }
  final frac = RegExp(r'^(-?\d+)/(-?\d+)$').firstMatch(compact);
  if (frac != null) {
    final d = int.parse(frac.group(2)!);
    if (d == 0) return null;
    return (int.parse(frac.group(1)!), d);
  }
  if (RegExp(r'^-?\d+$').hasMatch(compact)) {
    return (int.parse(compact), 1);
  }
  return null;
}

bool _matchesAnswerFormat(
  String user,
  (int, int) rat,
  NumericAnswerFormat format,
) {
  if (format.requireMixed) {
    final integer = rat.$2.abs() == 1 || rat.$1.abs() % rat.$2.abs() == 0;
    // 진분수는 대분수로 나타낼 수 없으므로 그대로 맞다.
    final proper = rat.$1.abs() < rat.$2.abs();
    if (!integer && !proper && !_isMixedNumberLiteral(user)) return false;
  }
  if (format.requireImproper && _isMixedNumberLiteral(user)) return false;
  if (format.requireReduced) {
    if (gcd(rat.$1.abs(), rat.$2.abs()) != 1) return false;
    final mixed = RegExp(
      r'^-?\d+\s+(\d+)\s*/\s*(\d+)$',
    ).firstMatch(user.trim());
    if (mixed != null) {
      final n = int.parse(mixed.group(1)!);
      final d = int.parse(mixed.group(2)!);
      if (gcd(n, d) != 1) return false;
    }
  }
  return true;
}

/// '{2, 3}' 과 '{3,2}' 처럼 나열법 집합은 순서와 무관하게 같다.
/// 조건제시법 `{x | …}` 는 문자열 비교로 둔다.
bool _setBraceAnswersEqual(String expected, String user) {
  final e = _parseRosterSet(expected);
  final u = _parseRosterSet(user);
  if (e == null || u == null) return false;
  final es = e.toSet();
  final us = u.toSet();
  return es.length == us.length && es.containsAll(us);
}

List<String>? _parseRosterSet(String raw) {
  if (raw.length < 2 || !raw.startsWith('{') || !raw.endsWith('}')) {
    return null;
  }
  final inner = raw.substring(1, raw.length - 1);
  if (inner.contains('|') || inner.contains(':')) return null;
  if (inner.isEmpty) return const [];
  final parts = inner.split(',');
  if (parts.any((p) => p.isEmpty)) return null;
  return parts;
}

/// '±3', '3, -3', '-3, 3', '3 또는 -3' 을 같은 답으로 본다.
bool plusMinusPairEqual(String expected, String user) {
  final e = _parsePlusMinusPair(expected);
  final u = _parsePlusMinusPair(user);
  if (e == null || u == null) return false;
  return e.$1 == u.$1 && e.$2 == u.$2;
}

(int, int)? _parsePlusMinusPair(String raw) {
  var s = raw.trim().replaceAll(' ', '').replaceAll('−', '-');
  s = s.replaceAll('또는', ',').replaceAll('와', ',').replaceAll('과', ',');
  final pm = RegExp(r'^±(\d+)$').firstMatch(s);
  if (pm != null) {
    final n = int.parse(pm.group(1)!);
    if (n == 0) return (0, 0);
    return (-n, n);
  }
  final two = RegExp(r'^(-?\d+),(-?\d+)$').firstMatch(s);
  if (two == null) return null;
  final a = int.parse(two.group(1)!);
  final b = int.parse(two.group(2)!);
  final lo = a < b ? a : b;
  final hi = a < b ? b : a;
  if (lo + hi != 0) return null;
  return (lo, hi);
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
    final parts = s.split('=');
    if (parts.length == 2) {
      final left = _evalSimpleArithmetic(parts[0]);
      final right = _evalSimpleArithmetic(parts[1]);
      // 등식 전체가 실제로 성립할 때만 그 값을 답 후보로 인정한다.
      // `알 수 없는 식=정답`처럼 오른쪽 일부만 같은 입력은 정답이 아니다.
      if (left != null && right != null && (left - right).abs() < 0.0001) {
        add(_formatNumericResult(right));
      }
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
      .replaceAll('－', '-')
      .replaceAll('﹣', '-')
      .replaceAll('‐', '-')
      .replaceAll('‑', '-')
      .replaceAll('‒', '-')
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
  var s = _takeLastArrowSegment(value.trim()).replaceAll(' ', '');
  s = s.replaceAll('루트', '√').replaceAll('−', '-');
  // 호도법(라디안) 지원: pi/PI/Pi/π/Π/파이 → π (대소문자/한글 변형 허용, normalize 전에)
  s = s.replaceAllMapped(
    RegExp(r'pi|π|Π|파이', caseSensitive: false),
    (_) => 'π',
  );
  var normalized = s.toUpperCase().replaceAll('PI', 'π');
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
