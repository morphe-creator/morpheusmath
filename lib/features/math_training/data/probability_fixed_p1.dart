import 'dart:math';

import 'package:morpheusmath/features/math_training/data/probability_unit01_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit02_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit03_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit04_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit05_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit06_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit07_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit08_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit09_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit10_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit11_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit12_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit13_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit14_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 신판 확률 고정 문항 디스패처. 이식이 끝난 단원만 가로챈다.
abstract final class ProbabilityFixedP1 {
  static bool handles(String levelId) =>
      levelId == 'M-PR-01' ||
      levelId == 'M-PR-03' ||
      levelId == 'M-PR-04' ||
      levelId == 'M-PR-05' ||
      levelId == 'M-PR-18' ||
      levelId == 'M-PR-06' ||
      levelId == 'M-PR-19' ||
      levelId == 'M-PR-07' ||
      levelId == 'M-PR-10' ||
      levelId == 'M-PR-11' ||
      levelId == 'M-PR-14' ||
      levelId == 'M-PR-16' ||
      levelId == 'M-PR-15' ||
      levelId == 'M-PR-17';

  static List<MathProblem> forLevel(String levelId) => switch (levelId) {
    'M-PR-01' => ProbabilityUnit01FixedP1.all,
    'M-PR-03' => ProbabilityUnit02FixedP1.all,
    'M-PR-04' => ProbabilityUnit03FixedP1.all,
    'M-PR-05' => ProbabilityUnit04FixedP1.all,
    'M-PR-18' => ProbabilityUnit05FixedP1.all,
    'M-PR-06' => ProbabilityUnit06FixedP1.all,
    'M-PR-19' => ProbabilityUnit07FixedP1.all,
    'M-PR-07' => ProbabilityUnit08FixedP1.all,
    'M-PR-10' => ProbabilityUnit09FixedP1.all,
    'M-PR-11' => ProbabilityUnit10FixedP1.all,
    'M-PR-14' => ProbabilityUnit11FixedP1.all,
    'M-PR-16' => ProbabilityUnit12FixedP1.all,
    'M-PR-15' => ProbabilityUnit13FixedP1.all,
    'M-PR-17' => ProbabilityUnit14FixedP1.all,
    _ => const <MathProblem>[],
  };

  /// [count]개를 고르게 섞어 돌려 준다. 객관식 정답 칸도 다시 배치한다.
  static List<MathProblem> round({
    required String levelId,
    required int count,
    required Random random,
  }) {
    if (count <= 0) return const <MathProblem>[];
    final pool = [...forLevel(levelId)];
    if (pool.isEmpty) return const <MathProblem>[];
    pool.shuffle(random);
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count) {
      var problem = pool[i % pool.length];
      if (i >= pool.length) {
        problem = _reshuffleOptions(problem, random);
      }
      out.add(_placeAnswer(problem, random));
      i++;
    }
    return out;
  }

  static MathProblem _reshuffleOptions(MathProblem problem, Random random) {
    return _placeAnswer(problem, random);
  }

  static MathProblem _placeAnswer(MathProblem problem, Random random) {
    final lines = problem.question.split('\n');
    final stem = <String>[];
    final options = <String>[];
    final numbered = RegExp(r'^(\d+)\.\s*(.+)$');
    for (final line in lines) {
      final match = numbered.firstMatch(line);
      if (match == null) {
        if (options.isEmpty) stem.add(line);
        continue;
      }
      options.add(match.group(2)!);
    }
    final index = int.tryParse(problem.answer);
    if (index == null ||
        options.length < 3 ||
        index < 1 ||
        index > options.length) {
      return problem;
    }
    final correct = options[index - 1];
    final rest = <String>[
      for (var i = 0; i < options.length; i++)
        if (i != index - 1) options[i],
    ]..shuffle(random);
    final slot = 1 + random.nextInt(options.length);
    final placed = List<String>.filled(options.length, '');
    placed[slot - 1] = correct;
    var restIndex = 0;
    for (var i = 0; i < placed.length; i++) {
      if (i == slot - 1) continue;
      placed[i] = rest[restIndex];
      restIndex++;
    }
    final question = StringBuffer(stem.join('\n').trimRight());
    for (var i = 0; i < placed.length; i++) {
      question
        ..writeln()
        ..write('${i + 1}. ${placed[i]}');
    }
    return MathProblem(
      question: question.toString(),
      answer: '$slot',
      explanation: problem.explanation,
      hint: problem.hint,
      intermediateSteps: problem.intermediateSteps,
      symbols: problem.symbols,
      horizontalLayout: problem.horizontalLayout,
      answerPrefix: problem.answerPrefix,
      functionExtras: problem.functionExtras,
      geometryExtras: problem.geometryExtras,
      animalCounter: problem.animalCounter,
      fractionShading: problem.fractionShading,
      isOxQuiz: problem.isOxQuiz,
      blackboardPages: problem.blackboardPages,
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
      practiceTypeId: problem.practiceTypeId,
      popupFigureRef: problem.popupFigureRef,
    );
  }
}
