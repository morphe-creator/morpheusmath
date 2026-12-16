import 'elem_course.dart';

final _decimal = RegExp(r'^-?[0-9]+(?:\.[0-9]+)?$');
final _fraction = RegExp(r'^(-?)([0-9]+)\s*/\s*([0-9]+)$');
final _disallowed = RegExp(
  r'고르|고른|고를|선택|다음\s*중|이\s*중에서|보기|모두\s*고|ㄱ|ㄴ|ㄷ|ㄹ|ㅁ|①|②|③|④|⑤|옳은|옳지|적절|해당|아닌\s*것|참인|거짓인|맞는\s*것|틀린\s*것|서술|증명|판단|순서대로',
);
final _numberTarget = RegExp(
  r'(?:값|몇\s*(?:개|명|번|가지|배|분|초|도|m|cm|kg|g)?|개수|넓이|길이|높이|거리|둘레|부피|평균|확률|속력|시간|나머지|합계|합|곱|차|기울기|좌표|항|최댓값|최솟값)(?:을|를|은|는|이|가)?\s*(?:구하시오|구하여라|구해\s*보세요|구하세요|구하면|얼마|몇|[?？]|[.]?$)',
);

/// Keeps native compatible input. For choice questions require a stand-alone
/// numeric target and entirely numeric, distinct, unillustrated alternatives.
ElemProblem? mathMockShortAnswer(ElemProblem item) {
  if (item.isOx || item.choiceFigures != null) return null;
  final answer = _keypadAnswer(item.answer);
  if (answer == null || item.prompt.trim().isEmpty) return null;
  final choices = item.choices;
  if (choices != null) {
    if (item.figure != null ||
        choices.length < 2 ||
        _disallowed.hasMatch(item.prompt) ||
        !_numberTarget.hasMatch(item.prompt)) {
      return null;
    }
    final seen = <(BigInt, BigInt)>{};
    for (final choice in choices) {
      final value = _exactValue(choice);
      if (value == null || !seen.add(value)) return null;
    }
    if (!seen.contains(_exactValue(answer))) return null;
  }
  return _MockNumericProblem(item, answer);
}

/// Formats answer data only, not the visible question.
String _stripMarkup(String raw) {
  final text = raw.trim().replaceAll('−', '-').replaceAll('⁄', '/');
  if (text.startsWith('-{') && text.endsWith('}')) {
    return '-' + text.substring(2, text.length - 1).trim();
  }
  if (text.startsWith('{') && text.endsWith('}')) {
    return text.substring(1, text.length - 1).trim();
  }
  return text;
}

String? _keypadAnswer(String raw) {
  final text = _stripMarkup(raw);
  if (_decimal.hasMatch(text) && text.length <= 9) return text;
  final frac = _fraction.firstMatch(text);
  if (frac == null ||
      frac[2]!.length > 3 ||
      frac[3]!.length > 3 ||
      int.parse(frac[3]!) == 0)
    return null;
  return frac[1]! + frac[2]! + '/' + frac[3]!;
}

(BigInt, BigInt)? _exactValue(String raw) {
  final text = _stripMarkup(raw);
  if (text.length > 30) return null;
  final frac = _fraction.firstMatch(text);
  if (frac != null) {
    final p = BigInt.parse(frac[1]! + frac[2]!);
    final q = BigInt.parse(frac[3]!);
    if (q == BigInt.zero) return null;
    final g = p.abs().gcd(q);
    return (p ~/ g, q ~/ g);
  }
  if (!_decimal.hasMatch(text)) return null;
  final dot = text.indexOf('.');
  if (dot == -1) return (BigInt.parse(text), BigInt.one);
  final p = BigInt.parse(text.replaceFirst('.', ''));
  final q = BigInt.from(10).pow(text.length - dot - 1);
  final g = p.abs().gcd(q);
  return (p ~/ g, q ~/ g);
}

class _MockNumericProblem extends ElemProblem {
  _MockNumericProblem(ElemProblem source, String answer)
    : super(
        prompt: source.prompt,
        answer: answer,
        explanation: source.explanation,
        signed: source.signed || answer.startsWith('-'),
        figure: source.figure,
        solutionFigure: source.solutionFigure,
        figurePlacement: source.figurePlacement,
      );

  @override
  bool isCorrect(String input) {
    // Preserve the existing grade-level fraction reduction policy.
    if (isFraction) return super.isCorrect(input);
    final text = input.trim().replaceAll('−', '-');
    if (text.length > inputLimit || !_decimal.hasMatch(text)) return false;
    return _exactValue(answer) == _exactValue(text);
  }
}
