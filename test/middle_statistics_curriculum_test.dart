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

  test('중1 통계 열과 진도는 같은 여덟 단계다', () {
    const middle1 = [
      'M-ST-01',
      'M-ST-05',
      'M-ST-06',
      'M-ST-11',
      'M-ST-02',
      'M-ST-03',
      'M-ST-12',
      'M-ST-04',
    ];
    expect(
      middleStatisticsSkillLevels.map((e) => e.id).take(8).toList(),
      middle1,
    );
    expect(middleStatisticsSkillLevels.map((e) => e.id).skip(8).toList(), [
      'M-ST-07',
      'M-ST-08',
      'M-ST-09',
      'M-ST-10',
    ]);
    final lane = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term2,
    ).firstWhere((row) => row.title == '자료의 정리와 해석');
    expect(lane.levelIds, middle1);
    final gradeColumn = allSkillLevels
        .where(
          (level) =>
              level.category == OperationCategory.statistics &&
              level.gradeBand == GradeBand.middle,
        )
        .map((level) => level.id)
        .toList();
    expect(gradeColumn, [
      ...middle1,
      'M-ST-07',
      'M-ST-08',
      'M-ST-09',
      'M-ST-10',
    ]);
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
    final stems = gen.generate('M-ST-11', 36);
    expect(stems.any((p) => p.question.contains('가장 작은')), isTrue);
    expect(stems.any((p) => p.question.contains('자료 개수')), isTrue);
    expect(stems.any((p) => p.question.contains('가장 큰')), isTrue);
    final maxAnswers = stems
        .where((p) => p.question.contains('가장 큰'))
        .map((p) => p.answer)
        .toSet();
    expect(maxAnswers.length, greaterThan(1));

    final bars = gen.generate('M-ST-03', 12);
    for (final p in bars) {
      expect(p.question.contains('이상'), isTrue, reason: p.question);
      expect(p.question.contains('미만'), isTrue, reason: p.question);
      expect(p.question.contains('-'), isFalse, reason: p.question);
    }

    final tables = gen.generate('M-ST-02', 40);
    expect(tables.any((p) => p.question.contains('계급의 크기')), isTrue);
    expect(tables.any((p) => p.question.contains('계급값')), isTrue);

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
      final frequencies = RegExp(r'미만: (\d+)명')
          .allMatches(p.question)
          .map((m) => int.parse(m.group(1)!))
          .toList();
      expect(_hasUniqueMaximum(frequencies), isTrue, reason: p.question);
    }

    for (final p in gen.generate('M-ST-03', 240)) {
      if (!p.question.contains('도수가 가장 큰 구간')) continue;
      final frequencies = RegExp(r'미만: (■+)')
          .allMatches(p.question)
          .map((m) => m.group(1)!.length)
          .toList();
      expect(_hasUniqueMaximum(frequencies), isTrue, reason: p.question);
    }

    for (final p in gen.generate('M-ST-12', 240)) {
      if (!p.question.contains('도수가 가장 큰 계급값')) continue;
      final frequencies = RegExp(r'\d+: (\d+)')
          .allMatches(p.question)
          .map((m) => int.parse(m.group(1)!))
          .toList();
      expect(_hasUniqueMaximum(frequencies), isTrue, reason: p.question);
    }
  });

  test('상대도수 비교 문제는 같은 값이면 정답 선택지가 생기지 않는다', () {
    final gen = MiddleStatisticsProblemGenerator(random: Random(20261020));
    final problems = gen.generate('M-ST-04', 240).where(
      (p) => p.question.contains('상대도수가 더 큰 반'),
    );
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
