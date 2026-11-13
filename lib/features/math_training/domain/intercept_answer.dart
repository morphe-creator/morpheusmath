import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// x절편·y절편 순차 입력 (내부 정답 형식: `x:{x},y:{y}`)
class InterceptAnswerInput {
  String x = '';
  String y = '';
  bool yActive = false;

  bool get isEmpty => x.isEmpty && y.isEmpty;

  bool get isComplete => x.isNotEmpty && y.isNotEmpty;

  String get combined => isComplete ? 'x:$x,y:$y' : '';

  void appendDigit(String digit) {
    if (yActive) {
      y += digit;
    } else {
      x += digit;
    }
  }

  void toggleSign() {
    if (yActive) {
      y = _flipSign(y);
    } else {
      x = _flipSign(x);
    }
  }

  void advanceToY() {
    if (x.isNotEmpty) yActive = true;
  }

  void backspace() {
    if (y.isNotEmpty) {
      y = y.substring(0, y.length - 1);
    } else if (yActive) {
      yActive = false;
    } else if (x.isNotEmpty) {
      x = x.substring(0, x.length - 1);
    }
  }

  void clear() {
    x = '';
    y = '';
    yActive = false;
  }

  /// [singleAskX]: 단일 절편 문항일 때 true=x절편, false=y절편 필드에 기록.
  /// null 이면 이중 절편 모드(yActive 기준).
  void applyInkRecognition(String text, {bool? singleAskX}) {
    var normalized = text.trim().replaceAll(' ', '');
    normalized = normalizeMathMinusChars(normalized);
    normalized = normalizeInkRecognition(normalized); // 부호·숫자 후처리

    // x:2 / y:-3 형태
    final labeled = RegExp(
      r'^(x|y)\s*[:=]\s*(-?\d+)$',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (labeled != null) {
      final value = labeled.group(2)!;
      final isX = labeled.group(1)!.toLowerCase() == 'x';
      if (singleAskX != null) {
        // 단일 문항: 라벨이 달라도 숫자만 해당 필드에 반영
        _setSingle(singleAskX, value);
      } else if (isX) {
        x = value;
        yActive = false;
      } else {
        y = value;
        yActive = true;
      }
      return;
    }

    final full = parseInterceptAnswer(normalized);
    if (full.$1 != null && full.$2 != null) {
      x = full.$1!;
      y = full.$2!;
      yActive = true;
      return;
    }

    // 순수 정수 (부호 포함). 단독 "-" 는 부호 토글 상태로 둠.
    if (normalized == '-') {
      if (singleAskX != null) {
        _setSingle(singleAskX, _flipSign(_getSingle(singleAskX)));
      } else {
        toggleSign();
      }
      return;
    }

    final signed = RegExp(r'^-?\d+$').firstMatch(normalized);
    if (signed == null) return;
    final value = signed.group(0)!;

    if (singleAskX != null) {
      _setSingle(singleAskX, value);
      return;
    }
    if (yActive) {
      y = value;
    } else {
      x = value;
    }
  }

  void _setSingle(bool askX, String value) {
    if (askX) {
      x = value;
      yActive = false;
    } else {
      y = value;
      yActive = true;
    }
  }

  String _getSingle(bool askX) => askX ? x : y;

  InterceptAnswerInput copy() => InterceptAnswerInput()
    ..x = x
    ..y = y
    ..yActive = yActive;

  static String flipSign(String value) => _flipSign(value);

  static String _flipSign(String value) {
    if (value.isEmpty) return '-';
    if (value == '-') return '';
    if (value.startsWith('-')) return value.substring(1);
    return '-$value';
  }
}

bool isDualInterceptAnswerProblem(MathProblem problem) => false;

bool isSingleInterceptAnswerProblem(MathProblem problem) =>
    problem.functionExtras?.kind == FunctionQuizKind.lineInterceptSingle;

String singleInterceptCombined(
  InterceptAnswerInput input, {
  required bool askX,
}) {
  if (askX) {
    return input.x.isEmpty || input.x == '-' ? '' : 'x:${input.x}';
  }
  return input.y.isEmpty || input.y == '-' ? '' : 'y:${input.y}';
}

bool singleInterceptInputComplete(
  InterceptAnswerInput input, {
  required bool askX,
}) {
  final v = askX ? input.x : input.y;
  return v.isNotEmpty && v != '-';
}

(String? x, String? y)? parseDualInterceptExpected(String answer) {
  final parsed = parseInterceptAnswer(answer);
  if (parsed.$1 == null || parsed.$2 == null) return null;
  return (parsed.$1, parsed.$2);
}
