import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';

enum SequenceA1dField { a1, d }

/// 등차수열 a₁·d 순차 입력 (정답 형식: a1:값,d:값)
class SequenceA1dAnswerInput {
  String a1 = '';
  String d = '';
  SequenceA1dField active = SequenceA1dField.a1;

  bool get isComplete => a1.isNotEmpty && d.isNotEmpty;

  String get activeValue =>
      active == SequenceA1dField.a1 ? a1 : d;

  void selectField(SequenceA1dField field) {
    if (field == SequenceA1dField.d && a1.isEmpty) return;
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
  }

  /// 입력 확정 — a₁ 입력 후 d 칸으로 이동
  void confirmEntry() {
    if (active == SequenceA1dField.a1 && a1.isNotEmpty) {
      active = SequenceA1dField.d;
    }
  }

  String get combined {
    if (!isComplete) return '';
    final a1n = int.tryParse(a1);
    final dn = int.tryParse(d);
    if (a1n == null || dn == null) return '';
    return formatA1dPair(a1n, dn);
  }

  SequenceA1dAnswerInput copy() => SequenceA1dAnswerInput()
    ..a1 = a1
    ..d = d
    ..active = active;

  static String _toggleSigned(String value) {
    if (value.isEmpty) return '-';
    if (value == '-') return '';
    if (value.startsWith('-')) return value.substring(1);
    return '-$value';
  }

  /// 필기 인식 결과를 활성 칸(a₁ 또는 d)에 반영합니다.
  SequenceA1dAnswerInput applyInkRecognition(String recognized) {
    final next = copy();
    final trimmed = recognized.trim();
    if (trimmed.isEmpty) return next;

    for (final ch in trimmed.split('')) {
      if (ch == '-') {
        next.toggleSign();
      } else if (RegExp(r'^\d$').hasMatch(ch)) {
        next.appendDigit(ch);
      }
    }
    return next;
  }
}

bool needsA1dSequentialInput(String levelId, String expectedAnswer) =>
    (levelId == 'SEQ-03' || levelId == 'SEQ-06') &&
    expectedAnswer.trim().startsWith('a1:');
