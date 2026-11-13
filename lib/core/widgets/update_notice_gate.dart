import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/app_update_repository.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// 로그인 사용자가 새 버전으로 앱을 실행했을 때 한 번만 안내한다.
/// 첫 설치에서는 업데이트 안내를 띄우지 않는다.
class UpdateNoticeGate extends ConsumerStatefulWidget {
  const UpdateNoticeGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<UpdateNoticeGate> createState() => _UpdateNoticeGateState();
}

class _UpdateNoticeGateState extends ConsumerState<UpdateNoticeGate> {
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GoogleAccountSnapshot?>(googleAccountProvider, (_, next) {
      if (next != null) _checkForUpdate();
    });
    return widget.child;
  }

  Future<void> _checkForUpdate() async {
    if (_checking || !mounted) return;
    if (ref.read(googleAccountProvider) == null) return;
    _checking = true;
    final prefs = ref.read(sharedPreferencesProvider);
    final previous = prefs.getString(StorageKeys.lastUpdateNoticeVersion);
    await prefs.setString(
      StorageKeys.lastUpdateNoticeVersion,
      AppLaunchConfig.versionLabel,
    );
    _checking = false;

    // 첫 설치는 업데이트가 아니므로 조용히 현재 버전만 기록한다.
    if (previous == null || previous == AppLaunchConfig.versionLabel || !mounted) {
      await _checkAvailableUpdate();
      return;
    }
    await _showUpdateNotice();
    await _checkAvailableUpdate();
  }

  Future<void> _showUpdateNotice() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('앱이 업데이트되었어요'),
        content: Text(
          '모패스쿨이 새 버전으로 바뀌었어요.\n\n'
          '더 안정적인 이용을 위해 업데이트 내용을 확인해 주세요. '
          '업데이트하지 않으면 일부 기능 이용에 제한이 있을 수 있어요.\n\n'
          '현재 버전: ${AppLaunchConfig.versionLabel}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('나중에'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  Future<void> _checkAvailableUpdate() async {
    if (!mounted) return;
    final update = await ref.read(appUpdateRepositoryProvider).loadAvailableUpdate();
    if (update == null || !mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final lastKey = prefs.getString(StorageKeys.lastAvailableUpdateNoticeKey);
    if (lastKey == update.noticeKey) return;
    await prefs.setString(
      StorageKeys.lastAvailableUpdateNoticeKey,
      update.noticeKey,
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('새 버전이 나왔어요'),
        content: Text(
          '현재 앱보다 새로운 버전이 준비되어 있어요.\n\n'
          '최신 버전: ${update.latestVersion}+${update.latestBuild}\n'
          '${update.notes?.trim().isNotEmpty == true ? '\n${update.notes!.trim()}\n' : ''}\n'
          '업데이트하지 않으면 일부 기능 이용에 제한이 있을 수 있어요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('나중에'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}
