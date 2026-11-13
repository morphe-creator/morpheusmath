// ignore_for_file: avoid_print
// 중등 일차부등식·이차방정식 JSON 생성
// 사용: dart run tool/generate_middle_equation_extension_json.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main(List<String> args) {
  final doReview = args.contains('--review') || args.contains('review');
  final onlyIdx = args.indexOf('--only');
  final onlyIds = onlyIdx >= 0 && onlyIdx + 1 < args.length
      ? args[onlyIdx + 1].split(',').map((s) => s.trim()).toSet()
      : <String>{};
  final outDir = Directory('assets/questions/middle')..createSync(recursive: true);
  var specs = [..._inequalitySpecs(), ..._quadraticSpecs()];
  if (onlyIds.isNotEmpty) {
    specs = specs.where((s) => onlyIds.contains(s.id)).toList();
    print('only: ${onlyIds.join(', ')} → ${specs.length} specs');
  }

  if (doReview) {
    // REVIEW MODE: focus on M-QUAD-10 and M-QUAD-11 per user request (인수분해 안되는 + |b|<=30 |c|<=1000)
    print('=== REVIEW MODE for M-QUAD-10 (근의 공식) and M-QUAD-11 (판별식) ===');
    final q10 = _quadFormula();
    final q11 = _quadDiscriminant();
    _printQuadReview('M-QUAD-10', q10, expectNonFactorable: true);
    _printQuadReview('M-QUAD-11', q11, expectNonFactorable: false);
    // dump 2 full samples to utf8 txt for manual review of Korean text
    final dump = File('tmp_quad_samples.txt');
    dump.writeAsStringSync('''=== M-QUAD-10 sample[0] ===
${q10[0]['question']}
answer: ${q10[0]['answer']}
explanation:
${q10[0]['explanation']}

=== M-QUAD-10 sample[4] ===
${q10[4]['question']}
answer: ${q10[4]['answer']}
explanation:
${q10[4]['explanation']}

=== M-QUAD-11 sample[0] ===
${q11[0]['question']}
answer: ${q11[0]['answer']}
explanation:
${q11[0]['explanation']}

=== M-QUAD-11 sample[5] ===
${q11[5]['question']}
answer: ${q11[5]['answer']}
explanation:
${q11[5]['explanation']}
''', mode: FileMode.write);
    print('\nReview output above + full samples written to tmp_quad_samples.txt . If good, run without --review to write JSONs.');
    return;
  }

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
      'symbols': spec.symbols,
      'problems': spec.problems,
    };
    File('${outDir.path}/${spec.id}.json').writeAsStringSync(encoder.convert(payload));
    print('generated ${spec.id} (${spec.problems.length})');
  }
}

void _printQuadReview(String id, List<Map<String, String>> probs, {required bool expectNonFactorable}) {
  print('\n--- $id : ${probs.length} problems ---');
  int maxB = 0, maxC = 0, dSquare = 0, dPos = 0, dZero = 0, dNeg = 0, dupOptCount = 0;
  final reg = RegExp(r'x²\s*([+-]?\s*\d*)x?\s*([+-]?\s*\d*)');
  for (final p in probs) {
    final q = p['question'] as String;
    final m = reg.firstMatch(q);
    if (m != null) {
      String bs = (m.group(1) ?? '').replaceAll(' ', '');
      String cs = (m.group(2) ?? '').replaceAll(' ', '');
      if (bs == '+' || bs == '-') bs = '${bs}1';
      if (bs.isEmpty || bs == 'x²') bs = '0';
      if (cs == '+' || cs == '-') cs = '${cs}1';
      if (cs.isEmpty) cs = '0';
      final b = int.tryParse(bs) ?? 0;
      final c = int.tryParse(cs) ?? 0;
      if (b.abs() > maxB) maxB = b.abs();
      if (c.abs() > maxC) maxC = c.abs();
      final D = b * b - 4 * c;
      if (D > 0 && _isPerfectSquare(D)) dSquare++;
      if (D > 0) dPos++;
      else if (D == 0) dZero++;
      else dNeg++;
    }
    // check unique opts
    final lines = q.split('\n');
    final opts = <String>{};
    for (final ln in lines.skip(1)) {
      if (ln.trim().isNotEmpty) opts.add(ln.trim());
    }
    if (opts.length < 4) dupOptCount++;
  }
  print('max |b|: $maxB (limit 30), max |c|: $maxC (limit 1000)');
  print('D perfect square (bad for 10): $dSquare , D>0: $dPos D=0:$dZero D<0:$dNeg');
  print('MC with duplicate opts (<4 unique): $dupOptCount');
  print('First 3 samples:');
  for (int i = 0; i < 3 && i < probs.length; i++) {
    final p = probs[i];
    print('Q: ${p['question']!.substring(0, min(120, p['question']!.length))}...');
    print('A: ${p['answer']}, expl starts: ${p['explanation']!.substring(0, 80)}...');
  }
  print('Last 1 sample expl prefix: ${probs.last['explanation']!.substring(0, 90)}...');
  if (expectNonFactorable && dSquare > 0) {
    print('!! REVIEW FAIL: some D perfect square in $id (should be 0)');
  }
  if (maxB > 30 || maxC > 1000) {
    print('!! REVIEW WARN: coeff exceeded limits');
  }
  if (dupOptCount > 0) {
    print('!! REVIEW FAIL: duplicate options found');
  }
}

class _Spec {
  const _Spec(this.id, this.title, this.sTime, this.symbols, this.problems);

