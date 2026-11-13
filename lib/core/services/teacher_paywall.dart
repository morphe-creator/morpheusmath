import 'package:morpheusmath/core/services/network_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/iap_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

/// 선생님 구독 안내. 학생 인원과 숙제 횟수로는 막지 않는다.
abstract final class TeacherPaywall {
  /// entitlement 없으면 paywall 표시 후 false. 허용이면 true.
  static Future<bool> ensureUnlocked({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    final email = ref.read(googleAccountProvider)?.email ??
        ref.read(googleAuthServiceProvider).currentAccount?.email;
    final prefs = ref.read(sharedPreferencesProvider);
    if (TeacherEntitlement.canUseTeacherTools(email, prefs)) {
      return true;
    }
    if (!context.mounted) return false;
    await show(context: context, ref: ref);
    // 다이얼로그에서 구매/테스트 후 다시 확인
    final prefs2 = ref.read(sharedPreferencesProvider);
    final email2 = ref.read(googleAccountProvider)?.email ??
        ref.read(googleAuthServiceProvider).currentAccount?.email;
    return TeacherEntitlement.canUseTeacherTools(email2, prefs2);
  }

  /// 미구독이면 학생 3명까지만 새로 연결한다. 넘으면 구독 안내를 띄운다.
  static Future<bool> ensureCanAddStudent({
    required BuildContext context,
    required WidgetRef ref,
    required int currentStudentCount,
  }) async {
    String? email() =>
        ref.read(googleAccountProvider)?.email ??
        ref.read(googleAuthServiceProvider).currentAccount?.email;
    if (TeacherEntitlement.canAddStudent(
      email(),
      ref.read(sharedPreferencesProvider),
      currentStudentCount: currentStudentCount,
    )) {
      return true;
    }
    if (!context.mounted) return false;
    await show(
      context: context,
      ref: ref,
      headline: limitHeadline,
    );
    return TeacherEntitlement.canAddStudent(
      email(),
      ref.read(sharedPreferencesProvider),
      currentStudentCount: currentStudentCount,
    );
  }

  static const limitHeadline =
      '구독하지 않으면 학생 ${IapConfig.teacherFreeSeatCount}명까지 연결하고 숙제를 보낼 수 있습니다. '
      '더 많은 학생과 함께하려면 선생님 구독이 필요합니다.';

  /// 숙제 보내기는 막지 않는다. 별은 전송 직전에 학생 1명당 1개씩 빠진다.
  static Future<bool> ensureCanSendHomework({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    return true;
  }

  /// 구독 안내. [headline] 이 있으면 본문 맨 위에 표시 (예: 무료 횟수 소진).
  static Future<void> show({
    required BuildContext context,
    required WidgetRef ref,
    String? headline,
  }) async {
    final iap = ref.read(iapServiceProvider);
    await iap.initialize();
    if (!context.mounted) return;
    final price = iap.storePriceLabel(IapConfig.teacherMonthlyProductId) ??
        IapConfig.teacherMonthlyFallbackPriceLabel;

    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '선생님 구독',
        accentColor: const Color(0xFF2A9D8F),
        maxWidth: 440,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: CosmicDialogShell.cancelButtonStyle,
            child: const Text('닫기'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (context.mounted) {
                context.push(AppRoutes.shop);
              }
            },
            child: const Text('매점으로'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (!context.mounted) return;
              await _buyTeacherSub(context, ref);
            },
            style: CosmicDialogShell.primaryButtonStyle(const Color(0xFF2A9D8F)),
            child: const Text('구독하기'),
          ),
        ],
        child: Text(
          '${headline == null ? '' : '$headline\n\n'}'
          '선생님 구독은 월 $price입니다.\n'
          '구독하면 숙제를 보낼 때 노란별이 빠지지 않습니다.\n'
          '구독하지 않으면 학생 한 명당 노란별 1개입니다.\n'
          '구독하지 않으면 학생 ${IapConfig.teacherFreeSeatCount}명까지 연결하고 숙제를 보낼 수 있습니다.\n'
          '관리자 계정은 구독 없이 숙제를 보내도 노란별이 빠지지 않습니다.',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  static Future<void> _buyTeacherSub(
    BuildContext context,
    WidgetRef ref,
  ) async {
    if (!await NetworkCheck.ensureOnlineOrNotify(
      context,
      message: NetworkCheck.purchaseMessage,
    )) {
      return;
    }
    if (!context.mounted) return;
    final iap = ref.read(iapServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('구독 결제를 준비하는 중…')),
    );
    final outcome = await iap.buyTeacherSubscription();
    ref.invalidate(teacherToolsUnlockedProvider);
    ref.invalidate(teacherExtraSeatPacksProvider);
    if (!context.mounted) return;
    switch (outcome.status) {
      case IapPurchaseStatus.success:
        messenger.showSnackBar(
          const SnackBar(content: Text('선생님 구독이 활성화되었습니다.')),
        );
      case IapPurchaseStatus.canceled:
        messenger.showSnackBar(
          const SnackBar(content: Text('구독이 취소되었습니다.')),
        );
      case IapPurchaseStatus.productNotFound:
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              '스토어에서 상품(${IapConfig.teacherMonthlyProductId})을 찾지 못했습니다.\n'
              'Play Console에 구독을 등록한 뒤 다시 시도해 주세요.',
            ),
          ),
        );
      case IapPurchaseStatus.storeUnavailable:
        messenger.showSnackBar(
          const SnackBar(content: Text('스토어를 사용할 수 없습니다.')),
        );
      case IapPurchaseStatus.failed:
        messenger.showSnackBar(
          SnackBar(
            content: Text(outcome.message ?? '구독 결제에 실패했습니다.'),
          ),
        );
    }
  }
}
