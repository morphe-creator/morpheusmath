// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

void main() {
  final outDir = Directory('assets/questions/middle')
    ..createSync(recursive: true);
  final specs = [
    _spec('M-MONO-01', '문자의 곱셈', 6.0, _variableProducts()),
    _spec('M-MONO-02', '단항식의 계수·차수', 6.5, _coefficientDegree()),
    _spec('M-MONO-03', '단항식 곱셈', 7.0, _monomialMultiply()),
    _spec('M-MONO-04', '단항식 나눗셈', 7.5, _monomialDivide()),
    _spec('M-MONO-05', '단항식 거듭제곱', 8.0, _monomialPower()),
    _spec('M-MONO-06', '곱셈·나눗셈 혼합', 8.5, _monomialMixed()),
    _spec('M-MONO-07', '식의 값', 7.5, _monomialEvaluate()),
    _spec('M-MONO-08', '단항식 활용', 8.5, _monomialApplications()),
    _spec('M-POLY-01', '동류항 찾기', 6.0, _likeTermIdentify()),
    _spec('M-POLY-02', '동류항 정리', 6.5, _combineLikeTerms()),
    _spec('M-POLY-03', '다항식 덧셈', 7.0, _polynomialAdd()),
    _spec('M-POLY-04', '다항식 뺄셈', 7.5, _polynomialSubtract()),
    _spec('M-POLY-05', '괄호 풀기', 7.5, _expandParentheses()),
    _spec('M-POLY-06', '분배법칙', 8.0, _distributiveProperty()),
    _spec('M-POLY-07', '일차식의 곱셈', 8.5, _linearProducts()),
    _spec('M-POLY-08', '다항식 식의 값', 8.0, _polynomialEvaluate()),
  ];

  const encoder = JsonEncoder.withIndent('  ');
  for (final spec in specs) {
    final payload = {
      'id': spec.id,
      'grade': 'middle',
      'title': spec.title,
      'sGradeSeconds': spec.sTime,
      'gradeStepSeconds': 0.7,
      'defaultCount': 20,
      'answerPrefix': '',
      'symbols': const ['x'],
      'problems': spec.problems,
    };
    File(
      '${outDir.path}/${spec.id}.json',
    ).writeAsStringSync(encoder.convert(payload));
    print('generated ${spec.id} (${spec.problems.length})');
  }
}

_Spec _spec(
  String id,
  String title,
  double sTime,
  List<Map<String, String>> problems,
) => _Spec(id, title, sTime, problems);

class _Spec {
  const _Spec(this.id, this.title, this.sTime, this.problems);

  final String id;
  final String title;
  final double sTime;
  final List<Map<String, String>> problems;
}

Map<String, String> _p(String question, String answer, String explanation) => {
  'question': _normalizeOneCoefficient(question),
  'answer': answer,
  'explanation': _normalizeOneCoefficient(explanation),
};

String _normalizeOneCoefficient(String text) {
  return text
      .replaceAllMapped(
        RegExp(r'(^|[^0-9A-Za-z])-1(?=x)'),
        (match) => '${match.group(1)}-',
      )
      .replaceAllMapped(
        RegExp(r'(^|[^0-9A-Za-z])1(?=x)'),
        (match) => '${match.group(1)}',
      );
}

Map<String, String> _mc(
  String question,
  int answerIndex,
  List<String> options,
  String explanation,
) {
  final stem = StringBuffer(question)..writeln();
  for (var i = 0; i < options.length; i++) {
    stem.writeln('${i + 1}. ${options[i]}');
  }
  return _p(
    stem.toString().trimRight(),
    '$answerIndex',
    '정답: ${options[answerIndex - 1]}\n$explanation',
  );
}

String _sign(int n) => n >= 0 ? '+ $n' : '- ${n.abs()}';
String _signedTerm(int coefficient, String variable) => coefficient >= 0
    ? '+ ${_term(coefficient, variable)}'
    : '- ${_term(-coefficient, variable)}';
String _term(int coefficient, String variable) {
  if (coefficient == 0) return '0';
  if (variable.isEmpty) return '$coefficient';
  if (coefficient == -1) return '-$variable';
  if (coefficient == 1) return variable;
  return '$coefficient$variable';
}

