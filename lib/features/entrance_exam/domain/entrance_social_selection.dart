import 'dart:math';
import 'entrance_social_diagnostic_materials.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/integration/mid_soc_quiz_pool.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';

/// 입학진단평가 사회(중등). 문항은 중등 사회 학습소(사회①·② 20단원) 5지선다를 4지선다로 줄여 고른다.
///
/// - 중1 → 사회① 10단원, 중2·중3 → 사회①·② 20단원(사회①·② 반씩).
/// - 단원마다 고르게(levelId = 단원 id `ms1-01` …) → 통지표에서 약한 단원을 바로 연다.
List<int> entranceSocialCoursesOf(LearnerGradeChoice grade) => switch (grade) {
  LearnerGradeChoice.m1 => const [1],
  LearnerGradeChoice.m2 || LearnerGradeChoice.m3 => const [1, 2],
  _ => const [],
};

List<EntranceSessionItem> entranceSocialPool(LearnerGradeChoice grade) {
  // 초3–6만 해당 학년 교과 문제를 추가한다. 중·고등 출제 범위는 그대로 둔다.
  if (grade.isElementary) {
    final course = ElemSocialCourses.byGrade(grade.index + 1);
    if (course == null || !course.isOpen) return const [];
    final out = <EntranceSessionItem>[];
    for (final unit in course.units) {
      for (final q in unit.problems) {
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
            area: EntranceArea.social,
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

  if ([
    LearnerGradeChoice.h1,
    LearnerGradeChoice.h2,
    LearnerGradeChoice.h3,
  ].contains(grade)) {
    return [
      for (final course in RevisedSocial3F.integratedCourses)
        for (final id in RevisedSocial3F.unitsFor(course))
          for (final q in RevisedSocial3F.itemsFor(id))
            if (!entranceSocialDiagnosticImageHold.contains(q.id))
            EntranceSessionItem(
              levelId: id,
              openId: id,
              titleKo: RevisedSocial3F.titleFor(id)!,
              laneTitle: '$course · 공통 기초',
              area: EntranceArea.social,
              kind: EntranceItemKind.mc,
              question: q.prompt,
              passage: entranceSocialDiagnosticPassage(q.id, q.source),
              choices: q.choices,
              correctIndex: q.answerIndex,
              explanation: q.explanation,
            ),
    ];
  }
  final out = <EntranceSessionItem>[];
  for (final c in entranceSocialCoursesOf(grade)) {
    final course = MidSocialCourses.byCourse(c);
    if (course == null) continue;
    for (final u in course.units) {
      for (final q in MidSocQuizPool.itemsOfUnit(u)) {
        out.add(
          EntranceSessionItem(
            levelId: u.id,
            openId: u.id,
            titleKo: '${course.title} ${u.number}. ${u.title}',
            laneTitle: '중등 ${course.title} · ${u.code}',
            area: EntranceArea.social,
            kind: EntranceItemKind.mc,
            question: q.question,
            choices: q.choices,
            correctIndex: q.correctIndex,
            explanation: q.explain,
          ),
        );
      }
    }
  }
  return out;
}

List<EntranceSessionItem> selectEntranceSocialItems({
  required LearnerGradeChoice grade,
  required int questionCount,
  required Random random,
  List<EntranceSessionItem>? poolOverride,
}) {
  final pool = poolOverride ?? entranceSocialPool(grade);
  if (pool.isEmpty) return const [];
  // 단원 순서를 섞고 사회①·②를 번갈아 놓아, 12문항이 앞 단원에만 몰리지 않게 한다.
  final byCourse = <String, List<String>>{};
  for (final item in pool) {
    final revised = RevisedSocial3F.integratedConceptId(item.levelId);
    final course =
        revised?.split('-').first ??
        (item.levelId.length >= 3
            ? item.levelId.substring(0, 3)
            : item.levelId);
    final ids = byCourse.putIfAbsent(course, () => <String>[]);
    if (!ids.contains(item.levelId)) ids.add(item.levelId);
  }
  final lanes = [
    for (final ids in byCourse.values) [...ids]..shuffle(random),
  ];
  final order = <String>[];
  for (var i = 0; lanes.any((l) => i < l.length); i++) {
    for (final l in lanes) {
      if (i < l.length) order.add(l[i]);
    }
  }
  final rank = {for (var i = 0; i < order.length; i++) order[i]: i};
  final ordered = [...pool]
    ..sort((a, b) => rank[a.levelId]!.compareTo(rank[b.levelId]!));
  return evenSampleByKey(
    ordered,
    keyOf: (item) => item.levelId,
    targetCount: capEntranceQuestionCount(questionCount),
    random: random,
  );
}
