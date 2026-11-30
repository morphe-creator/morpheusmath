import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/google_sign_in_flow.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

/// 지문분석 AI를 시작하기 전에 Firebase 로그인 여부를 확인한다.
///
/// 로그인되어 있으면 true. 아니면 안내창을 띄운다.
/// [로그인하기]는 매점이 아니라 구글 로그인을 바로 실행하고,
/// 성공하면 true를 돌려 주어 분석을 이어 갈 수 있게 한다.
///
/// 테스트에서는 [onLogin]으로 로그인 결과를 주입한다.
Future<bool> ensurePassageAnalysisSignedIn(
  BuildContext context, {
  bool? isLoggedIn,
  WidgetRef? ref,
  Future<bool> Function()? onLogin,
}) async {
  final signedIn = isLoggedIn ?? isServerAiAvailable();
  if (signedIn) return true;
  if (!context.mounted) return false;

  debugPrint('[지문분석] 로그인이 필요해요');

  final goLogin = await showDialog<bool>(
    context: context,
    builder: (ctx) => CosmicDialogShell(
      title: '로그인이 필요해요',
      accentColor: Colors.cyanAccent,
      maxWidth: 400,
      actions: [
        TextButton(
          key: const ValueKey('passage-analysis-login-cancel'),
          style: CosmicDialogShell.cancelButtonStyle,
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('취소'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('passage-analysis-login-button'),
          style: CosmicDialogShell.primaryButtonStyle(Colors.cyanAccent),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('로그인하기'),
        ),
      ],
      child: const Text(
        '지문분석은 로그인 후 사용할 수 있어요',
        style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
      ),
    ),
  );

  if (goLogin == true && context.mounted) {
    var ok = false;
    if (onLogin != null) {
      ok = await onLogin();
    } else if (ref != null) {
      final result = await startAppGoogleSignIn(ref: ref, context: context);
      ok = result.success;
    }
    return ok && context.mounted;
  }
  return false;
}

/// 서버 AI가 로그인 부재로 실패한 경우.
bool isPassageAnalysisLoginRequiredError(Object error) {
  final msg = error.toString();
  return msg.contains('로그인이 필요') ||
      msg.contains('Firebase 로그인') ||
      msg.contains('서버 로그인');
}