String _sup(int n) {
  const digits = {
    '0': '⁰',
    '1': '¹',
    '2': '²',
    '3': '³',
    '4': '⁴',
    '5': '⁵',
    '6': '⁶',
    '7': '⁷',
    '8': '⁸',
    '9': '⁹',
  };
  return '$n'.split('').map((d) => digits[d] ?? d).join();
}

String _power(String variable, int exponent) {
  return exponent == 1 ? variable : '$variable${_sup(exponent)}';
}

String _linearExpr(int coefficient, int constant) {
  final parts = <String>[];
  if (coefficient != 0) {
    parts.add(_term(coefficient, 'x'));
  }
  if (constant > 0) {
    parts.add(parts.isEmpty ? '$constant' : '+ $constant');
  } else if (constant < 0) {
    parts.add(parts.isEmpty ? '-${constant.abs()}' : '- ${constant.abs()}');
  }
  return parts.isEmpty ? '0' : parts.join(' ');
}

List<Map<String, String>> _variableProducts() => [
  for (var i = 0; i < 50; i++)
    () {
      final x = i % 5 + 1;
      final y = i % 4 + 2;
      return _mc('${x}a × ${y}b를 간단히 하면?', 1, [
        '${x * y}ab',
        '${x + y}ab',
        '${x * y}a+b',
        '${x}a${y}b',
      ], '계수는 곱하고 문자는 붙여 쓰므로 ${x * y}ab입니다.');
    }(),
];

List<Map<String, String>> _coefficientDegree() => [
  for (var i = 0; i < 50; i++)
    () {
      final c = i % 9 - 4;
      final coefficient = c == 0 ? 5 : c;
      final xExp = i % 4 + 1;
      final yExp = i % 3;
      final degree = xExp + yExp;
      final yPart = yExp == 0 ? '' : _power('y', yExp);
      return _mc(
        '단항식 $coefficient${_power('x', xExp)}$yPart의 계수와 차수는?',
        2,
        [
          '계수 $degree, 차수 $coefficient',
          '계수 $coefficient, 차수 $degree',
          '계수 ${coefficient.abs()}, 차수 $xExp',
          '계수 $coefficient, 차수 $xExp',
        ],
        '계수는 숫자 부분 $coefficient, 차수는 문자 지수의 합 $degree입니다.',
      );
    }(),
];

List<Map<String, String>> _monomialMultiply() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 2;
      final b = i % 4 + 1;
      final m = i % 3 + 1;
      final n = i % 4 + 1;
      return _mc(
        '($a${_power('x', m)}) × ($b${_power('x', n)})를 계산하면?',
        1,
        [
          '${a * b}${_power('x', m + n)}',
          '${a + b}${_power('x', m + n)}',
          '${a * b}${_power('x', m * n)}',
          '${a * b}${_power('x', m - n)}',
        ],
        '계수는 곱하고 같은 문자의 지수는 더합니다.',
      );
    }(),
];

List<Map<String, String>> _monomialDivide() => [
  for (var i = 0; i < 50; i++)
    () {
      final b = i % 4 + 2;
      final q = i % 5 + 2;
      final m = i % 4 + 3;
      final n = i % 3 + 1;
      final dividend = b * q;
      return _mc(
        '($dividend${_power('x', m)}) ÷ ($b${_power('x', n)})를 계산하면?',
        2,
        [
          '${dividend + b}${_power('x', m - n)}',
          '$q${_power('x', m - n)}',
          '$q${_power('x', m + n)}',
          '${dividend ~/ b}${_power('x', m)}',
        ],
        '계수는 나누고 같은 문자의 지수는 뺍니다.',
      );
    }(),
];

List<Map<String, String>> _monomialPower() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 2;
      final m = i % 3 + 1;
      final p = i % 3 + 2;
      var coefficient = 1;
      for (var j = 0; j < p; j++) {
        coefficient *= a;
      }
      return _mc('($a${_power('x', m)})${_sup(p)}를 계산하면?', 1, [
        '$coefficient${_power('x', m * p)}',
        '${a * p}${_power('x', m * p)}',
        '$coefficient${_power('x', m + p)}',
        '$a${_power('x', m * p)}',
      ], '(ab)ⁿ=aⁿbⁿ이고, (xᵐ)ⁿ=xᵐⁿ입니다.');
    }(),
];

