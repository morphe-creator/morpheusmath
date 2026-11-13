import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/device_session_service.dart';

/// 앱 시작·복귀 때 다른 기기 로그인을 확인하고, 불일치면 안내 후 로그아웃하는 흐름.
///
/// 확인이 겹쳐 실행돼도 다이얼로그는 한 번만 띄우고 signOut도 한 번만 부른다.
/// UI·서비스 의존성은 함수로 받아 위젯 테스트에서 가짜로 바꿀 수 있다.
class DeviceSessionGate {
  DeviceSessionGate({
    required this.check,
    required this.showMismatchDialog,
    required this.pushPasses,
    required this.signOut,
    this.minInterval = const Duration(seconds: 45),
  });

  final Future<DeviceSessionDecision> Function() check;

  /// 사용자가 확인을 누를 때 끝난다. 띄울 화면이 없으면 false.
  final Future<bool> Function() showMismatchDialog;
  final Future<void> Function() pushPasses;
  final Future<void> Function() signOut;
  final Duration minInterval;

  bool _deviceCheckInFlight = false;
  bool _mismatchDialogShowing = false;
  DateTime? _lastCheck;

  bool get isBusy => _deviceCheckInFlight || _mismatchDialogShowing;

  /// 로그아웃까지 했으면 true.
  ///
  /// [onDecision]은 서버 확인이 끝난 직후(다이얼로그를 띄우기 전)에 불린다.
  Future<bool> run({
    bool force = false,
    bool Function()? isMounted,
    void Function(DeviceSessionDecision decision)? onDecision,
  }) async {
    bool mounted() => isMounted?.call() ?? true;
    if (!mounted() || isBusy) return false;
    final now = DateTime.now();
    final last = _lastCheck;
    if (!force && last != null && now.difference(last) < minInterval) {
      return false;
    }
    _lastCheck = now;

    _deviceCheckInFlight = true;
    final DeviceSessionDecision decision;
    try {
      decision = await check();
    } finally {
      _deviceCheckInFlight = false;
    }
    onDecision?.call(decision);
    // 확인하는 사이에 다른 흐름이 먼저 다이얼로그를 띄웠을 수 있다.
    if (!mounted() ||
        decision != DeviceSessionDecision.kick ||
        _mismatchDialogShowing) {
      return false;
    }

    _mismatchDialogShowing = true;
    try {
      if (!await showMismatchDialog()) return false;
      try {
        await pushPasses().timeout(const Duration(seconds: 5));
      } catch (_) {}
      await signOut();
      return true;
    } finally {
      _mismatchDialogShowing = false;
    }
  }

  /// 앱 시작 때 쓴다. 확인은 백그라운드로 돌리고(다이얼로그를 기다리지 않는다),
  /// 서버 판정이 나오면 바로 돌아온다.
  /// 돌려주는 값이 true일 때만 계정별 초기화(예: 푸시 등록)를 이어간다.
  /// 다른 기기에 밀려난(kick) 계정이거나 이미 로그아웃됐으면 false.
  Future<bool> startupCheck({
    bool Function()? isMounted,
    bool Function()? isSignedIn,
    void Function()? onSignedOut,
    Duration decisionTimeout = const Duration(seconds: 12),
  }) async {
    final decided = Completer<DeviceSessionDecision?>();
    void settle(DeviceSessionDecision? decision) {
      if (!decided.isCompleted) decided.complete(decision);
    }

    unawaited(
      run(force: true, isMounted: isMounted, onDecision: settle)
          .then((signedOut) {
            settle(null);
            if (signedOut) onSignedOut?.call();
          })
          .catchError((Object _) {
            settle(null);
          }),
    );
    final decision = await decided.future.timeout(
      decisionTimeout,
      onTimeout: () => null,
    );
    if (decision == DeviceSessionDecision.kick) return false;
    if (_mismatchDialogShowing) return false;
    if (isMounted != null && !isMounted()) return false;
    return isSignedIn?.call() ?? true;
  }
}

/// 다른 기기 로그인 안내. 확인을 누르면 닫힌다.
Future<void> showDeviceMismatchDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: const Text('다른 기기에서 로그인했어요'),
      content: const Text(
        '이 계정이 다른 기기에서 로그인되어 이 기기에서는 로그아웃돼요. '
        '다시 쓰려면 이 기기에서 다시 로그인해 주세요.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}
