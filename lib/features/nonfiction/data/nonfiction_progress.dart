import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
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

  static bool unitUnlocked(LessonMasteryStore store, NonfictionUnit unit) {
    if (store.nonfictionOwned || store.teacherToolsActive) return true;
    if (NonfictionCatalog.chapterNumber(unit.id) <= 1) return true;
    final previous = NonfictionCatalog.previousOf(unit.id);
    if (previous == null) return true;
    return isCleared(store, previous);
  }

  static bool notesOpen(LessonMasteryStore store, NonfictionUnit unit) =>
      unit.hasNotes && unitUnlocked(store, unit);

  /// 확인 문제 = 연습 층. 개념 별 2개 전(또는 이용권 없음)에는 열리지 않는다.
  static bool checkOpen(LessonMasteryStore store, NonfictionUnit unit) {
    if (unit.checkQuestions.isEmpty) return false;
    if (!unitUnlocked(store, unit)) return false;
    if (store.nonfictionOwned) return true;
    return LessonStarPolicy.canEnterPractice(
      stars(store, unit, LessonStage.concept) ?? 0,
    );
  }

  /// 비문학 실전 = 실전 층. 확인(연습) 별 2개 이상, 확인이 없으면 단원만 열려 있으면 된다.
  static bool passageOpen(LessonMasteryStore store, NonfictionUnit unit) {
    if (unit.passageQuestions.isEmpty &&
        unit.kind != NonfictionUnitKind.overview) {
      return false;
    }
    if (!unitUnlocked(store, unit)) return false;
    if (store.nonfictionOwned) return true;
    if (unit.checkQuestions.isEmpty ||
        unit.kind == NonfictionUnitKind.overview) {
      return true;
    }
    return LessonStarPolicy.canEnterExam(
      stars(store, unit, LessonStage.practice) ?? 0,
    );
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
