import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';

/// 통지표에서 약한 영역의 단원을 연다. 없는 ID는 false만 돌리고 기록은 건드리지 않는다.
bool tryOpenEntranceUnit(BuildContext context, String levelId) {
  if (levelId.isEmpty) return false;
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
    context.push(StagedReadingRoutes.unitOf(staged.field, staged.id, track: StagedReadingTrack.ofStage(staged.stage)));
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
    context.push(AppRoutes.childrenLearning);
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
