import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';

/// 지문분석 AI를 시작하기 전에 Firebase 로그인 여부를 확인한다.
///
/// 로그인되어 있으면 true. 아니면 안내창만 띄우고 false를 돌려 주며,
/// 분석을 자동으로 이어 가지 않는다. [로그인하기]는 기존 매점 로그인 흐름으로 보낸다.
Future<bool> ensurePassageAnalysisSignedIn(
  BuildContext context, {
  bool? isLoggedIn,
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
    GoRouter.of(context).push(AppRoutes.shop);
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
