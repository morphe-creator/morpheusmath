import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart' show showLearningPassConfirmation;
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/star_shortage_sheet.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/presentation/widgets/study_lock_dialog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_lock.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';

Future<bool> stagedReadingBuyPass(WidgetRef ref, BuildContext context) async {
  final store = ref.read(lessonMasteryStoreProvider);
  if (store.nonfictionOwned) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(NonfictionLabels.treePassUsing)),
      );
    }
    return true;
  }
  const cost = StarEconomy.nonfictionTreePassRedCost;
  final red = ref.read(gamificationRepositoryProvider).redStars;
  final ok = await showLearningPassConfirmation(
    context,
    title: NonfictionLabels.treePass,
    details: '${NonfictionLabels.treePassOffer(cost)}\n'
        '지금 가진 만능별: $red개',
    confirmLabel: '열기',
    paper: SocialStudyChrome.paperCard,
    ink: SocialStudyChrome.ink,
    accent: SocialStudyChrome.seal,
    line: SocialStudyChrome.line,
  );
  if (ok != true || !context.mounted) return false;
  CloudSyncService? sync;
  try {
    sync = ref.read(cloudSyncServiceProvider);
  } catch (_) {
    sync = null;
  }
  if (ref.read(gamificationRepositoryProvider).redStars < cost) {
    final filled = await showStarShortageSheet(
      context: context,
      ref: ref,
      kind: StarKind.red,
      needed: cost,
    );
    if (!filled || !context.mounted) return false;
  }
  final bought = await ref
      .read(lessonMasteryStoreProvider)
      .purchaseNonfictionTree(ref.read(gamificationRepositoryProvider));
  // 철학 단계별 독해도 비문학 학습 자유이용권을 같이 쓴다. 계정에 바로 올린다.
  if (bought) sync?.pushTreePasses().ignore();
  ref.invalidate(gamificationRepositoryProvider);
  ref.invalidate(lessonMasteryStoreProvider);
  if (!context.mounted) return bought;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        bought
            ? NonfictionLabels.treePassOpened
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
  final prefs = ref.read(sharedPreferencesProvider);
  final cueId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
  final startId = StagedReadingPlacementStore.loadPlacement(
        prefs,
        field: unit.field,
      )?.startUnit()?.id;
  final red = ref.read(gamificationRepositoryProvider).redStars;
  final notice = quiz
      ? StagedReadingLock.quizNotice(
          store: store,
          unit: unit,
          redStars: red,
          adaptiveCueUnitId: cueId,
          placementStartUnitId: startId,
        )
      : StagedReadingLock.unitNotice(
          store: store,
          unit: unit,
          redStars: red,
          adaptiveCueUnitId: cueId,
          placementStartUnitId: startId,
        );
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
  final prefs = ref.read(sharedPreferencesProvider);
  final cueId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
  final startId = StagedReadingPlacementStore.loadPlacement(
        prefs,
        field: unit.field,
      )?.startUnit()?.id;
  return StagedReadingProgress.unitUnlocked(
    ref.read(lessonMasteryStoreProvider),
    unit,
    adaptiveCueUnitId: cueId,
    placementStartUnitId: startId,
  );
}
