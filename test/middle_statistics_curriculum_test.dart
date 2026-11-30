import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

void main() {
  test('M-ST has 12 levels without range/quartile/boxplot', () {
    expect(middleStatisticsSkillLevels.length, 12);
    final titles = middleStatisticsSkillLevels.map((e) => e.titleKo).join('|');
    expect(titles.contains('범위'), isFalse);
    expect(titles.contains('사분위'), isFalse);
    expect(titles.contains('상자'), isFalse);
    expect(titles.contains('분산'), isTrue);
    expect(titles.contains('표준편차'), isTrue);
  });

  test('중1 자료 정리와 중3 통계(대푯값 포함) 열이 진도와 같다', () {
    expect(
      middleStatisticsSkillLevels.map((e) => e.id).toList(),
      middleStatisticsLevelIds,
    );
    expect(
      middleStatisticsLevelIds.take(6).toList(),
      middle1StatisticsLevelIds,
    );
    expect(
      middleStatisticsLevelIds.skip(6).toList(),
      middle3StatisticsLevelIds,
    );
    final lane = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term2,
    ).firstWhere((row) => row.title == '자료의 정리와 해석');
    expect(lane.levelIds, middle1StatisticsLevelIds);
    final m3 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle3Term2,
    ).firstWhere((row) => row.title == '통계');
    expect(m3.levelIds, middle3StatisticsLevelIds);
    final gradeColumn = allSkillLevels
        .where(
          (level) =>
              level.category == OperationCategory.statistics &&
              level.gradeBand == GradeBand.middle,
        )
        .map((level) => level.id)
        .toList();
    expect(gradeColumn, middleStatisticsLevelIds);
  });

  test('all M-ST-01~12 generate problems with explanations', () {
    final gen = MiddleStatisticsProblemGenerator();
    for (final level in middleStatisticsSkillLevels) {
      final ps = gen.generate(level.id, 8);
      expect(ps.length, greaterThanOrEqualTo(5), reason: level.id);
      for (final p in ps) {
        expect(p.question.trim().isNotEmpty, isTrue, reason: level.id);
        expect(p.answer.trim().isNotEmpty, isTrue, reason: level.id);
        expect(
          p.explanation.trim().length,
          greaterThan(15),
          reason: '${level.id}: ${p.question}',
        );
      }
    }
  });

  test('M-ST-12 도수분포다각형은 보기가 섞이고 계급값 읽기가 있다', () {
    final gen = MiddleStatisticsProblemGenerator(random: Random(12));
    final ps = gen.generate('M-ST-12', 24);
    expect(ps.length, greaterThanOrEqualTo(8));

    String stemOf(String question) {
      final i = question.indexOf('\n1.');
      return i >= 0 ? question.substring(0, i) : question;
    }

    String chosen(MathProblem p) {
      final n = int.parse(p.answer);
      final line = p.question
          .split('\n')
          .firstWhere((row) => row.startsWith('$n. '));
      return line.substring('$n. '.length);
    }

    final stems = ps.map((p) => stemOf(p.question)).toSet();
    expect(stems.length, greaterThanOrEqualTo(5));

    final nameItems = ps.where((p) => p.question.contains('윗변의 중점'));
    expect(nameItems, isNotEmpty);
    for (final p in nameItems) {
      expect(chosen(p), '도수분포다각형');
    }
    final mcAnswers = ps
        .where((p) => p.question.contains('\n1.'))
        .map((p) => p.answer)
        .toSet();
    expect(mcAnswers.length, greaterThan(1));

    final reads = ps.where((p) => p.question.contains('도수가 가장 큰 계급값'));
    expect(reads, isNotEmpty);
    for (final p in reads) {
      final pairs = RegExp(r'(\d+): (\d+)')
          .allMatches(p.question)
          .map((m) => (int.parse(m.group(1)!), int.parse(m.group(2)!)))
          .toList();
      var best = pairs.first;
      for (final pair in pairs) {
        if (pair.$2 > best.$2) best = pair;
      }
      expect(p.answer, '${best.$1}', reason: p.question);
    }
  });

  test('줄기와 잎·히스토그램·상대도수·중앙값이 한 가지로 고정되지 않는다', () {
    final gen = MiddleStatisticsProblemGenerator(random: Random(4));
    final stems = gen.generate('M-ST-11', 72);

    String chosen(MathProblem problem) {
      final number = int.parse(problem.answer);
      final prefix = '$number. ';
      return problem.question
          .split('\n')
          .firstWhere((line) => line.startsWith(prefix))
          .substring(prefix.length);
    }

    List<int> tableData(MathProblem problem) {
      final values = <int>[];
      for (final line in problem.blackboardPages.single.split('\n')) {
        final match = RegExp(r'^\s*(\d+)\s+│\s*(.*)$').firstMatch(line);
        if (match == null) continue;
        final stem = int.parse(match.group(1)!);
        for (final leaf in RegExp(r'\d+').allMatches(match.group(2)!)) {
          values.add(stem * 10 + int.parse(leaf.group(0)!));
        }
      }
      return values;
    }

    final coveredTypes = <String>{};
    for (final problem in stems) {
      expect(problem.multipleChoiceGridLayout, isTrue);
      expect(problem.blackboardPages, hasLength(1));
      expect(problem.question, isNot(contains('줄기 │ 잎')));
      final table = problem.blackboardPages.single;
      expect(table, contains('줄기 │ 잎'));
      expect(table, contains('읽는 법:'));
      final data = tableData(problem);
      expect(data.length, inInclusiveRange(10, 25), reason: table);
      expect(data, orderedEquals([...data]..sort()));
      expect(
        data.map((value) => value ~/ 10).toSet().length,
        greaterThanOrEqualTo(3),
      );

      final answer = chosen(problem);
      final question = problem.question;
      if (question.contains('가장 큰 자료')) {
        coveredTypes.add('max');
        expect(answer, '${data.last}');
      } else if (question.contains('가장 작은 자료')) {
        coveredTypes.add('min');
        expect(answer, '${data.first}');
      } else if (question.contains('자료의 합')) {
        coveredTypes.add('sum');
        final positions = RegExp(r'(\d+)번째').allMatches(question).toList();
        final a = int.parse(positions[0].group(1)!);
        final b = int.parse(positions[1].group(1)!);
        expect(answer, '${data[a - 1] + data[b - 1]}');
      } else if (question.contains('몇 %')) {
        coveredTypes.add('percent');
        expect(data, hasLength(20));
        final bounds = RegExp(r'(\d+) 이상 (\d+) 이하').firstMatch(question)!;
        final low = int.parse(bounds.group(1)!);
        final high = int.parse(bounds.group(2)!);
        final count = data
            .where((value) => value >= low && value <= high)
            .length;
        expect(answer, '${count * 5}%');
      } else if (question.contains('자료의 개수')) {
        coveredTypes.add('range');
        final bounds = RegExp(r'(\d+) 이상 (\d+) 이하').firstMatch(question)!;
        final low = int.parse(bounds.group(1)!);
        final high = int.parse(bounds.group(2)!);
        final count = data
            .where((value) => value >= low && value <= high)
            .length;
        expect(answer, '$count');
      } else {
        coveredTypes.add('nth');
        final order = int.parse(
          RegExp(r'(\d+)번째').firstMatch(question)!.group(1)!,
        );
        expect(answer, '${data[order - 1]}');
      }
    }
    expect(
      coveredTypes,
      containsAll(['max', 'min', 'nth', 'sum', 'range', 'percent']),
    );

    final bars = gen.generate('M-ST-03', 12);
    for (final p in bars) {
      expect(p.question.contains('이상'), isTrue, reason: p.question);
      expect(p.question.contains('미만'), isTrue, reason: p.question);
      expect(p.question.contains('-'), isFalse, reason: p.question);
    }

    final tables = gen.generate('M-ST-02', 40);
    expect(tables.any((p) => p.question.contains('계급의 크기')), isTrue);
    expect(tables.any((p) => p.question.contains('계급값')), isTrue);
    expect(tables.any((p) => p.question.contains('번째로 잘하는')), isTrue);
    for (final problem in tables) {
      expect(problem.blackboardPages, hasLength(1));
      expect(problem.question, isNot(contains('도수(명)')));
      expect(problem.blackboardPages.single, contains('계급'));
      expect(problem.blackboardPages.single, contains('도수(명)'));
      expect(problem.blackboardPages.single, contains('합계'));
    }

    final relatives = gen.generate('M-ST-04', 36);
    expect(relatives.any((p) => p.question.contains('상대도수가 더 큰 반')), isTrue);

    final centers = gen.generate('M-ST-06', 48);
    expect(centers.any((p) => p.explanation.contains('짝수')), isTrue);
    expect(centers.any((p) => p.question.contains('대푯값')), isTrue);
  });

  test('도수가 가장 큰 계급을 묻는 문제는 최댓값이 하나뿐이다', () {
    final gen = MiddleStatisticsProblemGenerator(random: Random(20261020));

    for (final p in gen.generate('M-ST-02', 240)) {
      if (!p.question.contains('도수가 가장 큰 계급')) continue;
      final frequencies = RegExp(r'미만\s*│\s*(\d+)')
          .allMatches(p.blackboardPages.single)
          .map((m) => int.parse(m.group(1)!))
          .toList();
      expect(_hasUniqueMaximum(frequencies), isTrue, reason: p.question);
    }

    for (final p in gen.generate('M-ST-03', 240)) {
      if (!p.question.contains('도수가 가장 큰 구간')) continue;
      final frequencies = RegExp(
        r'미만: (■+)',
      ).allMatches(p.question).map((m) => m.group(1)!.length).toList();
      expect(_hasUniqueMaximum(frequencies), isTrue, reason: p.question);
    }

    for (final p in gen.generate('M-ST-12', 240)) {
      if (!p.question.contains('도수가 가장 큰 계급값')) continue;
      final frequencies = RegExp(
        r'\d+: (\d+)',
      ).allMatches(p.question).map((m) => int.parse(m.group(1)!)).toList();
      expect(_hasUniqueMaximum(frequencies), isTrue, reason: p.question);
    }
  });

  test('도수분포표에서 높은 점수부터 누적해 n번째 학생의 계급을 찾는다', () {
    final gen = MiddleStatisticsProblemGenerator(random: Random(20261126));
    final problems = gen
        .generate('M-ST-02', 120)
        .where((problem) => problem.question.contains('번째로 잘하는'))
        .toList();
    expect(problems, isNotEmpty);

    for (final problem in problems) {
      final rank = int.parse(
        RegExp(r'(\d+)번째로 잘하는').firstMatch(problem.question)!.group(1)!,
      );
      final rows = RegExp(r'(\d+) 이상 (\d+) 미만\s*│\s*(\d+)')
          .allMatches(problem.blackboardPages.single)
          .map(
            (match) => (
              int.parse(match.group(1)!),
              int.parse(match.group(2)!),
              int.parse(match.group(3)!),
            ),
          )
          .toList();
      expect(rows, hasLength(4));

      var accumulated = 0;
      late (int, int, int) expected;
      for (final row in rows.reversed) {
        accumulated += row.$3;
        if (rank <= accumulated) {
          expected = row;
          break;
        }
      }
      final answerNumber = int.parse(problem.answer);
      final answerPrefix = '$answerNumber. ';
      final chosen = problem.question
          .split('\n')
          .firstWhere((line) => line.startsWith(answerPrefix))
          .substring(answerPrefix.length);
      expect(chosen, '${expected.$1} 이상 ${expected.$2} 미만');
    }
  });

  test('상대도수 비교 문제는 같은 값이면 정답 선택지가 생기지 않는다', () {
    final gen = MiddleStatisticsProblemGenerator(random: Random(20261020));
    final problems = gen
        .generate('M-ST-04', 240)
        .where((p) => p.question.contains('상대도수가 더 큰 반'));
    for (final p in problems) {
      expect(p.answer, anyOf('1', '2'), reason: p.question);
    }
  });
}

bool _hasUniqueMaximum(List<int> values) {
  if (values.isEmpty) return false;
  final maximum = values.reduce((a, b) => a > b ? a : b);
  return values.where((value) => value == maximum).length == 1;
}
