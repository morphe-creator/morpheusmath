import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/services/app_update_repository.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// 로그인 후, 설치 버전이 최신보다 낮으면 업데이트 안내를 보여 준다.
/// 「나중에」는 이번 세션만 닫고, 버전별로 영구 숨기지 않는다.
class UpdateNoticeGate extends ConsumerStatefulWidget {
  const UpdateNoticeGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<UpdateNoticeGate> createState() => _UpdateNoticeGateState();
}

class _UpdateNoticeGateState extends ConsumerState<UpdateNoticeGate> {
  bool _checking = false;
  bool _dialogVisible = false;
  String? _sessionAccountId;
  String? _dismissedNoticeKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GoogleAccountSnapshot?>(googleAccountProvider, (previous, next) {
      if (previous?.id != next?.id) {
        _dismissedNoticeKey = null;
        _sessionAccountId = next?.id;
      }
      if (next != null) _checkForUpdate();
    });
    return widget.child;
  }

  Future<void> _checkForUpdate() async {
    if (_checking || _dialogVisible || !mounted) return;
    final account = ref.read(googleAccountProvider);
    if (account == null) return;
    if (_sessionAccountId != account.id) {
      _sessionAccountId = account.id;
      _dismissedNoticeKey = null;
    }

    _checking = true;
    AppUpdateInfo? update;
    try {
      update =
          await ref.read(appUpdateRepositoryProvider).loadAvailableUpdate();
    } on Object {
      update = null;
    }
    _checking = false;
    if (update == null || !mounted) return;
    if (_dismissedNoticeKey == update.noticeKey) return;

    _dialogVisible = true;
    final action = await showDialog<_UpdateNoticeAction>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final notes = update!.notes?.trim();
        return AlertDialog(
          title: const Text('새 버전이 나왔어요'),
          content: Text(
            '현재 앱보다 새로운 버전이 준비되어 있어요.\n\n'
            '최신 버전: ${update.latestVersion}+${update.latestBuild}'
            '${notes != null && notes.isNotEmpty ? '\n\n$notes' : ''}\n\n'
            '더 안정적인 이용을 위해 업데이트해 주세요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_UpdateNoticeAction.later),
              child: const Text('나중에'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_UpdateNoticeAction.updateNow),
              child: const Text('지금 업데이트'),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    _dialogVisible = false;
    _dismissedNoticeKey = update.noticeKey;
    if (action == _UpdateNoticeAction.updateNow) {
      await _openStore();
    }
  }

  Future<void> _openStore() async {
    final urls = <String>[
      if (defaultTargetPlatform == TargetPlatform.android)
        'market://details?id=${AppLaunchConfig.packageId}',
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          AppLaunchConfig.appStoreUrl.isNotEmpty)
        AppLaunchConfig.appStoreUrl,
      AppLaunchConfig.playStoreUrl,
    ];
    for (final raw in urls) {
      try {
        if (await launchUrl(
          Uri.parse(raw),
          mode: LaunchMode.externalApplication,
        )) {
          return;
        }
      } on Object {
        // 다음 스토어 주소로 재시도한다.
      }
    }
  }
}

enum _UpdateNoticeAction { later, updateNow }
