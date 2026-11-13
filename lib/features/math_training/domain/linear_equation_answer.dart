import 'package:morpheusmath/core/services/digital_ink_service.dart';

/// 일차함수 m, b 순차 입력 (정답 형식: `m:기울기,b:y절편`)
enum LinearEquationField { m, b }

class LinearEquationAnswerInput {
  String m = '';
  String b = '';
  LinearEquationField active = LinearEquationField.m;

  bool get bActive => active == LinearEquationField.b;

  bool get isComplete {
    if (m.isEmpty || b.isEmpty || m == '-' || b == '-' || m == '/') {
      return false;
    }
    if (m.endsWith('/')) return false;
    return true;
  }

  String get combined => isComplete ? 'm:$m,b:$b' : '';

  String get activeValue => active == LinearEquationField.m ? m : b;

  void selectField(LinearEquationField field) {
    active = field;
  }

  void appendToken(String token) {
    if (active == LinearEquationField.b) {
      if (RegExp(r'^\d$').hasMatch(token)) {
        b += token;
      } else if (token == '-') {
        b = _toggleSigned(b);
      }
      return;
    }
    if (RegExp(r'^[\d/]$').hasMatch(token)) {
      m += token;
    } else if (token == '-') {
      m = _toggleSigned(m);
    }
  }

  void advanceToB() {
    if (m.isNotEmpty && m != '-' && m != '/' && !m.endsWith('/')) {
      active = LinearEquationField.b;
    }
  }

  void backspace() {
    if (active == LinearEquationField.b) {
      if (b.isNotEmpty) {
        b = b.substring(0, b.length - 1);
      }
      return;
    }
    if (m.isNotEmpty) {
      m = m.substring(0, m.length - 1);
    }
  }

  void clear() {
    m = '';
    b = '';
    active = LinearEquationField.m;
  }

  void applyInkRecognition(String text) {
    var normalized = normalizeInkRecognition(text.trim().replaceAll(' ', ''));
    final parsed = parseLinearEquationExpected(normalized);
    if (parsed != null) {
      m = parsed.m;
      b = parsed.b;
      active = LinearEquationField.b;
      return;
    }

    if (normalized == '-') {
      if (active == LinearEquationField.b) {
        b = _toggleSigned(b);
      } else {
        m = _toggleSigned(m);
      }
      return;
    }

    final fraction = RegExp(r'^-?\d+/-?\d+$').firstMatch(normalized);
    final integer = RegExp(r'^-?\d+$').firstMatch(normalized);
    final value = fraction?.group(0) ?? integer?.group(0);
    if (value == null) return;

    if (active == LinearEquationField.b) {
      b = value;
    } else {
      m = value;
    }
  }

  LinearEquationAnswerInput copy() => LinearEquationAnswerInput()
    ..m = m
    ..b = b
    ..active = active;
}

class LinearEquationExpected {
  const LinearEquationExpected({required this.m, required this.b});

  final String m;
  final String b;
}

LinearEquationExpected? parseLinearEquationExpected(String raw) {
  final s = normalizeMathMinusChars(raw.trim().replaceAll(' ', ''));
  final mMatch = RegExp(r'm:\s*([^,]+)').firstMatch(s);
  final bMatch = RegExp(r'b:\s*(-?\d+)').firstMatch(s);
  if (mMatch == null || bMatch == null) return null;
  return LinearEquationExpected(
    m: mMatch.group(1)!.trim(),
    b: bMatch.group(1)!,
  );
}

bool linearEquationInputMatches(
  LinearEquationAnswerInput input,
  LinearEquationExpected expected,
) {
  if (!input.isComplete) return false;
  return input.m == expected.m && input.b == expected.b;
}

String _toggleSigned(String value) {
  if (value.isEmpty) return '-';
  if (value == '-') return '';
  if (value.startsWith('-')) return value.substring(1);
  return '-$value';
}
