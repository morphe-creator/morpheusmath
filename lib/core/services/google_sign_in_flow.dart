import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/widgets/apple_sign_in_button.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

/// 이미 있는 구글 로그인 흐름을 화면에서 바로 실행한다.
///
/// 성공하면 계정 제공자를 갱신하고 클라우드 동기화·진도 이전 안내를 이어서 처리한다.
/// iOS에서는 먼저 Google / Apple 중 하나를 고르는 창을 띄운다(Apple 로그인 추가, 2026-12-16).
Future<GoogleSignInResult> startAppGoogleSignIn({
  required WidgetRef ref,
  required BuildContext context,
}) async {
  final auth = ref.read(googleAuthServiceProvider);
  GoogleSignInResult result;
  if (GoogleAuthService.isAppleSignInAvailable) {
    final choice = await showLoginMethodChooser(context);
    if (choice == null) {
      return const GoogleSignInResult(success: false, canceled: true);
    }
    result = choice == LoginMethod.apple
        ? await auth.signInWithApple()
        : await auth.signIn();
  } else {
    result = await auth.signIn();
  }
  if (!context.mounted) return result;
  ref.invalidate(googleAccountProvider);
  if (!result.success) return result;
  try {
    await ref.read(cloudSyncServiceProvider).onSignedIn(claimDevice: true);
  } catch (e, st) {
    debugPrint('startAppGoogleSignIn.onSignedIn: $e\n$st');
  }
  if (context.mounted) {
    await resolveProgressOwnerConflictIfNeeded(context, ref);
  }
  return result;
}

enum LoginMethod { google, apple }

/// iOS 로그인 방법 고르기. 닫으면 null.
Future<LoginMethod?> showLoginMethodChooser(BuildContext context) {
  return showDialog<LoginMethod>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF121624),
      title: const Text('로그인 방법 선택', style: TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            key: const ValueKey('login-chooser-google'),
            onPressed: () => Navigator.of(ctx).pop(LoginMethod.google),
            icon: const Icon(Icons.login),
            label: const Text('Google로 로그인'),
          ),
          const SizedBox(height: 12),
          AppleSignInButton(
            onPressed: () => Navigator.of(ctx).pop(LoginMethod.apple),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('취소'),
        ),
      ],
    ),
  );
}
