import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

class StagedReadingLockNotice {
  const StagedReadingLockNotice({
    required this.message,
    required this.canOpenWithPass,
  });

  final String message;
  final bool canOpenWithPass;
}

/// 단계별 독해는 읽기·단원 문제·통합 평가에 별도 이용권 잠금이 없다.
abstract final class StagedReadingLock {
  static StagedReadingLockNotice? unitNotice({
    required LessonMasteryStore store,
    required StagedReadingUnit unit,
    required int redStars,
    String? adaptiveCueUnitId,
    String? placementStartUnitId,
  }) => null;

  static StagedReadingLockNotice? quizNotice({
    required LessonMasteryStore store,
    required StagedReadingUnit unit,
    required int redStars,
    String? adaptiveCueUnitId,
    String? placementStartUnitId,
  }) => null;
}
