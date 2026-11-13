// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

void main() {
  final outDir = Directory('assets/questions/high')
    ..createSync(recursive: true);
  final specs = [
    _spec(1, '다항식의 용어', 7.0, _terms()),
    _spec(2, '차수와 계수', 7.0, _degreeCoefficient()),
    _spec(3, '동류항 정리', 7.5, _likeTerms()),
    _spec(4, '다항식 덧셈·뺄셈', 8.0, _addSubtract()),
    _spec(5, '다항식 곱셈', 8.5, _multiply()),
    _spec(6, '곱셈공식 기본', 8.5, _basicIdentities()),
    _spec(7, '곱셈공식 활용', 9.0, _identityApplications()),
    _spec(8, '다항식 나눗셈', 9.0, _division()),
    _spec(9, '항등식의 계수 비교', 9.5, _identityCoefficients()),
    _spec(10, '나머지정리', 9.5, _remainderTheorem()),
    _spec(11, '인수정리', 10.0, _factorTheorem()),
    _spec(12, '인수분해 종합', 10.5, _factorization()),
  ];
  const encoder = JsonEncoder.withIndent('  ');
  for (final spec in specs) {
    final id = 'H-POLY-${spec.number.toString().padLeft(2, '0')}';
    final payload = {
      'id': id,
      'grade': 'high',
      'title': spec.title,
      'sGradeSeconds': spec.sTime,
      'gradeStepSeconds': 0.7,
      'defaultCount': 20,
      'answerPrefix': '',
      'symbols': const ['x'],
      'problems': spec.problems,
    };
    File('${outDir.path}/$id.json').writeAsStringSync(encoder.convert(payload));
    print('generated $id (${spec.problems.length})');
  }
}

_LevelSpec _spec(
  int number,
  String title,
  double sTime,
  List<Map<String, String>> problems,
) => _LevelSpec(number, title, sTime, problems);

class _LevelSpec {
  const _LevelSpec(this.number, this.title, this.sTime, this.problems);

