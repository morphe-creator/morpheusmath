import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

List<String> _options(String question) {
  final lines = question.split('\n').skip(1);
  final options = <String>[];
  for (final line in lines) {
    final match = RegExp(r'^(\d+)\.\s*(.*)$').firstMatch(line.trim());
    if (match == null) continue;
    options.add(match.group(2)!);
  }
  return options;
}

String _correctOption(MathProblem problem) {
  final options = _options(problem.question);
  final index = int.parse(problem.answer) - 1;
  return options[index];
}

int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x == 0 ? 1 : x;
}

bool _squareFree(int n) {
  if (n <= 1) return false;
  var rest = n;
  var p = 2;
  while (p * p <= rest) {
    if (rest % (p * p) == 0) return false;
    if (rest % p == 0) {
      rest ~/= p;
      if (rest % p == 0) return false;
    }
    p = p == 2 ? 3 : p + 2;
  }
  return true;
}

({int mb, int coef, int rad, int den}) _parseReducedRoot(String text) {
  final match = RegExp(
    r'x = \(([−-]?)(\d+) ± (?:(\d+)√|√)(\d+)\)(?: / (\d+))?',
  ).firstMatch(text);
  expect(match, isNotNull, reason: text);
  final sign = match!.group(1) == '' ? 1 : -1;
  final mb = sign * int.parse(match.group(2)!);
  final coef = match.group(3) == null ? 1 : int.parse(match.group(3)!);
  final rad = int.parse(match.group(4)!);
  final den = match.group(5) == null ? 1 : int.parse(match.group(5)!);
  return (mb: mb, coef: coef, rad: rad, den: den);
}

({int mb, int coef, int rad, int den}) _expectedRoot(int a, int b, int c) {
  final discriminant = b * b - 4 * a * c;
  var square = 1;
  var rest = discriminant;
  var p = 2;
  while (p * p <= rest) {
    final sq = p * p;
    while (rest % sq == 0) {
      rest ~/= sq;
      square *= p;
    }
    p = p == 2 ? 3 : p + 2;
  }
  var mb = -b;
  var coef = square;
  var den = 2 * a;
  final divisor = _gcd(_gcd(mb, coef), den);
  mb ~/= divisor;
  coef ~/= divisor;
  den ~/= divisor;
  return (mb: mb, coef: coef, rad: rest, den: den);
}

(int, int, int)? _parseQuad(String question) {
  final stem = question.split('\n').first.replaceAll('의 해는?', '').trim();
  final match = RegExp(
    r'^(?:(\d+)x²|x²)(?:\s*([+\-−])\s*(\d*)x)?(?:\s*([+\-−])\s*(\d+))?\s*=\s*0$',
  ).firstMatch(stem);
  if (match == null) return null;
  final a = match.group(1) == null ? 1 : int.parse(match.group(1)!);
  var b = 0;
  if (match.group(2) != null) {
    final mag = match.group(3) == null || match.group(3)!.isEmpty
        ? 1
        : int.parse(match.group(3)!);
    b = match.group(2) == '+' ? mag : -mag;
  }
  var c = 0;
  if (match.group(4) != null) {
    final mag = int.parse(match.group(5)!);
    c = match.group(4) == '+' ? mag : -mag;
  }
  return (a, b, c);
}

int _positiveRoot(int d, int hyp) {
  for (var x = 1; x < hyp; x++) {
    final other = x + d;
    if (x * x + other * other == hyp * hyp) return x;
  }
  fail('거리 $hyp, 속력 차 $d에서 양의 속력을 찾지 못함');
}

