enum SequenceSumEvenField { ends, pairs, sum }

/// 등차수열 합(짝수 항) — ends×pairs=sum 순차 입력
class SequenceSumEvenAnswerInput {
  String ends = '';
  String pairs = '';
  String sum = '';
  SequenceSumEvenField active = SequenceSumEvenField.ends;

  bool get isComplete => ends.isNotEmpty && pairs.isNotEmpty && sum.isNotEmpty;

  String get activeValue => switch (active) {
        SequenceSumEvenField.ends => ends,
        SequenceSumEvenField.pairs => pairs,
        SequenceSumEvenField.sum => sum,
      };

  void selectField(SequenceSumEvenField field, {required SumEvenExpected expected}) {
    switch (field) {
      case SequenceSumEvenField.ends:
        active = SequenceSumEvenField.ends;
      case SequenceSumEvenField.pairs:
        if (ends == expected.ends) active = SequenceSumEvenField.pairs;
      case SequenceSumEvenField.sum:
        if (ends == expected.ends && pairs == expected.pairs) {
          active = SequenceSumEvenField.sum;
        }
    }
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

  void advanceIfCorrect(SumEvenExpected expected) {
    if (active == SequenceSumEvenField.ends && ends == expected.ends) {
      active = SequenceSumEvenField.pairs;
    } else if (active == SequenceSumEvenField.pairs &&
        ends == expected.ends &&
        pairs == expected.pairs) {
      active = SequenceSumEvenField.sum;
    }
  }

  String get combined {
    if (!isComplete) return '';
    return formatSumEvenAnswer(
      ends: int.parse(ends),
      pairs: int.parse(pairs),
      sum: int.parse(sum),
    );
  }

  SequenceSumEvenAnswerInput copy() => SequenceSumEvenAnswerInput()
    ..ends = ends
    ..pairs = pairs
    ..sum = sum
    ..active = active;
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
