import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

enum SequenceA1dField { a1, d }

/// 둘째 칸 의미: 등차 공차 d / 등비 공비 r / 복소수 허수부 im
enum SequencePairSecond { d, r, reIm }

/// 등차 a₁·d / 등비 a₁·r / 복소수 실수부·허수부 입력
/// 정답 포맷: a1:값,d:값 | a1:값,r:값 | re:값,im:값
class SequenceA1dAnswerInput {
  String a1 = '';
  String d = '';
  SequenceA1dField active = SequenceA1dField.a1;
  SequencePairSecond second = SequencePairSecond.d;

  bool get isRatioMode => second == SequencePairSecond.r;
  bool get isComplexReImMode => second == SequencePairSecond.reIm;

  bool get isComplete {
    if (a1.isEmpty || d.isEmpty || a1 == '-' || d == '-') return false;
    return int.tryParse(a1) != null && int.tryParse(d) != null;
  }

  /// 미입력 안내 (null이면 완료) — 복소수는 칸 선택 안내 문구
  String? get incompleteWarningMessage {
    if (isComplexReImMode) {
      if (a1.isEmpty || a1 == '-' || int.tryParse(a1) == null) {
        return '실수부분의 정답칸을 선택한 후 정답을 입력하세요.';
      }
      if (d.isEmpty || d == '-' || int.tryParse(d) == null) {
        return '허수부분의 정답칸을 선택한 후 정답을 입력하세요.';
      }
      return null;
    }
    if (a1.isEmpty || a1 == '-' || int.tryParse(a1) == null) {
      return 'a₁(첫째항)을 입력해 주세요.';
    }
    if (d.isEmpty || d == '-' || int.tryParse(d) == null) {
      return isRatioMode ? 'r(공비)를 입력해 주세요.' : 'd(공차)를 입력해 주세요.';
    }
    return null;
  }

  String get activeValue =>
      active == SequenceA1dField.a1 ? a1 : d;

  void selectField(SequenceA1dField field) {
    active = field;
  }

  void appendDigit(String digit) {
    if (active == SequenceA1dField.a1) {
      a1 += digit;
    } else {
      d += digit;
    }
  }

  void toggleSign() {
    if (active == SequenceA1dField.a1) {
      a1 = _toggleSigned(a1);
    } else {
      d = _toggleSigned(d);
    }
  }

  void backspace() {
    if (active == SequenceA1dField.a1) {
      if (a1.isNotEmpty) a1 = a1.substring(0, a1.length - 1);
    } else if (d.isNotEmpty) {
      d = d.substring(0, d.length - 1);
    }
  }

  void clear() {
    a1 = '';
    d = '';
    active = SequenceA1dField.a1;
    // second(모드)는 유지
  }

  /// 입력 확정 — a₁ 입력 후 둘째 칸으로 이동
  void confirmEntry() {
    if (active == SequenceA1dField.a1 && _isFieldComplete(a1)) {
      active = SequenceA1dField.d;
    }
  }

  /// 활성 칸이 첫째이고 유효 숫자가 있으면 둘째 칸으로 이동
  void advanceIfFirstComplete() {
    if (active == SequenceA1dField.a1 && _isFieldComplete(a1)) {
      active = SequenceA1dField.d;
    }
  }

  bool get firstFieldComplete => _isFieldComplete(a1);

  static bool _isFieldComplete(String value) {
    if (value.isEmpty || value == '-') return false;
    return int.tryParse(value) != null;
  }

  String get combined {
    if (!isComplete) return '';
    final a1n = int.tryParse(a1);
    final dn = int.tryParse(d);
    if (a1n == null || dn == null) return '';
    if (isComplexReImMode) return formatReImPair(a1n, dn);
    if (isRatioMode) return formatA1rPair(a1n, dn);
    return formatA1dPair(a1n, dn);
  }

  SequenceA1dAnswerInput copy() => SequenceA1dAnswerInput()
    ..a1 = a1
    ..d = d
    ..active = active
    ..second = second;

  static String _toggleSigned(String value) {
    if (value.isEmpty) return '-';
    if (value == '-') return '';
    if (value.startsWith('-')) return value.substring(1);
    return '-$value';
  }

  /// 필기 인식 결과를 활성 칸에 반영합니다.
  /// 인식된 정수는 해당 칸을 **교체**하고, 첫째 칸이면 자동으로 둘째 칸으로 이동합니다.
  SequenceA1dAnswerInput applyInkRecognition(String recognized) {
    final next = copy();
    final normalized = recognized.trim().replaceAll(' ', '');
    if (normalized.isEmpty) return next;

    // 전체 쌍 형식 한 번에 인식
    if (next.isComplexReImMode) {
      final pair = parseReImPair(normalized);
      if (pair != null) {
        next.a1 = '${pair.re}';
        next.d = '${pair.im}';
        next.active = SequenceA1dField.d;
        return next;
      }
    } else {
      final a1M = RegExp(r'a1:\s*(-?\d+)').firstMatch(normalized);
      final secondM = RegExp(r'[dr]:\s*(-?\d+)').firstMatch(normalized);
      if (a1M != null && secondM != null) {
        next.a1 = a1M.group(1)!;
        next.d = secondM.group(1)!;
        next.active = SequenceA1dField.d;
        return next;
      }
    }

    // 단일 정수: 활성 칸 교체 후, 첫째 칸이면 다음 칸으로
    final signed = RegExp(r'^-?\d+$').firstMatch(normalized);
    if (signed != null) {
      final value = signed.group(0)!;
      if (next.active == SequenceA1dField.a1) {
        next.a1 = value;
        next.active = SequenceA1dField.d;
      } else {
        next.d = value;
      }
      return next;
    }

    // 부분 인식 폴백: 자릿수 누적 후 첫째 칸 완료 시 이동
    for (final ch in normalized.split('')) {
      if (ch == '-') {
        next.toggleSign();
      } else if (RegExp(r'^\d$').hasMatch(ch)) {
        next.appendDigit(ch);
      }
    }
    next.advanceIfFirstComplete();
    return next;
  }
}

bool needsA1dSequentialInput(String levelId, String expectedAnswer) {
  final ans = expectedAnswer.trim();
  // 복소수 곱셈(H-CPX-04)·등비수열3(SEQ-19)은 객관식 — a1d 이중 칸 미사용
  if (!ans.startsWith('a1:')) return false;
  return levelId == 'SEQ-02' ||
      levelId == 'SEQ-06' ||
      levelId == 'SEQ-12' ||
      levelId == 'SEQ-13';
}

bool isA1rExpectedAnswer(String expectedAnswer) =>
    expectedAnswer.trim().startsWith('a1:') &&
    RegExp(r'r:\s*-?\d+').hasMatch(expectedAnswer);

bool isReImExpectedAnswer(String expectedAnswer) =>
    expectedAnswer.trim().startsWith('re:') &&
    RegExp(r'im:\s*-?\d+').hasMatch(expectedAnswer);

String formatReImPair(int re, int im) => 're:$re,im:$im';

({int re, int im})? parseReImPair(String raw) {
  final reM = RegExp(r're:\s*(-?\d+)').firstMatch(raw);
  final imM = RegExp(r'im:\s*(-?\d+)').firstMatch(raw);
  if (reM == null || imM == null) return null;
  return (re: int.parse(reM.group(1)!), im: int.parse(imM.group(1)!));
}

bool reImAnswersEqual(String expected, String user) {
  final e = parseReImPair(expected);
  final u = parseReImPair(user);
  if (e == null || u == null) return false;
  return e.re == u.re && e.im == u.im;
}