  final String id;
  final String title;
  final double sTime;
  final List<String> symbols;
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

List<_Spec> _inequalitySpecs() => [
  _spec('M-INEQ-01', '부등호의 의미', 6.0, _ineqMeaning()),
  _spec('M-INEQ-02', '수직선에서 해 읽기', 7.0, _ineqNumberLine()),
  _spec('M-INEQ-03', '양변에 더하기·빼기', 6.0, _ineqAddSubtract()),
  _spec('M-INEQ-04', '양수 곱하기·나누기', 7.0, _ineqPositiveScale()),
  _spec('M-INEQ-05', '음수 곱하기·나누기', 8.0, _ineqNegativeScale()),
  _spec('M-INEQ-06', 'x+a>b', 7.0, _ineqXPlus()),
  _spec('M-INEQ-07', 'ax>b', 8.0, _ineqAx()),
  _spec('M-INEQ-08', 'ax+b>c', 8.0, _ineqAxPlus()),
  _spec('M-INEQ-09', 'ax+b>cx+d', 9.0, _ineqBothSides()),
  _spec('M-INEQ-10', '괄호가 있는 부등식', 9.0, _ineqParentheses()),
  _spec('M-INEQ-11', '분수가 있는 부등식', 10.0, _ineqFractions(), symbols: ['/']),
  _spec('M-INEQ-12', '해를 수직선으로', 8.0, _ineqGraphSolution()),
  _spec('M-INEQ-13', '수직선 보고 식 고르기', 8.0, _ineqChooseFromGraph()),
  _spec('M-INEQ-14', '정수해의 개수', 9.0, _ineqIntegerCount()),
  _spec('M-INEQ-15', '가장 큰·작은 정수해', 9.0, _ineqExtremeInteger()),
  _spec('M-INEQ-16', '최소·최대 조건 활용', 10.0, _ineqMinMaxApplication()),
  _spec('M-INEQ-17', '가격·개수 조건 활용', 10.0, _ineqPriceApplication()),
];

List<_Spec> _quadraticSpecs() => [
  _spec('M-QUAD-01', '이차방정식 구분', 7.0, _quadIdentify()),
  _spec('M-QUAD-26', '다항식=다항식 구분', 8.0, _quadIdentifyPolyEq()),
  _spec('M-QUAD-02', '식을 전개하기', 8.0, _quadExpandForm()),
  _spec('M-QUAD-03', '인수분해형', 8.0, _quadFactoredRoots()),
  _spec('M-QUAD-04', '공통인수', 8.0, _quadCommonFactor()),
  _spec('M-QUAD-05', '완전제곱식 인수분해', 9.0, _quadPerfectSquare()),
  _spec('M-QUAD-06', '(a+b)(a−b)', 9.0, _quadDifferenceSquares()),
  _spec('M-QUAD-07', '제곱근 이용', 9.0, _quadSquareRoot()),
  _spec('M-QUAD-08', '(x+a)^2=b', 9.0, _quadShiftedSquare()),
  _spec('M-QUAD-09', '완전제곱식 만들기', 10.0, _quadCompleteSquare()),
  _spec('M-QUAD-10', '근의 공식', 10.0, _quadFormula()),
  _spec('M-QUAD-11', '판별식', 9.0, _quadDiscriminant()),
  _spec('M-QUAD-12', '해가 주어진 상수', 10.0, _quadParameterFromRoot()),
  _spec('M-QUAD-13', '두 근의 합과 곱', 10.0, _quadSumProduct()),
  _spec('M-QUAD-14', '넓이 기본', 10.0, _quadAreaBasic()),
  _spec('M-QUAD-15', '넓이 변형', 10.0, _quadAreaVariation()),
  _spec('M-QUAD-16', '테두리·길 문제', 11.0, _quadBorder()),
  _spec('M-QUAD-17', '연속하는 수', 10.0, _quadConsecutive()),
  _spec('M-QUAD-18', '두 수의 관계', 10.0, _quadNumberRelation()),
  _spec('M-QUAD-19', '속력·시간·거리', 11.0, _quadSpeed()),
  _spec('M-QUAD-20', '물체의 운동', 11.0, _quadMotion()),
  _spec('M-QUAD-21', '포물선과 x절편', 10.0, _quadIntercepts()),
  _spec('M-QUAD-22', '최대·최소 활용', 11.0, _quadMaxMin()),
  _spec('M-QUAD-23', '조건에 맞는 해', 10.0, _quadContextRoot()),
];

_Spec _spec(
  String id,
  String title,
  double sTime,
  List<Map<String, String>> problems, {
  List<String> symbols = const ['x'],
}) => _Spec(id, title, sTime, symbols, problems);

String _sign(int n) => n >= 0 ? '+ $n' : '- ${n.abs()}';

List<Map<String, String>> _ineqMeaning() => [
  for (var i = 0; i < 50; i++)
    () {
      final n = i - 8;
      final type = i % 4;
      return switch (type) {
        0 => _mc('x > $n의 뜻으로 알맞은 것은?', 2, [
          'x는 $n보다 작다',
          'x는 $n보다 크다',
          'x는 $n과 같다',
          'x는 $n 이하이다',
        ], '>는 왼쪽 값이 오른쪽 값보다 크다는 뜻입니다.'),
        1 => _mc('x ≤ $n의 뜻으로 알맞은 것은?', 4, [
          'x는 $n보다 크다',
          'x는 $n 미만이다',
          'x는 $n와 다르다',
          'x는 $n 이하이다',
        ], '≤는 작거나 같다는 뜻입니다.'),
        2 => _mc('x ≥ $n의 뜻으로 알맞은 것은?', 1, [
          'x는 $n 이상이다',
          'x는 $n 미만이다',
          'x는 $n와 다르다',
          'x는 $n보다 작다',
        ], '≥는 크거나 같다는 뜻입니다.'),
        _ => _mc('x < $n의 뜻으로 알맞은 것은?', 3, [
          'x는 $n보다 크다',
          'x는 $n 이상이다',
          'x는 $n보다 작다',
          'x는 $n과 같다',
        ], '<는 왼쪽 값이 오른쪽 값보다 작다는 뜻입니다.'),
      };
    }(),
];

List<Map<String, String>> _ineqNumberLine() => [
  for (var i = 0; i < 50; i++)
    () {
      final n = i - 9;
      final include = i.isOdd;
      final right = i % 4 < 2;
      final answer = right ? (include ? 2 : 1) : (include ? 4 : 3);
      final dot = include ? '닫힌 동그라미' : '열린 동그라미';
      final direction = right ? '오른쪽' : '왼쪽';
      return _mc(
        '수직선에서 $n에 $dot, $direction 방향입니다. 알맞은 부등식은?',
        answer,
        ['x > $n', 'x ≥ $n', 'x < $n', 'x ≤ $n'],
        '${include ? '닫힌' : '열린'} 동그라미는 ${include ? '포함' : '미포함'}, $direction 방향은 ${right ? '크다' : '작다'} 쪽입니다.',
      );
    }(),
];

List<Map<String, String>> _ineqAddSubtract() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 9 + 1;
      final x = i - 10;
      final right = x + a;
      return _mc('x + $a > $right의 해는?', 1, [
        'x > $x',
        'x < $x',
        'x > ${right + a}',
        'x < ${right - a}',
      ], '양변에서 $a를 빼면 x > ${right - a}, 즉 x > $x입니다.');
    }(),
];

List<Map<String, String>> _ineqPositiveScale() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 2;
      final x = i % 11 - 5;
      final right = a * x;
      return _mc('${a}x < $right의 해는?', 2, [
        'x > $x',
        'x < $x',
        'x ≥ $x',
        'x ≤ $x',
      ], '양변을 양수 $a로 나누면 부등호 방향은 그대로입니다.');
    }(),
];

List<Map<String, String>> _ineqNegativeScale() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = -(i % 5 + 2);
      final x = i % 11 - 5;
      final right = a * x;
      return _mc('${a}x < $right의 해는?', 1, [
        'x > $x',
        'x < $x',
        'x ≥ $x',
        'x ≤ $x',
      ], '음수 $a로 나누면 부등호 방향이 바뀌므로 x > $x입니다.');
    }(),
];

List<Map<String, String>> _ineqXPlus() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 9 - 4;
      final x = i % 13 - 6;
      final right = x + a;
      return _mc('x ${_sign(a)} ≥ $right의 해는?', 3, [
        'x > $x',
        'x < $x',
        'x ≥ $x',
        'x ≤ $x',
      ], '상수항을 이항하면 x ≥ $x입니다.');
    }(),
];

List<Map<String, String>> _ineqAx() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 6 + 2;
      final x = i % 11 - 5;
      return _mc('${a}x ≥ ${a * x}의 해는?', 3, [
        'x > $x',
        'x < $x',
        'x ≥ $x',
        'x ≤ $x',
      ], '양수 $a로 나누면 x ≥ $x입니다.');
    }(),
];

List<Map<String, String>> _ineqAxPlus() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 2;
      final b = i % 7 - 3;
      final x = i % 11 - 5;
      final right = a * x + b;
      return _mc('${a}x ${_sign(b)} > $right의 해는?', 1, [
        'x > $x',
        'x < $x',
        'x ≥ $x',
        'x ≤ $x',
      ], '상수항을 이항한 뒤 양수 $a로 나누면 x > $x입니다.');
    }(),
];

List<Map<String, String>> _ineqBothSides() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 4 + 4;
      final c = i % 3 + 1;
      final b = i % 7 - 3;
      final x = i % 11 - 5;
      final d = (a - c) * x + b;
      return _mc(
        '${a}x ${_sign(b)} > ${c}x ${_sign(d)}의 해는?',
        1,
        ['x > $x', 'x < $x', 'x ≥ $x', 'x ≤ $x'],
        'x항을 한쪽으로 모으면 ${a - c}x > ${d - b}이고, 양수 ${a - c}로 나누면 x > $x입니다.',
      );
    }(),
];

List<Map<String, String>> _ineqParentheses() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 4 + 2;
      final b = i % 7 - 3;
      final x = i % 11 - 5;
      final right = a * (x + b);
      return _mc('$a(x ${_sign(b)}) < $right의 해는?', 2, [
        'x > $x',
        'x < $x',
        'x ≥ $x',
        'x ≤ $x',
      ], '괄호를 풀고 양수 $a로 나누면 x < $x입니다.');
    }(),
];

List<Map<String, String>> _ineqFractions() => [
  for (var i = 0; i < 50; i++)
    () {
      final d = i.isEven ? 2 : 3;
      final x = i % 11 - 5;
      final add = i % 5 + 1;
      final right = x + add;
      return _mc(
        '(x + ${add * d})/$d ≥ $right의 해는?',
        3,
        ['x > $x', 'x < $x', 'x ≥ $x', 'x ≤ $x'],
        '양변에 양수 $d를 곱하면 x+${add * d} ≥ ${right * d}, 따라서 x ≥ $x입니다.',
      );
    }(),
];

