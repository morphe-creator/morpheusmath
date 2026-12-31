import 'dart:math';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';

/// 입학진단평가 과학(중등). 문항은 중등 과학 학습소(새 23단원) 데이터에서 그때그때 고른다.
///
/// - 중1 → 1~7단원, 중2 → 8~15단원, 중3 → 16~23단원.
/// - 개념대화 · 분류 · 심화 질문 + 표·막대 자료 소통(자료는 지문 칸에 글로).
/// - 단원마다 고르게(levelId = 단원 id) → 통지표에서 약한 단원을 바로 연다.
int? entranceScienceGradeOf(LearnerGradeChoice grade) => switch (grade) {
  LearnerGradeChoice.m1 => 1,
  LearnerGradeChoice.m2 => 2,
  LearnerGradeChoice.m3 => 3,
  _ => null,
};

final _numericChoice = RegExp(r'^[0-9−\-.]');

List<EntranceSessionItem> entranceSciencePool(LearnerGradeChoice grade) {
  if (grade.isElementary) {
    final course = ElemScienceCourses.byGrade(grade.index + 1);
    if (course == null || !course.open) return const [];
    final out = <EntranceSessionItem>[];
    for (final unit in course.units) {
      for (final q in unit.allProblems) {
        if (entranceNeedsUnshownFigure(q.prompt)) continue;
        final reordered = entranceDiagnosticChoices(
          q.choices,
          q.answer,
          Random(q.id.hashCode),
        );
        if (reordered == null) continue;
        final (choices, answer) = reordered;
        out.add(
          EntranceSessionItem(
            levelId: unit.id,
            titleKo: unit.title,
            laneTitle: course.title,
            area: EntranceArea.science,
            kind: EntranceItemKind.mc,
            question: q.isOx ? '맞으면 O, 틀리면 X를 골라요.\n${q.prompt}' : q.prompt,
            choices: choices,
            correctIndex: answer,
            explanation: q.explain,
          ),
        );
      }
    }
    return uniqueEntranceReviewItems(out);
  }
  final g = entranceScienceGradeOf(grade);
  if (g == null) {
    if (grade != LearnerGradeChoice.h1 &&
        grade != LearnerGradeChoice.h2 &&
        grade != LearnerGradeChoice.h3) {
      return const [];
    }
    return [
      for (final course in const ['통합과학1', '통합과학2'])
        for (final id in RevisedScience3F.unitsFor(course))
          for (final q in RevisedScience3F.itemsFor(id))
            EntranceSessionItem(
              levelId: id,
              openId: id,
              titleKo: RevisedScience3F.titleFor(id)!,
              laneTitle: '$course · 공통 기초',
              area: EntranceArea.science,
              kind: EntranceItemKind.mc,
              question: q.choices.first.startsWith('O ·')
                  ? '다음 문장의 옳고 그름을 판단하세요.\n${q.question}'
                  : q.question,
              choices: q.choices,
              correctIndex: q.correctIndex,
              explanation: q.why,
            ),
    ];
  }
  final out = <EntranceSessionItem>[];
  for (final i in sciUnitsOfGrade(g)) {
    for (final q in sciQuizItemsOf(i)) {
      var choices = q.choices;
      var correct = q.correct;
      // 수 보기는 오름차순 그대로, 글 보기는 문항마다 고정 씨앗으로 섞는다.
      if (!choices.every(_numericChoice.hasMatch)) {
        final order = List<int>.generate(choices.length, (k) => k)
          ..shuffle(Random(q.id.hashCode));
        choices = [for (final k in order) q.choices[k]];
        correct = order.indexOf(q.correct);
      }
      out.add(
        EntranceSessionItem(
          levelId: q.unitId,
          openId: q.unitId,
          titleKo: q.unitTitle,
          laneTitle: '중$g 과학 · ${q.kind}',
          area: EntranceArea.science,
          kind: EntranceItemKind.mc,
          question: q.question,
          passage: q.unitId == 'mid_sci_v2_u19' &&
                  q.question == 'C 지점에서 공의 운동 에너지는?'
              ? 'A 지점(높이 20 m)에서 공을 가만히 놓았으며 공기 저항은 무시한다.\n${q.passage ?? ""}'
              : q.passage,
          choices: choices,
          correctIndex: correct,
          explanation: q.explain,
        ),
      );
    }
  }
  return out;
}

List<EntranceSessionItem> selectEntranceScienceItems({
  required LearnerGradeChoice grade,
  required int questionCount,
  required Random random,
  List<EntranceSessionItem>? poolOverride,
}) {
  final pool = uniqueEntranceReviewItems(
    poolOverride ?? entranceSciencePool(grade),
  );
  if (pool.isEmpty) return const [];
  final target = capEntranceQuestionCount(questionCount);
  List<EntranceSessionItem> sample(List<EntranceSessionItem> bank, int count) =>
      count <= 0
      ? const []
      : evenSampleByKey(
          bank,
          keyOf: (item) => item.levelId,
          targetCount: count,
          random: random,
        );

  final first = pool.where((item) => item.levelId.startsWith('SCI1-')).toList();
  final second = pool
      .where((item) => item.levelId.startsWith('SCI2-'))
      .toList();
  if (first.isNotEmpty && second.isNotEmpty) {
    // 원고 순으로만 순환하면 12문항이 모두 통합과학1에서 나갈 수 있다.
    first.shuffle(random);
    second.shuffle(random);
    final left = sample(first, min(first.length, (target + 1) ~/ 2));
    final right = sample(second, min(second.length, target - left.length));
    final selected = [...left, ...right];
    if (selected.length < target) {
      selected.addAll(
        sample(
          pool.where((item) => !selected.contains(item)).toList(),
          target - selected.length,
        ),
      );
    }
    return selected..shuffle(random);
  }
  return sample([...pool]..shuffle(random), target)..shuffle(random);
}
