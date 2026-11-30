import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

List<String> _mcOptions(String question) {
  final options = <String>[];
  for (final line in question.split('\n')) {
    final m = RegExp(r'^(\d+)\.\s*(.+)$').firstMatch(line.trim());
    if (m != null) options.add(m.group(2)!);
  }
  return options;
}

void main() {
  const noSol = '해가 없다';
  const infSol = '해가 무수히 많다';

  test('M-EQ-14 문제는 특수해 두 보기와 x = a 두 보기가 있는 4지선다이다', () {
    final eq = MiddleEquationGenerator();
    final problems = eq.generate('M-EQ-14', 40);
    expect(problems.length, 40);
    for (final p in problems) {
      final opts = _mcOptions(p.question);
      expect(opts, hasLength(4), reason: p.question);
      expect(opts.toSet().length, 4, reason: '중복 보기: $opts');
      expect(opts, contains(noSol), reason: p.question);
      expect(opts, contains(infSol), reason: p.question);
      final xs = opts.where((o) => o.startsWith('x = ')).toList();
      expect(xs, hasLength(2), reason: '$opts');
      for (final x in xs) {
        expect(x, matches(RegExp(r'^x = (−|-)?\d+$')), reason: x);
      }
      final ans = int.tryParse(p.answer.trim());
      expect(ans, isNotNull, reason: p.answer);
      expect(ans, inInclusiveRange(1, 4), reason: p.answer);
      expect(opts[ans! - 1], isIn(opts));
      expect(p.explanation, isNotEmpty, reason: p.question);
      expect(multipleChoiceOptionCount(p), 4, reason: p.question);
      expect(hidesAnswerInputTabs(p), isTrue, reason: p.question);
      expect(p.question, isNot(contains('모든 수 또는 해 없음')));
    }
  });

  test('여러 시드에서 유일해·해가 없다·해가 무수히 많다를 모두 만든다', () {
    final counts = <String, int>{'unique': 0, 'none': 0, 'inf': 0};
    for (var seed = 1; seed <= 8; seed++) {
      final eq = MiddleEquationGenerator(random: Random(seed * 97 + 13));
      final problems = eq.generate('M-EQ-14', 30);
      expect(problems.length, 30, reason: 'seed $seed');
      for (final p in problems) {
        final opts = _mcOptions(p.question);
        final idx = int.parse(p.answer.trim());
        final chosen = opts[idx - 1];
        if (chosen == noSol) {
          counts['none'] = counts['none']! + 1;
        } else if (chosen == infSol) {
          counts['inf'] = counts['inf']! + 1;
        } else if (chosen.startsWith('x = ')) {
          counts['unique'] = counts['unique']! + 1;
        } else {
          fail('예상치 못한 정답 보기: $chosen\n${p.question}');
        }
      }
    }
    final total = counts.values.reduce((a, b) => a + b);
    expect(counts['unique']! / total, inInclusiveRange(0.25, 0.65),
        reason: '$counts');
    expect(counts['none']!, greaterThan(0), reason: '$counts');
    expect(counts['inf']!, greaterThan(0), reason: '$counts');
    expect(
      counts.keys.where((k) => counts[k]! > 0).toSet(),
      containsAll({'unique', 'none', 'inf'}),
    );
  });
}