List<Map<String, String>> _ineqGraphSolution() => [
  for (var i = 0; i < 50; i++)
    () {
      final n = i - 8;
      final type = i % 4;
      return switch (type) {
        0 => _mc('x > $n의 해를 수직선으로 나타낸 것으로 알맞은 것은?', 1, [
          '$n 열린 동그라미, 오른쪽',
          '$n 닫힌 동그라미, 오른쪽',
          '$n 열린 동그라미, 왼쪽',
          '$n 닫힌 동그라미, 왼쪽',
        ], '>는 기준값을 포함하지 않고 오른쪽 방향입니다.'),
        1 => _mc('x ≥ $n의 해를 수직선으로 나타낸 것으로 알맞은 것은?', 2, [
          '$n 열린 동그라미, 오른쪽',
          '$n 닫힌 동그라미, 오른쪽',
          '$n 열린 동그라미, 왼쪽',
          '$n 닫힌 동그라미, 왼쪽',
        ], '≥는 기준값을 포함하고 오른쪽 방향입니다.'),
        2 => _mc('x < $n의 해를 수직선으로 나타낸 것으로 알맞은 것은?', 3, [
          '$n 닫힌 동그라미, 오른쪽',
          '$n 열린 동그라미, 오른쪽',
          '$n 열린 동그라미, 왼쪽',
          '$n 닫힌 동그라미, 왼쪽',
        ], '<는 기준값을 포함하지 않고 왼쪽 방향입니다.'),
        _ => _mc('x ≤ $n의 해를 수직선으로 나타낸 것으로 알맞은 것은?', 4, [
          '$n 열린 동그라미, 오른쪽',
          '$n 닫힌 동그라미, 오른쪽',
          '$n 열린 동그라미, 왼쪽',
          '$n 닫힌 동그라미, 왼쪽',
        ], '≤는 기준값을 포함하고 왼쪽 방향입니다.'),
      };
    }(),
];

List<Map<String, String>> _ineqChooseFromGraph() => [
  for (var i = 0; i < 50; i++)
    () {
      final n = i - 7;
      final include = i.isEven;
      final right = i % 4 == 0 || i % 4 == 1;
      final answer = right ? (include ? 2 : 1) : (include ? 4 : 3);
      return _mc(
        '수직선에서 $n에 ${include ? '닫힌' : '열린'} 동그라미, ${right ? '오른쪽' : '왼쪽'} 방향입니다. 알맞은 부등식은?',
        answer,
        ['x > $n', 'x ≥ $n', 'x < $n', 'x ≤ $n'],
        '${include ? '닫힌' : '열린'} 동그라미와 방향을 함께 읽습니다.',
      );
    }(),
];

List<Map<String, String>> _ineqIntegerCount() => [
  for (var i = 0; i < 50; i++)
    () {
      final lower = i % 7 - 5;
      final upper = lower + i % 6 + 4;
      final answer = upper - lower;
      return _mc(
        '$lower < x ≤ $upper 를 만족하는 정수 x의 개수는?',
        2,
        ['${answer - 1}개', '$answer개', '${answer + 1}개', '${answer + 2}개'],
        '정수는 ${lower + 1}부터 $upper까지이므로 $answer개입니다.',
      );
    }(),
];

List<Map<String, String>> _ineqExtremeInteger() => [
  for (var i = 0; i < 50; i++)
    () {
      final bound = i - 9;
      final askGreatest = i.isEven;
      final answer = askGreatest ? bound - 1 : bound + 1;
      return _mc(
        askGreatest
            ? 'x < $bound 를 만족하는 가장 큰 정수는?'
            : 'x > $bound 를 만족하는 가장 작은 정수는?',
        1,
        [
          '$answer',
          '$bound',
          '${answer + (askGreatest ? -1 : 1)}',
          '${bound + (askGreatest ? 1 : -1)}',
        ],
        askGreatest
            ? '$bound보다 작은 정수 중 가장 큰 수는 $answer입니다.'
            : '$bound보다 큰 정수 중 가장 작은 수는 $answer입니다.',
      );
    }(),
];

List<Map<String, String>> _ineqMinMaxApplication() => [
  for (var i = 0; i < 50; i++)
    () {
      final unit = (i % 5 + 2) * 1000;
      final answer = i + 3;
      final budget = unit * answer + unit ~/ 2;
      return _mc(
        '한 개에 $unit원인 물건을 사고 예산은 $budget원 이하입니다. 살 수 있는 최대 개수는?',
        3,
        ['${answer - 2}개', '${answer - 1}개', '$answer개', '${answer + 1}개'],
        '${unit}x ≤ $budget 이므로 정수 최대값은 $answer입니다.',
      );
    }(),
];

List<Map<String, String>> _ineqPriceApplication() => [
  for (var i = 0; i < 50; i++)
    () {
      final fixed = (i % 4 + 1) * 1000;
      final unit = (i % 4 + 2) * 1000;
      final base = i + 3;
      final target = fixed + unit * base;
      final answer = base + 1;
      return _mc(
        '기본요금 $fixed원에 1개당 $unit원이 추가됩니다. 총액이 $target원보다 크려면 최소 몇 개가 필요합니까?',
        2,
        ['${answer - 1}개', '$answer개', '${answer + 1}개', '${answer + 2}개'],
        '$fixed+${unit}x > $target 이므로 x > $base, 최소 정수는 $answer입니다.',
      );
    }(),
];

/// 일차식 ax+b=0 (0계수 항은 생략, 0x 표기 금지)
String _fmtLinearEq(int a, int b) {
  if (a == 0) {
    if (b == 0) return '0 = 0';
    return '${b >= 0 ? b : b} = 0';
  }
  final xPart = a == 1
      ? 'x'
      : a == -1
          ? '-x'
          : '${a}x';
  if (b == 0) return '$xPart = 0';
  if (b > 0) return '$xPart + $b = 0';
  return '$xPart - ${-b} = 0';
}

List<Map<String, String>> _quadIdentify() {
  final out = <Map<String, String>>[];
  // 1~10: 표준형 ax²+bx+c=0 (b=0·c=0 포함, a≠0)
  // 11~50: 다항식=다항식 꼴 (정리 후 이차인지)
  for (var i = 0; i < 50; i++) {
    final a = i % 5 + 1; // 항상 ≥1
    final b = i % 7 - 3; // -3..3 포함 0
    final c = i % 5 - 1; // -1..3 포함 0
    if (i < 10) {
      final linearA = a;
      final linearB = b == 0 ? 2 : b;
      final quadratic = _fmtEq(a, b, c);
      out.add(_mc('다음 중 이차방정식인 것은?', 2, [
        _fmtLinearEq(linearA, linearB),
        quadratic,
        '1/x + ${c == 0 ? 2 : c.abs()} = 0',
        'x³ ${_sign(c == 0 ? 2 : c)} = 0'
            .replaceAll('+ -', '- ')
            .replaceAll('  ', ' '),
      ], '정리 후 최고차항이 x²이고 계수 a≠0이면 이차방정식.\n'
          '정답: $quadratic\n'
          '※ a=0이면 이차가 아님. b=0·c=0이어도 a≠0이면 이차방정식\n'
          '  (예: x²=0, x²+3x=0, x²+5=0).'));
    } else {
      // 다항식 = 다항식 → 정리하면 이차
      final kind = i % 4;
      late String correct;
      late String expl;
      late List<String> opts;
      switch (kind) {
        case 0:
          // x(x-p)=q → 이차
          final p = (i % 4) + 1;
          final q = (i % 5) + 1;
          correct = 'x(x-$p)=$q';
          expl =
              '$correct → x²-${p}x-$q=0 (최고차 x², a=1≠0) 이므로 이차방정식.';
          opts = [
            '${a}x=${a + 2}',
            correct,
            '1/x=$p',
            'x³=$q',
          ];
        case 1:
          // (x+p)(x+q)=r
          final p = (i % 3) + 1;
          final q = (i % 4) + 2;
          final r = i % 6;
          correct = '(x+$p)(x+$q)=$r';
          expl =
              '$correct 전개·이항 → x²+${p + q}x+${p * q - r}=0 → 이차방정식.';
          opts = [
            'x+$p=x-$q',
            correct,
            '(x+$p)/x=2',
            'x³-$p=0',
          ];
        case 2:
          // 좌변 이차 = 우변 일차
          final left = _fmtPoly(a, b, c == 0 ? 1 : c);
          final right = _fmtPoly(0, a + 1, b == 0 ? 2 : b.abs());
          correct = '$left = $right';
          expl =
              '양변을 한쪽으로 모으면 최고차항이 ${a}x² (a≠0)이므로 이차방정식.';
          opts = [
            _fmtLinearEq(a + 1, 3),
            correct,
            '1/x + $a = 0',
            'x³ = ${a + 2}',
          ];
        default:
          // 겉보기 이차지만 a 상쇄 → 일차 (오답 쪽에 두고 정답은 진짜 이차)
          final p = (i % 3) + 2;
          correct = 'x²+$p = ${2}x';
          expl =
              'x²+$p=${2}x → x²-2x+$p=0 → 최고차 x²이므로 이차방정식.';
          opts = [
            '2x²+x = 2x²+3', // 정리하면 일차
            correct,
            'x/2=4',
            '√x=3',
          ];
      }
      out.add(_mc(
        '다음 중 정리하면 이차방정식이 되는 것은?',
        opts.indexOf(correct) + 1,
        opts,
        expl,
      ));
    }
  }
  return out;
}

