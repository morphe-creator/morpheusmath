import 'dart:async';
import 'dart:io' show InternetAddress, SocketException;

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

/// 가벼운 인터넷 연결 확인. connectivity 패키지 없이 DNS 조회로 판단한다.
/// 별을 쓰는 학습은 이 결과와 상관없이 항상 기기에서 바로 진행한다.
abstract final class NetworkCheck {
  /// 테스트에서 바꿔 끼울 수 있다.
  @visibleForTesting
  static Future<bool> Function()? debugOverride;

  static Future<bool> isOnline({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final override = debugOverride;
    if (override != null) return override();
    if (!FamilyAccessPolicy.onlineAllowed) return false;
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup(
        'firestore.googleapis.com',
      ).timeout(timeout);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
  }

  static const offlineTitle = '인터넷에 연결되어 있지 않아요';

  /// 별을 받을 때(로그인 보상·로비 별·선물·광고 등).
  static const receiveMessage =
      '별을 받으려면 인터넷 연결이 필요해요.\nWi-Fi나 데이터를 켜고 다시 해 주세요.';

  /// 매점 충전·구독 결제 전.
  static const purchaseMessage =
      '별 충전은 인터넷에 연결된 상태에서만 할 수 있어요.\nWi-Fi나 데이터 연결을 확인한 뒤 다시 눌러 주세요.';

  /// 교환·환급처럼 기기에 먼저 넣어 두고 나중에 서버에 보내는 경우.
  static const queuedMessage =
      '지금은 오프라인이라 별을 먼저 기기에 넣어 두었어요.\nWi-Fi에 연결하면 자동으로 반영돼요.';

  static bool _queuedNoticeShown = false;

  static Future<void> showOfflineDialog(
    BuildContext context, {
    String message = receiveMessage,
    String title = offlineTitle,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: title,
        accentColor: const Color(0xFF38BDF8),
        maxWidth: 440,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF38BDF8),
              foregroundColor: Colors.black87,
            ),
            child: const Text('알겠어요'),
          ),
        ],
        child: Text(
          message,
          style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
        ),
      ),
    );
  }

  /// 오프라인이면 안내 팝업을 띄우고 false. 온라인이면 true.
  static Future<bool> ensureOnlineOrNotify(
    BuildContext context, {
    String message = receiveMessage,
  }) async {
    if (await isOnline()) return true;
    if (context.mounted) await showOfflineDialog(context, message: message);
    return false;
  }

  /// 오프라인일 때 "나중에 반영돼요" 안내. 한 번 실행에 한 번만.
  static Future<void> noticeQueuedIfOffline(BuildContext context) async {
    if (_queuedNoticeShown) return;
    if (await isOnline()) return;
    if (!context.mounted) return;
    _queuedNoticeShown = true;
    await showOfflineDialog(
      context,
      title: '연결되면 반영돼요',
      message: queuedMessage,
    );
  }
}