List<Map<String, String>> _monomialMixed() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 4 + 2;
      final b = i % 5 + 2;
      final d = i % 3 + 2;
      final coef = a * b;
      final xExp = i % 4 + 3;
      final divisorExp = i % 2 + 1;
      return _mc(
        '(${coef * d}${_power('x', xExp)}) ÷ ($d${_power('x', divisorExp)}) × ${a}x를 계산하면?',
        3,
        [
          '$coef${_power('x', xExp - divisorExp)}',
          '${coef * a}${_power('x', xExp + divisorExp)}',
          '${coef * a}${_power('x', xExp - divisorExp + 1)}',
          '${coef * d}${_power('x', xExp - divisorExp + 1)}',
        ],
        '나눗셈 후 다시 곱합니다. 계수는 ${coef * d}÷$d×$a=${coef * a}, 지수는 $xExp-$divisorExp+1입니다.',
      );
    }(),
];

List<Map<String, String>> _monomialEvaluate() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 1;
      final x = i % 5 - 2;
      final y = i % 4 + 1;
      final value = a * x * x * y;
      return _mc('x=$x, y=$y일 때 ${a}x²y의 값은?', 1, [
        '$value',
        '${a * x * y}',
        '${a * (x + x) * y}',
        '${value.abs()}',
      ], '$a×$x²×$y=$value입니다.');
    }(),
];

List<Map<String, String>> _monomialApplications() => [
  for (var i = 0; i < 50; i++)
    () {
      final widthCoef = i % 5 + 2;
      final heightCoef = i % 4 + 1;
      final areaCoef = widthCoef * heightCoef;
      return _mc(
        '가로가 ${widthCoef}x, 세로가 ${heightCoef}y인 직사각형의 넓이는?',
        2,
        [
          '${widthCoef + heightCoef}xy',
          '${areaCoef}xy',
          '${areaCoef}x+y',
          '${widthCoef}x²${heightCoef}y',
        ],
        '직사각형의 넓이는 가로×세로이므로 ${widthCoef}x×${heightCoef}y=${areaCoef}xy입니다.',
      );
    }(),
];

List<Map<String, String>> _likeTermIdentify() => [
  for (var i = 0; i < 50; i++)
    () {
      final exp = i % 3 + 1;
      return _mc('${i + 2}${_power('x', exp)}와 동류항인 것은?', 1, [
        '${i + 5}${_power('x', exp)}',
        '${i + 5}${_power('x', exp + 1)}',
        '${i + 5}${_power('y', exp)}',
        '${i + 5}xy',
      ], '동류항은 문자와 지수가 모두 같은 항입니다.');
    }(),
];

List<Map<String, String>> _combineLikeTerms() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 7 + 2;
      final b = const [-3, -2, -1, 1, 2, 3][i % 6];
      final c = i % 6 + 1;
      final xCoef = a + c;
      return _mc(
        '${_linearExpr(a, b)} + ${_term(c, 'x')}를 정리하면?',
        1,
        [
          _linearExpr(xCoef, b),
          _term(a + b + c, 'x'),
          _linearExpr(a - c, b),
          _linearExpr(xCoef, -b),
        ],
        'x항끼리 더하고 상수항 $b는 그대로 둡니다.',
      );
    }(),
];

List<Map<String, String>> _polynomialAdd() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 1;
      final constantPairs = const [
        (-3, -2),
        (-2, -1),
        (-1, 2),
        (1, 3),
        (2, -1),
        (3, 1),
      ];
      final (b, d) = constantPairs[i % constantPairs.length];
      final c = i % 4 + 2;
      final correct = _linearExpr(a + c, b + d);
      final distractors = _distinctPolynomialAddOptions(correct, [
        _linearExpr(a - c, b - d),
        _linearExpr(a + b, c + d),
        _linearExpr(a * c, b + d),
        _linearExpr(a + c + 1, b + d),
        _linearExpr(a + c, b + d + (b + d > 0 ? 1 : -1)),
      ]);
      return _mc(
        '(${_linearExpr(a, b)}) + (${_linearExpr(c, d)})를 정리하면?',
        2,
        [distractors[0], correct, distractors[1], distractors[2]],
        '동류항끼리 더하면 x의 계수는 ${a + c}, 상수항은 ${b + d}입니다.',
      );
    }(),
];