/// 다항식=다항식 구조에서 이차방정식 구분 (레벨 10 다음)
List<Map<String, String>> _quadIdentifyPolyEq() {
  final out = <Map<String, String>>[];
  final rng = Random(2601);
  while (out.length < 50) {
    final kind = out.length % 5;
    late String correct;
    late String expl;
    late List<String> wrongs;
    switch (kind) {
      case 0:
        final p = rng.nextInt(5) + 1;
        final q = rng.nextInt(6) + 1;
        correct = 'x(x-$p)=$q';
        expl =
            '【정리】 x(x-$p)=$q\n'
            '→ x²-${p}x-$q=0\n'
            '최고차항 x², a=1≠0 → 이차방정식.';
        wrongs = ['${p}x=$q', 'x+$p=x-$q', '1/x=$p', 'x³=$q'];
      case 1:
        final p = rng.nextInt(4) + 1;
        final q = rng.nextInt(4) + 2;
        final r = rng.nextInt(5);
        correct = '(x-$p)(x+$q)=$r';
        expl =
            '【정리】 (x-$p)(x+$q)=$r 전개 후 이항\n'
            '→ x²+…=0 꼴, 최고차 x² → 이차방정식.';
        wrongs = [
          '(x-$p)+(x+$q)=0',
          'x-$p=$q',
          '(x-$p)/x=1',
          'x³-$p=x',
        ];
      case 2:
        final a = rng.nextInt(3) + 1;
        final b = rng.nextInt(7) - 3;
        final c = rng.nextInt(5) - 1;
        final left = _fmtPoly(a, b, c);
        final right = _fmtPoly(0, rng.nextInt(4) + 1, rng.nextInt(5));
        correct = '$left = $right';
        expl =
            '【정리】 $correct\n'
            '한쪽으로 모으면 ${a}x² 항이 남고 a≠0 → 이차방정식.\n'
            '※ 상수항·일차항이 0이어도(생략되어도) a≠0이면 이차.';
        wrongs = [
          _fmtLinearEq(a + 1, 2),
          '1/x + $a = $b',
          'x³ = $a',
          '${a}x = ${a + 3}',
        ];
      case 3:
        // 이차처럼 보이나 x² 상쇄 → 일차 (정답은 다른 진짜 이차)
        final k = rng.nextInt(3) + 1;
        final m = rng.nextInt(4) + 1;
        correct = '(x+$m)² = ${m * m + 4}';
        expl =
            '【정리】 (x+$m)²=${m * m + 4}\n'
            '→ x²+${2 * m}x+$m*$m - ${m * m + 4}=0\n'
            '→ x²+…=0, a=1≠0 → 이차방정식.';
        wrongs = [
          '${k}x² + x = ${k}x² + 3', // a 상쇄
          '2x = 8',
          'x + 1 = x - 2',
          '√(x+1)=2',
        ];
      default:
        final p = rng.nextInt(3) + 1;
        correct = 'x² + $p = 3x';
        expl =
            '【정리】 x²+$p=3x → x²-3x+$p=0\n'
            '최고차 x² → 이차방정식. (우변이 0이 아니어도 됨)';
        wrongs = [
          'x² + 2x = x² + 5',
          '4x - 1 = 0',
          '1/(x+1)=2',
          'x³ - x = 0',
        ];
    }
    final opts = [correct, ...wrongs];
    // answer index after shuffle in _mc? _mc takes answer as 1-based before shuffle?
    // look at _mc
    out.add(_mc(
      '다음 중 정리하면 이차방정식이 되는 것은?',
      1,
      opts,
      expl,
    ));
  }
  return out;
}

/// 인수·제곱 꼴을 전개하여 (이차식) = 상수 꼴로 쓰기
List<Map<String, String>> _quadExpandForm() {
  final out = <Map<String, String>>[];
  for (var i = 0; i < 50; i++) {
    final kind = i % 3;
    if (kind == 0) {
      // (x-p)(x-q) = r
      final p = i % 5 + 1;
      final q = i % 4 + 2;
      final r = i % 7; // 0 포함 — 우변이 0이어도 전개 연습
      final sum = p + q;
      final prod = p * q;
      final left = _fmtPoly(1, -sum, prod);
      final correct = '$left = $r';
      out.add(_mc(
        '(x-$p)(x-$q)=$r 을 전개한 것은?',
        1,
        [
          correct,
          '${_fmtPoly(1, sum, prod)} = $r',
          '${_fmtPoly(1, -sum, -prod)} = $r',
          '${_fmtPoly(1, -prod, sum)} = $r',
        ],
        '(x-$p)(x-$q)=x²-(p+q)x+pq = x²-${sum}x+$prod\n'
        '우변 $r 은 그대로 두어\n'
        '  $correct\n'
        '※ 반드시 =0으로 옮기지 않아도 됩니다.',
      ));
    } else if (kind == 1) {
      // x(x-p) = r
      final p = i % 6 + 1;
      final r = (i % 5) + 1;
      final left = _fmtPoly(1, -p, 0);
      final correct = '$left = $r';
      out.add(_mc(
        'x(x-$p)=$r 을 전개한 것은?',
        1,
        [
          correct,
          '${_fmtPoly(1, p, 0)} = $r',
          '${_fmtPoly(1, -p, p)} = $r',
          'x² = $r',
        ],
        'x(x-$p)=x²-${p}x\n'
        '→ $correct',
      ));
    } else {
      // (x+p)² = r  or (x-p)² = r
      final p = i % 4 + 1;
      final r = (i % 6) + 1;
      final minus = i.isEven;
      final stem = minus ? '(x-$p)²=$r' : '(x+$p)²=$r';
      final b = minus ? -2 * p : 2 * p;
      final c = p * p;
      final left = _fmtPoly(1, b, c);
      final correct = '$left = $r';
      out.add(_mc(
        '$stem 을 전개한 것은?',
        1,
        [
          correct,
          '${_fmtPoly(1, -b, c)} = $r',
          '${_fmtPoly(1, b, -c)} = $r',
          '${_fmtPoly(1, b, 0)} = $r',
        ],
        '${minus ? '(x-a)²=x²-2ax+a²' : '(x+a)²=x²+2ax+a²'}\n'
        'a=$p 이므로 $correct',
      ));
    }
  }
  return out;
}

List<Map<String, String>> _quadFactoredRoots() => [
  for (var i = 0; i < 50; i++)
    () {
      final p = i % 6 + 1;
      final q = i % 5 + 2;
      return _mc('(x-$p)(x-$q)=0의 해는?', 2, [
        'x=-$p, -$q',
        'x=$p, $q',
        'x=$p만',
        'x=$q만',
      ], '곱이 0이면 x-$p=0 또는 x-$q=0입니다.');
    }(),
];

List<Map<String, String>> _quadCommonFactor() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 1;
      var r = i % 9 - 4;
      if (r == 0) r = 2; // b=0 → 0x 표기 방지
      final b = -a * r;
      final eq = _fmtEq(a, b, 0);
      final factored = a == 1
          ? 'x(x ${_sign(-r)})'
          : '${a}x(x ${_sign(-r)})';
      return _mc(
        '$eq의 해는?',
        1,
        ['x=0, $r', 'x=0, ${-r}', 'x=$r만', 'x=${-r}만'],
        '$factored=0이므로 x=0 또는 x=$r입니다.',
      );
    }(),
];

