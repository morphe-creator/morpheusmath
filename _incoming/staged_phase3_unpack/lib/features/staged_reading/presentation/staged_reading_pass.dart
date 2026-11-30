import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/widgets/study_lock_dialog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_lock.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';

Future<bool> stagedReadingBuyPass(WidgetRef ref, BuildContext context) async {
  final store = ref.read(lessonMasteryStoreProvider);
  if (store.nonfictionOwned) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('비문학 훈련소 트리자유이용권을 이용 중이에요.')),
      );
    }
    return true;
  }
  const cost = StarEconomy.nonfictionTreePassRedCost;
  final red = ref.read(gamificationRepositoryProvider).redStars;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('비문학 훈련소 트리자유이용권'),
      content: Text(
        '만능별 $cost개로 비문학 훈련소 트리자유이용권을 엽니다.\n'
        '철학 계보와 단계별 훈련의 문제를 이용할 때 하늘별이 차감되지 않습니다.\n'
        '지금 가진 만능별: $red개',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('닫기'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('열기'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;
  final bought = await ref
      .read(lessonMasteryStoreProvider)
      .purchaseNonfictionTree(ref.read(gamificationRepositoryProvider));
  ref.invalidate(gamificationRepositoryProvider);
  ref.invalidate(lessonMasteryStoreProvider);
  if (!context.mounted) return bought;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        bought
            ? '비문학 훈련소 트리자유이용권을 열었어요. 문제를 이용할 때 하늘별이 차감되지 않습니다.'
            : '만능별이 모자랍니다. $cost개가 필요해요.',
      ),
    ),
  );
  return bought;
}

Future<bool> stagedReadingOpenOrLock({
  required BuildContext context,
  required WidgetRef ref,
  required StagedReadingUnit unit,
  required bool quiz,
  required Future<void> Function() open,
}) async {
  final store = ref.read(lessonMasteryStoreProvider);
  final red = ref.read(gamificationRepositoryProvider).redStars;
  final notice = quiz
      ? StagedReadingLock.quizNotice(store: store, unit: unit, redStars: red)
      : StagedReadingLock.unitNotice(store: store, unit: unit, redStars: red);
  if (notice == null) {
    await open();
    return true;
  }
  final buy = await StudyLockDialog.show(
    context,
    title: '해금 조건',
    message: notice.message,
    confirmLabel: '닫기',
    actionLabel: notice.canOpenWithPass ? '별로 열기' : null,
  );
  if (buy == true && context.mounted) {
    await stagedReadingBuyPass(ref, context);
  }
  return false;
}

String stagedReadingEntryNotice(int cost) {
  if (cost <= 0) return '';
  return '하늘별 $cost개가 차감됩니다.';
}

bool stagedReadingUnitOpen(WidgetRef ref, StagedReadingUnit unit) {
  return StagedReadingProgress.unitUnlocked(
    ref.read(lessonMasteryStoreProvider),
    unit,
  );
}
