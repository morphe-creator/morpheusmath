import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 신판 미분 문제 문자열 정리기.
///
/// 생성기마다 흩어진 표기 잔재(ASCII 하이픈, `+−`, `−−`, `1x`, `+0`,
/// `x−(3)`, `(x)`, 숫자 뒤 조사)를 한곳에서 정리하고, `해당 없음 n`
/// 채움 보기를 정수 변형 보기로 바꾼다. 정리 뒤 보기가 겹치거나 채움
/// 보기를 대체하지 못하면 `null`을 돌려 생성 단계에서 버리게 한다.
abstract final class DerivativeTextTidy {
  static final RegExp _optionLine = RegExp(r'^(\d+)\.\s(.*)$');
  static const String _filler = '해당 없음';

  /// 문제 하나를 정리한다. 품질 기준을 못 넘으면 `null`.
  static MathProblem? problem(MathProblem source) {
    final lines = source.question.split('\n');
    final stem = <String>[];
    final options = <String>[];
    for (final line in lines) {
      final match = _optionLine.firstMatch(line);
      if (match != null && (options.isNotEmpty || stem.isNotEmpty)) {
        options.add(text(match.group(2)!));
      } else if (options.isEmpty) {
        stem.add(text(line));
      } else {
        // 보기 뒤에 이어지는 줄은 마지막 보기에 붙인다.
        options[options.length - 1] = '${options.last}\n${text(line)}';
      }
    }
    List<String> finalOptions = options;
    if (options.any((option) => option.startsWith(_filler))) {
      final filled = fillOptions(options);
      if (filled == null) return null;
      finalOptions = filled;
    }
    if (finalOptions.toSet().length != finalOptions.length) return null;
    final question = [
      ...stem,
      for (var i = 0; i < finalOptions.length; i++)
        '${i + 1}. ${finalOptions[i]}',
    ].join('\n');
    if (hasLargeDenominator(question)) return null;
    return MathProblem(
      question: question,
      answer: source.answer,
      explanation: text(source.explanation),
      hint: source.hint == null ? null : text(source.hint!),
      intermediateSteps: source.intermediateSteps,
      symbols: source.symbols,
      horizontalLayout: source.horizontalLayout,
      answerPrefix: source.answerPrefix,
      functionExtras: source.functionExtras,
      geometryExtras: source.geometryExtras,
      animalCounter: source.animalCounter,
      fractionShading: source.fractionShading,
      isOxQuiz: source.isOxQuiz,
      blackboardPages: source.blackboardPages,
      multipleChoiceGridLayout: source.multipleChoiceGridLayout,
      practiceTypeId: source.practiceTypeId,
    );
  }

  static final RegExp _denominator = RegExp(r'/\(?(\d+)\)?');

  /// 학생 화면 분수의 분모 상한. 몫의 미분에서 나오는 제곱 분모(36까지)는 허용한다.
  static const int maxDenominator = 36;

  /// 발문과 정답 보기에 나오는 정수의 상한. 오답 보기는 검사하지 않는다.
  static const int maxNumber = 100;
  static final RegExp _integer = RegExp(r'\d+');

  /// 발문이나 정답에 [maxNumber]보다 큰 정수가 있으면 true.
  static bool hasLargeNumber(MathProblem problem) {
    final stem = <String>[];
    final options = <String>[];
    for (final line in problem.question.split('\n')) {
      final match = _optionLine.firstMatch(line);
      if (match != null) {
        options.add(match.group(2)!);
      } else if (options.isEmpty) {
        stem.add(line);
      }
    }
    final index = int.tryParse(problem.answer);
    final answer = index != null && index >= 1 && index <= options.length
        ? options[index - 1]
        : problem.answer;
    for (final match in _integer.allMatches('${stem.join('\n')}\n$answer')) {
      final digits = match.group(0)!;
      if (digits.length > 3 || int.parse(digits) > maxNumber) return true;
    }
    return false;
  }