List<Map<String, String>> _quadPerfectSquare() {
  final rng = Random(505);
  return [
    for (var i = 0; i < 50; i++)
      () {
        final a = i - 10;
        final b = 2 * a;
        final c = a * a;
        final eq = _fmtEq(1, b, c);
        final root = -a;
        final correct = 'x=$root';
        final distractors = a == 0
            ? ['x=1', 'x=-1', '해 없음', 'x=2', 'x=-2', 'x=±1']
            : [
                'x=$a',
                'x=±${a.abs()}',
                '해 없음',
                'x=${root + 1}',
                'x=${root - 1}',
                'x=${root + 2}',
              ];
        final options = _distinct4(correct, distractors, rng);
        final answerIndex = options.indexOf(correct) + 1;
        final poly = eq.replaceAll(' = 0', '');
        final expl = a == 0
            ? 'x² = 0이므로 x=0입니다.'
            : '$poly = ${_binomialSquared(a)} = 0이므로 $correct입니다.';
        return _mc('$eq의 해는?', answerIndex, options, expl);
      }(),
  ];
}

String _binomialSquared(int a) {
  if (a == 0) return '0²';
  return a > 0 ? '(x+$a)²' : '(x$a)²';
}

/// 양의 정수 최대공약수
int _posGcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  if (x == 0 && y == 0) return 1;
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x == 0 ? 1 : x;
}

/// 기약분수 p/q (q=1이면 정수)
String _fmtReducedFrac(int p, int q) {
  if (q == 0) return '?';
  if (q < 0) {
    p = -p;
    q = -q;
  }
  final g = _posGcd(p, q);
  p ~/= g;
  q ~/= g;
  if (q == 1) return '$p';
  return '$p/$q';
}

/// 합차 해 표기 x=±(기약)
String _fmtPmRoot(int p, int q) => 'x=±${_fmtReducedFrac(p, q)}';

/// 합차 객관식 오답: 수치 ± 표기만. '~만'·'해 없음' 미사용.
List<String> _diffSquaresNumericDistractors(int num, int den, Random rng) {
  final correct = _fmtPmRoot(num, den);
  final cands = <String>{
    _fmtPmRoot(num * den, 1),
    _fmtPmRoot(num * num, 1),
    _fmtPmRoot(den * den, 1),
    _fmtPmRoot(num + 1, den),
    _fmtPmRoot((num - 1).abs().clamp(1, 99), den),
    _fmtPmRoot(num, (den + 1).clamp(1, 99)),
    if (den > 1) _fmtPmRoot(num, den - 1),
    if (den > 1) _fmtPmRoot(den, num == 0 ? 1 : num),
    _fmtPmRoot(num + den, den),
    _fmtPmRoot(num * 2, den),
    _fmtPmRoot(num + 2, 1),
    _fmtPmRoot((num + den).clamp(1, 30), 1),
    _fmtPmRoot(num, 1),
    _fmtPmRoot(den, 1),
  };
  cands.remove(correct);
  final list = cands.where((s) => s != correct).toList()..shuffle(rng);
  return list;
}

/// (a+b)(a−b)=a²−b². 보기 전부 x=±… 수치. '~만'·'해 없음' 제외.
/// 0~9: 정수 계수 / 10~: 분수 계수(완전제곱 분수) 포함.
List<Map<String, String>> _quadDifferenceSquares() {
  final rng = Random(606);
  final out = <Map<String, String>>[];
  const sqNums = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12];
  var guard = 0;
  while (out.length < 50 && guard < 2000) {
    guard++;
    final index = out.length;
    final allowFrac = index >= 10;
    final roll = rng.nextInt(allowFrac ? 10 : 6);

    late final String question;
    late final String correct;
    late final List<String> distractors;
    late final String explanation;

    if (roll <= 2) {
      // ① x² − k² = 0 → x = ±k
      final k = 1 + (index + roll) % 15; // 1..15 다양
      final kk = k * k;
      question = 'x²-$kk=0의 해는?';
      correct = _fmtPmRoot(k, 1);
      distractors = [
        _fmtPmRoot(kk, 1), // 상수항을 근으로 착각
        ..._diffSquaresNumericDistractors(k, 1, rng),
      ];
      explanation =
          'A²−B²=(A−B)(A+B)\n'
          'x²-$kk=(x-$k)(x+$k)=0\n'
          '→ x=$k 또는 x=${-k}\n'
          '→ $correct\n'
          '※ 상수항 $kk 자체를 근으로 쓰면 안 됩니다 (√$kk=$k).';
    } else if (roll <= 5) {
      // ② a²x² − b² = 0 → x = ±b/a (기약)
      var a = 1 + rng.nextInt(8); // 1..8
      var b = 1 + rng.nextInt(12); // 1..12
      if (a == 1 && rng.nextBool()) a = 2 + rng.nextInt(5);
      // 주기적으로 a=b → ±1 케이스 확보
      if (index % 11 == 5) {
        a = 2 + (index % 4); // 2..5
        b = a;
      }
      final aa = a * a;
      final bb = b * b;
      question = '${aa}x²-$bb=0의 해는?';
      correct = _fmtPmRoot(b, a);
      final red = _fmtReducedFrac(b, a);
      distractors = [
        _fmtPmRoot(a, b),
        _fmtPmRoot(b, 1),
        _fmtPmRoot(a, 1),
        _fmtPmRoot(aa, 1),
        _fmtPmRoot(bb, 1),
        _fmtPmRoot(b + a, a),
        _fmtPmRoot(b, a + 1),
        ..._diffSquaresNumericDistractors(b, a, rng),
      ];
      explanation = a == b
          ? '${aa}x²-$bb=0\n'
              '(${a}x)²−$b²=0  또는  $aa(x²−1)=0\n'
              '(${a}x-$b)(${a}x+$b)=0\n'
              '→ ${a}x=±$b → x=±$red\n'
              '→ $correct  (약분! ±$b/$a = ±$red)'
          : '(${a}x)²−$b²=(${a}x-$b)(${a}x+$b)=0\n'
              '→ ${a}x=±$b → x=±$red\n'
              '→ $correct'
              '${_posGcd(a, b) > 1 ? '  (약분 적용)' : ''}';
    } else if (allowFrac && roll <= 7) {
      // ③ x² − (p/q)² = 0 → x=±p/q
      var p = sqNums[rng.nextInt(sqNums.length)];
      var q = sqNums[rng.nextInt(sqNums.length)];
      if (q == 1) q = 2 + rng.nextInt(5);
      final g = _posGcd(p, q);
      p ~/= g;
      q ~/= g;
      if (q == 1) continue;
      final pp = p * p;
      final qq = q * q;
      question = 'x²-($pp/$qq)=0의 해는?';
      correct = _fmtPmRoot(p, q);
      distractors = [
        _fmtPmRoot(q, p),
        _fmtPmRoot(pp, qq),
        _fmtPmRoot(p, 1),
        _fmtPmRoot(q, 1),
        _fmtPmRoot(p + 1, q),
        _fmtPmRoot(p, q + 1),
        ..._diffSquaresNumericDistractors(p, q, rng),
      ];
      explanation =
          'x² − ($p/$q)² = 0\n'
          'x² − $pp/$qq = 0\n'
          '(x − $p/$q)(x + $p/$q) = 0\n'
          '→ x = ±$p/$q\n'
          '→ $correct\n'
          '※ $pp/$qq 는 ($p/$q)² 이므로 근은 ±√($pp/$qq)=±$p/$q (유리수).';
    } else if (allowFrac) {
      // ④ (m/n)² x² − (p/q)² = 0 → x = ±(p n)/(q m)
      var m = sqNums[rng.nextInt(sqNums.length)];
      var n = sqNums[rng.nextInt(sqNums.length)];
      var p = sqNums[rng.nextInt(sqNums.length)];
      var q = sqNums[rng.nextInt(sqNums.length)];
      if (n == 1 && m == 1) n = 2;
      final gm = _posGcd(m, n);
      m ~/= gm;
      n ~/= gm;
      final gp = _posGcd(p, q);
      p ~/= gp;
      q ~/= gp;
      if (n == 1 && q == 1) continue;
      final mm = m * m;
      final nn = n * n;
      final pp = p * p;
      final qq = q * q;
      final coefPart = nn == 1 ? '${mm}x²' : '($mm/$nn)x²';
      final constPart = qq == 1 ? '$pp' : '($pp/$qq)';
      question = '$coefPart-$constPart=0의 해는?';
      final rootP = p * n;
      final rootQ = q * m;
      correct = _fmtPmRoot(rootP, rootQ);
      final red = _fmtReducedFrac(rootP, rootQ);
      distractors = [
        _fmtPmRoot(rootQ, rootP),
        _fmtPmRoot(p, q),
        _fmtPmRoot(m, n),
        _fmtPmRoot(p * m, q * n),
        _fmtPmRoot(rootP + rootQ, rootQ),
        _fmtPmRoot(pp, qq),
        _fmtPmRoot(mm, nn),
        ..._diffSquaresNumericDistractors(rootP, rootQ, rng),
      ];
      final aStr = n == 1 ? '$m' : '$m/$n';
      final bStr = q == 1 ? '$p' : '$p/$q';
      explanation =
          '($aStr · x)² − ($bStr)² = 0\n'
          '($aStr x − $bStr)($aStr x + $bStr) = 0\n'
          '→ $aStr x = ±$bStr\n'
          '→ x = ±($bStr)/($aStr) = ±$red\n'
          '→ $correct\n'
          '※ 계수의 제곱근이 유리수($aStr, $bStr)이므로 근도 유리수입니다.';
    } else {
      continue;
    }

    // 정답·비수치 문구 제거 후 4지 선다
    distractors.removeWhere((d) {
      final t = d.trim();
      return t == correct.trim() ||
          t.contains('만') ||
          t.contains('해 없음') ||
          t.contains('없음') ||
          t.contains('√');
    });
    final opts = _distinct4(correct, distractors, rng)..shuffle(rng);
    // shuffle 후 정답 위치 재계산 — _distinct4는 정답을 [0]에 두므로 shuffle 필요
    final options = List<String>.from(opts);
    // 최종 보기에 비수치 문구 없는지 확인
    if (options.any((o) =>
        o.contains('만') || o.contains('해 없음') || o.contains('없음'))) {
      continue;
    }
    if (options.toSet().length != 4 || !options.contains(correct)) continue;
    final ans = options.indexOf(correct) + 1;
    out.add(_mc(question, ans, options, explanation));
  }
  return out;
}