void main() {
  test('M-QUAD-19 gives 30 items and the choice matches recomputed x', () {
    final problems = MiddleEquationGenerator(random: Random(19)).generate(
      'M-QUAD-19',
      30,
    );
    expect(problems, hasLength(30));
    for (final problem in problems) {
      final options = _options(problem.question);
      expect(options.toSet(), hasLength(4), reason: problem.question);
      final correct = _correctOption(problem);
      expect(options.where((o) => o == correct), hasLength(1));

      final right = RegExp(
        r'시속 (\d+)km 빨라.*거리가 (\d+)km',
      ).firstMatch(problem.question);
      final trip = RegExp(
        r'\(x−(\d+)\)시간 달려 (\d+)km',
      ).firstMatch(problem.question);
      final drop = RegExp(
        r'높이 (\d+)m에서.*?높이가 (\d+)−5t²',
      ).firstMatch(problem.question);
      if (right != null) {
        final speed = _positiveRoot(
          int.parse(right.group(1)!),
          int.parse(right.group(2)!),
        );
        expect(correct, '시속 ${speed}km', reason: problem.question);
      } else if (trip != null) {
        final gap = int.parse(trip.group(1)!);
        final distance = int.parse(trip.group(2)!);
        int? found;
        for (var x = gap + 1; x < 40; x++) {
          if (x * (x - gap) == distance) found = x;
        }
        expect(found, isNotNull, reason: problem.question);
        expect(correct, '$found', reason: problem.question);
      } else if (drop != null) {
        final height = int.parse(drop.group(1)!);
        expect(int.parse(drop.group(2)!), height);
        expect(height % 5, 0);
        final t2 = height ~/ 5;
        final t = _isqrt(t2);
        expect(t * t, t2, reason: problem.question);
        expect(correct, '$t초', reason: problem.question);
      } else {
        fail('M-QUAD-19 문제 꼴을 읽지 못함: ${problem.question}');
      }
      expect(problem.explanation.contains('D/x'), isFalse);
      expect(problem.question.contains('km/h로'), isFalse);
    }
  });

  test('equation line choices are distinct and explanations stay clean', () {
    final ids = <String>[
      for (var n = 1; n <= 18; n++) 'M-EQ-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 19; n++) 'M-INEQ-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 28; n++) 'M-QUAD-${n.toString().padLeft(2, '0')}',
    ];
    final failures = <String>[];
    final seen = <String>{};
    for (var seed = 0; seed < 20; seed++) {
      for (final id in ids) {
        if (seen.contains(id)) continue;
        final raw = MiddleEquationGenerator(random: Random(seed)).generate(
          id,
          10,
        );
        if (raw.length != 10) {
          seen.add(id);
          failures.add('$id seed $seed length ${raw.length}');
          continue;
        }
        final problems = HighGeometryExplanation.applyWhereAppropriate(raw);
        for (final problem in problems) {
          final options = _options(problem.question);
          if (options.isNotEmpty) {
            final index = int.tryParse(problem.answer);
            final distinct = options.toSet().length == 4 && options.length == 4;
            final once = index != null &&
                index >= 1 &&
                index <= options.length &&
                options.where((option) => option == options[index - 1]).length ==
                    1;
            if (!distinct || !once) {
              seen.add(id);
              failures.add(
                '$id seed $seed choices ${options.length}/${options.toSet().length} answer ${problem.answer}',
              );
              break;
            }
          }
          final explanation = problem.explanation;
          final badFormula = explanation.contains('나눠지는 수')
              ? 'remainder'
              : explanation.contains('문제에 맞는 공식을 고른 뒤')
                  ? 'placeholder'
                  : explanation.contains('not sq')
                      ? 'not sq'
                      : explanation.contains('calc')
                          ? 'calc'
                          : RegExp(r'-\d²').hasMatch(explanation)
                              ? 'ascii-square'
                              : '';
          if (badFormula.isNotEmpty) {
            seen.add(id);
            final body = explanation.contains('【이 문제 풀이】')
                ? explanation.split('【이 문제 풀이】').last.trim()
                : explanation;
            final brief = body.length > 180 ? body.substring(0, 180) : body;
            failures.add('$id seed $seed $badFormula\n$brief');
            break;
          }
        }
      }
    }
    expect(failures, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('M-QUAD-10 answers are reduced and have one correct value', () {
    final problems = MiddleEquationGenerator(random: Random(10)).generate(
      'M-QUAD-10',
      40,
    );
    expect(problems, hasLength(40));
    for (final problem in problems) {
      final options = _options(problem.question);
      expect(options.any((option) => option.contains('∓')), isFalse);
      final correct = _correctOption(problem);
      final parsed = _parseReducedRoot(correct);
      expect(_squareFree(parsed.rad), isTrue, reason: correct);
      expect(_gcd(_gcd(parsed.mb, parsed.coef), parsed.den), 1, reason: correct);
      final coeffs = _parseQuad(problem.question);
      expect(coeffs, isNotNull, reason: problem.question);
      final expected = _expectedRoot(coeffs!.$1, coeffs.$2, coeffs.$3);
      expect(parsed.mb, expected.mb, reason: problem.question);
      expect(parsed.coef, expected.coef, reason: correct);
      expect(parsed.rad, expected.rad, reason: correct);
      expect(parsed.den, expected.den, reason: correct);
      expect(problem.explanation.contains('따라서'), isTrue);
      expect(problem.explanation.contains('야.'), isTrue);
    }
  });

  test('numbers take the right particle and solutions keep every line', () {
    final ids = <String>[
      for (var n = 1; n <= 18; n++) 'M-EQ-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 19; n++) 'M-INEQ-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 28; n++) 'M-QUAD-${n.toString().padLeft(2, '0')}',
    ];
    // 2·4·5·9(이·사·오·구)는 받침 없음, 0·1·3·6·7·8(영·일·삼·육·칠·팔)은 받침 있음.
    // 1·7·8은 ㄹ 받침이라 '로'가 맞다.
    final wrongParticle = <String, RegExp>{
      '받침 없는 수 + 이야': RegExp(r'(?<![0-9./])[0-9]*[2459]이야'),
      '받침 있는 수 + 야': RegExp(r'(?<![0-9./])[0-9]*[013678]야'),
      '받침 없는 수 + 을': RegExp(r'(?<![0-9./])[0-9]*[2459]을(?=$|[\s,.])'),
      '받침 있는 수 + 를': RegExp(r'(?<![0-9./])[0-9]*[013678]를'),
      '받침 없는 수 + 은': RegExp(r'(?<![0-9./])[0-9]*[2459]은(?=$|[\s,.])'),
      '받침 있는 수 + 는': RegExp(r'(?<![0-9./])[0-9]*[013678]는'),
      '0·3·6 + 로': RegExp(r'(?<![0-9./])[0-9]*[036]로(?=$|[\s,.])'),
      '1·2·4·5·7·8·9 + 으로': RegExp(r'(?<![0-9./])[0-9]*[1245789]으로'),
    };
    final header = RegExp(r'^(?:【[^】]*】|\[[^\]]*\])$');
    final failures = <String>[];
    for (var seed = 0; seed < 5; seed++) {
      for (final id in ids) {
        final raw = MiddleEquationGenerator(random: Random(seed * 31 + 7))
            .generate(id, 6);
        final shown = HighGeometryExplanation.applyWhereAppropriate(raw);
        for (var i = 0; i < raw.length; i++) {
          final text = '${shown[i].question}\n${shown[i].explanation}';
          for (final entry in wrongParticle.entries) {
            final m = entry.value.firstMatch(text);
            if (m != null) {
              failures.add('$id seed $seed ${entry.key}: '
                  '${text.substring((m.start - 15).clamp(0, text.length), (m.end + 5).clamp(0, text.length))}');
            }
          }
          if (text.contains(' -') || RegExp(r'[0-9x)]-[0-9x(]').hasMatch(text)) {
            failures.add('$id seed $seed 하이픈 음수');
          }
          // 원래 해설이 여러 줄이면 【이 문제 풀이】도 여러 줄이어야 한다.
          final rawText = raw[i].explanation;
          if (DualPaneText.tryParse(rawText) == null) {
            final rawLines = rawText
                .split('\n')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty && !header.hasMatch(e))
                .length;
            final right = DualPaneText.tryParse(shown[i].explanation)?.right ??
                shown[i].explanation;
            if (rawLines >= 2 && right.contains('【이 문제 풀이】')) {
              var body = right.split('【이 문제 풀이】').last;
              final tip = body.indexOf('【주의사항');
              if (tip >= 0) body = body.substring(0, tip);
              final bodyLines =
                  body.split('\n').where((e) => e.trim().isNotEmpty).length;
              if (bodyLines < rawLines) {
                failures.add('$id seed $seed 풀이 줄 $bodyLines < 원래 $rawLines');
              }
            }
          }
        }
      }
    }
    expect(failures, isEmpty, reason: failures.take(20).join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('elementary equation/expression explanations have no formula placeholder', () {
    final generator = MathProblemGenerator();
    final ids = <String>[
      for (var n = 1; n <= 20; n++) 'E-EQ-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 20; n++) 'E-EX-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 10; n++) 'E-INEQ-${n.toString().padLeft(2, '0')}',
    ];
    final failures = <String>[];
    var checked = 0;
    for (final id in ids) {
      final problems = generator.generate(id, 15);
      for (final p in problems) {
        checked++;
        final e = p.explanation;
        if (e.contains('문제에 맞는 공식') || e.contains('적용공식을 고른다')) {
          failures.add('$id placeholder');
          break;
        }
        if (RegExp(r'(?<![0-9.])1x(?![0-9])').hasMatch(p.question) ||
            p.question.contains('+-') ||
            p.question.contains('+0')) {
          failures.add('$id 표기: ${p.question}');
          break;
        }
      }
    }
    expect(checked, greaterThan(300));
    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}

int _isqrt(int n) {
  var x = 0;
  while ((x + 1) * (x + 1) <= n) {
    x++;
  }
  return x;
}
