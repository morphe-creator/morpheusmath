import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart';

void main() {
  for (final id in ['H-CONT-03', 'H-CONT-05', 'H-CONT-10']) {
    test(
      '$id inserts original continuity types with verified staged solutions',
      () {
        final problems = HighCalculusProblemGenerator(
          random: Random(19),
        ).generate(id, 64);
        final answers = <bool>{};
        var stagedCount = 0;
        for (final (index, problem) in problems.indexed) {
          final staged = parseHorongHint(problem.hint);
          if (index % 8 != 3) {
            expect(staged, isNull);
            continue;
          }
          stagedCount++;
          expect(staged, hasLength(4));
          expect(
            parseHorongHint(
              solutionHintForProblem(
                problem: problem,
                levelId: id,
                problemIndex: index + 1,
              ),
            ),
            staged,
          );
          final stem = problem.question.split('(답: 번호만 1~5)').first;
          final options = RegExp(
            r'^\d\. ([^\n]+)$',
            multiLine: true,
          ).allMatches(problem.question).map((m) => m[1]!).toList();
          expect(options.toSet(), hasLength(5));
          final actual = options[int.parse(problem.answer) - 1];
          final String expected;
          if (id == 'H-CONT-03') {
            final limits = RegExp(
              r'\)\+(\d+)',
            ).allMatches(stem).map((m) => m[1]!).toList();
            expect(limits, hasLength(2));
            expect(limits.first, limits.last);
            expected = 'k=${limits.first}';
          } else if (id == 'H-CONT-05') {
            final c = RegExp(r'²\+(\d+)\(').firstMatch(stem)![1]!;
            final d = RegExp(r'\)\+(\d+)  \(x >').firstMatch(stem)![1]!;
            answers.add(c == d);
            expected = c == d ? c : '이 점의 값만으로는 이을 수 없다.';
          } else {
            final left = RegExp(r'\{ (\d+)  \(x ≤ (\d+)\)').firstMatch(stem)!;
            final right = RegExp(r'(\d+)  \(x ≥ (\d+)\)').firstMatch(stem)!;
            final middle = RegExp(r'k\+(\d*)\(x−(\d+)\)').firstMatch(stem)!;
            final a = int.parse(left[2]!);
            final b = int.parse(right[2]!);
            final m = int.tryParse(middle[1]!) ?? 1;
            expect(int.parse(middle[2]!), a);
            final c = int.parse(left[1]!);
            final d = int.parse(right[1]!);
            final same = c == d - m * (b - a);
            answers.add(same);
            expected = same ? 'k=$c' : '그런 k는 없다.';
          }
          expect(actual, expected);
          expect(problem.explanation, contains(expected));
        }
        expect(stagedCount, 8);
        if (id != 'H-CONT-03') expect(answers, {true, false});
      },
    );
  }
}