  static bool hasLargeDenominator(String text) {
    for (final match in _denominator.allMatches(text)) {
      if (int.parse(match.group(1)!) > maxDenominator) return true;
    }
    return false;
  }

  // ── 표기 정리 ──
  static final RegExp _asciiMinus = RegExp(r'(?<![가-힣])-(?=[0-9a-zA-Z(√|])');
  static final RegExp _plusMinus = RegExp(r'\+−');
  static final RegExp _numberMinusMinus = RegExp(r'(?<=[0-9])−−(\d+(?:/\d+)?)');
  static final RegExp _minusMinus = RegExp(r'−−');
  static final RegExp _timesMinus = RegExp(r'([×·])−(\d+(?:/\d+)?)');
  static final RegExp _minusParenZero = RegExp(r'(?<=[a-z)²³⁴])−\(0\)(?![/\d])');
  static final RegExp _minusParen = RegExp(r'(?<=[a-z)²³⁴])−\((\d+)\)(?![/\d])');
  static final RegExp _minusParenNeg = RegExp(r'(?<=[a-z)²³⁴])−\(−(\d+)\)(?![/\d])');
  static final RegExp _plusParen = RegExp(r'(?<=[a-z)²³⁴])\+\((\d+)\)(?![/\d])');
  static final RegExp _parenVar = RegExp(r"(?<![A-Za-z′'_)\]])\(([a-z])\)(?![′'])");
  static final RegExp _parenVarPower = RegExp(
    r"(?<![A-Za-z′'_)\]])\(([a-z][²³⁴])\)(?![′'⁰¹²³⁴⁵⁶⁷⁸⁹])",
  );
  static final RegExp _unitCoefficient = RegExp(r'(?<![0-9.,/])1(?=[xth](?![a-z]))');
  static final RegExp _leadZeroPlus = RegExp(r'=0[xt]\+');
  static final RegExp _leadZeroMinus = RegExp(r'=0[xt]−');
  static final RegExp _zeroTerm = RegExp(r'[+−]0[xt](?![⁰¹²³⁴⁵0-9])');
  static final RegExp _zeroConstant = RegExp(r'(?<=[a-z²³⁴⁵])[+−]0(?![0-9./,])');
  static final RegExp _copula = RegExp(r'(\d)(?:이)?(라는|라고|라면)(?=[\s,.)?!]|$)');
  static final RegExp _numberParticle = RegExp(
    r'(\d+)(/\d+)?(으로|와|과|가|이|를|을|는|은|로)(?=[\s,.)?!]|$)',
  );
  static final RegExp _powerParticle = RegExp(
    r'([²³⁴])(으로|와|과|가|이|를|을|는|은|로)(?=[\s,.)?!]|$)',
  );

  /// 숫자 끝자리 받침: 0 없음, 1 받침, 2 ㄹ받침.
  static const Map<String, int> _batchim = {
    '0': 1, '1': 2, '2': 0, '3': 1, '4': 0,
    '5': 0, '6': 1, '7': 2, '8': 2, '9': 0,
  };

  static String _particleFor(int batchim, String particle) {
    switch (particle) {
      case '로':
      case '으로':
        return batchim == 1 ? '으로' : '로';
      case '와':
      case '과':
        return batchim == 0 ? '와' : '과';
      case '가':
      case '이':
        return batchim == 0 ? '가' : '이';
      case '를':
      case '을':
        return batchim == 0 ? '를' : '을';
      default:
        return batchim == 0 ? '는' : '은';
    }
  }

