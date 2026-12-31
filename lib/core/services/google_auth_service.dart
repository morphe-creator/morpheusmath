import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/google_oauth_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/account_entitlement_guard.dart';
import 'package:morpheusmath/core/services/auth_session.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/google_sign_in_diagnosis.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final googleAuthServiceProvider = Provider<GoogleAuthService>(
  (ref) => GoogleAuthService(ref.watch(sharedPreferencesProvider)),
);

/// 현재 로그인된 Google 계정 스냅샷 (UI 갱신용).
final googleAccountProvider = Provider<GoogleAccountSnapshot?>((ref) {
  return ref.watch(googleAuthServiceProvider).currentAccount;
});

/// 앱 기동 시 [GoogleAuthService.restoreSession]이 끝나면 true.
/// 끝나기 전에는 로비 로그인 경고를 띄우지 않는다.
final authRestoreFinishedProvider =
    NotifierProvider<AuthRestoreFinishedNotifier, bool>(
      AuthRestoreFinishedNotifier.new,
    );

class AuthRestoreFinishedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void markFinished() => state = true;
}

/// Google 계정 연동.
///
/// Firebase 설정 시 [FirebaseAuth] 에도 로그인하여 Firestore 동기화·친구 기능을 켭니다.
/// 미설정 시 로컬 prefs 표시만 (기존 동작).
class GoogleAuthService {
  GoogleAuthService(this._prefs);

  final SharedPreferences _prefs;
  GoogleSignInResult _restrictedSignIn() => GoogleSignInResult.failed(
    failureStage: 'Family access',
    errorCode: 'LOCAL_ONLY',
    errorMessage: '이 학습 모드에서는 온라인 로그인을 이용할 수 없어요.',
  );

  /// Play 서명·GMS 실패가 생성자에서 앱을 죽이지 않도록 지연 생성.
  GoogleSignIn? _googleSignIn;

  GoogleSignIn? _client({bool allowWhenRestricted = false}) {
    if (!allowWhenRestricted && !FamilyAccessPolicy.onlineAllowed) return null;
    final existing = _googleSignIn;
    if (existing != null) return existing;
    try {
      final created = GoogleSignIn(
        scopes: const ['email', 'profile'],
        serverClientId: GoogleOAuthConfig.serverClientId,
      );
      _googleSignIn = created;
      return created;
    } catch (e, st) {
      debugPrint('GoogleAuthService._client failed: $e\n$st');
      return null;
    }
  }

  GoogleAccountSnapshot? get currentAccount {
    if (!FamilyAccessPolicy.onlineAllowed) return null;
    // Firebase uid 우선
    if (FirebaseBootstrap.isReady) {
      final u = FirebaseAuth.instance.currentUser;
      if (u != null) {
        return GoogleAccountSnapshot(
          id: u.uid,
          email: u.email ?? _prefs.getString(StorageKeys.googleUserEmail) ?? '',
          displayName:
              u.displayName ??
              _prefs.getString(StorageKeys.googleUserDisplayName) ??
              u.email ??
              '',
          photoUrl:
              u.photoURL ?? _prefs.getString(StorageKeys.googleUserPhotoUrl),
        );
      }
    }
    final id = _prefs.getString(StorageKeys.googleUserId);
    if (id == null || id.isEmpty) return null;
    return GoogleAccountSnapshot(
      id: id,
      email: _prefs.getString(StorageKeys.googleUserEmail) ?? '',
      displayName: _prefs.getString(StorageKeys.googleUserDisplayName) ?? '',
      photoUrl: _prefs.getString(StorageKeys.googleUserPhotoUrl),
    );
  }

  bool get isSignedIn => currentAccount != null;

  /// 앱 기동 시 silent 복원 시도.
  ///
  /// Firebase [currentUser]는 앱 업데이트 직후 등에서 로컬 세션이
  /// 복원되기 전까지 잠시 null일 수 있다. 첫 [authStateChanges]를
  /// 기다린 뒤, 그래도 없으면 Google silent sign-in을 시도한다.
  Future<GoogleAccountSnapshot?> restoreSession({
    Duration persistedAuthTimeout = const Duration(seconds: 5),
    Stream<User?>? authStateChanges,
  }) async {
    if (!FamilyAccessPolicy.onlineAllowed) return null;
    try {
      if (FirebaseBootstrap.isReady) {
        final existing = await waitForPersistedAuthState<User>(
          current: FirebaseAuth.instance.currentUser,
          authStateChanges:
              authStateChanges ?? FirebaseAuth.instance.authStateChanges(),
          timeout: persistedAuthTimeout,
        );
        if (existing != null) {
          await _persistFirebase(existing);
          return currentAccount;
        }
      }
      final googleUser = await _client()?.signInSilently();
      if (googleUser != null) {
        await _linkFirebaseIfReady(googleUser);
        await _persistGoogle(googleUser);
        return currentAccount;
      }
      return currentAccount;
    } catch (e, st) {
      debugPrint('GoogleAuthService.restoreSession: $e\n$st');
      return currentAccount;
    }
  }

