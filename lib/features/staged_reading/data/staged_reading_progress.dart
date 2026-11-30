/// 단계별 훈련 진도 키와 해금. 분야를 키 앞에 붙인다.
library;

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

abstract final class StagedReadingProgress {
  static const track = LessonTrack.stagedReading;

  /// 비문학 훈련소와 같은 장부 칸을 쓴다.
  static const ledgerCategory = StarLedgerCategory.nonfictionLesson;

  static const ledgerLabelKo = '비문학 학습';

  static String chapterKey({required String field, required String unitId}) =>
      '$field|$unitId';

  static String chapterKeyFor(StagedReadingUnit unit) =>
      chapterKey(field: unit.field, unitId: unit.id);

  static String writingDraftKey({
    required String field,
    required String writingId,
  }) => 'staged_reading.writing.$field.$writingId';

  static int chapterNumber(StagedReadingUnit unit) =>
      StagedReadingCatalog.chapterNumber(unit);

  static int? stars(
    LessonMasteryStore store,
    StagedReadingUnit unit,
    LessonStage stage,
  ) => store.bestStars(track, chapterKeyFor(unit), stage);

  static LessonStage quizStage(StagedReadingUnit unit) =>
      unit.isExam ? LessonStage.exam : LessonStage.practice;

  static bool isCleared(LessonMasteryStore store, StagedReadingUnit unit) {
    final stage = quizStage(unit);
    return LessonStarPolicy.canEnterNextConcept(stars(store, unit, stage) ?? 0);
  }

  static bool unitUnlocked(
    LessonMasteryStore store,
    StagedReadingUnit unit, {
    String? adaptiveCueUnitId,
    String? placementStartUnitId,
  }) {
    if (adaptiveCueUnitId != null && adaptiveCueUnitId == unit.id) return true;
    if (placementStartUnitId != null && placementStartUnitId == unit.id) {
      return true;
    }
    // 학년별 추천 출발점과 관계없이 각 단계의 첫 지문은 직접 시작할 수 있다.
    if (StagedReadingCatalog.isFirstRegularUnit(unit)) return true;
    if (store.nonfictionOwned || store.teacherToolsActive) return true;
    final previous = StagedReadingCatalog.previousOf(unit);
    if (previous == null) return true;
    return isCleared(store, previous);
  }

  /// 읽기를 마친 뒤(개념 별 2개 이상)이거나 이용권이 있으면 문제를 연다.
  static bool quizOpen(
    LessonMasteryStore store,
    StagedReadingUnit unit, {
    String? adaptiveCueUnitId,
    String? placementStartUnitId,
  }) {
    if (!unitUnlocked(
      store,
      unit,
      adaptiveCueUnitId: adaptiveCueUnitId,
      placementStartUnitId: placementStartUnitId,
    )) {
      return false;
    }
    if (store.nonfictionOwned) return true;
    if (unit.isExam) return true;
    return LessonStarPolicy.canEnterPractice(
      stars(store, unit, LessonStage.concept) ?? 0,
    );
  }

  static Future<void> recordReadingComplete(
    LessonMasteryStore store,
    StagedReadingUnit unit,
  ) async {
    await store.recordBest(
      track: track,
      chapterKey: chapterKeyFor(unit),
      stage: LessonStage.concept,
      stars: 3,
    );
  }

  static LessonEntryPlan entryPlan(
    LessonMasteryStore store,
    StagedReadingUnit unit,
    LessonStage stage,
  ) {
    final base = lessonEntryPlan(
      store: store,
      track: track,
      levelId: unit.id,
      stage: stage,
    );
    if (stage != LessonStage.concept) return base;
    final tierCost = switch (unit.stage) {
      >= 1 && <= 3 => StarEconomy.stagedReadingStage1To3BlueCost,
      >= 6 => StarEconomy.stagedReadingMiddleBlueCost,
      _ => base.cost,
    };
    final recorded = stars(store, unit, LessonStage.concept);
    final exempt =
        store.nonfictionOwned ||
        (recorded ?? 0) >= 3 ||
        (store.teacherToolsActive && recorded != null);
    return LessonEntryPlan(
      chapterNumber: base.chapterNumber,
      chapterKey: base.chapterKey,
      cost: exempt ? 0 : tierCost,
    );
  }
}
