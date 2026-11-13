import 'dart:math';

import 'package:morpheusmath/features/math_training/data/elementary_problem_guidelines.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

/// 초등 연산에서 답이 대분수(예: `2 1/3`)인 문항을 5지선다로 바꾼다.
///
/// 키패드에는 띄어쓰기 칸이 없어 대분수를 칠 수 없으므로, 대분수 답 문항은
/// 기존 객관식 형식(`(답: 번호만 1~5)` + `1. 보기` 줄)으로 바꾼다.
/// 보기 글자는 [MathExpressionDisplay]가 분수 꼴로 조판한다.
///
/// - 보기 5개: 정답 1 + 자주 하는 실수 4
/// - 값이 같은 보기는 두지 않는다. 단, 문제가 「대분수로」 답하라고 할 때만
///   같은 값의 가분수 1개를 꼴 실수 보기로 둘 수 있다.
class MixedNumberChoice {
  MixedNumberChoice._();

  static const optionCount = 5;

  static final _mixedLiteral = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)$');

  /// 답이 대분수 글자(`w n/d`)인지.
  static bool isMixedAnswer(String answer) =>
      _mixedLiteral.hasMatch(answer.trim());

  /// 문제가 답을 「대분수로」 쓰라고 하는지. 주어진 수를 「대분수 2 1/6」처럼
  /// 소개만 하는 문장은 해당하지 않는다.
  static bool asksMixedForm(String question) =>
      question.contains('대분수로') || question.contains('(대분수)');

  /// [p]의 답이 대분수면 5지선다로 바꾼 문항, 아니면 [p] 그대로.
  static MathProblem convert(MathProblem p, Random random) {
    final m = _mixedLiteral.firstMatch(p.answer.trim());
    if (m == null) return p;
    final w = int.parse(m.group(1)!);
    final n = int.parse(m.group(2)!);
    final d = int.parse(m.group(3)!);
    if (d < 2 || n < 1 || n >= d) return p;
    final correct = p.answer.trim().replaceAll(RegExp(r'\s+'), ' ');
    final wrong = distractors(
      whole: w,
      numerator: n,
      denominator: d,
      question: p.question,
      random: random,
    );
    if (wrong.length < optionCount - 1) return p;
    final options = [correct, ...wrong.take(optionCount - 1)]..shuffle(random);
    final answerIndex = options.indexOf(correct) + 1;
    final buffer = StringBuffer(p.question.trimRight())
      ..writeln()
      ..writeln('(답: 번호만 1~$optionCount)');
    for (var i = 0; i < options.length; i++) {
      buffer.writeln('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buffer.toString().trimRight(),
      answer: '$answerIndex',
      explanation: p.explanation,
      hint: p.hint,
      symbols: p.symbols,
      answerPrefix: p.answerPrefix,
      geometryExtras: p.geometryExtras,
      animalCounter: p.animalCounter,
      fractionShading: p.fractionShading,
      blackboardPages: p.blackboardPages,
      multipleChoiceGridLayout: true,
      practiceTypeId: p.practiceTypeId,
    );
  }

  /// 정답 `w n/d`(기약)에 대한 오답 4개 이상. 값이 서로 다르고 정답과도 다르다
  /// (꼴 요구 문항의 같은 값 가분수 1개는 예외).
  static List<String> distractors({
    required int whole,
    required int numerator,
    required int denominator,
    required String question,
    required Random random,
  }) {
    final correctValue = (whole * denominator + numerator, denominator);
    final seenValues = <(int, int)>{_reduce(correctValue)};
    final seenText = <String>{_format(correctValue)};
    final out = <String>[];

    void addValue((int, int) v) {
      if (out.length >= optionCount - 1) return;
      if (v.$1 <= 0 || v.$2 <= 0) return;
      final r = _reduce(v);
      if (seenValues.contains(r)) return;
      // 초등 분모 범위(20 이하)를 넘는 보기는 쓰지 않는다.
      if (r.$2 > maxElementaryDenominator) return;
      // 기약이 아닌 분수 부분은 꼴 실수이므로 쓰지 않는다(값만 다른 보기).
      if (gcd(v.$1 % v.$2, v.$2) != 1 && v.$1 % v.$2 != 0) return;
      final text = _format(v);
      if (!seenText.add(text)) return;
      seenValues.add(r);
      out.add(text);
    }

    // 1) 문제 식에서 읽어 낸 실수(분모끼리 더함, 자연수만 곱함 등)
    for (final v in _contextMistakes(question)) {
      if (out.length >= 2) break;
      addValue(v);
    }

    // 2) 「대분수로」 문항: 가분수를 그대로 둔 꼴 실수
    if (asksMixedForm(question)) {
      final improper = '${correctValue.$1}/$denominator';
      if (seenText.add(improper)) out.add(improper);
    }

    // 3) 자연수 부분·분자 1~2 차이
    final generic = <(int, int)>[
      ((whole + 1) * denominator + numerator, denominator),
      ((whole - 1) * denominator + numerator, denominator),
      (whole * denominator + numerator + 1, denominator),
      (whole * denominator + numerator - 1, denominator),
    ]..shuffle(random);
    final extra = <(int, int)>[
      ((whole + 2) * denominator + numerator, denominator),
      (whole * denominator + numerator + 2, denominator),
      (whole * denominator + numerator - 2, denominator),
      ((whole - 2) * denominator + numerator, denominator),
      ((whole + 1) * denominator + numerator + 1, denominator),
      ((whole + 1) * denominator + numerator - 1, denominator),
      ((whole + 3) * denominator + numerator, denominator),
      ((whole - 1) * denominator + numerator + 1, denominator),
      ((whole + 2) * denominator + numerator + 1, denominator),
      ((whole + 4) * denominator + numerator, denominator),
    ];
    for (final v in [...generic, ...extra]) {
      // 자연수 부분이 바뀌는 후보는 분자 칸을 넘지 않게 같은 분모로만 만든다.
      addValue(v);
    }
    return out;
  }

  static const _operand = r'(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)';
  static final _fracOpFrac = RegExp('$_operand\\s*([+−\\-])\\s*$_operand');
  static final _fracTimesNat = RegExp('$_operand\\s*×\\s*(\\d+)(?!\\s*/)');
  static final _natTimesFrac = RegExp('(\\d+)\\s*×\\s*$_operand');

  static List<(int, int)> _contextMistakes(String question) {
    final out = <(int, int)>[];
    final q = question.split('\n').first;
    final fo = _fracOpFrac.firstMatch(q);
    if (fo != null) {
      final w1 = int.tryParse(fo.group(1) ?? '') ?? 0;
      final n1 = int.parse(fo.group(2)!);
      final d1 = int.parse(fo.group(3)!);
      final op = fo.group(4)!;
      final w2 = int.tryParse(fo.group(5) ?? '') ?? 0;
      final n2 = int.parse(fo.group(6)!);
      final d2 = int.parse(fo.group(7)!);
      if (op == '+') {
        // 분모끼리도 더함: 자연수끼리 + (n1+n2)/(d1+d2)
        final den = d1 + d2;
        out.add(((w1 + w2) * den + n1 + n2, den));
        // 받아올림을 잊음: 분수 부분 합이 1을 넘어도 자연수에 더하지 않음
        if (d1 == d2 && n1 + n2 > d1) {
          out.add(((w1 + w2) * d1 + (n1 + n2 - d1), d1));
        }
      } else if (d1 == d2 && w1 >= w2) {
        // 받아내림 대신 큰 분자에서 작은 분자를 뺌
        final diff = (n1 - n2).abs();
        if (diff > 0) out.add(((w1 - w2) * d1 + diff, d1));
        // 받아내림 후 자연수를 줄이지 않음
        if (n1 < n2) out.add(((w1 - w2) * d1 + n1 + d1 - n2, d1));
      }
      return out;
    }
    final ft = _fracTimesNat.firstMatch(q);
    final nf = ft == null ? _natTimesFrac.firstMatch(q) : null;
    if (ft != null || nf != null) {
      final int w;
      final int n;
      final int d;
      final int k;
      if (ft != null) {
        w = int.tryParse(ft.group(1) ?? '') ?? 0;
        n = int.parse(ft.group(2)!);
        d = int.parse(ft.group(3)!);
        k = int.parse(ft.group(4)!);
      } else {
        k = int.parse(nf!.group(1)!);
        w = int.tryParse(nf.group(2) ?? '') ?? 0;
        n = int.parse(nf.group(3)!);
        d = int.parse(nf.group(4)!);
      }
      if (w > 0) {
        // 대분수의 자연수 부분만 곱함
        out.add((w * k * d + n, d));
        // 분수 부분만 곱하고 자연수는 그대로 둠
        out.add((w * d + n * k, d));
      } else {
        // 가분수를 대분수로 바꿀 때 몫을 하나 적게 셈
        final total = n * k;
        if (total > 2 * d) out.add((total - d, d));
      }
    }
    return out;
  }

  static (int, int) _reduce((int, int) v) {
    final g = gcd(v.$1.abs(), v.$2.abs());
    return g == 0 ? v : (v.$1 ~/ g, v.$2 ~/ g);
  }

  /// 분수 값을 보기 글자로: 대분수 `w n/d`, 진분수 `n/d`, 자연수 `w`.
  /// 분수 부분은 약분해 둔다.
  static String _format((int, int) v) {
    final r = _reduce(v);
    final num = r.$1;
    final den = r.$2;
    if (den == 1) return '$num';
    if (num < den) return '$num/$den';
    return '${num ~/ den} ${num % den}/$den';
  }
}