  Future<GoogleSignInResult> signIn() async {
    if (!FamilyAccessPolicy.onlineAllowed) return _restrictedSignIn();
    try {
      debugPrint('GoogleAuthService.signIn: starting Google Sign-In UI…');
      final google = _client();
      if (google == null) {
        return GoogleSignInResult.failed(
          failureStage: 'Google 계정 인증 / Android OAuth',
          errorCode: 'CLIENT_INIT',
          errorMessage: 'Google 로그인 클라이언트를 시작하지 못했습니다. Play 서비스와 네트워크를 확인하세요.',
        );
      }
      final account = await google.signIn();
      if (account == null) {
        debugPrint('GoogleAuthService.signIn: canceled by user (account=null)');
        return const GoogleSignInResult(success: false, canceled: true);
      }
      debugPrint('GoogleAuthService.signIn: Google account authenticated');
      final linkError = await _linkFirebaseIfReady(account);
      if (FirebaseBootstrap.isReady &&
          FirebaseAuth.instance.currentUser == null) {
        debugPrint(
          'GoogleAuthService.signIn: Firebase ready but currentUser null after link'
          ' detail=$linkError',
        );
        try {
          await _client()?.signOut();
        } catch (_) {}
        await _clearPrefs();
        return GoogleSignInResult.failed(
          failureStage: 'Firebase 인증 연동',
          errorCode: 'FIREBASE_AUTH',
          errorMessage: linkError == null || linkError.isEmpty
              ? 'Firebase 연동에 실패했습니다. 네트워크·google-services 설정을 확인한 뒤 다시 로그인해 주세요.'
              : 'Firebase 연동 실패: $linkError',
        );
      }
      await _persistGoogle(account);
      final snap = currentAccount;
      debugPrint('GoogleAuthService.signIn: completed');
      return GoogleSignInResult(success: true, account: snap);
    } catch (e, st) {
      debugPrint('GoogleAuthService.signIn: FAILED $e\n$st');
      return GoogleSignInResult.fromCaught(
        e,
        st,
        failureStage: 'Google 계정 인증 / Android OAuth',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Apple 로그인 (iOS 전용, 2026-12-16 App Store 등록)
  //
  // firebase_auth의 네이티브 [AppleAuthProvider] 흐름(signInWithProvider)을 쓴다.
  // 새 패키지가 필요 없고, Android·Windows 빌드에는 영향이 없다.
  // 로그인 뒤에는 Google과 같은 [_persistFirebase]로 저장하므로 이후 흐름
  // (클라우드 동기화·아이디코드 생성·진도 이전)은 호출한 화면이 Google과 똑같이 처리한다.
  // ---------------------------------------------------------------------------

  /// Apple 로그인 버튼을 보여 줄 수 있는 플랫폼인지 (iOS만).
  static bool get isAppleSignInAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// 지금 로그인한 Firebase 사용자가 Apple로 로그인했는지.
  bool get isAppleUser {
    if (!FirebaseBootstrap.isReady) return false;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return user.providerData.any((info) => info.providerId == 'apple.com');
  }

  AppleAuthProvider _appleProvider() => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  static bool _isAppleCancel(FirebaseAuthException e) {
    final code = e.code.toLowerCase();
    final msg = (e.message ?? '').toLowerCase();
    return code.contains('cancel') ||
        msg.contains('canceled') ||
        msg.contains('cancelled') ||
        msg.contains('error 1001');
  }

  static String _appleErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'operation-not-allowed':
        return 'Apple 로그인이 아직 준비되지 않았어요. 잠시 후 다시 시도해 주세요.';
      case 'account-exists-with-different-credential':
        return '같은 이메일로 다른 방법(Google)으로 가입한 계정이 있어요. 그 방법으로 로그인해 주세요.';
      case 'network-request-failed':
        return '인터넷 연결을 확인한 뒤 다시 시도해 주세요.';
      case 'user-disabled':
        return '이 계정은 사용할 수 없어요. 고객 지원으로 문의해 주세요.';
      case 'unsupported-platform':
        return '이 기기에서는 Apple 로그인을 사용할 수 없어요.';
      default:
        return 'Apple 로그인에 실패했어요. 잠시 후 다시 시도해 주세요.';
    }
  }

  /// Apple이 이름을 처음 한 번만 주므로, 받은 이름이 있으면 표시 이름으로 저장한다.
  Future<void> _keepAppleName(UserCredential cred) async {
    final user = cred.user;
    if (user == null) return;
    if ((user.displayName ?? '').trim().isNotEmpty) return;
    final profile = cred.additionalUserInfo?.profile;
    if (profile == null) return;
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = profile[k];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
      return '';
    }

    var name = pick(const ['name', 'displayName']);
    if (name.isEmpty) {
      final given = pick(const ['given_name', 'givenName', 'firstName']);
      final family = pick(const ['family_name', 'familyName', 'lastName']);
      name = '$family$given'.trim();
    }
    if (name.isEmpty) return;
    try {
      await user.updateDisplayName(name);
      await user.reload();
    } catch (e, st) {
      debugPrint('GoogleAuthService._keepAppleName: $e\n$st');
    }
  }

