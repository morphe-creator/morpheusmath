import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';

/// 이미 있는 구글 로그인 흐름을 화면에서 바로 실행한다.
///
/// 성공하면 계정 제공자를 갱신하고 클라우드 동기화·진도 이전 안내를 이어서 처리한다.
Future<GoogleSignInResult> startAppGoogleSignIn({
  required WidgetRef ref,
  required BuildContext context,
}) async {
  final result = await ref.read(googleAuthServiceProvider).signIn();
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