List<Map<String, String>> _quadSquareRoot() {
  final rng = Random(707);
  const perfect = [4, 9, 16, 25, 36, 49, 64, 81, 100, 121, 144];
  const nonPerfect = [
    2, 3, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 18, 20, 24, 27, 28, 32, 45, 48,
    50, 72, 75,
  ];
  final out = <Map<String, String>>[];
  for (var i = 0; i < 50; i++) {
    // 0,1: 완전제곱→±정수 / 2: 완전제곱→±√(완전제곱수) / 3,4: 비완전제곱→±√k
    final mode = i % 5;
    if (mode == 0 || mode == 1) {
      final value = perfect[i % perfect.length];
      final root = sqrt(value).round();
      final correct = 'x=±$root';
      final w1 = root + 1 + (i % 2);
      final w2 = (root - 1).clamp(1, 99);
      final opts = _distinct4(
        correct,
        [
          'x=±$w1',
          'x=±$w2',
          'x=±$value',
          'x=±√${value + 5}',
          'x=±√${w1 * w1}',
          'x=$root, ${-w1}',
          'x=±${root * 2}',
          'x=√$value',
        ],
        rng,
      );
      final ans = opts.indexOf(correct) + 1;
      out.add(_mc(
        'x²=$value의 해는?',
        ans,
        opts,
        'x²=$value → x=±√$value=±$root\n'
        '(√$value=$root, 양·음 모두)',
      ));
    } else if (mode == 2) {
      // 완전제곱이어도 답을 ±√k 형태로
      final value = perfect[(i + 2) % perfect.length];
      final root = sqrt(value).round();
      final correct = 'x=±√$value';
      final opts = _distinct4(
        correct,
        [
          'x=±√${value + 3}',
          'x=±√${value + 12}',
          'x=±${root + 1}',
          'x=±$value',
          'x=√$value',
          'x=±√${(root + 1) * (root + 1)}',
          'x=±${root + 2}',
        ],
        rng,
      );
      final ans = opts.indexOf(correct) + 1;
      out.add(_mc(
        'x²=$value의 해는?',
        ans,
        opts,
        '일반형: x=±√$value\n'
        '√$value=$root 이므로 x=±$root 와 같습니다.\n'
        '둘 다 옳은 표기이지만, 여기서는 ±√ 꼴을 고릅니다.',
      ));
    } else {
      final value = nonPerfect[i % nonPerfect.length];
      final correct = 'x=±√$value';
      final other = nonPerfect[(i + 5) % nonPerfect.length];
      final opts = _distinct4(
        correct,
        [
          'x=±√$other',
          'x=±$value',
          'x=√$value',
          'x=±√${value + 1}',
          'x=±√${value * 2}',
          'x=±${(sqrt(value).floor())}',
          'x=±√${value + 7}',
        ],
        rng,
      );
      final ans = opts.indexOf(correct) + 1;
      out.add(_mc(
        'x²=$value의 해는?',
        ans,
        opts,
        'x²=$value (완전제곱수 아님)\n'
        '→ x=±√$value\n'
        '정수로 더 줄일 수 없으면 이 형태가 답입니다.',
      ));
    }
  }
  return out;
}

List<Map<String, String>> _quadShiftedSquare() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 5 + 1;
      final r = i % 4 + 2;
      return _mc('(x+$a)²=${r * r}의 해는?', 2, [
        'x=${a + r}, ${a - r}',
        'x=${-a + r}, ${-a - r}',
        'x=$r만',
        'x=${-a}만',
      ], 'x+$a=±$r 이므로 x=${-a + r}, ${-a - r}입니다.');
    }(),
];

List<Map<String, String>> _quadCompleteSquare() => [
  for (var i = 0; i < 50; i++)
    () {
      final half = i - 10;
      final b = 2 * half;
      final c = half * half;
      return _mc(
        'x² ${_sign(b)}x + □ 를 완전제곱식으로 만들 때 □는?',
        1,
        ['$c', '${c + 1}', '${b.abs()}', '${b * b}'],
        'x의 계수 $b의 절반 $half를 제곱하므로 □=$c입니다.',
      );
    }(),
];

// 객관식 보기의 경우 절대로 같은 보기가 생기지 않도록 만들때, 메모리에 주의사항으로 기억해두자.
List<String> _distinct4(String correct, List<String> cands, Random rng) {
  final seen = <String>{correct};
  final res = <String>[correct];
  final shuffled = List<String>.from(cands)..shuffle(rng);
  for (final c in shuffled) {
    final cc = c.trim();
    if (cc.isNotEmpty && !seen.contains(cc)) {
      seen.add(cc);
      res.add(cc);
      if (res.length == 4) break;
    }
  }
  // fallback distinct
  var k = 0;
  while (res.length < 4) {
    final fb = 'x=(${k+10} ± √99)/2';
    if (!seen.contains(fb)) {
      seen.add(fb);
      res.add(fb);
    }
    k++;
  }
  return res;
}

bool _isPerfectSquare(int n) {
  if (n <= 0) return n == 0;
  final s = sqrt(n).floor();
  return s * s == n;
}

/// 이차식 ax²+bx+c=0 표기.
/// - a ≠ 0 필수 (이차방정식)
/// - b=0, c=0 이면 해당 항 생략 (0x, +0 금지)
String _fmtEq(int a, int b, int c) {
  if (a == 0) {
    throw ArgumentError('이차항 계수 a는 0이 될 수 없음 (이차방정식 아님)');
  }
  final aa = a == 1 ? '' : a == -1 ? '-' : '$a';
  String bb = '';
  if (b != 0) {
    final s = b > 0 ? '+' : '-';
    final ab = b.abs();
    bb = ' $s ${ab == 1 ? '' : ab}x';
  }
  String cc = '';
  if (c != 0) {
    final s = c > 0 ? '+' : '-';
    cc = ' $s ${c.abs()}';
  }
  var s =
      '${aa}x²$bb$cc = 0'.replaceAll('  ', ' ').replaceAll('+ -', '- ').replaceAll('- -', '+ ').trim();
  if (s.startsWith('+')) s = s.substring(1);
  return s;
}