  /// Apple로 로그인 (iOS).
  Future<GoogleSignInResult> signInWithApple() async {
    if (!FamilyAccessPolicy.onlineAllowed) return _restrictedSignIn();
    if (!isAppleSignInAvailable) {
      return GoogleSignInResult.failed(
        failureStage: 'Apple 로그인',
        errorCode: 'UNSUPPORTED_PLATFORM',
        errorMessage: 'Apple 로그인은 iPhone·iPad에서만 사용할 수 있어요.',
      );
    }
    if (!FirebaseBootstrap.isReady) {
      return GoogleSignInResult.failed(
        failureStage: 'Apple 로그인',
        errorCode: 'FIREBASE_NOT_READY',
        errorMessage: '로그인 서버가 아직 준비되지 않았어요. 잠시 후 다시 시도해 주세요.',
      );
    }
    try {
      final cred = await FirebaseAuth.instance.signInWithProvider(
        _appleProvider(),
      );
      if (cred.user == null) {
        return GoogleSignInResult.failed(
          failureStage: 'Apple 로그인',
          errorCode: 'NO_USER',
          errorMessage: 'Apple 로그인에 실패했어요. 잠시 후 다시 시도해 주세요.',
        );
      }
      await _keepAppleName(cred);
      await _persistFirebase(FirebaseAuth.instance.currentUser ?? cred.user!);
      debugPrint(
        'GoogleAuthService.signInWithApple: SUCCESS uid=\${cred.user!.uid}',
      );
      return GoogleSignInResult(success: true, account: currentAccount);
    } on FirebaseAuthException catch (e, st) {
      debugPrint(
        'GoogleAuthService.signInWithApple: \${e.code} \${e.message}\n$st',
      );
      if (_isAppleCancel(e)) {
        return const GoogleSignInResult(success: false, canceled: true);
      }
      return GoogleSignInResult.failed(
        failureStage: 'Apple 로그인',
        errorCode: e.code,
        errorMessage: _appleErrorMessage(e),
      );
    } catch (e, st) {
      debugPrint('GoogleAuthService.signInWithApple: FAILED $e\n$st');
      final text = e.toString().toLowerCase();
      if (text.contains('canceled') || text.contains('cancelled')) {
        return const GoogleSignInResult(success: false, canceled: true);
      }
      return GoogleSignInResult.failed(
        failureStage: 'Apple 로그인',
        errorCode: 'APPLE_SIGN_IN_FAILED',
        errorMessage: 'Apple 로그인에 실패했어요. 잠시 후 다시 시도해 주세요.',
      );
    }
  }

