import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated_exam.dart';
import 'package:morpheusmath/features/study_plan/data/steady_plan_courses.dart';
import 'package:morpheusmath/features/study_plan/domain/steady_progression_plan.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

/// 일정 진도 과제를 기존 단원 화면 또는 모의시험으로 연다.
void openSteadyPlanTask(BuildContext context, StudyPlanTask task) {
  if (task.kind == StudyTaskKind.review || isSteadyReviewUnitId(task.unitId)) {
    _openReview(context, task);
    return;
  }
  _openNewUnit(context, task);
}

void _openNewUnit(BuildContext context, StudyPlanTask task) {
  final subjectId = task.subjectId;
  final unitId = task.unitId;
  if (subjectId == kHistoryWorldSubjectId) {
    final unit = historyWorldById(unitId);
    final path = unit != null && unit.hasNotes
        ? '${AppRoutes.historyWorld}/notes?unit=${Uri.encodeQueryComponent(unitId)}'
        : '${AppRoutes.historyWorld}/quiz?unit=${Uri.encodeQueryComponent(unitId)}&layer=practice';
    context.push(path);
    return;
  }
  if (subjectId == kSocialIntegrated1SubjectId ||
      subjectId == kSocialIntegrated2SubjectId) {
    final units = SocialIntegratedExam.unitsOfBook(subjectId);
    final hasNotes = units.any((unit) => unit.id == unitId && unit.hasNotes);
    final path = hasNotes
        ? '${AppRoutes.socialIntegrated}/notes?unit=${Uri.encodeQueryComponent(unitId)}'
        : '${AppRoutes.socialIntegrated}/quiz?unit=${Uri.encodeQueryComponent(unitId)}&layer=practice';
    context.push(path);
    return;
  }
  final tree = historyTreeForSubject(subjectId);
  if (tree != null) {
    final levelId = _firstLevelId(unitId);
    if (levelId != null) {
      context.push(
        '${AppRoutes.historyTopic}?levelId=${Uri.encodeQueryComponent(levelId)}',
      );
    } else {
      context.push(AppRoutes.historyTraining);
    }
  }
}

String? _firstLevelId(String zoneId) {
  for (final zone in HistoryForest.zones) {
    if (zone.id != zoneId) continue;
    for (final level in zone.levels) {
      if (level.isPractice) return level.id;
    }
    if (zone.levels.isNotEmpty) return zone.levels.first.id;
  }
  return null;
}

void _openReview(BuildContext context, StudyPlanTask task) {
  final unitIds = decodeSteadyReviewUnitId(task.unitId);
  if (unitIds.isEmpty) return;
  final subjectId = task.subjectId;
  final tree = historyTreeForSubject(subjectId);
  if (tree != null) {
    context.push(AppRoutes.curriculumExam, extra: _scopedHistory(tree, unitIds));
    return;
  }
  if (subjectId == kHistoryWorldSubjectId) {
    context.push(
      AppRoutes.curriculumExam,
      extra: SocialIntegratedExam.setupArgsForUnits(
        titleKo: '$historyWorldLabelKo 누적 복습',
        subtitleKo: '앞에서 배운 단원의 연습문제로 복습합니다.',
        units: historyWorldUnits,
        unitIds: unitIds,
        contentId: 'history-world-steady-review',
        mapRoute: AppRoutes.historyWorld,
      ),
    );
    return;
  }
  if (subjectId == kSocialIntegrated1SubjectId ||
      subjectId == kSocialIntegrated2SubjectId) {
    final course = steadyPlanCourseById(subjectId);
    context.push(
      AppRoutes.curriculumExam,
      extra: SocialIntegratedExam.setupArgsForUnits(
        titleKo: '${course?.titleKo ?? '통합사회'} 누적 복습',
        subtitleKo: '앞에서 배운 단원의 연습문제로 복습합니다.',
        units: SocialIntegratedExam.unitsOfBook(subjectId),
        unitIds: unitIds,
        contentId: 'social-steady-review-$subjectId',
        mapRoute: AppRoutes.socialIntegrated,
      ),
    );
  }
}

CurriculumExamSetupArgs _scopedHistory(
  HistoryTree tree,
  List<String> zoneIds,
) {
  final base = HistoryExam.setupArgs(tree);
  final allowed = zoneIds.toSet();
  return CurriculumExamSetupArgs(
    titleKo: '${tree.titleKo} 누적 복습',
    subtitleKo: '앞에서 배운 소단원을 모의시험으로 복습합니다.',
    theme: base.theme,
    accent: base.accent,
    scopes: [
      for (final scope in base.scopes)
        if (allowed.contains(scope.id)) scope,
    ],
    poolOf: (ids) => HistoryExam.practicePool(tree: tree, zoneIds: ids),
    backdropOf: base.backdropOf,
    category: base.category,
    actionLabel: '${tree.titleKo} 누적 복습',
    contentId: '${base.contentId}-steady-review',
    mapRoute: base.mapRoute,
    onFinished: base.onFinished,
  );
}