/// 다항식 조각 (우변/좌변용, =0 없음). a는 0 가능(일차만), a=b=c=0 이면 상수 0.
String _fmtPoly(int a, int b, int c) {
  final parts = <String>[];
  if (a != 0) {
    if (a == 1) {
      parts.add('x²');
    } else if (a == -1) {
      parts.add('-x²');
    } else {
      parts.add('${a}x²');
    }
  }
  if (b != 0) {
    final ab = b.abs();
    final x = ab == 1 ? 'x' : '${ab}x';
    if (parts.isEmpty) {
      parts.add(b > 0 ? x : '-$x');
    } else {
      parts.add(b > 0 ? '+ $x' : '- $x');
    }
  }
  if (c != 0) {
    if (parts.isEmpty) {
      parts.add('$c');
    } else {
      parts.add(c > 0 ? '+ $c' : '- ${c.abs()}');
    }
  }
  if (parts.isEmpty) return '0';
  return parts.join(' ').replaceAll('  ', ' ');
}

List<Map<String, String>> _quadFormula() {
  final rng = Random(42); // deterministic for reviewability
  final out = <Map<String, String>>[];
  int guard = 0;
  while (out.length < 50 && guard < 2000) {
    guard++;
    // 중등 연습: 계수 과대 방지 (기존 c∈[-1000,1000] → 작은 범위)
    final a = 1 + rng.nextInt(3); // 1..3
    final b = rng.nextInt(25) - 12; // -12..12
    final c = rng.nextInt(41) - 20; // -20..20
    final D = b * b - 4 * a * c;
    // D 상한: √D 계산 부담·표시 크기 제한
    if (D <= 0 || D >= 200 || _isPerfectSquare(D)) continue;
    final eq = _fmtEq(a, b, c);
    final den = 2 * a;
    final mb = -b; // plugged -b value (positive if b neg)
    final correct = 'x = ($mb ± √$D) / $den';
    // plausible wrong formula apps (sign flip of b, denom err, D err, pm flip)
    final cands = <String>[
      'x = (${-mb} ± √$D) / $den', // b sign wrong (i.e. original b not -b)
      'x = ($mb ± √$D) / ${den + 1}', // wrong 2a
      'x = ($mb ± √${D + 4}) / $den', // D miscalc +4
      'x = ($mb ∓ √$D) / $den', // pm sign flip
      'x = ($mb ± √${(D * 2).abs()}) / $den', // D*2 wrong
      if (a == 1) 'x = ($mb ± √$D) / $a', // forgot *2
    ];
    final opts = _distinct4(correct, cands, rng);
    final ansIdx = opts.indexOf(correct) + 1;
    final q = '$eq 의 해는?\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}';
    final expl = '''【기본 원리】
이차방정식 $eq 은 정수 계수로 인수분해가 되지 않습니다.
(D = $D 는 완전제곱수가 아니므로, 두 근은 무리수입니다.)
따라서 근의 공식을 반드시 사용해야 합니다.

왜 공식? (x - r)(x - s) = 0 형태로 인수분해하여 정수 근 r,s 를 바로 찾을 수 없기 때문입니다.
인수분해가 안 되는 전형적인 경우에 공식이 일반적인 해결 도구가 됩니다.

과정:
1. a=$a, b=$b, c=$c
2. 판별식 D = b² - 4ac = $b² - 4×$a×$c = $D (>0 이고 완전제곱 아님)
3. √D = √$D (더 이상 자연수로 간단히 할 수 없음)
4. x = (-b ± √D) / 2a = ($mb ± √$D) / $den

의미: 근의 공식은 모든 이차방정식 ax²+bx+c=0 의 근을 구하는 가장 일반적인 방법입니다.
인수분해, 완전제곱식, 제곱근 이용 등이 통하지 않을 때 필수이며,
D>0, D=0, D<0 모든 경우에 적용 가능합니다 (실근/중근/허근 구분도 D로).

검증: 공식의 유도 과정( ax²+bx+c=0 → a(x + b/2a)² = (b²-4ac)/4a  → ... )을 기억하세요.
대입하여 원래 식에 대입해 0이 되는지 확인할 수 있습니다. 예: 한 근을 대입해 좌변=0 검증.''';
    out.add(_p(q, '$ansIdx', expl));
  }
  return out;
}

List<Map<String, String>> _quadDiscriminant() {
  final rng = Random(99);
  final out = <Map<String, String>>[];
  int guard = 0;
  int forcedZero = 0;
  while (out.length < 50 && guard < 2000) {
    guard++;
    int a = 1 + rng.nextInt(2);
    int b, c, D;
    if (out.length % 5 == 0 && forcedZero < 10) {
      // force D=0 for variety in 판별식 (middle school must see repeated root case)
      final r = rng.nextInt(11) - 5; // small, |2*a*r|<=20 <=30
      b = 2 * a * r;
      c = a * r * r;
      D = 0;
      forcedZero++;
    } else {
      a = 1 + rng.nextInt(2);
      b = rng.nextInt(61) - 30;
      c = rng.nextInt(2001) - 1000;
      D = b * b - 4 * a * c;
    }
    // allow D any sign for variety of 2/1/0 roots
    final eq = _fmtEq(a, b, c);
    // mix question types for depth
    final qtype = out.length % 3;
    late String q;
    late List<String> rawOpts;
    late int ansIdx;
    if (qtype == 0) {
      // # of real roots
      final nRoots = D > 0 ? 2 : (D == 0 ? 1 : 0);
      ansIdx = nRoots == 2 ? 1 : (nRoots == 1 ? 2 : 3);
      rawOpts = ['2개', '1개', '0개', '무수히 많음'];
      q = '$eq 의 실근의 개수는?';
      // explCore not needed (full expl built below)
    } else if (qtype == 1) {
      // D value MC
      final correctD = D;
      rawOpts = [
        '$correctD',
        '${correctD + 2}',
        '${correctD - 3}',
        '${(correctD * 2).abs()}',
      ];
      ansIdx = 1;
      q = '$eq 의 판별식 D의 값은?';
      // explCore not needed (full expl built below)
    } else {
      // sign of D or #roots variant
      final sign = D > 0 ? '양수' : (D == 0 ? '0' : '음수');
      ansIdx = D > 0 ? 1 : (D == 0 ? 2 : 3);
      rawOpts = ['D > 0 (서로 다른 2실근)', 'D = 0 (중근 1개)', 'D < 0 (실근 없음)', 'D의 부호로 판단 불가'];
      q = '$eq 에서 판별식 D의 부호와 실근 상황은?';
      // explCore not needed (full expl built below)
    }
    // ensure 4 distinct opts
    final opts = _distinct4(rawOpts[ansIdx - 1], rawOpts.where((o) => o != rawOpts[ansIdx-1]).toList(), rng);
    // remap ans if shuffled? wait since we put correct first then shuffle no, _distinct4 keeps correct first then adds, but we shuffle inside? Wait fix: we need index after shuffle no, _distinct4 keeps correct at [0] then shuffles? No look: it puts correct[0], then adds from shuffled cands.
    // To get correct ans after, better shuffle the final 4 and find.
    final finalOpts = List<String>.from(opts)..shuffle(rng);
    final realAns = finalOpts.indexOf(rawOpts[ansIdx-1]) + 1;
    final qq = '$q\n1. ${finalOpts[0]}\n2. ${finalOpts[1]}\n3. ${finalOpts[2]}\n4. ${finalOpts[3]}';
    final expl = '''【기본 원리】
이차방정식 $eq 의 판별식 D를 구하고, 그 값이 실근의 개수와 성질을 결정합니다.
D = b² - 4ac (a≠0). 이 값 하나로 근의 존재와 개수를 판별할 수 있습니다.

왜 판별식? 인수분해가 어렵거나 불가능한 경우, 또는 근의 개수만 빠르게 알고 싶을 때 D를 계산하면
근의 공식을 쓰지 않고도 실근 2개 / 중근 1개 / 실근 없음을 즉시 알 수 있습니다.
(그래프가 x축과 몇 점에서 만나는지도 바로 알 수 있음)

과정:
1. a=$a, b=$b, c=$c 로 식 확인
2. D = b² - 4ac = $D 계산
3. D의 부호 판정: ${D > 0 ? 'D>0 → 2개의 서로 다른 실근' : (D == 0 ? 'D=0 → 중근 1개 (반복근)' : 'D<0 → 실근 없음 (복소수 근)')}
4. 필요시 근의 공식으로 실제 근 값 구함 (D>=0 일 때)

의미: D는 이차함수/이차방정식의 핵심 지표. D>0 포물선이 두 점 교차, D=0 접함, D<0 만나지 않음.
실생활 문제(넓이, 속력, 포물선 운동)에서 해의 존재 여부를 D로 미리 판단할 수 있어 유용합니다.

검증: D를 직접 계산해 위 분류에 맞는지 확인. D>=0이면 근의 공식 대입으로 실수 근 1~2개 나오는지 점검 가능.''';
    out.add(_p(qq, '$realAns', expl));
  }
  return out;
}