  /// 계정 삭제 전 Apple 재인증 + Apple 토큰 폐기.
  ///
  /// Apple은 Sign in with Apple 사용자가 계정을 삭제할 때 토큰을 폐기하도록 요구한다.
  /// 성공하면 새 authorization code로 [FirebaseAuth.revokeTokenWithAuthorizationCode]를
  /// 호출한다(폐기 실패는 기록만 하고 삭제는 계속). 취소하면 canceled 결과를 돌려준다.
  Future<GoogleSignInResult> reauthenticateWithAppleForDeletion() async {
    if (!FamilyAccessPolicy.onlineAllowed) return _restrictedSignIn();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const GoogleSignInResult(
        success: false,
        errorMessage: '로그인된 사용자가 없습니다.',
      );
    }
    try {
      final cred = await user.reauthenticateWithProvider(_appleProvider());
      final code = cred.additionalUserInfo?.authorizationCode;
      if (code != null && code.isNotEmpty) {
        try {
          await FirebaseAuth.instance.revokeTokenWithAuthorizationCode(code);
        } catch (e, st) {
          debugPrint('GoogleAuthService apple revoke: $e\n$st');
        }
      }
      await _persistFirebase(FirebaseAuth.instance.currentUser ?? user);
      return GoogleSignInResult(success: true, account: currentAccount);
    } on FirebaseAuthException catch (e, st) {
      debugPrint(
        'GoogleAuthService.reauthenticateWithAppleForDeletion: \${e.code} \${e.message}\n$st',
      );
      if (_isAppleCancel(e)) {
        return const GoogleSignInResult(success: false, canceled: true);
      }
      return GoogleSignInResult.failed(
        failureStage: 'Apple 재인증',
        errorCode: e.code,
        errorMessage: _appleErrorMessage(e),
      );
    } catch (e, st) {
      debugPrint(
        'GoogleAuthService.reauthenticateWithAppleForDeletion: $e\n$st',
      );
      return GoogleSignInResult.failed(
        failureStage: 'Apple 재인증',
        errorCode: 'APPLE_REAUTH_FAILED',
        errorMessage: 'Apple 로그인 확인에 실패했어요. 잠시 후 다시 시도해 주세요.',
      );
    }
  }

  /// 로그아웃 직전에 호출되는 기기 선점 해제 연결.
  /// 클라우드 동기화 서비스가 만들어질 때 등록되며, Firebase 로그아웃 전에 실행된다.
  static Future<void> Function()? beforeSignOutReleaseDevice;

  Future<void> signOut() async {
    // 로그아웃은 온라인 데이터 허용 여부와 관계없이, 로그인된 계정이면 진행한다.
    // 제한 연령이라도 이미 로그인된 계정은 빠져나올 수 있어야 한다.
    // 로그인되어 있지 않은 제한 모드에서는 기존처럼 로컬 계정 캐시를 지우지 않는다.
    if (!FamilyAccessPolicy.onlineAllowed) {
      try {
        await FirebaseBootstrap.ensureInitializedForParentalConsent();
      } catch (_) {}
      var signedIn = false;
      if (FirebaseBootstrap.isInitialized) {
        try {
          signedIn = FirebaseAuth.instance.currentUser != null;
        } catch (_) {}
      }
      if (!signedIn) return;
    }
    // 인증이 살아 있을 때, 이 설치가 선점한 활성 기기 기록을 서버에서 비운다.
    final releaseDevice = beforeSignOutReleaseDevice;
    if (releaseDevice != null) {
      try {
        await releaseDevice().timeout(const Duration(seconds: 8));
      } catch (e, st) {
        debugPrint('GoogleAuthService.signOut releaseDevice: $e\n$st');
      }
    }
    // 이용권·진도·별을 계정 몫으로 보관한 뒤 게스트 진도를 되살린다.
    await _releaseEntitlements();
    await _releaseProgressToGuest();
    try {
      await _client(allowWhenRestricted: true)?.signOut();
    } catch (e, st) {
      debugPrint('GoogleAuthService.signOut google: $e\n$st');
    }
    if (FirebaseBootstrap.isInitialized) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (e, st) {
        debugPrint('GoogleAuthService.signOut firebase: $e\n$st');
      }
    }
    await _clearPrefs();
    FamilyAccessPolicy.noteCurrentUid(null);
  }

  Future<String?> _linkFirebaseIfReady(GoogleSignInAccount account) async {
    if (!FirebaseBootstrap.isReady) {
      debugPrint(
        'GoogleAuthService._linkFirebaseIfReady: Firebase not ready — local only',
      );
      return 'Firebase가 아직 준비되지 않았습니다.';
    }
    try {
      final auth = await account.authentication;
      debugPrint(
        'GoogleAuthService._linkFirebaseIfReady: idToken=${auth.idToken != null} '
        'accessToken=${auth.accessToken != null}',
      );
      if (auth.idToken == null || auth.idToken!.trim().isEmpty) {
        return 'Google idToken이 비어 있습니다. OAuth 웹 클라이언트(serverClientId)와 '
            'SHA-1(google-services) 설정을 확인하세요.';
      }
      final credential = GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      );
      final cred = await FirebaseAuth.instance.signInWithCredential(credential);
      if (cred.user != null) {
        debugPrint(
          'GoogleAuthService._linkFirebaseIfReady: Firebase uid=${cred.user!.uid}',
        );
        await _persistFirebase(cred.user!);
        return null;
      }
      return 'Firebase 사용자 생성이 비어 있습니다.';
    } on FirebaseAuthException catch (e, st) {
      debugPrint(
        'GoogleAuthService._linkFirebaseIfReady: ${e.code} ${e.message}\n$st',
      );
      return 'Firebase Auth(${e.code}): ${e.message ?? e.code}';
    } catch (e, st) {
      debugPrint('GoogleAuthService._linkFirebaseIfReady: $e\n$st');
      return e.toString();
    }
  }

  Future<void> _persistGoogle(GoogleSignInAccount account) async {
    // Firebase uid 가 있으면 그걸 id 로 저장
    final uid = FirebaseBootstrap.isReady
        ? FirebaseAuth.instance.currentUser?.uid
        : null;
    await _prefs.setString(StorageKeys.googleUserId, uid ?? account.id);
    await _prefs.setString(StorageKeys.googleUserEmail, account.email);
    await _prefs.setString(
      StorageKeys.googleUserDisplayName,
      account.displayName ?? account.email,
    );
    final photo = account.photoUrl;
    if (photo != null && photo.isNotEmpty) {
      await _prefs.setString(StorageKeys.googleUserPhotoUrl, photo);
    } else {
      await _prefs.remove(StorageKeys.googleUserPhotoUrl);
    }
  }

  Future<void> _persistFirebase(User user) async {
    await _prefs.setString(StorageKeys.googleUserId, user.uid);
    await _prefs.setString(StorageKeys.googleUserEmail, user.email ?? '');
    await _prefs.setString(
      StorageKeys.googleUserDisplayName,
      user.displayName ?? user.email ?? '학습자',
    );
    final photo = user.photoURL;
    if (photo != null && photo.isNotEmpty) {
      await _prefs.setString(StorageKeys.googleUserPhotoUrl, photo);
    }
  }

  Future<void> _releaseProgressToGuest() async {
    try {
      await ProgressOwnership(_prefs).releaseToGuest();
    } catch (e, st) {
      debugPrint('GoogleAuthService._releaseProgressToGuest: $e\n$st');
    }
  }

  /// 현재 계정의 이용권을 uid 몫으로 따로 보관하고 기기 전역 플래그를 비운다.
  /// 보관분은 같은 계정으로 다시 로그인할 때 되살아나 미전송 구매 업로드도 이어진다.
  Future<void> _releaseEntitlements({bool discard = false, String? uid}) async {
    try {
      final id =
          uid ??
          (FirebaseBootstrap.isReady
              ? FirebaseAuth.instance.currentUser?.uid
              : null) ??
          _prefs.getString(StorageKeys.googleUserId);
      await AccountEntitlementGuard.releaseOnSignOut(
        _prefs,
        id,
        discard: discard,
      );
    } catch (e, st) {
      debugPrint('GoogleAuthService._releaseEntitlements: $e\n$st');
    }
  }

  Future<void> _clearPrefs() async {
    await _prefs.remove(StorageKeys.googleUserId);
    await _prefs.remove(StorageKeys.googleUserEmail);
    await _prefs.remove(StorageKeys.googleUserDisplayName);
    await _prefs.remove(StorageKeys.googleUserPhotoUrl);
  }

  /// 계정 삭제용 로컬 캐시 (학습 점수·오답·지문은 유지).
  Future<void> _clearAccountLocalCaches() async {
    await _prefs.remove(StorageKeys.userInviteCodeCache);
    await _prefs.remove(StorageKeys.claimedGiftMailIds);
    await _prefs.remove(StorageKeys.progressLocalSnapshot);
    await _prefs.remove(StorageKeys.progressLocalSnapshotAt);
    await _prefs.remove(StorageKeys.starLedgerV1);
    await _prefs.remove(StorageKeys.starSpendTotalsV1);
    await _prefs.remove(StorageKeys.starSpendPendingV1);
    await _prefs.remove(StorageKeys.starSpendEventsV1);
    await _prefs.remove('star_grant_events_v1');
    await _prefs.remove('star_spend_recent_v1');
    await _prefs.remove(StorageKeys.lastStarSpendUploadAt);
    await _prefs.remove(StorageKeys.starSpendCloudCacheV1);
    await _prefs.remove(StorageKeys.starSpendCloudCacheAt);
    await _prefs.remove(StorageKeys.customDisplayName);
  }

  /// 최근 로그인 재확인 — Google 로그인 UI + Firebase reauthenticate.
  Future<GoogleSignInResult> reauthenticateWithGoogle() async {
    if (!FamilyAccessPolicy.onlineAllowed) return _restrictedSignIn();
    try {
      if (!FirebaseBootstrap.isReady) {
        return const GoogleSignInResult(
          success: false,
          errorMessage: 'Firebase가 준비되지 않았습니다.',
        );
      }
      // 신선한 자격 증명을 위해 Google 세션만 해제 후 다시 로그인
      try {
        await _client()?.signOut();
      } catch (_) {}
      final google = _client();
      if (google == null) {
        return const GoogleSignInResult(
          success: false,
          errorMessage: 'Google 로그인 클라이언트를 시작하지 못했습니다.',
        );
      }
      final account = await google.signIn();
      if (account == null) {
        return const GoogleSignInResult(success: false, canceled: true);
      }
      final auth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      );
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.reauthenticateWithCredential(credential);
        await _persistFirebase(user);
      } else {
        final cred = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );
        if (cred.user != null) {
          await _persistFirebase(cred.user!);
        }
      }
      await _persistGoogle(account);
      return GoogleSignInResult(success: true, account: currentAccount);
    } catch (e, st) {
      debugPrint('GoogleAuthService.reauthenticateWithGoogle: $e\n$st');
      return GoogleSignInResult.fromCaught(
        e,
        st,
        failureStage: 'Google 계정 인증 / Android OAuth',
      );
    }
  }

  /// Firebase Auth 사용자 삭제. requires-recent-login 시 예외 전파.
  Future<void> deleteFirebaseUser() async {
    if (!FirebaseBootstrap.isReady) {
      throw StateError('Firebase가 준비되지 않았습니다.');
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('로그인된 사용자가 없습니다.');
    }
    await user.delete();
  }

  /// Play 준수 계정 삭제 오케스트레이션.
  ///
  /// [wipeCloud]에서 친구·우편·users/inviteIndex 등 Firestore 정리를 수행한 뒤
  /// Auth 사용자를 삭제하고 로컬 Google/초대/선물/진도스냅샷 prefs만 지웁니다.
  Future<AccountDeleteResult> deleteMyAccount({
    required Future<void> Function(String expectedUid) wipeCloud,
    @visibleForTesting User? userOverride,
    @visibleForTesting Future<void> Function(User user)? deleteUserOverride,
    @visibleForTesting User? Function()? currentUserOverride,
  }) async {
    if (userOverride == null) {
      if (!FirebaseBootstrap.isInitialized) {
        try {
          await FirebaseBootstrap.ensureInitializedForParentalConsent();
        } catch (_) {}
      }
      if (!FirebaseBootstrap.isInitialized) {
        return const AccountDeleteResult.failed('Firebase가 준비되지 않았습니다.');
      }
    }
    var user = userOverride ?? FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const AccountDeleteResult.needsReauth();
    }

    final deletedUid = user.uid;
    // Apple 로그인 계정: 삭제 전에 Apple 재인증을 하고 토큰을 폐기한다.
    if (isAppleUser && isAppleSignInAvailable) {
      final apple = await reauthenticateWithAppleForDeletion();
      if (!apple.success) {
        return AccountDeleteResult.failed(
          apple.canceled
              ? '로그인이 취소되어 계정 삭제를 중단했습니다.'
              : (apple.errorMessage ?? 'Apple 로그인 확인에 실패했습니다.'),
        );
      }
      user = FirebaseAuth.instance.currentUser ?? user;
    }
    try {
      final currentBeforeWipe = currentUserOverride != null
          ? currentUserOverride()
          : (userOverride ?? FirebaseAuth.instance.currentUser);
      if (currentBeforeWipe?.uid != deletedUid || user.uid != deletedUid) {
        throw StateError('Account changed before deletion');
      }
      await wipeCloud(deletedUid);
    } catch (e, st) {
      debugPrint('GoogleAuthService.deleteMyAccount wipeCloud: $e\n$st');
      return AccountDeleteResult.failed(
        '클라우드 데이터를 지우지 못해 계정 삭제를 보류했습니다. 다시 시도해 주세요.',
      );
    }

    final currentAfterWipe = currentUserOverride != null
        ? currentUserOverride()
        : (userOverride ?? FirebaseAuth.instance.currentUser);
    if (currentAfterWipe == null || currentAfterWipe.uid != deletedUid) {
      return const AccountDeleteResult.failed(
        '계정이 바뀌어 계정 삭제를 보류했습니다. 다시 시도해 주세요.',
      );
    }

    try {
      if (deleteUserOverride != null) {
        await deleteUserOverride(user);
      } else {
        await user.delete();
      }
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'GoogleAuthService.deleteMyAccount delete: ${e.code} ${e.message}',
      );
      if (e.code == 'requires-recent-login') {
        return const AccountDeleteResult.needsReauth();
      }
      return AccountDeleteResult.failed(e.message ?? e.code);
    } catch (e, st) {
      debugPrint('GoogleAuthService.deleteMyAccount delete: $e\n$st');
      return AccountDeleteResult.failed(e.toString());
    }

    try {
      await _client()?.signOut();
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await _clearPrefs();
    await _clearAccountLocalCaches();
    // 삭제된 계정의 이용권은 보관하지 않고 버린다.
    await _releaseEntitlements(discard: true, uid: deletedUid);
    return const AccountDeleteResult.success();
  }
}

