import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

/// 파일 받기 실패가 인터넷 없음(소켓·Storage 네트워크/재시도 한도)인지 본다.
bool isContentDownloadOfflineError(Object error) {
  if (error is SocketException) return true;
  if (error is HandshakeException) return true;
  if (error is FirebaseException) {
    final code = error.code.toLowerCase();
    if (_offlineFirebaseCodes.contains(code)) return true;
    if (_looksOffline('${error.message ?? ''} $code')) return true;
  }
  if (error is PlatformException) {
    final code = error.code.toLowerCase();
    final msg = '${error.message ?? ''} ${error.details ?? ''} $code';
    if (code.contains('network') || _looksOffline(msg)) return true;
  }
  return _looksOffline(error.toString());
}

const _offlineFirebaseCodes = {
  'unavailable',
  'retry-limit-exceeded',
  'network-request-failed',
  'deadline-exceeded',
};

bool _looksOffline(String raw) {
  final msg = raw.toLowerCase();
  const needles = [
    'socketexception',
    'failed host lookup',
    'network is unreachable',
    'network_unreachable',
    'no address associated',
    'network-request-failed',
    'retry-limit-exceeded',
    'software caused connection abort',
    'connection reset by peer',
    'clientexception',
    'offline',
    'nodename nor servname',
  ];
  for (final n in needles) {
    if (msg.contains(n)) return true;
  }
  // Firebase / OS 메시지의 "unavailable"은 네트워크 단절에 자주 붙는다.
  if (msg.contains('unavailable') &&
      (msg.contains('firebase') ||
          msg.contains('storage') ||
          msg.contains('network') ||
          msg.contains('backend'))) {
    return true;
  }
  return false;
}

/// 닫기 / 다시 시도. 다시 시도면 true.
Future<bool> showContentDownloadOfflineDialog(BuildContext context) async {
  const accent = Color(0xFF7DD3FC);
  final retry = await showCosmicAlert<bool>(
    context: context,
    title: '인터넷 연결이 필요해요',
    message: 'Wi‑Fi나 모바일 데이터를 켜 주세요.',
    accentColor: accent,
    barrierDismissible: true,
    actions: (ctx) => [
      TextButton(
        style: CosmicDialogShell.cancelButtonStyle,
        onPressed: () => Navigator.pop(ctx, false),
        child: const Text('닫기'),
      ),
      FilledButton(
        style: CosmicDialogShell.primaryButtonStyle(accent),
        onPressed: () => Navigator.pop(ctx, true),
        child: const Text('다시 시도'),
      ),
    ],
  );
  return retry == true;
}
