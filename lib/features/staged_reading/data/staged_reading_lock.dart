import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';

class StagedReadingLockNotice {
  const StagedReadingLockNotice({
    required this.message,
    required this.canOpenWithPass,
  });

  final String message;
  final bool canOpenWithPass;
}

/// 계보와 같은 별 규칙으로 잠금 안내를 만든다. 이용권은 비문학 훈련소와 공유한다.
abstract final class StagedReadingLock {
  static StagedReadingLockNotice? unitNotice({
    required LessonMasteryStore store,
    required StagedReadingUnit unit,
    required int redStars,
    String? adaptiveCueUnitId,
    String? placementStartUnitId,
  }) {
    if (StagedReadingProgress.unitUnlocked(
      store,
      unit,
      adaptiveCueUnitId: adaptiveCueUnitId,
      placementStartUnitId: placementStartUnitId,
    )) {
      return null;
    }
    final passOwned = store.nonfictionOwned;
    final previous = StagedReadingCatalog.previousOf(unit);
    final body = previous == null
        ? '이전 단원을 별 2개 이상으로 클리어하면 이 단원이 열려요.'
        : _previousBody(store, previous);
    return StagedReadingLockNotice(
      message: body +
          _passHint(passOwned, redStars, '모든 단원을 바로 이용할 수 있어요.'),
      canOpenWithPass: !passOwned,
    );
  }

  static StagedReadingLockNotice? quizNotice({
    required LessonMasteryStore store,
    required StagedReadingUnit unit,
    required int redStars,
    String? adaptiveCueUnitId,
    String? placementStartUnitId,
  }) {
    final unitLock = unitNotice(
      store: store,
      unit: unit,
      redStars: redStars,
      adaptiveCueUnitId: adaptiveCueUnitId,
      placementStartUnitId: placementStartUnitId,
    );
    if (unitLock != null) return unitLock;
    if (StagedReadingProgress.quizOpen(store, unit)) return null;
    final stars =
        StagedReadingProgress.stars(store, unit, LessonStage.concept) ?? 0;
    final passOwned = store.nonfictionOwned;
    return StagedReadingLockNotice(
      message: '이 단원의 글을 끝까지 읽고 나면 문제가 열려요.\n'
          '지금 받은 읽기 별: $stars개'
          '${_passHint(passOwned, redStars, '읽기 별과 상관없이 문제를 이용할 수 있어요.')}',
      canOpenWithPass: !passOwned,
    );
  }

  static String _previousBody(
    LessonMasteryStore store,
    StagedReadingUnit previous,
  ) {
    final title = previous.displayTitle;
    if (previous.isExam) {
      final stars = StagedReadingProgress.stars(
            store,
            previous,
            LessonStage.exam,
          ) ??
          0;
      return '이전 「$title」을 별 2개 이상으로 클리어해야 이 단원이 열려요.\n'
          '지금 받은 평가 별: $stars개';
    }
    final stars = StagedReadingProgress.stars(
          store,
          previous,
          LessonStage.practice,
        ) ??
        0;
    return '이전 단원 「$title」의 문제를 별 2개 이상으로 클리어해야 이 단원이 열려요.\n'
        '지금 받은 문제 별: $stars개';
  }

  static String _passHint(bool owned, int redStars, String effect) {
    if (owned) return '';
    final cost = StarEconomy.nonfictionTreePassRedCost;
    return '\n\n또는 만능별 $cost개로 ${NonfictionLabels.treePass}을 열면 $effect\n'
        '지금 가진 만능별: $redStars개';
  }
}