class GoogleAccountSnapshot {
  const GoogleAccountSnapshot({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;

  bool get isAdmin => AdminConfig.isAdminEmail(email);
}

class GoogleSignInResult {
  const GoogleSignInResult({
    required this.success,
    this.account,
    this.canceled = false,
    this.errorMessage,
    this.failureStage,
    this.errorCode,
    this.diagnosis,
  });

  factory GoogleSignInResult.failed({
    required String failureStage,
    required String errorCode,
    required String errorMessage,
  }) {
    return GoogleSignInResult(
      success: false,
      failureStage: failureStage,
      errorCode: errorCode,
      errorMessage: errorMessage,
      diagnosis: GoogleSignInDiagnosis.fromCodes(
        errorCode: errorCode,
        errorMessage: errorMessage,
      ),
    );
  }

  factory GoogleSignInResult.fromCaught(
    Object error,
    StackTrace stack, {
    required String failureStage,
  }) {
    final diagnosis = GoogleSignInDiagnosis.fromError(error, stack);
    final api = diagnosis.apiCode;
    return GoogleSignInResult(
      success: false,
      failureStage: failureStage,
      errorCode: api == null
          ? (diagnosis.platformCode ?? 'GOOGLE_SIGN_IN_FAILED')
          : 'ApiException: $api',
      errorMessage: diagnosis.raw,
      diagnosis: diagnosis,
    );
  }

  final bool success;
  final GoogleAccountSnapshot? account;
  final bool canceled;
  final String? errorMessage;
  final String? failureStage;
  final String? errorCode;
  final GoogleSignInDiagnosis? diagnosis;

  GoogleSignInDiagnosis get resolvedDiagnosis =>
      diagnosis ??
      GoogleSignInDiagnosis.fromCodes(
        errorCode: errorCode,
        errorMessage: errorMessage,
        canceled: canceled,
        success: success,
      );
}

/// 계정 삭제 결과.
class AccountDeleteResult {
  const AccountDeleteResult._(this.status, [this.message]);

  const AccountDeleteResult.success() : this._(AccountDeleteStatus.success);

  const AccountDeleteResult.needsReauth()
    : this._(AccountDeleteStatus.needsReauth);

  const AccountDeleteResult.failed(String message)
    : this._(AccountDeleteStatus.failed, message);

  final AccountDeleteStatus status;
  final String? message;

  bool get isSuccess => status == AccountDeleteStatus.success;
  bool get needsReauth => status == AccountDeleteStatus.needsReauth;
  bool get isFailed => status == AccountDeleteStatus.failed;
}

enum AccountDeleteStatus { success, needsReauth, failed }
