// H-MAT-07 성분 규칙 — aij 표기 (밑줄 없음, 표시 시 aᵢⱼ)
// Run: dart run tool/generate_h_mat_07.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

String _matLabels(List<String> m) =>
    '( ${m[0]}  ${m[1]} )\n( ${m[2]}  ${m[3]} )';

typedef _Rule = ({String rule, int Function(int i, int j) eval});

final _rules = <_Rule>[
  (rule: 'i + j', eval: (i, j) => i + j),
  (rule: 'i + 2j', eval: (i, j) => i + 2 * j),
  (rule: '2i + j', eval: (i, j) => 2 * i + j),
  (rule: '2i - j', eval: (i, j) => 2 * i - j),
  (rule: '3i - j', eval: (i, j) => 3 * i - j),
  (rule: 'i - j + 2', eval: (i, j) => i - j + 2),
  (rule: '2i + 3j - 1', eval: (i, j) => 2 * i + 3 * j - 1),
  (rule: 'i × j', eval: (i, j) => i * j),
  (rule: 'i² + j', eval: (i, j) => i * i + j),
  (rule: '3i + 2j', eval: (i, j) => 3 * i + 2 * j),
];

String _sub(String rule, int i, int j) {
  return switch (rule) {
    'i + j' => '$i + $j',
    'i + 2j' => '$i + ${2 * j}',
    '2i + j' => '${2 * i} + $j',
    '2i - j' => '${2 * i} - $j',
    '3i - j' => '${3 * i} - $j',
    'i - j + 2' => '$i - $j + 2',
    '2i + 3j - 1' => '${2 * i} + ${3 * j} - 1',
    'i × j' => '$i × $j',
    'i² + j' => '$i² + $j',
    '3i + 2j' => '${3 * i} + ${2 * j}',
    _ => rule,
  };
}

Map<String, dynamic> _mc({
  required String stem,
  required String correct,
  required List<String> wrongs,
  required String explanation,
  required Random rng,
}) {
  final seen = <String>{correct};
  final opts = <String>[correct];
  for (final w in wrongs) {
    if (w.trim().isEmpty || !seen.add(w.trim())) continue;
    opts.add(w.trim());
    if (opts.length == 4) break;
  }
  var k = 1;
  while (opts.length < 4) {
    final c = int.tryParse(correct);
    final fb = c != null ? '${c + k}' : 'x$k';
    if (seen.add(fb)) opts.add(fb);
    k++;
    if (k > 40) break;
  }
  opts.shuffle(rng);
  final idx = opts.indexOf(correct) + 1;
  return {
    'question':
        '$stem\n1. ${opts[0]}\n2. ${opts[1]}\n3. ${opts[2]}\n4. ${opts[3]}',
    'answer': '$idx',
    'explanation': explanation,
    'hint': 'aij 규칙에 i(행 번호), j(열 번호)를 1부터 대입하세요.',
  };
}

List<String> _near(int c, Random r, [List<int> extra = const []]) {
  final s = <String>{};
  for (final d in [-4, -3, -2, -1, 1, 2, 3, 4, 5, -5]) {
    s.add('${c + d}');
  }
  for (final e in extra) {
    s.add('$e');
  }
  s.remove('$c');
  final list = s.toList()..shuffle(r);
  return list;
}

List<Map<String, dynamic>> _build(Random rng) {
  final problems = <Map<String, dynamic>>[];
  for (var n = 0; n < 50; n++) {
    final spec = _rules[rng.nextInt(_rules.length)];
    final values = [
      for (var i = 1; i <= 2; i++)
        for (var j = 1; j <= 2; j++) spec.eval(i, j),
    ];
    final kind = n % 5;
    switch (kind) {
      case 0:
        {
          final row = 1 + rng.nextInt(2);
          final col = 1 + rng.nextInt(2);
          final idx = (row - 1) * 2 + (col - 1);
          final ans = values[idx];
          problems.add(_mc(
            stem:
                'aij = ${spec.rule} (i,j는 1부터) 일 때, a$row$col의 값은?',
            correct: '$ans',
            wrongs: _near(ans, rng, values),
            explanation:
                '【aij 대입】\n'
                'a$row$col → i=$row, j=$col\n'
                'a$row$col = ${_sub(spec.rule, row, col)} = $ans',
            rng: rng,
          ));
        }
      case 1:
        {
          final ask = rng.nextInt(4);
          final row = ask ~/ 2 + 1;
          final col = ask % 2 + 1;
          final labels = values.map((v) => '$v').toList();
          labels[ask] = '?';
          final ans = values[ask];
          problems.add(_mc(
            stem:
                'aij = ${spec.rule} (i,j=1,2) 일 때\n'
                'A=${_matLabels(labels)}\n'
                '의 a$row$col는?',
            correct: '$ans',
            wrongs: _near(ans, rng, values),
            explanation:
                '【빈 칸】\n'
                'a$row$col = ${_sub(spec.rule, row, col)} = $ans',
            rng: rng,
          ));
        }
      case 2:
        {
          final sum = values.reduce((a, b) => a + b);
          problems.add(_mc(
            stem: 'aij = ${spec.rule} (i,j=1,2) 일 때, A의 네 수의 합은?',
            correct: '$sum',
            wrongs: _near(sum, rng, [values[0] + values[3], values[0]]),
            explanation:
                '【네 수 합】\n'
                'a11=${values[0]}, a12=${values[1]}, '
                'a21=${values[2]}, a22=${values[3]}\n'
                '합 = $sum',
            rng: rng,
          ));
        }
      case 3:
        {
          final s = values[0] + values[3];
          problems.add(_mc(
            stem:
                'aij = ${spec.rule} (i,j=1,2) 일 때,\n'
                '왼쪽 위와 오른쪽 아래 수의 합(a11+a22)은?',
            correct: '$s',
            wrongs: _near(s, rng, [values[0], values[3], values.reduce((a, b) => a + b)]),
            explanation:
                '【왼쪽 위+오른쪽 아래】\n'
                'a11=${values[0]}, a22=${values[3]}\n'
                '합 = $s',
            rng: rng,
          ));
        }
      default:
        {
          final rowSum = values[0] + values[1];
          problems.add(_mc(
            stem:
                'aij = ${spec.rule} (i,j=1,2) 일 때, 1행 두 수의 합(a11+a12)은?',
            correct: '$rowSum',
            wrongs: _near(rowSum, rng, [values[2] + values[3], values[0]]),
            explanation:
                '【1행 합】\n'
                'a11=${values[0]}, a12=${values[1]} → 합 $rowSum',
            rng: rng,
          ));
        }
    }
  }
  return problems;
}

void main() {
  final rng = Random(20260717);
  final problems = _build(rng);
  final path = 'assets/questions/high/H-MAT-07.json';
  File(path).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
      'id': 'H-MAT-07',
      'grade': 'high',
      'title': 'Lv7. 성분 규칙으로 행렬 채우기',
      'sGradeSeconds': 9.0,
      'defaultCount': 10,
      'answerPrefix': '',
      'symbols': <String>[],
      'multipleChoiceGridLayout': true,
      'note': 'aij 표기(밑줄 없음). UI에서 aᵢⱼ 작은 첨자로 렌더.',
      'problems': problems,
    })}\n',
    encoding: utf8,
  );
  stdout.writeln('Wrote ${problems.length} → $path');
}
