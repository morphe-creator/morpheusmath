import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/private_progress_uploader.dart';

bool _dialogOpen = false;
bool _launchPrompted = false;

/// 서버 저장·불러오기가 오프라인 때문에 막혔을 때 보여 주는 안내 문구.
const progressOfflineMessage = 'Wi-Fi나 데이터를 켜 주세요.';

/// 앱의 기존 오프라인 안내 팝업(우주 테마 다이얼로그)으로 [progressOfflineMessage]를 보여 준다.
Future<void> showProgressOfflineDialog(BuildContext context) async {
  if (!context.mounted) return;
  await NetworkCheck.showOfflineDialog(
    context,
    title: '서버에 연결할 수 없어요',
    message: progressOfflineMessage,
  );
}

/// 앱 시작 때 복원된 로그인용: 계정 진도를 불러온 뒤, 선생님 구독 안내와
/// 기기 구매 별 옮기기 확인을 실행 한 번당 한 번만 띄운다.
/// 화면이 맨 위에 있을 때만 띄우고, 아니면 다음 호출 때 다시 시도한다.
Future<void> resolveProgressOwnerConflictOncePerLaunch(
  BuildContext context,
  WidgetRef ref,
) async {
  if (_launchPrompted || !context.mounted) return;
  final sync = ref.read(cloudSyncServiceProvider);
  if (sync.currentUid == null) return;
  final route = ModalRoute.of(context);
  if (route != null && !route.isCurrent) return;
  await resolveProgressOwnerConflictIfNeeded(context, ref);
  if (!context.mounted) return;
  if (sync.isAccountAdopted) {
    _launchPrompted = true;
  }
}

/// 로그인·계정 전환 뒤: 그 계정 진도·별을 바로 불러오고,
/// 선생님 구독 안내와 (있을 때만) 기기 구매 별 이전 확인을 띄운다.
/// 선택 창(이 기기 진도 유지 / 서버 진도 불러오기)은 띄우지 않는다.
Future<void> resolveProgressOwnerConflictIfNeeded(
  BuildContext context,
  WidgetRef ref,
) async {
  if (_dialogOpen || !context.mounted) return;
  final sync = ref.read(cloudSyncServiceProvider);
  final uid = sync.currentUid;
  if (uid == null) return;

  if (!sync.isAccountAdopted) {
    try {
      await sync.adoptAccountIfNeeded(uid);
    } on ProgressOfflineException {
      if (!context.mounted) return;
      await showProgressOfflineDialog(context);
      return;
    }
  }
  if (!context.mounted || !sync.isAccountAdopted) return;

  final showTeacher = sync.pendingTeacherAttachNotice;
  final showTransfer = sync.shouldAskGuestStarTransfer;
  if (!showTeacher && !showTransfer) return;

  _dialogOpen = true;
  try {
    if (showTeacher && context.mounted) {
      await showCosmicAlert<void>(
        context: context,
        title: '선생님 구독',
        message: '선생님 구독은 지금 로그인한 계정에 붙어요.',
        barrierDismissible: false,
        actions: (ctx) => [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: CosmicDialogShell.primaryButtonStyle(const Color(0xFF7DD3FC)),
            child: const Text('확인'),
          ),
        ],
      );
      sync.clearTeacherAttachNotice();
    }

    if (showTransfer && sync.isAccountAdopted && context.mounted) {
      final amount = sync.pendingGuestStarTransferAmount;
      final move = await showCosmicAlert<bool>(
        context: context,
        title: '기기에서 산 별',
        message:
            '기기에서 산 만능별 $amount개를 이 계정으로 옮길까요?\n\n'
            '옮기지 않으면 로그아웃했을 때 이 기기에서만 쓸 수 있어요.',
        barrierDismissible: false,
        actions: (ctx) => [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: CosmicDialogShell.cancelButtonStyle,
            child: const Text('게스트에 남김'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: CosmicDialogShell.primaryButtonStyle(const Color(0xFF7DD3FC)),
            child: const Text('옮기기'),
          ),
        ],
      );
      if (!context.mounted) return;
      if (move == true) {
        final granted = await sync.transferGuestPurchasedStars();
        if (!context.mounted) return;
        final msg = granted > 0
            ? '만능별 $granted개를 계정으로 옮겼어요.'
            : '별을 옮기지 못했어요. 연결을 확인한 뒤 다시 시도해 주세요.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      } else if (move == false) {
        await sync.declineGuestStarTransfer();
      }
    }
  } finally {
    _dialogOpen = false;
  }
}