List<Map<String, String>> _quadParameterFromRoot() => [
  for (var i = 0; i < 50; i++)
    () {
      final root = i % 7 - 3;
      var b = i % 5 - 2;
      if (b == 0) b = 1;
      final k = -(root * root + b * root);
      final left = _fmtEq(1, b, 0).replaceAll(' = 0', ''); // x² ± bx
      return _mc(
        'x=$root가 $left + k = 0의 해일 때 k는?',
        1,
        ['$k', '${k + 1}', '${-k}', '${k - 1}'],
        '대입: $root² + (${b})×$root + k = 0 → k=$k',
      );
    }(),
];

List<Map<String, String>> _quadSumProduct() => [
  for (var i = 0; i < 50; i++)
    () {
      final p = i % 7 - 3;
      final q = i % 5 + 1;
      final sum = p + q;
      final product = p * q;
      final eq = _fmtEq(1, -sum, product);
      return _mc(
        '$eq의 두 근의 합과 곱은?',
        2,
        [
          '합 ${-sum}, 곱 $product',
          '합 $sum, 곱 $product',
          '합 $product, 곱 $sum',
          '합 $sum, 곱 ${-product}',
        ],
        'x²-(합)x+(곱)=0 이므로 합=$sum, 곱=$product입니다.',
      );
    }(),
];

List<Map<String, String>> _quadAreaBasic() => [
  for (var i = 0; i < 50; i++)
    () {
      final height = i % 9 + 3;
      final diff = i % 5 + 1;
      final area = height * (height + diff);
      return _mc(
        '가로가 세로보다 ${diff}cm 긴 직사각형의 넓이가 ${area}cm²입니다. 세로는?',
        2,
        ['${height - 1}cm', '${height}cm', '${height + diff}cm', '${area}cm'],
        '세로를 x라 하면 x(x+$diff)=$area이고 x=$height입니다.',
      );
    }(),
];

List<Map<String, String>> _quadAreaVariation() => [
  for (var i = 0; i < 50; i++)
    () {
      final x = i % 7 + 2;
      final a = i % 4 + 1;
      final b = i % 5 + 2;
      final area = (x + a) * (x + b);
      return _mc(
        '가로 x+$a, 세로 x+$b인 직사각형의 넓이가 $area입니다. x는?',
        2,
        ['${x - 1}', '$x', '${x + 1}', '${x + 2}'],
        '(x+$a)(x+$b)=$area이므로 x=$x입니다.',
      );
    }(),
];

List<Map<String, String>> _quadBorder() => [
  for (var i = 0; i < 50; i++)
    () {
      final x = i % 4 + 1;
      final inner = i + 5;
      final outer = inner + 2 * x;
      return _mc(
        '바깥 한 변 ${outer}cm인 정사각형 안쪽에 폭 xcm의 테두리를 두었습니다. 안쪽 넓이가 ${inner * inner}cm²일 때 x는?',
        2,
        ['${x - 1}cm', '${x}cm', '${x + 1}cm', '${x + 2}cm'],
        '안쪽 한 변은 $outer-2x이고, $outer-2x=$inner입니다.',
      );
    }(),
];

List<Map<String, String>> _quadConsecutive() => [
  for (var i = 0; i < 50; i++)
    () {
      final n = i + 2;
      final product = n * (n + 1);
      return _mc(
        '연속하는 두 자연수의 곱이 $product입니다. 두 수는?',
        3,
        [
          '${n - 2}, ${n - 1}',
          '${n - 1}, $n',
          '$n, ${n + 1}',
          '${n + 1}, ${n + 2}',
        ],
        '작은 수를 x라 하면 x(x+1)=$product이고 x=$n입니다.',
      );
    }(),
];

List<Map<String, String>> _quadNumberRelation() => [
  for (var i = 0; i < 50; i++)
    () {
      final a = i % 9 + 2;
      final b = a + i % 5 + 1;
      return _mc(
        '두 양수의 합이 ${a + b}, 곱이 ${a * b}입니다. 두 수는?',
        1,
        [
          '$a, $b',
          '${a - 1}, ${b + 1}',
          '${a + 1}, ${b - 1}',
          '${a + 2}, ${b + 2}',
        ],
        '한 수를 x라 하면 x(${a + b}-x)=${a * b}입니다.',
      );
    }(),
];

List<Map<String, String>> _quadSpeed() => [
  for (var i = 0; i < 50; i++)
    () {
      final x = (i % 5 + 2) * 10;
      final inc = (i % 3 + 1) * 10;
      final distance = x * (x + inc) ~/ inc;
      return _mc(
        '거리 ${distance}km를 속력 x km/h로 갈 때보다 x+$inc km/h로 가면 1시간 빠릅니다. x는?',
        1,
        ['$x', '${x + 10}', '${x + inc}', '${x * 2}'],
        '$distance/x - $distance/(x+$inc)=1을 만족하는 양수 해는 x=$x입니다.',
      );
    }(),
];

List<Map<String, String>> _quadMotion() => [
  for (var i = 0; i < 50; i++)
    () {
      final t = i + 2;
      final velocity = 5 * t;
      return _mc(
        '높이 h=-5t²+${velocity}t인 물체가 땅에 닿는 시간 t는? (t>0)',
        2,
        ['${t - 1}초', '$t초', '${t + 1}초', '$velocity초'],
        '-5t²+${velocity}t=0이므로 t=0 또는 $t입니다.',
      );
    }(),
];

List<Map<String, String>> _quadIntercepts() => [
  for (var i = 0; i < 50; i++)
    () {
      final p = i % 6 - 2;
      final q = i % 5 + 1;
      final b = -(p + q);
      final c = p * q;
      final yExpr = _fmtEq(1, b, c).replaceAll(' = 0', '');
      final eq = _fmtEq(1, b, c);
      return _mc(
        '이차함수 y=$yExpr의 x절편은?',
        1,
        ['$p, $q', '${-p}, ${-q}', '0, $q', '$p, ${-q}'],
        'x절편은 y=0일 때의 x값이므로 $eq을 풉니다.',
      );
    }(),
];

List<Map<String, String>> _quadMaxMin() => [
  for (var i = 0; i < 50; i++)
    () {
      final sum = (i + 4) * 2;
      final half = sum ~/ 2;
      return _mc('합이 $sum인 두 양수의 곱이 최대가 될 때 두 수는?', 2, [
        '${half - 1}, ${half + 1}',
        '$half, $half',
        '${half - 2}, ${half + 2}',
        '1, ${sum - 1}',
      ], '합이 일정할 때 두 수가 같을수록 곱이 큽니다.');
    }(),
];

List<Map<String, String>> _quadContextRoot() => [
  for (var i = 0; i < 50; i++)
    () {
      final positive = i % 9 + 2;
      final negative = -(i % 5 + 1);
      final b = -(positive + negative);
      final c = positive * negative;
      final eq = _fmtEq(1, b, c);
      return _mc(
        '어떤 길이 x가 $eq을 만족합니다. 길이로 가능한 값은?',
        3,
        ['$negative', '${-positive}', '$positive', '$positive와 $negative 모두'],
        '해는 $positive 또는 $negative이고, 길이는 양수이므로 $positive입니다.',
      );
    }(),
];
