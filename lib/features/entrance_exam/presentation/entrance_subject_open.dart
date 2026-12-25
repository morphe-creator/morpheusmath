import 'dart:async';

import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_course_screen.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_unit_map_screen.dart';
import 'package:morpheusmath/features/science/integration/revised_integrated_science_review_screen.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_unit_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';

/// 통지표에서 약한 영역의 단원을 연다. 없는 ID는 false만 돌리고 기록은 건드리지 않는다.
bool tryOpenEntranceUnit(BuildContext context, String levelId) {
  if (levelId.isEmpty) return false;
  // Exact revised elementary unit, preserving the science course's normal gate.
  for (final course in ElemScienceCourses.all) {
    if (course.open && course.units.any((unit) => unit.id == levelId)) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              ElemScienceCourseScreen(course: course, focusUnitId: levelId),
        ),
      );
      return true;
    }
  }
  final elementarySocial = ElemSocialCourses.unitById(levelId);
  if (elementarySocial != null) {
    unawaited(() async {
      final allowed = await ensureLearningPassUnit(
        context,
        subject: LearningPassSubjects.elemSocial(elementarySocial.grade),
        unitId: elementarySocial.id,
      );
      if (!context.mounted || !allowed) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ElemSocialUnitMapScreen(unit: elementarySocial),
        ),
      );
    }());
    return true;
  }
  final revised = RevisedSocial3F.integratedConceptId(levelId);
  if (revised != null) {
    final plan = socialConceptPlan(revised);
    if (plan == null) return false;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => ElemStepConceptView(
          title: plan.title,
          plan: plan,
          accumulateDialogue: true,
          wrapChoices: true,
          stepPicker: true,
          showRightScale: MediaQuery.sizeOf(routeContext).width >= 620,
          finishLabel: '통지표로 돌아가기',
          onFinish: () => Navigator.of(routeContext).maybePop(),
        ),
      ),
    );
    return true;
  }
  // 중등 사회①·② 단원 `ms1-01` … `ms2-10`: 그 단원 지도 화면을 연다.
  final socUnit = MidSocialCourses.unitById(levelId);
  if (socUnit != null) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MidSocialUnitMapScreen(unit: socUnit),
      ),
    );
    return true;
  }
  // 중등 과학 학습소(새 23단원) 단원 `mid_sci_v2_u01` …: 아래 `mid…` 국어 어휘 경로보다 먼저 본다.
  final sciUnit = sciUnitIndexOf(levelId);
  if (sciUnit != null) {
    MidSciV2UnitScreen.open(context, sciUnit);
    return true;
  }
  if (levelId.startsWith('SCI') && RevisedScience3F.owns(levelId)) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RevisedIntegratedScienceReviewScreen(unitId: levelId),
      ),
    );
    return true;
  }
  // 새 학습소 수학 단원(`elab:<학년>:<대단원 id>`): 그 학년 코스 화면에서 대단원 팝업을 연다.
  if (isEntranceNewLabLevelId(levelId)) {
    final lab = parseEntranceNewLabLevelId(levelId);
    if (lab == null) return false;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ElemCourseScreen(
          grade: lab.grade,
          subject: entranceHighMathSubjectOfLevel(levelId),
          initialUnitId: lab.unit.id,
        ),
      ),
    );
    return true;
  }
  if (findSkillLevel(levelId) != null) {
    context.push(
      '${AppRoutes.mathQuiz}?levelId=${Uri.encodeQueryComponent(levelId)}',
    );
    return true;
  }
  if (NonfictionCatalog.byId(levelId) != null) {
    context.push('${AppRoutes.nonfictionTraining}/quiz/$levelId');
    return true;
  }
  final staged = StagedReadingCatalog.unitOfQuestion(levelId);
  if (staged != null) {
    context.push(
      StagedReadingRoutes.unitOf(
        staged.field,
        staged.id,
        track: StagedReadingTrack.ofStage(staged.stage),
      ),
    );
    return true;
  }
  if (levelId.startsWith('E-GR-')) {
    context.push('${AppRoutes.grammarTraining}/practice?levelId=$levelId');
    return true;
  }
  if (historyWorldById(levelId) != null || levelId.startsWith('HST3-')) {
    context.push('${AppRoutes.historyWorld}/quiz?unit=$levelId&layer=practice');
    return true;
  }
  if (levelId.startsWith('HST1-') || levelId.startsWith('HST2-')) {
    context.push('${AppRoutes.historyTopic}?levelId=$levelId');
    return true;
  }
  if (levelId.startsWith('AV12-')) {
    context.push('${AppRoutes.koreanVocabulary}?scope=elementary&grade=12');
    return true;
  }
  if (levelId.startsWith('MV34-')) {
    // 3·4학년 어휘는 전용 퀴즈 경로가 없어 어휘 나무로 안내한다.
    context.push(AppRoutes.koreanVocabulary);
    return true;
  }
  if (levelId.startsWith('KV-') ||
      levelId.contains('korean') ||
      levelId.startsWith('high') ||
      levelId.startsWith('mid')) {
    context.push(AppRoutes.koreanVocabulary);
    return true;
  }
  return false;
}

/// 영어 단어 테마처럼, 영역 힌트가 있을 때만 여는 경로.
bool tryOpenEntranceUnitForArea(
  BuildContext context,
  String levelId,
  EntranceArea? area,
) {
  if (tryOpenEntranceUnit(context, levelId)) return true;
  if (area == EntranceArea.englishVocab && levelId.isNotEmpty) {
    context.push('${AppRoutes.wordQuiz}?theme=$levelId&count=10');
    return true;
  }
  if (area == EntranceArea.koreanVocab && levelId.isNotEmpty) {
    context.push(AppRoutes.koreanVocabulary);
    return true;
  }
  return false;
}
