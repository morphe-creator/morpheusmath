import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

enum XYPairField { x, y }

/// x, y 순차 입력 (정답 형식: `x:값,y:값`)
class XYPairAnswerInput {
  String x = '';
  String y = '';
  XYPairField active = XYPairField.x;

  bool get isComplete {
    if (x.isEmpty || y.isEmpty || x == '-' || y == '-' || x == '/' || y == '/') {
      return false;
    }
    if (x.endsWith('/') || y.endsWith('/')) return false;
    return true;
  }

  String get combined => isComplete ? formatXYPairAnswer(x: x, y: y) : '';

  String get activeValue => active == XYPairField.x ? x : y;

  void selectField(XYPairField field) {
    active = field;
  }

  void appendToken(String token) {
    if (active == XYPairField.y) {
      _appendToField(token, isY: true);
      return;
    }
    _appendToField(token, isY: false);
  }

  void _appendToField(String token, {required bool isY}) {
    if (RegExp(r'^[\d/]$').hasMatch(token)) {
      if (isY) {
        y += token;
      } else {
        x += token;
      }
    } else if (token == '-') {
      if (isY) {
        y = _toggleSigned(y);
      } else {
        x = _toggleSigned(x);
      }
    }
  }

  void advanceToY() {
    if (_isFieldComplete(x)) active = XYPairField.y;
  }

  void advanceIfXComplete() {
    if (active == XYPairField.x && _isFieldComplete(x)) {
      active = XYPairField.y;
    }
  }

  void backspace() {
    if (active == XYPairField.y) {
      if (y.isNotEmpty) {
        y = y.substring(0, y.length - 1);
      }
      return;
    }
    if (x.isNotEmpty) {
      x = x.substring(0, x.length - 1);
    }
  }

  void clear() {
    x = '';
    y = '';
    active = XYPairField.x;
  }

  void applyInkRecognition(String text) {
    var normalized = text.trim().replaceAll(' ', '');
    normalized = normalized
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('－', '-')
        .replaceAll('﹣', '-')
        .replaceAll('‐', '-')
        .replaceAll('‑', '-')
        .replaceAll('‒', '-')
        .replaceFirstMapped(RegExp(r'^[tT_~lI](?=\d)'), (_) => '-');
    final parsed = parseXYPairExpected(normalized);
    if (parsed != null) {
      x = parsed.x;
      y = parsed.y;
      active = XYPairField.y;
      return;
    }
    if (normalized == '-') {
      if (active == XYPairField.y) {
        y = y.isEmpty || y == '-'
            ? (y == '-' ? '' : '-')
            : (y.startsWith('-') ? y.substring(1) : '-$y');
      } else {
        x = x.isEmpty || x == '-'
            ? (x == '-' ? '' : '-')
            : (x.startsWith('-') ? x.substring(1) : '-$x');
      }
      return;
    }
    final fraction = RegExp(r'^-?\d+/-?\d+$').firstMatch(normalized);
    final integer = RegExp(r'^-?\d+$').firstMatch(normalized);
    final value = fraction?.group(0) ?? integer?.group(0);
    if (value == null) return;
    if (active == XYPairField.y) {
      y = value;
    } else {
      x = value;
    }
  }

  XYPairAnswerInput copy() => XYPairAnswerInput()
    ..x = x
    ..y = y
    ..active = active;

  static bool _isFieldComplete(String value) {
    if (value.isEmpty || value == '-' || value == '/' || value.endsWith('/')) {
      return false;
    }
    return true;
  }
}

class XYPairExpected {
  const XYPairExpected({required this.x, required this.y});

  final String x;
  final String y;
}

String formatXYPairAnswer({required String x, required String y}) => 'x:$x,y:$y';

XYPairExpected? parseXYPairExpected(String raw) {
  final xMatch = RegExp(r'x:\s*([^,]+)').firstMatch(raw);
  final yMatch = RegExp(r'y:\s*([^,]+)').firstMatch(raw);
  if (xMatch == null || yMatch == null) return null;
  return XYPairExpected(
    x: xMatch.group(1)!.trim(),
    y: yMatch.group(1)!.trim(),
  );
}

bool xyPairAnswersEqual(String expected, String user) {
  if (expected.trim() == user.trim()) return true;
  final e = parseXYPairExpected(expected);
  final u = parseXYPairExpected(user);
  if (e == null || u == null) return false;
  return fractionsEqual(e.x, u.x) && fractionsEqual(e.y, u.y);
}

bool needsXYPairSequentialInput(String levelId, String expectedAnswer) {
  if (levelId == 'M-EQ-08' ||
      levelId == 'M-EQ-09' ||
      levelId == 'M-EQ-10' ||
      levelId == 'M-EQ-16' ||
      levelId == 'M-EQ-17') {
    return true;
  }
  return expectedAnswer.trim().startsWith('x:') &&
      RegExp(r'y:\s*').hasMatch(expectedAnswer);
}

String _toggleSigned(String value) {
  if (value.isEmpty) return '-';
  if (value == '-') return '';
  if (value.startsWith('-')) return value.substring(1);
  return '-$value';
}