  final int number;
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

String _signedTerm(int coefficient, String variable) {
  if (coefficient == 0) return '';
  if (coefficient > 0) return '+ ${_term(coefficient, variable)}';
  return '- ${_term(-coefficient, variable)}';
}

String _term(int coefficient, String variable) {
  if (coefficient == 0) return '';
  if (variable.isEmpty) return '$coefficient';
  if (coefficient == 1) return variable;
  if (coefficient == -1) return '-$variable';
  return '$coefficient$variable';
}

String _poly2(int a, int b, int c) {
  final first = _term(a, 'x²');
  final second = b == 0 ? '' : ' ${_signedTerm(b, 'x')}';
  final third = c == 0 ? '' : ' ${_signedTerm(c, '')}';
  final expression = '$first$second$third'.trim();
  return expression.startsWith('+ ') ? expression.substring(2) : expression;
}

String _linearExpr(int coefficient, int constant) {
  final first = _term(coefficient, 'x');
  final second = constant == 0 ? '' : ' ${_signedTerm(constant, '')}';
  final expression = '$first$second'.trim();
  if (expression.isEmpty) return '0';
  return expression.startsWith('+ ') ? expression.substring(2) : expression;
}

List<Map<String, String>> _terms() {
  const samples = [
    ('3x²-2x+5', '3개', '3x², -2x, 5'),
    ('-x³+4x-7', '3개', '-x³, 4x, -7'),
    ('2x⁴+x²-6x+1', '4개', '2x⁴, x², -6x, 1'),
    ('5x³-9', '2개', '5x³, -9'),
    ('x²+8x', '2개', 'x², 8x'),
  ];
  return [
    for (var i = 0; i < 20; i++)
      () {
        final s = samples[i % samples.length];
        final extra = i ~/ samples.length;
        final expression = extra == 0 ? s.$1 : '${s.$1} ${_sign(extra)}y';
        final count = extra == 0 ? s.$2 : '${int.parse(s.$2[0]) + 1}개';
        return _mc(
          '다항식 $expression의 항의 개수는?',
          2,
          [
            '${int.parse(count[0]) - 1}개',
            count,
            '${int.parse(count[0]) + 1}개',
            '차수와 같다',
          ],
          '항은 덧셈·뺄셈으로 나누어진 각각의 덩어리입니다. ${s.$3}${extra == 0 ? '' : ', ${extra}y'}',
        );
      }(),
  ];
}

List<Map<String, String>> _degreeCoefficient() => [
  for (var i = 0; i < 20; i++)
    () {
      final degree = i % 4 + 2;
      final lead = i % 5 + 2;
      final linear = i % 7 - 3;
      final constant = i % 6 + 1;
      final expression =
          '${lead}x${_sup(degree)} ${_sign(linear)}x ${_sign(constant)}';
      final lowerDegree = degree - 1;
      return _mc(
        '다항식 $expression의 차수와 최고차항의 계수는?',
        1,
        [
          '$degree차, 계수 $lead',
          '$lowerDegree차, 계수 $lead',
          '$degree차, 계수 $linear',
          '$lead차, 계수 $degree',
        ],
        '가장 높은 지수는 $degree이고 그 항의 계수는 $lead입니다.',
      );
    }(),
];

List<Map<String, String>> _likeTerms() => [
  for (var i = 0; i < 20; i++)
    () {
      final a = i % 7 + 1;
      final b = const [-4, -3, -2, -1, 1, 2, 3, 4][i % 8];
      final c = i % 6 + 2;
      var d = i % 5 + 1;
      while (b == d || b == -d || c == d) {
        d = d % 5 + 1;
      }
      final xCoef = a + c;
      final constant = b - d;
      return _mc(
        '${_linearExpr(a, b)} + ${_term(c, 'x')} - $d를 정리하면?',
        1,
        [
          _linearExpr(xCoef, constant),
          _linearExpr(a + b, c - d),
          _linearExpr(xCoef, b + d),
          _linearExpr(a - c, constant),
        ],
        'x항끼리, 상수항끼리 모으면 ${_term(a, 'x')}+${_term(c, 'x')}=${_term(xCoef, 'x')}, $b-$d=$constant입니다.',
      );
    }(),
];

List<Map<String, String>> _addSubtract() => [
  for (var i = 0; i < 20; i++)
    () {
      final a = i % 5 + 1;
      final b = i % 7 - 3;
      final c = i % 4 + 2;
      final d = i % 6 - 2;
      final x2 = a + c;
      final x = b - d;
      return _mc(
        '(${_poly2(a, b, 0)}) + (${_poly2(c, -d, 0)})를 정리하면?',
        2,
        [
          _poly2(a - c, b + d, 0),
          _poly2(x2, x, 0),
          _poly2(x2, b + d, 0),
          _poly2(a * c, x, 0),
        ],
        '동류항끼리 더하면 x²의 계수는 $a+$c=$x2, x의 계수는 $b-$d=$x입니다.',
      );
    }(),
];

List<Map<String, String>> _multiply() => [
  for (var i = 0; i < 20; i++)
    () {
      final a = i % 5 + 1;
      final b = i % 7 - 3;
      final c = i % 4 + 2;
      final x2 = a * c;
      final x = b * c;
      return _mc(
        '${c}x(${a}x ${_sign(b)})를 전개하면?',
        1,
        [
          '${x2}x² ${_sign(x)}x',
          '${a + c}x² ${_sign(b + c)}x',
          '${x2}x ${_sign(x)}',
          '${a * b}x² ${_sign(c)}x',
        ],
        '분배법칙으로 ${c}x×${a}x=${x2}x², ${c}x×$b=${x}x입니다.',
      );
    }(),
];

List<Map<String, String>> _basicIdentities() => [
  for (var i = 0; i < 20; i++)
    () {
      final a = i - 10;
      final middle = 2 * a;
      final constant = a * a;
      return _mc('(x ${_sign(a)})²을 전개하면?', 2, [
        'x² ${_sign(a)}x + $constant',
        'x² ${_sign(middle)}x + $constant',
        'x² + $constant',
        'x² ${_sign(middle)}x ${_sign(a)}',
      ], '(x+a)²=x²+2ax+a²입니다.');
    }(),
];

List<Map<String, String>> _identityApplications() => [
  for (var i = 0; i < 20; i++)
    () {
      final a = i % 9 + 2;
      final b = i % 6 + 1;
      final answer = a * a - b * b;
      return _mc('$a²-$b²의 값은?', 1, [
        '$answer',
        '${(a - b) * (a - b)}',
        '${a * a + b * b}',
        '${a * b}',
      ], 'a²-b²=(a-b)(a+b)이므로 ($a-$b)($a+$b)=$answer입니다.');
    }(),
];

List<Map<String, String>> _division() => [
  for (var i = 0; i < 20; i++)
    () {
      final q1 = i % 5 + 1;
      final q0 = i % 7 - 3;
      final root = i % 6 - 2;
      final remainder = i % 5 - 1;
      final b = q0 - q1 * root;
      final c = remainder - q0 * root;
      return _mc(
        '(${_poly2(q1, b, c)})을 x ${_sign(-root)}로 나눌 때 몫과 나머지는?',
        2,
        [
          '몫 ${q1}x ${_sign(q0)}, 나머지 ${-remainder}',
          '몫 ${q1}x ${_sign(q0)}, 나머지 $remainder',
          '몫 ${q1}x ${_sign(b)}, 나머지 $c',
          '몫 x ${_sign(q0)}, 나머지 $remainder',
        ],
        '나누는 식이 x-$root이고, 피제수=(x-$root)(${q1}x ${_sign(q0)})+$remainder입니다.',
      );
    }(),
];

List<Map<String, String>> _identityCoefficients() => [
  for (var i = 0; i < 20; i++)
    () {
      final a = i % 5 + 1;
      final b = i % 7 - 3;
      final c = i % 6 + 2;
      final targetX = a + b;
      final targetConst = c;
      return _mc(
        '${a}x² + px + q ≡ ${a}x² ${_sign(targetX)}x ${_sign(targetConst)}일 때 p+q는?',
        1,
        [
          '${targetX + targetConst}',
          '$targetX',
          '$targetConst',
          '${targetX - targetConst}',
        ],
        '계수 비교로 p=$targetX, q=$targetConst이므로 p+q=${targetX + targetConst}입니다.',
      );
    }(),
];

List<Map<String, String>> _remainderTheorem() => [
  for (var i = 0; i < 20; i++)
    () {
      final root = i % 7 - 3;
      final a = i % 4 + 1;
      final b = i % 5 - 2;
      final c = i % 6 + 1;
      final value = a * root * root + b * root + c;
      return _mc(
        'f(x)=${_poly2(a, b, c)}를 x ${_sign(-root)}로 나눌 때 나머지는?',
        3,
        ['${value + 1}', '${-value}', '$value', '$root'],
        '나머지정리에 따라 나머지는 f($root)=$value입니다.',
      );
    }(),
];

List<Map<String, String>> _factorTheorem() => [
  for (var i = 0; i < 20; i++)
    () {
      final root = i % 7 - 3;
      final a = i % 4 + 1;
      final b = i % 5 - 2;
      final c = -(a * root * root + b * root);
      return _mc(
        'f(x)=${_poly2(a, b, c)}일 때 x ${_sign(-root)}가 f(x)의 인수인지 판단하면?',
        1,
        ['인수이다', '인수가 아니다', 'x=$root만 인수이다', '판단할 수 없다'],
        'f($root)=0이므로 인수정리에 의해 x-$root는 인수입니다.',
      );
    }(),
];

List<Map<String, String>> _factorization() => [
  for (var i = 0; i < 20; i++)
    () {
      final p = i % 7 - 3;
      final q = i % 5 + 1;
      final b = -(p + q);
      final c = p * q;
      return _mc(
        'x² ${_sign(b)}x ${_sign(c)}를 인수분해하면?',
        2,
        [
          '(x ${_sign(p)})(x ${_sign(q)})',
          '(x ${_sign(-p)})(x ${_sign(-q)})',
          '(x ${_sign(b)})(x ${_sign(c)})',
          '인수분해할 수 없음',
        ],
        '두 수 p, q의 합이 ${p + q}, 곱이 $c가 되도록 찾으면 (x ${_sign(-p)})(x ${_sign(-q)})입니다.',
      );
    }(),
];

String _sup(int n) => switch (n) {
  2 => '²',
  3 => '³',
  4 => '⁴',
  5 => '⁵',
  _ => '^$n',
};
