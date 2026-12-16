import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';

/// 단원·층 해금과 별 단계.
///
/// 사회훈련소와 같이 개념 노트는 [LessonStage.concept], 확인 문제(연습)는
/// [LessonStage.practice], 비문학 실전·총괄은 [LessonStage.exam]이다.
/// 개념 노트를 끝까지 읽으면 개념 별 3개를 받아, 확인 문제와 단계가 겹치지 않는다.
abstract final class NonfictionProgress {
  static const track = LessonTrack.nonfiction;

  static const ledgerCategory = StarLedgerCategory.nonfictionLesson;

  /// 별 장부에 보이는 이름. 카테고리 표기와 같게 둔다.
  static const ledgerLabelKo = '비문학 학습';

  static int? stars(
    LessonMasteryStore store,
    NonfictionUnit unit,
    LessonStage stage,
  ) => store.bestStars(track, unit.id, stage);

  static bool isCleared(LessonMasteryStore store, NonfictionUnit unit) {
    if (unit.kind == NonfictionUnitKind.overview ||
        unit.passageQuestions.isNotEmpty) {
      final value = stars(store, unit, LessonStage.exam) ?? 0;
      return LessonStarPolicy.canEnterNextConcept(value);
    }
    final value = stars(store, unit, LessonStage.practice) ?? 0;
    return LessonStarPolicy.canEnterNextConcept(value);
  }

  static bool unitUnlocked(LessonMasteryStore store, NonfictionUnit unit) =>
      true;

  static bool notesOpen(LessonMasteryStore store, NonfictionUnit unit) =>
      unit.hasNotes;

  static bool checkOpen(LessonMasteryStore store, NonfictionUnit unit) =>
      unit.checkQuestions.isNotEmpty;

  /// 총정리가 아니고, 같은 단원에 기본 문제와 별도 실전문제가 모두 있는 경우만 해당한다.
  static bool requiresPassForFinalPractice(NonfictionUnit unit) =>
      unit.kind == NonfictionUnitKind.philosopher &&
      unit.checkQuestions.isNotEmpty &&
      unit.passageQuestions.isNotEmpty;

  static bool passageOpen(LessonMasteryStore store, NonfictionUnit unit) {
    if (unit.kind == NonfictionUnitKind.overview) {
      return unit.passageQuestions.isNotEmpty || unit.checkQuestions.isNotEmpty;
    }
    if (unit.passageQuestions.isEmpty) return false;
    return !requiresPassForFinalPractice(unit) ||
        store.nonfictionOwned ||
        store.teacherToolsActive;
  }

  static LessonStage stageFor({
    required bool overview,
    required NonfictionLayer? layer,
  }) {
    if (overview) return LessonStage.exam;
    return layer == NonfictionLayer.check
        ? LessonStage.practice
        : LessonStage.exam;
  }

  /// 개념 노트를 끝까지 읽으면 개념 별 3개. 확인 문제 별과는 키를 나누어 쓴다.
  static Future<void> recordNotesComplete(
    LessonMasteryStore store,
    NonfictionUnit unit,
  ) async {
    await store.recordBest(
      track: track,
      chapterKey: unit.id,
      stage: LessonStage.concept,
      stars: 3,
    );
  }

  static LessonEntryPlan entryPlan(
    LessonMasteryStore store,
    NonfictionUnit unit,
    LessonStage stage,
  ) {
    final base = lessonEntryPlan(
      store: store,
      track: track,
      levelId: unit.id,
      stage: stage,
    );
    if (stage != LessonStage.concept) return base;
    final recorded = stars(store, unit, LessonStage.concept);
    final exempt =
        store.nonfictionOwned ||
        (recorded ?? 0) >= 3 ||
        (store.teacherToolsActive && recorded != null);
    return LessonEntryPlan(
      chapterNumber: base.chapterNumber,
      chapterKey: base.chapterKey,
      cost: exempt ? 0 : StarEconomy.nonfictionHighBlueCost,
    );
  }
}