List<String> _distinctPolynomialAddOptions(
  String correct,
  List<String> candidates,
) {
  final out = <String>[];
  final seen = {correct};
  for (final candidate in candidates) {
    if (candidate == '0') continue;
    if (seen.add(candidate)) out.add(candidate);
    if (out.length == 3) break;
  }
  return out;
}

List<Map<String, String>> _polynomialSubtract() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 3;
      final b = i % 7 - 3;
      final c = i % 4 + 1;
      final d = i % 6 - 2;
      return _mc(
        '(${_linearExpr(a, b)}) - (${_linearExpr(c, d)})를 정리하면?',
        3,
        [
          _linearExpr(a + c, b + d),
          _linearExpr(a - c, b + d),
          _linearExpr(a - c, b - d),
          _linearExpr(a * c, b - d),
        ],
        '빼는 괄호의 부호를 바꾸어 ${_linearExpr(a, b)} ${_signedTerm(-c, 'x')} ${_sign(-d)}로 계산합니다.',
      );
    }(),
];

List<Map<String, String>> _expandParentheses() => [
  for (var i = 0; i < 50; i++)
    () {
      final k = i % 5 + 2;
      final a = i % 4 + 1;
      final b = i % 7 - 3;
      return _mc('$k(${a}x ${_sign(b)})를 전개하면?', 1, [
        '${k * a}x ${_sign(k * b)}',
        '${k + a}x ${_sign(k + b)}',
        '${k * a}x ${_sign(b)}',
        '${a}x ${_sign(k * b)}',
      ], '괄호 안의 각 항에 $k를 곱합니다.');
    }(),
];

List<Map<String, String>> _distributiveProperty() => [
  for (var i = 0; i < 50; i++)
    () {
      final k = i % 5 + 2;
      final a = i % 4 + 1;
      final b = i % 6 + 1;
      return _mc('${k}x(${a}x ${_sign(b)})를 전개하면?', 2, [
        '${k + a}x² ${_sign(k + b)}x',
        '${k * a}x² ${_sign(k * b)}x',
        '${k * a}x ${_sign(k * b)}',
        '${k * b}x² ${_sign(k * a)}x',
      ], '${k}x를 각 항에 곱합니다.');
    }(),
];

List<Map<String, String>> _linearProducts() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 1;
      final b = i % 6 - 2;
      final c = i % 4 + 2;
      final d = i % 5 - 1;
      final x2 = a * c;
      final x = a * d + b * c;
      final constant = b * d;
      return _mc(
        '(${a}x ${_sign(b)})(${c}x ${_sign(d)})를 전개하면?',
        1,
        [
          '${x2}x² ${_sign(x)}x ${_sign(constant)}',
          '${a + c}x² ${_sign(b + d)}x ${_sign(constant)}',
          '${x2}x² ${_sign(a * d)}x ${_sign(constant)}',
          '${x2}x ${_sign(x)}',
        ],
        '각 항을 모두 곱해 x²항, x항, 상수항을 모읍니다.',
      );
    }(),
];

List<Map<String, String>> _polynomialEvaluate() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 4 + 1;
      final b = i % 7 - 3;
      final c = i % 6 - 2;
      final x = i % 5 - 2;
      final value = a * x * x + b * x + c;
      return _mc(
        'x=$x일 때 ${a}x² ${_sign(b)}x ${_sign(c)}의 값은?',
        1,
        ['$value', '${a * x + b + c}', '${value.abs()}', '${a + b + c}'],
        'x에 $x를 대입하면 $a×$x² ${_sign(b)}×$x ${_sign(c)} = $value입니다.',
      );
    }(),
];
