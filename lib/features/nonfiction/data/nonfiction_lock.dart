import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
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

/// 코드에 있는 실제 해금 조건으로 안내 문구를 만든다.
abstract final class NonfictionLock {
  static NonfictionLockNotice? notice({
    required LessonMasteryStore store,
    required NonfictionUnit unit,
    required NonfictionLockTarget target,
    required int redStars,
  }) {
    final passOwned = store.nonfictionOwned;
    switch (target) {
      case NonfictionLockTarget.unit:
      case NonfictionLockTarget.notes:
        if (NonfictionProgress.unitUnlocked(store, unit)) return null;
        return _unitNotice(store, unit, redStars, passOwned);
      case NonfictionLockTarget.check:
        if (NonfictionProgress.checkOpen(store, unit)) return null;
        if (!NonfictionProgress.unitUnlocked(store, unit)) {
          return _unitNotice(store, unit, redStars, passOwned);
        }
        final stars =
            NonfictionProgress.stars(store, unit, LessonStage.concept) ?? 0;
        return NonfictionLockNotice(
          message: '이 단원의 개념 정리를 끝까지 읽고 개념 별 2개 이상을 '
              '받으면 확인 문제가 열려요.\n'
              '지금 받은 개념 별: $stars개'
              '${_passHint(passOwned, redStars, '개념 별과 상관없이 확인 문제를 이용할 수 있어요.')}',
          canOpenWithPass: !passOwned,
        );
      case NonfictionLockTarget.passage:
        final unlocked = NonfictionProgress.unitUnlocked(store, unit);
        final open = NonfictionProgress.passageOpen(store, unit) ||
            (unit.kind == NonfictionUnitKind.overview && unlocked);
        if (open) return null;
        if (!unlocked) {
          return _unitNotice(store, unit, redStars, passOwned);
        }
        final stars =
            NonfictionProgress.stars(store, unit, LessonStage.practice) ?? 0;
        final overview = unit.kind == NonfictionUnitKind.overview;
        final label = overview ? '총괄 문제' : '비문학 실전';
        final subject = overview ? '$label가' : '$label이';
        final object = overview ? '$label를' : '$label을';
        return NonfictionLockNotice(
          message: '이 단원의 확인 문제를 풀어 별 2개 이상을 받으면 '
              '$subject 열려요.\n'
              '지금 받은 확인 별: $stars개'
              '${_passHint(passOwned, redStars, '확인 별과 상관없이 $object 이용할 수 있어요.')}',
          canOpenWithPass: !passOwned,
        );
    }
  }

  static NonfictionLockNotice _unitNotice(
    LessonMasteryStore store,
    NonfictionUnit unit,
    int redStars,
    bool passOwned,
  ) {
    final previous = NonfictionCatalog.previousOf(unit.id);
    final body = previous == null
        ? '이전 단원을 별 2개 이상으로 클리어하면 이 단원이 열려요.'
        : _previousBody(store, previous);
    return NonfictionLockNotice(
      message: body +
          _passHint(
            passOwned,
            redStars,
            '모든 단원을 바로 이용할 수 있어요.',
          ),
      canOpenWithPass: !passOwned,
    );
  }

  static String _previousBody(
    LessonMasteryStore store,
    NonfictionUnit previous,
  ) {
    final title = previous.displayTitle;
    final concept =
        NonfictionProgress.stars(store, previous, LessonStage.concept) ?? 0;
    final practice =
        NonfictionProgress.stars(store, previous, LessonStage.practice) ?? 0;
    final exam =
        NonfictionProgress.stars(store, previous, LessonStage.exam) ?? 0;
    final needsExam = previous.kind == NonfictionUnitKind.overview ||
        previous.passageQuestions.isNotEmpty;
    final examLabel = previous.kind == NonfictionUnitKind.overview
        ? '총괄 문제'
        : '비문학 실전';
    final examObject = previous.kind == NonfictionUnitKind.overview
        ? '$examLabel를'
        : '$examLabel을';
    final examStarLabel = previous.kind == NonfictionUnitKind.overview
        ? '총괄 별'
        : '실전 별';

    if (previous.hasNotes &&
        previous.checkQuestions.isNotEmpty &&
        !LessonStarPolicy.canEnterPractice(concept)) {
      if (concept == 0) {
        return '이전 단원 「$title」의 개념 정리를 먼저 끝까지 읽어야 해요. '
            '그다음 확인 문제를 별 2개 이상으로 클리어하고, $examLabel에서도 '
            '별 2개 이상을 받으면 이 단원이 열려요.\n'
            '지금 받은 개념 별: $concept개';
      }
      return '이전 단원 「$title」의 개념 정리는 아직 별 2개가 되지 않았어요. '
          '개념 정리를 끝까지 읽고, 확인 문제와 $examLabel에서 각각 별 2개 이상을 '
          '받으면 이 단원이 열려요.\n'
          '지금 받은 개념 별: $concept개';
    }

    if (previous.checkQuestions.isNotEmpty &&
        needsExam &&
        !LessonStarPolicy.canEnterExam(practice)) {
      return '이전 단원 「$title」의 확인 문제를 별 2개 이상으로 클리어해야 '
          '$examObject 풀 수 있어요. $examLabel에서 별 2개 이상을 받으면 '
          '이 단원이 열려요.\n'
          '지금 받은 확인 별: $practice개';
    }

    if (needsExam && !LessonStarPolicy.canEnterNextConcept(exam)) {
      return '이전 단원 「$title」의 $examObject 별 2개 이상으로 클리어해야 '
          '이 단원이 열려요.\n'
          '지금 받은 $examStarLabel: $exam개';
    }

    if (!needsExam && !LessonStarPolicy.canEnterNextConcept(practice)) {
      return '이전 단원 「$title」의 확인 문제를 별 2개 이상으로 클리어해야 '
          '이 단원이 열려요.\n'
          '지금 받은 확인 별: $practice개';
    }

    return '이전 단원 「$title」을 별 2개 이상으로 클리어해야 이 단원이 열려요.';
  }

  static String _passHint(bool owned, int redStars, String effect) {
    if (owned) return '';
    final cost = StarEconomy.nonfictionTreePassRedCost;
    return '\n\n또는 만능별 $cost개로 트리자유이용권을 열면 $effect\n'
        '지금 가진 만능별: $redStars개';
  }
}
