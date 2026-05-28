/// 나머지 있는 나눗셈 — 몫·나머지 순차 입력 (내부 정답 형식: `{몫}R{나머지}`)
class RemainderAnswerInput {
  String quotient = '';
  String remainder = '';
  bool remainderActive = false;

  bool get isEmpty => quotient.isEmpty && remainder.isEmpty;

  bool get isComplete => quotient.isNotEmpty && remainder.isNotEmpty;

  String get combined => isComplete ? '${quotient}R$remainder' : '';

  void appendDigit(String digit) {
    if (remainderActive) {
      remainder += digit;
    } else {
      quotient += digit;
    }
  }

  void advanceToRemainder() {
    if (quotient.isNotEmpty) remainderActive = true;
  }

  void backspace() {
    if (remainder.isNotEmpty) {
      remainder = remainder.substring(0, remainder.length - 1);
    } else if (remainderActive) {
      remainderActive = false;
    } else if (quotient.isNotEmpty) {
      quotient = quotient.substring(0, quotient.length - 1);
    }
  }

  void clear() {
    quotient = '';
    remainder = '';
    remainderActive = false;
  }

  void applyInkRecognition(String text) {
    final normalized = text.trim().replaceAll(' ', '').toUpperCase();
    final match = RegExp(r'^(\d+)R(\d+)$').firstMatch(normalized);
    if (match != null) {
      quotient = match.group(1)!;
      remainder = match.group(2)!;
      remainderActive = true;
      return;
    }
    final digits = RegExp(r'^(\d+)$').firstMatch(normalized);
    if (digits == null) return;
    final value = digits.group(1)!;
    if (remainderActive) {
      remainder = value;
    } else {
      quotient = value;
    }
  }

  RemainderAnswerInput copy() => RemainderAnswerInput()
    ..quotient = quotient
    ..remainder = remainder
    ..remainderActive = remainderActive;
}

bool isRemainderAnswerProblem(String answer, List<String> symbols) =>
    symbols.contains('R') || answer.toUpperCase().contains('R');

(String quotient, String remainder)? parseRemainderAnswer(String answer) {
  final match =
      RegExp(r'^(\d+)R(\d+)$', caseSensitive: false).firstMatch(answer.trim());
  if (match == null) return null;
  return (match.group(1)!, match.group(2)!);
}
