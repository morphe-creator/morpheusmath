import 'package:morpheusmath/core/services/network_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/star_shortage_sheet.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 3색 별 차감·확인.
/// - 노랑: 영어 지문 생산소(API)
/// - 하늘: 연산·단어장(비 API)
/// - 만능(red): 공용 충전 → 교환
abstract final class WalletStarGate {
  /// 레거시: 만능 별 잔액.
  static int balance(WidgetRef ref) =>
      ref.read(gamificationRepositoryProvider).redStars;

  static int balanceOf(WidgetRef ref, StarKind kind) =>
      ref.read(gamificationRepositoryProvider).starsOf(kind);

  /// After a successful red→target exchange. 진입=true.
  static Future<bool> confirmEnterAfterExchange(BuildContext context) async {
    final enter = await showCosmicDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CosmicDialogShell(
        title: '별 교체',
        accentColor: const Color(0xFF38BDF8),
        maxWidth: 400,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: CosmicDialogShell.cancelButtonStyle,
            child: const Text('아니요'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: CosmicDialogShell.primaryButtonStyle(const Color(0xFF38BDF8)),
            child: const Text('진입'),
          ),
        ],
        child: const Text(
          '별을 교체했어요. 학습으로 진입할까요?',
          style: CosmicDialogShell.bodyStyle,
        ),
      ),
    );
    return enter == true;
  }

  /// Exchange 1 red to [target]. Fail/no-red → snackbar. Success → confirm enter.
  static Future<bool> exchangeThenAskEnter({
    required BuildContext context,
    required WidgetRef ref,
    StarKind target = StarKind.blue,
    int redAmount = 1,
  }) async {
    final repo = ref.read(gamificationRepositoryProvider);
    if (repo.redStars < redAmount) {
      if (!context.mounted) return false;
      final filled = await ensureEnough(
        context: context,
        ref: ref,
        kind: StarKind.red,
        needed: redAmount,
      );
      if (!filled || !context.mounted) return false;
      return exchangeThenAskEnter(
        context: context,
        ref: ref,
        target: target,
        redAmount: redAmount,
      );
    }
    // 노랑 교환은 서버가 확인해야 생긴다(오프라인에서 노랑·만능은 늘지 않는다).
    if (target == StarKind.yellow &&
        !await NetworkCheck.ensureOnlineOrNotify(context)) {
      return false;
    }
    final ok = target == StarKind.yellow
        ? await repo.exchangeRedToYellow(redAmount)
        : await repo.exchangeRedToBlue(redAmount);
    if (ok && target == StarKind.yellow) {
      await ref.read(cloudSyncServiceProvider).flushPendingStarSpends();
      ref.invalidate(gamificationRepositoryProvider);
    }
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('교환에 실패했습니다.')));
      }
      return false;
    }
    if (!context.mounted) return true;
    await NetworkCheck.noticeQueuedIfOffline(context);
    if (!context.mounted) return true;
    return confirmEnterAfterExchange(context);
  }

  /// [kind] 별 차감. 부족 시 안내(교환·상점).
  static Future<bool> trySpend({
    required BuildContext context,
    required WidgetRef ref,
    required int cost,
    required String actionLabel,
    StarKind kind = StarKind.yellow,
    bool requireConfirm = false,
    StarLedgerCategory category = StarLedgerCategory.other,
    String? contentId,
  }) async {
    if (cost <= 0) return true;

    final repo = ref.read(gamificationRepositoryProvider);
    final bal = repo.starsOf(kind);

    if (bal < cost) {
      if (!context.mounted) return false;
      final recovered = await ensureEnough(
        context: context,
        ref: ref,
        kind: kind,
        needed: cost,
      );
      if (recovered && context.mounted) {
        return trySpend(
          context: context,
          ref: ref,
          cost: cost,
          actionLabel: actionLabel,
          kind: kind,
          requireConfirm: false,
          category: category,
          contentId: contentId,
        );
      }
      return false;
    }

    if (requireConfirm) {
      final ok = await showCosmicDialog<bool>(
        context: context,
        builder: (ctx) => CosmicDialogShell(
          title: '${kind.labelKo} 사용',
          accentColor: kind.color,
          maxWidth: 400,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: CosmicDialogShell.cancelButtonStyle,
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: CosmicDialogShell.primaryButtonStyle(kind.color),
              child: Text('${kind.shortKo} $cost개 사용'),
            ),
          ],
          child: Text(
            '$actionLabel에 ${kind.labelKo} $cost개가 사용됩니다.\n'
            '(보유: $bal개 → ${bal - cost}개)',
            style: CosmicDialogShell.bodyStyle,
          ),
        ),
      );
      if (ok != true) return false;
    }

    final spent = await repo.spendStars(
      kind,
      cost,
      category: category,
      labelKo: actionLabel,
      contentId: contentId,
    );
    if (!spent) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('별 차감에 실패했습니다. 다시 시도해 주세요.')),
        );
      }
      return false;
    }

    ref.invalidate(gamificationRepositoryProvider);

    if (context.mounted) {
      final remaining = ref.read(gamificationRepositoryProvider).starsOf(kind);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$actionLabel — ${kind.labelKo} $cost개 사용 (잔여 $remaining개)',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    return true;
  }

  /// 영어 AI 문제 세트(종합·실전·오답 재풀이·기존 DB 세트) → 하늘 별.
  /// (노랑 별은 지문 DB 첫 생성에만 쓴다. 이름은 호출처 호환을 위해 유지)
  static Future<bool> spendForExam({
    required BuildContext context,
    required WidgetRef ref,
    String actionLabel = '시험',
  }) async {
    return trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.englishAiSetBlueCost,
      actionLabel: actionLabel,
      kind: StarKind.blue,
      category: StarLedgerCategory.enExam,
    );
  }

  /// 만점 시 세트에 쓴 하늘 별 환급.
  static Future<void> refundExamOnPerfect(WidgetRef ref) async {
    await ref
        .read(gamificationRepositoryProvider)
        .addStars(
          StarKind.blue,
          StarEconomy.englishAiSetBlueCost,
          category: StarLedgerCategory.refund,
          labelKo: '세트 만점 환급(하늘 별)',
        );
    ref.invalidate(gamificationRepositoryProvider);
  }

  /// 실패 등으로 이미 낸 별을 돌려준다 (원장 카테고리: 환급).
  static Future<void> refundStars(
    WidgetRef ref,
    StarKind kind,
    int amount, {
    required String labelKo,
  }) async {
    if (amount <= 0) return;
    await ref
        .read(gamificationRepositoryProvider)
        .addStars(
          kind,
          amount,
          category: StarLedgerCategory.refund,
          labelKo: labelKo,
        );
    ref.invalidate(gamificationRepositoryProvider);
  }

  /// 하늘 별 1개 소모 (연산·단어·문법·역사 연습).
  static Future<bool> spendForBlueLesson(
    WidgetRef ref, {
    required StarLedgerCategory category,
    required String labelKo,
    int cost = StarEconomy.lessonAttemptCost,
  }) async {
    final repo = ref.read(gamificationRepositoryProvider);
    if (repo.blueStars < cost) return false;
    final ok = await repo.spendStars(
      StarKind.blue,
      cost,
      category: category,
      labelKo: labelKo,
    );
    if (ok) ref.invalidate(gamificationRepositoryProvider);
    return ok;
  }

  /// A/S(정답률 90% 이상) 하늘 별 환급.
  static Future<void> refundBlueLessonOnHighGrade(
    WidgetRef ref, {
    required String labelKo,
    int amount = StarEconomy.lessonAttemptCost,
  }) async {
    await ref
        .read(gamificationRepositoryProvider)
        .addStars(
          StarKind.blue,
          amount,
          category: StarLedgerCategory.refund,
          labelKo: labelKo,
        );
    ref.invalidate(gamificationRepositoryProvider);
  }

  static bool isHighGradeAccuracy({required int correct, required int total}) {
    if (total <= 0) return false;
    return correct * 100 >= total * 90;
  }

  /// 연습문제에서 파란별 3개를 전액 환급하는 만점 조건.
  static bool isPerfectAccuracy({required int correct, required int total}) {
    return total > 0 && correct == total;
  }

  /// 단어장·3단 테스트 → 하늘 별.
  static Future<bool> spendForWordTest(
    WidgetRef ref, {
    StarLedgerCategory category = StarLedgerCategory.wordTest,
    String labelKo = '단어 테스트',
  }) {
    return spendForBlueLesson(ref, category: category, labelKo: labelKo);
  }

  /// 단어 테스트 A/S → 하늘 별 환급.
  static Future<void> refundWordTestOnHighGrade(
    WidgetRef ref, {
    String labelKo = '단어 테스트 A/S 환급',
  }) {
    return refundBlueLessonOnHighGrade(ref, labelKo: labelKo);
  }

  /// 별이 모자라면 빠른 구매·교환 팝업을 연다. 잔액이 [needed] 이상이면 true.
  static Future<bool> ensureEnough({
    required BuildContext context,
    required WidgetRef ref,
    required StarKind kind,
    required int needed,
    Future<void> Function()? onResolved,
  }) async {
    if (needed <= 0) return true;
    final have = ref.read(gamificationRepositoryProvider).starsOf(kind);
    if (have >= needed) return true;
    if (!context.mounted) return false;
    final recovered = await showStarShortageSheet(
      context: context,
      ref: ref,
      kind: kind,
      needed: needed,
      onResolved: onResolved,
    );
    if (!recovered) return false;
    return ref.read(gamificationRepositoryProvider).starsOf(kind) >= needed;
  }

}
