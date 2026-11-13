// ignore_for_file: avoid_print

import 'dart:io';

import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

const _sampleCount = 10;

Future<void> main() async {
  final generator = MathProblemGenerator();
  final levels = allSkillLevels
      .where((level) => level.gradeBand == GradeBand.elementary)
      .toList();

  print('초등 문제 품질 감사: ${levels.length}개 레벨 × $_sampleCount문제');
  print('id\t생성\t고유\t중복률\t객관식\tOX\t주관식\t최대질문줄\t긴질문\t빈줄\t최대풀이줄');
  await _flush();

  var empty = 0;
  var longQuestionLevels = 0;
  var duplicateLevels = 0;
  for (final level in levels) {
    print('검사 중: ${level.id}');
    await _flush();
    final problems = generator.generate(level.id, _sampleCount);
    if (problems.isEmpty) empty++;

    final uniqueQuestions = problems
        .map((p) => '${p.question}\u241E${p.answer}\u241E${p.explanation}')
        .toSet()
        .length;
    final duplicateRate = problems.isEmpty
        ? 0.0
        : (1 - uniqueQuestions / problems.length) * 100;
    if (duplicateRate >= 10) duplicateLevels++;

    var multipleChoice = 0;
    var ox = 0;
    var subjective = 0;
    var maxQuestionLines = 0;
    var longQuestions = 0;
    var blankLines = 0;
    var maxExplanationLines = 0;

    for (final problem in problems) {
      final questionLines = _nonEmptyLines(problem.question);
      final explanationLines = _nonEmptyLines(problem.explanation);
      maxQuestionLines = _max(maxQuestionLines, questionLines.length);
      maxExplanationLines = _max(maxExplanationLines, explanationLines.length);
      if (questionLines.any((line) => line.runes.length > 44)) {
        longQuestions++;
      }
      if (problem.question.contains('\n\n')) blankLines++;

      if (problem.isOxQuiz) {
        ox++;
      } else if (multipleChoiceOptionCount(problem) != null) {
        multipleChoice++;
      } else {
        subjective++;
      }
    }
    if (longQuestions > 0) longQuestionLevels++;

    print(
      '${level.id}\t${problems.length}\t$uniqueQuestions\t'
      '${duplicateRate.toStringAsFixed(1)}%\t$multipleChoice\t$ox\t'
      '$subjective\t$maxQuestionLines\t$longQuestions\t$blankLines\t'
      '$maxExplanationLines',
    );
    await _flush();
  }

  print('');
  print('요약: 빈 레벨 $empty개, 중복률 10% 이상 $duplicateLevels개, 긴 질문 포함 $longQuestionLevels개');
  await _flush();
}

Future<void> _flush() => stdout.flush();

List<String> _nonEmptyLines(String value) => value
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .toList();

int _max(int a, int b) => a > b ? a : b;
