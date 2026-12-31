import 'dart:math';
import 'elem_advanced.dart';
import 'elem_choice_order.dart';
import 'elem_coaching.dart';
import 'elem_concept_ox.dart';
import 'elem_course.dart';
import 'elem_hard_relevel_progress.dart';

/// Only register levels whose visible type order was checked against their generator.
class ElemAdvancedTypePlan {
  const ElemAdvancedTypePlan(
    this.slots,
    this.guide, {
    this.coaching,
    this.ox = const [],
  });
  final List<int> slots;
  final List<ElemScreen> guide;
  final ElemCoachingScript? coaching;
  final List<ElemConceptOxItem> ox;
}

abstract final class ElemAdvancedStudy {
  static const assessmentTitle = '응용·심화 소단원 평가';
  static const minAssessmentQuestions = 10;

  static int assessmentQuestionCount(int typeCount) =>
      max(minAssessmentQuestions, typeCount * 2);

  static ElemTree practice(
    ElemTree base,
    ElemAdvancedStep step,
    int type,
    ElemAdvancedTypePlan plan, {
    void Function(String)? onPrompt,
  }) {
    final id = ElemHardRelevelProgress.resolve(
      '${ElemAdvanced.stageId(base.id, step.level.number)}/type-${type + 1}',
    );
    return _tree(
      base,
      id,
      step.typeTitles[type],
      step.seconds,
      ElemStageKind.applied,
      (random, index) {
        final problem = step
            .gen(random, plan.slots[index % plan.slots.length])
            .problem;
        onPrompt?.call(problem.prompt);
        return problem;
      },
    );
  }

  /// 03-10의 원래 저장 키를 직접 사용한다.
  /// 현재 표시 위치 고1-원-01/adv3/type-4는 03-12에 매핑되므로 resolve를 거치지 않는다.
  static ElemTree preservedCircle310Practice(
    ElemTree base,
    ElemAdvancedStep step, {
    required ElemProblem Function(Random random) generate,
    void Function(String)? onPrompt,
  }) => _tree(
    base,
    ElemHardRelevelProgress.circle310ProgressId,
    ElemHardRelevelProgress.circle310Title,
    step.seconds,
    ElemStageKind.applied,
    (random, index) {
      final problem = generate(random);
      onPrompt?.call(problem.prompt);
      return problem;
    },
  );

  static String assessmentId(ElemTree base, ElemAdvancedStep step) =>
      '${ElemAdvanced.stageId(base.id, step.level.number)}/type-final';

  static ElemTree assessment(ElemTree base, ElemAdvancedStep step) => _tree(
    base,
    assessmentId(base, step),
    assessmentTitle,
    step.seconds,
    ElemStageKind.finalAssessment,
    (random, index) => step.gen(random, index).problem,
    questionCount: assessmentQuestionCount(step.typeTitles.length),
  );

  // Keep every registered type in the exam even when a normal session's
  // duplicate filter would advance to a different generator slot.
  static List<ElemProblem> assessmentSet(
    Random random,
    ElemAdvancedStep step,
    List<ElemAdvancedTypePlan> plans, {
    Set<String> practicePrompts = const {},
  }) {
    if (plans.isEmpty || plans.any((plan) => plan.slots.isEmpty)) {
      throw ArgumentError(
        'Assessment requires a generator slot for each type.',
      );
    }
    final perType = [
      for (final plan in plans) plan.slots.toList()..shuffle(random),
    ]..shuffle(random);
    final order = [
      for (var i = 0; i < assessmentQuestionCount(perType.length); i++)
        perType[i % perType.length][(i ~/ perType.length) %
            perType[i % perType.length].length],
    ]..shuffle(random);
    final seen = <String>{};
    return [
      for (final slot in order)
        _unique(random, step, slot, seen, practicePrompts),
    ];
  }

  static ElemProblem _unique(
    Random random,
    ElemAdvancedStep step,
    int slot,
    Set<String> seen,
    Set<String> practicePrompts,
  ) {
    ElemProblem? unusedInExam;
    late ElemProblem candidate;
    for (var attempt = 0; attempt < 48; attempt++) {
      candidate = step.gen(random, slot).problem;
      if (seen.contains(candidate.prompt)) continue;
      if (!practicePrompts.contains(candidate.prompt)) {
        seen.add(candidate.prompt);
        return elemOrderChoices(candidate, choiceSeed: nextHardDbChoiceSeed());
      }
      unusedInExam ??= candidate;
    }
    // A small generator pool must not drop a type or shorten the assessment.
    final fallback = unusedInExam ?? candidate;
    seen.add(fallback.prompt);
    return elemOrderChoices(fallback, choiceSeed: nextHardDbChoiceSeed());
  }

  static ElemTree _tree(
    ElemTree base,
    String id,
    String label,
    double seconds,
    ElemStageKind kind,
    ElemGen gen, {
    int questionCount = 10,
  }) => ElemTree(
    id: id,
    title: base.title,
    cycle: ElemCycle.applied,
    achievementCodes: const [],
    summary: '',
    screens: const [],
    stages: [
      ElemStage(
        id: id,
        kind: kind,
        title: label,
        seconds: seconds,
        typeId: id,
        gen: gen,
        questionCount: questionCount,
      ),
    ],
  );
}
