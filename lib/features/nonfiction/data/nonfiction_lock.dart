import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_progress.dart';

/// 비문학 훈련소에서 잠긴 버튼을 눌렀을 때 안내할 대상.
enum NonfictionLockTarget { unit, notes, check, passage }

/// 해금 조건 문구와 트리자유이용권으로 열 수 있는지.
class NonfictionLockNotice {
  const NonfictionLockNotice({
    required this.message,
    required this.canOpenWithPass,
  });

  final String message;
  final bool canOpenWithPass;
}

/// 마지막 실전문제의 이용권 안내.

abstract final class NonfictionLock {
  static NonfictionLockNotice? notice({
    required LessonMasteryStore store,
    required NonfictionUnit unit,
    required NonfictionLockTarget target,
    required int redStars,
  }) {
    if (target != NonfictionLockTarget.passage ||
        !NonfictionProgress.requiresPassForFinalPractice(unit) ||
        NonfictionProgress.passageOpen(store, unit)) {
      return null;
    }
    final cost = StarEconomy.nonfictionTreePassRedCost;
    return NonfictionLockNotice(
      message:
          '별도로 제공되는 마지막 실전문제는 비문학 학습 자유이용권으로 풀 수 있어요.\n\n'
          '이용권 가격: 만능별 $cost개\n지금 가진 만능별: $redStars개',
      canOpenWithPass: true,
    );
  }
}