  static String text(String source) {
    var s = source;
    s = s.replaceAll(_asciiMinus, '−');
    s = s.replaceAll(_plusMinus, '−');
    s = s.replaceAllMapped(_numberMinusMinus, (m) => '−(−${m[1]})');
    s = s.replaceAll(_minusMinus, '+');
    s = s.replaceAllMapped(_timesMinus, (m) => '${m[1]}(−${m[2]})');
    s = s.replaceAll(_minusParenZero, '');
    s = s.replaceAllMapped(_minusParen, (m) => '−${m[1]}');
    s = s.replaceAllMapped(_minusParenNeg, (m) => '+${m[1]}');
    s = s.replaceAllMapped(_plusParen, (m) => '+${m[1]}');
    s = s.replaceAllMapped(_parenVar, (m) => m[1]!);
    s = s.replaceAllMapped(_parenVarPower, (m) => m[1]!);
    s = s.replaceAll(_unitCoefficient, '');
    s = s.replaceAll(_leadZeroPlus, '=');
    s = s.replaceAll(_leadZeroMinus, '=−');
    s = s.replaceAll(_zeroTerm, '');
    s = s.replaceAll(_zeroConstant, '');
    // 0항을 지운 뒤 새로 생긴 (x)·1x를 한 번 더 정리한다.
    s = s.replaceAllMapped(_parenVar, (m) => m[1]!);
    s = s.replaceAllMapped(_parenVarPower, (m) => m[1]!);
    s = s.replaceAll(_unitCoefficient, '');
    s = s.replaceAllMapped(_copula, (m) {
      final digit = m[1]!;
      return '$digit${_batchim[digit] == 0 ? '' : '이'}${m[2]}';
    });
    s = s.replaceAllMapped(_numberParticle, (m) {
      // 분수 a/b는 'b분의 a'로 읽으므로 분자 끝자리로 조사를 고른다.
      final digits = m[1]!;
      final batchim = _batchim[digits[digits.length - 1]]!;
      return '$digits${m[2] ?? ''}${_particleFor(batchim, m[3]!)}';
    });
    s = s.replaceAllMapped(
      _powerParticle,
      (m) => '${m[1]}${_particleFor(1, m[2]!)}',
    );
    return s;
  }

  // ── 채움 보기 대체 ──
  static final RegExp _digits = RegExp(r'\d+');
  static const List<int> _deltas = [1, -1, 2, -2, 3, -3, 4, -4, 5, -5];

  static bool _isDigit(String c) =>
      c.isNotEmpty && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  /// 보기 문자열의 마지막 독립 정수를 [delta]만큼 바꾼다. 분수 성분은 건드리지 않는다.
  static String? perturb(String source, int delta) {
    final matches = _digits.allMatches(source).toList().reversed;
    for (final m in matches) {
      final start = m.start;
      final end = m.end;
      final before = start > 0 ? source[start - 1] : '';
      final after = end < source.length ? source[end] : '';
      if ('/(.'.contains(before) && before.isNotEmpty) continue;
      if ('/.)'.contains(after) && after.isNotEmpty) continue;
      if (_isDigit(before) || _isDigit(after)) continue;
      final negative = before == '−' &&
          (start < 2 || ' =,:['.contains(source[start - 2]));
      final value = int.parse(m.group(0)!) * (negative ? -1 : 1) + delta;
      final text = value < 0 ? '−${-value}' : '$value';
      if (negative) {
        return '${source.substring(0, start - 1)}$text${source.substring(end)}';
      }
      final standalone = before.isEmpty || ' =,:['.contains(before);
      if (standalone) {
        return '${source.substring(0, start)}$text${source.substring(end)}';
      }
      if (value < 1) continue;
      return '${source.substring(0, start)}$value${source.substring(end)}';
    }
    return null;
  }

  /// `해당 없음 n` 보기를 정답·오답의 정수 변형으로 바꾼다. 못 채우면 `null`.
  static List<String>? fillOptions(List<String> options) {
    final real = [
      for (final option in options)
        if (!option.startsWith(_filler)) option,
    ];
    if (real.length == options.length) return options;
    final out = [...real];
    for (final delta in _deltas) {
      for (final base in real) {
        if (out.length >= options.length) return out;
        final candidate = perturb(base, delta);
        if (candidate != null && !out.contains(candidate)) out.add(candidate);
      }
    }
    return out.length >= options.length ? out : null;
  }
}
