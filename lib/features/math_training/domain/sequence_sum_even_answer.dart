enum SequenceSumEvenField { ends, pairs, sum }

/// 등차수열 합(짝수 항) — ends×pairs=sum 순차 입력
class SequenceSumEvenAnswerInput {
  String ends = '';
  String pairs = '';
  String sum = '';
  SequenceSumEvenField active = SequenceSumEvenField.ends;

  bool get isComplete {
    if (ends.isEmpty || pairs.isEmpty || sum.isEmpty) return false;
    // '-' 만 입력된 상태는 미완성
    if (ends == '-' || pairs == '-' || sum == '-') return false;
    return int.tryParse(ends) != null &&
        int.tryParse(pairs) != null &&
        int.tryParse(sum) != null;
  }

  String get activeValue => switch (active) {
        SequenceSumEvenField.ends => ends,
        SequenceSumEvenField.pairs => pairs,
        SequenceSumEvenField.sum => sum,
      };

  void selectField(SequenceSumEvenField field) {
    active = field;
  }

  void appendDigit(String digit) {
    switch (active) {
      case SequenceSumEvenField.ends:
        ends += digit;
      case SequenceSumEvenField.pairs:
        pairs += digit;
      case SequenceSumEvenField.sum:
        sum += digit;
    }
  }

  void replaceActiveValue(String value) {
    switch (active) {
      case SequenceSumEvenField.ends:
        ends = value;
      case SequenceSumEvenField.pairs:
        pairs = value;
      case SequenceSumEvenField.sum:
        sum = value;
    }
  }

  /// 활성 칸 부호 토글 (처음+마지막이 음수일 때)
  void toggleSign() {
    switch (active) {
      case SequenceSumEvenField.ends:
        ends = _toggleSigned(ends);
      case SequenceSumEvenField.pairs:
        pairs = _toggleSigned(pairs);
      case SequenceSumEvenField.sum:
        sum = _toggleSigned(sum);
    }
  }

  void backspace() {
    switch (active) {
      case SequenceSumEvenField.ends:
        if (ends.isNotEmpty) ends = ends.substring(0, ends.length - 1);
      case SequenceSumEvenField.pairs:
        if (pairs.isNotEmpty) pairs = pairs.substring(0, pairs.length - 1);
      case SequenceSumEvenField.sum:
        if (sum.isNotEmpty) sum = sum.substring(0, sum.length - 1);
    }
  }

  void clear() {
    ends = '';
    pairs = '';
    sum = '';
    active = SequenceSumEvenField.ends;
  }

  String get combined {
    if (!isComplete) return '';
    final e = int.tryParse(ends);
    final p = int.tryParse(pairs);
    final s = int.tryParse(sum);
    if (e == null || p == null || s == null) return '';
    return formatSumEvenAnswer(ends: e, pairs: p, sum: s);
  }

  /// 미입력 안내 메시지 (null이면 모두 입력됨)
  String? get incompleteWarningMessage {
    if (ends.isEmpty || ends == '-' || int.tryParse(ends) == null) {
      return '처음+마지막을 입력해 주세요.';
    }
    if (pairs.isEmpty || pairs == '-' || int.tryParse(pairs) == null) {
      return '같은 합의 개수를 입력해 주세요.';
    }
    if (sum.isEmpty || sum == '-' || int.tryParse(sum) == null) {
      return '수열의 합을 입력해 주세요.';
    }
    return null;
  }

  SequenceSumEvenAnswerInput copy() => SequenceSumEvenAnswerInput()
    ..ends = ends
    ..pairs = pairs
    ..sum = sum
    ..active = active;

  static String _toggleSigned(String value) {
    if (value.isEmpty) return '-';
    if (value == '-') return '';
    if (value.startsWith('-')) return value.substring(1);
    return '-$value';
  }
}

class SumEvenExpected {
  const SumEvenExpected({
    required this.ends,
    required this.pairs,
    required this.sum,
  });

  final String ends;
  final String pairs;
  final String sum;
}

String formatSumEvenAnswer({
  required int ends,
  required int pairs,
  required int sum,
}) =>
    'ends:$ends,pairs:$pairs,sum:$sum';

SumEvenExpected? parseSumEvenExpected(String raw) {
  final endsM = RegExp(r'ends:\s*(-?\d+)').firstMatch(raw);
  final pairsM = RegExp(r'pairs:\s*(-?\d+)').firstMatch(raw);
  final sumM = RegExp(r'sum:\s*(-?\d+)').firstMatch(raw);
  if (endsM == null || pairsM == null || sumM == null) return null;
  return SumEvenExpected(
    ends: endsM.group(1)!,
    pairs: pairsM.group(1)!,
    sum: sumM.group(1)!,
  );
}

bool sumEvenAnswersEqual(String expected, String user) {
  final e = parseSumEvenExpected(expected);
  final u = parseSumEvenExpected(user);
  if (e == null || u == null) return false;
  return e.ends == u.ends && e.pairs == u.pairs && e.sum == u.sum;
}

bool needsSumEvenSequentialInput(String levelId, String expectedAnswer) =>
    levelId == 'SEQ-07' && expectedAnswer.trim().startsWith('ends:');
