import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/settings/presentation/parental_consent_screen.dart';
import 'package:morpheusmath/core/services/installed_app_version.dart';
import 'package:morpheusmath/core/widgets/apple_sign_in_button.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/widgets/sound_toggle_volume_tile.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/private_progress_uploader.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';
import 'package:morpheusmath/features/social/presentation/admin_star_spend_summary_sheet.dart';
import 'package:morpheusmath/features/settings/presentation/teacher_subscription_section.dart';
import 'package:morpheusmath/features/social/data/friend_repository.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    builder: (context) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends ConsumerStatefulWidget {
  const _SettingsDialog();

  @override
  ConsumerState<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends ConsumerState<_SettingsDialog> {
  bool _googleBusy = false;
  bool _progressBusy = false;
  bool _displayNameBusy = false;
  String? _inviteCode;
  late final TextEditingController _displayNameCtrl;

  @override
  void initState() {
    super.initState();
    FamilyAccessPolicy.policyRevision.addListener(_onParentalPolicyRevision);
    final prefs = ref.read(sharedPreferencesProvider);
    _displayNameCtrl = TextEditingController(
      text: prefs.getString(StorageKeys.customDisplayName) ?? '',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sync = ref.read(cloudSyncServiceProvider);
      setState(() => _inviteCode = sync.cachedInviteCode);
      if (sync.isCloudAvailable) {
        sync
            .ensureUserProfile()
            .then((code) {
              if (!mounted) return;
              if (code != null) setState(() => _inviteCode = code);
            })
            .catchError((e) {
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('아이디코드 준비 실패: $e')));
            });
      }
    });
  }

  /// 보호자 동의가 앱을 다시 켜지 않고 확인되면 설정 화면도 바로 다시 그린다.
  void _onParentalPolicyRevision() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FamilyAccessPolicy.policyRevision.removeListener(_onParentalPolicyRevision);
    _displayNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveDisplayName() async {
    if (_displayNameBusy) return;
    setState(() => _displayNameBusy = true);
    final err = await ref
        .read(cloudSyncServiceProvider)
        .saveCustomDisplayName(_displayNameCtrl.text);
    if (!mounted) return;
    setState(() => _displayNameBusy = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    final shown = resolveDisplayName(ref.read(sharedPreferencesProvider));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('표시 이름을 저장했습니다: $shown')));
  }

  Future<void> _handleGoogleAuth({required bool signIn, bool apple = false}) =>
      _handleAuth(signIn: signIn, apple: apple);

  /// Google·Apple 공통 로그인/로그아웃 처리 (성공 뒤 동기화·아이디코드 흐름 동일).
  Future<void> _handleAuth({required bool signIn, bool apple = false}) async {
    if (!FamilyAccessPolicy.onlineAllowed || _googleBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _googleBusy = true);
    final auth = ref.read(googleAuthServiceProvider);
    if (signIn) {
      final result = apple ? await auth.signInWithApple() : await auth.signIn();
      if (mounted) {
        ref.invalidate(googleAccountProvider);
        if (result.success) {
          // 별·진도 클라우드 동기화 + 아이디코드 생성
          try {
            await ref
                .read(cloudSyncServiceProvider)
                .onSignedIn(claimDevice: true);
            if (mounted) {
              await resolveProgressOwnerConflictIfNeeded(context, ref);
            }
            final code = await ref
                .read(cloudSyncServiceProvider)
                .ensureUserProfile();
            if (mounted) setState(() => _inviteCode = code);
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('아이디코드 준비 실패: $e')));
            }
          }
          final name =
              result.account?.displayName ?? result.account?.email ?? '';
          final codeHint = _inviteCode != null ? ' · 아이디코드 $_inviteCode' : '';
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.googleSignInSuccess(name)}$codeHint'),
            ),
          );
        } else if (result.canceled) {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('로그인이 취소되었습니다.')));
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.errorMessage ??
                    (apple ? 'Apple 로그인에 실패했어요.' : l10n.googleSignInFailed),
              ),
            ),
          );
        }
        if (mounted) setState(() => _googleBusy = false);
      }
    } else {
      try {
        await ref
            .read(cloudSyncServiceProvider)
            .flushPushNow(reason: 'sign-out');
      } catch (_) {}
      await auth.signOut();
      FamilyAccessPolicy.noteCurrentUid(null);
      if (mounted) {
        ref.invalidate(googleAccountProvider);
        setState(() {
          _googleBusy = false;
          _inviteCode = null;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.googleSignOutSuccess)));
      }
    }
  }

  Future<void> _saveProgress() async {
    if (_progressBusy) return;
    setState(() => _progressBusy = true);
    var msg = '';
    var ownerConflict = false;
    var offline = false;
    try {
      // 서비스 안의 40초 제한이 먼저 끝나지만, 어떤 경우에도 busy가 풀리도록 한 번 더 제한한다.
      msg =
          await ref
              .read(cloudSyncServiceProvider)
              .saveProgressEverywhere()
              .timeout(const Duration(seconds: 45)) ??
          '진도를 저장했습니다.';
    } on ProgressOwnerConflictException catch (e) {
      ownerConflict = true;
      msg = e.message;
    } on ProgressOfflineException {
      offline = true;
    } on TimeoutException {
      offline = true;
    } on ProgressSaveException catch (e) {
      msg = e.message;
    } catch (e) {
      msg = '진도 저장에 실패했습니다. 인터넷 연결을 확인한 뒤 다시 시도해 주세요. (${e.runtimeType})';
    }
    if (!mounted) return;
    setState(() => _progressBusy = false);
    if (ownerConflict) {
      await resolveProgressOwnerConflictIfNeeded(context, ref);
      return;
    }
    if (offline) {
      await showProgressOfflineDialog(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _confirmDeleteAccount() async {
    if (_googleBusy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const _AccountDeleteConfirmDialog(),
    );
    if (confirmed != true || !mounted) return;
    await _runDeleteAccount();
  }

  Future<void> _runDeleteAccount({bool retried = false}) async {
    if (!mounted) return;
    setState(() => _googleBusy = true);
    final auth = ref.read(googleAuthServiceProvider);
    final messenger = ScaffoldMessenger.of(context);

    final result = await auth.deleteMyAccount(
      wipeCloud: (uid) async {
        await ref
            .read(friendRepositoryProvider)
            .deleteMySocialData(expectedUid: uid);
        await ref
            .read(cloudSyncServiceProvider)
            .deleteMyCloudData(expectedUid: uid);
        await ParentalConsentAccountBinder(
          ref.read(sharedPreferencesProvider),
        ).onAccountDeleted(uid, enforceCurrentUid: true);
      },
    );

    if (!mounted) return;

    if (result.isSuccess) {
      ref.invalidate(googleAccountProvider);
      setState(() {
        _googleBusy = false;
        _inviteCode = null;
      });
      messenger.showSnackBar(const SnackBar(content: Text('계정이 삭제되었습니다.')));
      return;
    }

    if (result.needsReauth) {
      if (retried) {
        setState(() => _googleBusy = false);
        messenger.showSnackBar(
          const SnackBar(content: Text('최근 로그인 확인에 실패했습니다. 다시 시도해 주세요.')),
        );
        return;
      }
      setState(() => _googleBusy = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            auth.isAppleUser
                ? '보안을 위해 Apple 로그인을 다시 진행합니다.'
                : '보안을 위해 Google 로그인을 다시 진행합니다.',
          ),
        ),
      );
      final reauth = auth.isAppleUser
          ? await auth.reauthenticateWithAppleForDeletion()
          : await auth.reauthenticateWithGoogle();
      if (!mounted) return;
      if (reauth.success) {
        ref.invalidate(googleAccountProvider);
        await _runDeleteAccount(retried: true);
        return;
      }
      setState(() => _googleBusy = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            reauth.canceled
                ? '로그인이 취소되어 계정 삭제를 중단했습니다.'
                : (reauth.errorMessage ?? '재인증에 실패했습니다.'),
          ),
        ),
      );
      return;
    }

    setState(() => _googleBusy = false);
    messenger.showSnackBar(
      SnackBar(content: Text(result.message ?? '계정 삭제에 실패했습니다.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vibration = ref.watch(vibrationEnabledProvider);
    final backgroundMusic = ref.watch(backgroundMusicEnabledProvider);
    final backgroundMusicVolume = ref.watch(backgroundMusicVolumeProvider);
    final soundEffects = ref.watch(soundEffectsEnabledProvider);
    final soundEffectsVolume = ref.watch(soundEffectsVolumeProvider);
    final locale = ref.watch(localeCodeProvider);
    final googleAccount = ref.watch(googleAuthServiceProvider).currentAccount;
    final cloudSync = ref.watch(cloudSyncServiceProvider);
    final isAdmin = googleAccount?.isAdmin ?? false;
    final inset = responsiveValue(context: context, phone: 16, tablet: 24);
    final maxW = responsiveValue(context: context, phone: 360, tablet: 420);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, maxHeight: 520),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF2F4F3E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF6B4C2A), width: 5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SettingsHeader(
                  title: l10n.settings,
                  onClose: () => Navigator.of(context).pop(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(inset, 4, inset, inset),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SettingsSection(
                          icon: Icons.g_mobiledata_rounded,
                          title: l10n.googleAccountTitle,
                          subtitle: l10n.googleAccountSettingsHint,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                googleAccount != null
                                    ? '${googleAccount.displayName}\n${googleAccount.email}'
                                    : l10n.googleAccountNotLinked,
                                style: AppTypography.statValue(
                                  context,
                                ).copyWith(fontSize: 13, height: 1.35),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final prefs = ref.read(
                                      sharedPreferencesProvider,
                                    );
                                    await showDialog<void>(
                                      context: context,
                                      builder: (_) =>
                                          GuardianAgeManagementDialog(
                                            prefs: prefs,
                                            existingInviteCode: _inviteCode,
                                            studentOwnEmail:
                                                googleAccount?.email,
                                            onPolicyChanged: () {
                                              ref.invalidate(
                                                googleAccountProvider,
                                              );
                                              if (mounted) setState(() {});
                                            },
                                          ),
                                    );
                                    if (mounted) setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.manage_accounts_outlined,
                                    size: 16,
                                    color: Colors.white70,
                                  ),
                                  label: Text(
                                    '연령대 · 보호자 동의 관리 (${FamilyAccessPolicy.bandLabelKo(FamilyAccessPolicy.band)})',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              if (googleAccount != null) ...[
                                const SizedBox(height: 8),
                                StarBurstButton(
                                  onPressed: _progressBusy
                                      ? null
                                      : _saveProgress,
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.teal.withValues(
                                    alpha: 0.25,
                                  ),
                                  child: Text(
                                    _progressBusy
                                        ? '저장 중…'
                                        : cloudSync.isCloudAvailable
                                        ? '진도 상황 서버 저장'
                                        : '진도 상황 로컬 저장',
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              if (!FamilyAccessPolicy.onlineAllowed)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '기기에서 학습 중 · 보호자 동의 후 로그인·진도 저장·선생님 연결을 이용할 수 있어요.',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    StarBurstButton(
                                      onPressed: () async {
                                        final prefs = ref.read(
                                          sharedPreferencesProvider,
                                        );
                                        await Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                ParentalConsentScreen(
                                                  prefs: prefs,
                                                  existingInviteCode:
                                                      _inviteCode,
                                                  studentOwnEmail:
                                                      googleAccount?.email,
                                                  onPolicyChanged: () {
                                                    ref.invalidate(
                                                      googleAccountProvider,
                                                    );
                                                    if (mounted)
                                                      setState(() {});
                                                  },
                                                ),
                                          ),
                                        );
                                        if (mounted) setState(() {});
                                      },
                                      scale: ButtonScale.small,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 9,
                                      ),
                                      borderRadius: 18,
                                      backgroundColor: Colors.amber.withValues(
                                        alpha: 0.25,
                                      ),
                                      child: const Text('보호자 동의 후 온라인 학습 열기'),
                                    ),
                                  ],
                                )
                              else if (_googleBusy)
                                const Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.lightGreenAccent,
                                    ),
                                  ),
                                )
                              else
                                StarBurstButton(
                                  onPressed: () => _handleGoogleAuth(
                                    signIn: googleAccount == null,
                                  ),
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: Text(
                                    googleAccount == null
                                        ? l10n.googleSignIn
                                        : l10n.googleSignOut,
                                  ),
                                ),
                              if (FamilyAccessPolicy.onlineAllowed &&
                                  !_googleBusy &&
                                  googleAccount == null &&
                                  GoogleAuthService.isAppleSignInAvailable) ...[
                                const SizedBox(height: 10),
                                AppleSignInButton(
                                  onPressed: () =>
                                      _handleAuth(signIn: true, apple: true),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final prefs = ref.read(
                                      sharedPreferencesProvider,
                                    );
                                    await showDialog<void>(
                                      context: context,
                                      builder: (_) =>
                                          GuardianAgeManagementDialog(
                                            prefs: prefs,
                                            existingInviteCode: _inviteCode,
                                            studentOwnEmail:
                                                googleAccount?.email,
                                            onPolicyChanged: () {
                                              ref.invalidate(
                                                googleAccountProvider,
                                              );
                                              if (mounted) setState(() {});
                                            },
                                          ),
                                    );
                                    if (mounted) setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.manage_accounts_outlined,
                                    size: 16,
                                    color: Colors.white70,
                                  ),
                                  label: Text(
                                    '연령대 · 보호자 동의 관리 (${FamilyAccessPolicy.bandLabelKo(FamilyAccessPolicy.band)})',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              if (googleAccount != null) ...[
                                const SizedBox(height: 8),
                                if (_inviteCode != null)
                                  Row(
                                    children: [
                                      const Text(
                                        '아이디코드: ',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      SelectableText(
                                        _inviteCode!,
                                        style: const TextStyle(
                                          color: Colors.amberAccent,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                          fontSize: 15,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: '복사',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () {
                                          Clipboard.setData(
                                            ClipboardData(text: _inviteCode!),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text('아이디코드를 복사했습니다'),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.copy,
                                          size: 16,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  )
                                else if (!ref
                                    .read(cloudSyncServiceProvider)
                                    .isCloudAvailable) ...[
                                  const Text(
                                    '클라우드 로그인 필요 — 다시 Google 로그인해 아이디코드를 받으세요',
                                    style: TextStyle(
                                      color: Colors.orangeAccent,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ] else ...[
                                  const Text(
                                    '아이디코드 준비 중…',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: _googleBusy
                                          ? null
                                          : () async {
                                              final messenger =
                                                  ScaffoldMessenger.of(context);
                                              try {
                                                final code = await ref
                                                    .read(
                                                      cloudSyncServiceProvider,
                                                    )
                                                    .ensureUserProfile();
                                                if (!mounted) return;
                                                setState(
                                                  () => _inviteCode = code,
                                                );
                                                if (code == null) {
                                                  messenger.showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        '아이디코드를 받지 못했습니다. 클라우드 상태를 확인하세요.',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              } catch (e) {
                                                if (!mounted) return;
                                                messenger.showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      '아이디코드 준비 실패: $e',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                      child: const Text('다시 받기'),
                                    ),
                                  ),
                                ],
                              ],
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final prefs = ref.read(
                                      sharedPreferencesProvider,
                                    );
                                    await showDialog<void>(
                                      context: context,
                                      builder: (_) =>
                                          GuardianAgeManagementDialog(
                                            prefs: prefs,
                                            existingInviteCode: _inviteCode,
                                            studentOwnEmail:
                                                googleAccount?.email,
                                            onPolicyChanged: () {
                                              ref.invalidate(
                                                googleAccountProvider,
                                              );
                                              if (mounted) setState(() {});
                                            },
                                          ),
                                    );
                                    if (mounted) setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.manage_accounts_outlined,
                                    size: 16,
                                    color: Colors.white70,
                                  ),
                                  label: Text(
                                    '연령대 · 보호자 동의 관리 (${FamilyAccessPolicy.bandLabelKo(FamilyAccessPolicy.band)})',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              if (googleAccount != null) ...[
                                const SizedBox(height: 12),
                                const Text(
                                  '표시 이름',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _displayNameCtrl,
                                  maxLength: 16,
                                  decoration: const InputDecoration(
                                    hintText: '앱에 보일 이름 (2~16자)',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                    counterText: '',
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: StarBurstButton(
                                    onPressed: _displayNameBusy
                                        ? null
                                        : _saveDisplayName,
                                    scale: ButtonScale.small,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    borderRadius: 16,
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.08,
                                    ),
                                    child: Text(
                                      _displayNameBusy ? '저장 중…' : '표시 이름 저장',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '비우면 Google 이름·이메일을 사용합니다. (현재: '
                                  '${resolveDisplayName(ref.watch(sharedPreferencesProvider))})',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                    height: 1.3,
                                  ),
                                ),
                              ],

                              if (isAdmin) ...[
                                const SizedBox(height: 8),
                                StarBurstButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push(AppRoutes.mathTraining);
                                  },
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: const Text('개발자 · 구 연산학습소'),
                                ),
                                const SizedBox(height: 8),
                                StarBurstButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push(AppRoutes.adminGift);
                                  },
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: const Text('관리자 · 선물 보내기'),
                                ),
                                const SizedBox(height: 8),
                                StarBurstButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push(AppRoutes.adminDeveloperInbox);
                                  },
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: const Text('관리자 · 받은 쪽지함'),
                                ),
                                const SizedBox(height: 8),
                                StarBurstButton(
                                  onPressed: () =>
                                      showAdminStarSpendSummary(context, ref),
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: const Text('관리자 · 별 사용 요약'),
                                ),
                                const SizedBox(height: 8),
                                StarBurstButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push(AppRoutes.adminTtsVoices);
                                  },
                                  scale: ButtonScale.small,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  borderRadius: 20,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  child: const Text('관리자 · TTS 목소리 확인'),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: TeacherSubscriptionSection(
                                    compact: true,
                                    onChanged: () {
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    final prefs = ref.read(
                                      sharedPreferencesProvider,
                                    );
                                    await showDialog<void>(
                                      context: context,
                                      builder: (_) =>
                                          GuardianAgeManagementDialog(
                                            prefs: prefs,
                                            existingInviteCode: _inviteCode,
                                            studentOwnEmail:
                                                googleAccount?.email,
                                            onPolicyChanged: () {
                                              ref.invalidate(
                                                googleAccountProvider,
                                              );
                                              if (mounted) setState(() {});
                                            },
                                          ),
                                    );
                                    if (mounted) setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.manage_accounts_outlined,
                                    size: 16,
                                    color: Colors.white70,
                                  ),
                                  label: Text(
                                    '연령대 · 보호자 동의 관리 (${FamilyAccessPolicy.bandLabelKo(FamilyAccessPolicy.band)})',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              if (googleAccount != null) ...[
                                const SizedBox(height: 4),
                                TextButton(
                                  onPressed: _googleBusy
                                      ? null
                                      : _confirmDeleteAccount,
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.redAccent,
                                  ),
                                  child: const Text('계정 삭제'),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _SettingsSection(
                          icon: Icons.vibration_outlined,
                          title: l10n.vibration,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  vibration ? l10n.on : l10n.off,
                                  style: AppTypography.statValue(context),
                                ),
                              ),
                              Switch.adaptive(
                                value: vibration,
                                activeTrackColor: const Color(0xFF7CB342),
                                onChanged: (value) {
                                  ref
                                      .read(vibrationEnabledProvider.notifier)
                                      .setEnabled(value);
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _SettingsSection(
                          icon: backgroundMusic
                              ? Icons.music_note_outlined
                              : Icons.music_off_outlined,
                          title: l10n.settingsBackgroundMusic,
                          child: DarkSoundToggleVolume(
                            toggleKey: const ValueKey('settings-bgm'),
                            sliderKey: const ValueKey('settings-bgm-volume'),
                            enabledLabel: l10n.on,
                            disabledLabel: l10n.off,
                            volumeLabel: l10n.settingsBackgroundMusicVolume,
                            enabled: backgroundMusic,
                            volume: backgroundMusicVolume,
                            onEnabledChanged: (value) =>
                                applyBackgroundMusicEnabled(ref, value),
                            onVolumeChanged: (value) =>
                                applyBackgroundMusicVolume(ref, value),
                            valueStyle: AppTypography.statValue(context),
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _SettingsSection(
                          icon: soundEffects
                              ? Icons.volume_up_outlined
                              : Icons.volume_off_outlined,
                          title: l10n.settingsSoundEffects,
                          child: DarkSoundToggleVolume(
                            toggleKey: const ValueKey('settings-sfx'),
                            sliderKey: const ValueKey('settings-sfx-volume'),
                            enabledLabel: l10n.on,
                            disabledLabel: l10n.off,
                            volumeLabel: l10n.settingsSoundEffectsVolume,
                            enabled: soundEffects,
                            volume: soundEffectsVolume,
                            onEnabledChanged: (value) =>
                                applySoundEffectsEnabled(ref, value),
                            onVolumeChanged: (value) =>
                                applySoundEffectsVolume(ref, value),
                            valueStyle: AppTypography.statValue(context),
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        _SettingsSection(
                          icon: Icons.translate_outlined,
                          title: l10n.languageSelectionTitle,
                          subtitle: l10n.languageSelectionSubtitle,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final code in const ['ko', 'en', 'ja', 'zh'])
                                _LanguageChip(
                                  label: switch (code) {
                                    'ko' => l10n.languageKorean,
                                    'en' => l10n.languageEnglish,
                                    'ja' => l10n.languageJapanese,
                                    'zh' => l10n.languageChinese,
                                    _ => code,
                                  },
                                  selected: locale == code,
                                  onTap: () async {
                                    await ref
                                        .read(localeCodeProvider.notifier)
                                        .setLocale(code);
                                  },
                                ),
                            ],
                          ),
                        ),
                        SizedBox(height: inset * 0.75),
                        if (kDebugMode && isAdmin)
                          _SettingsSection(
                            icon: Icons.science_outlined,
                            title: '임시',
                            subtitle: '전적 초기화 · 별 추가',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FilledButton.tonal(
                                  onPressed: () async {
                                    await ref
                                        .read(gamificationRepositoryProvider)
                                        .resetAllForTesting();
                                    await ref
                                        .read(trainingScoreRepositoryProvider)
                                        .clearAll();
                                    await ref
                                        .read(mathWrongRepositoryProvider)
                                        .clearAll();
                                    if (!context.mounted) return;
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    Navigator.of(context).pop();
                                    messenger.showSnackBar(
                                      const SnackBar(
                                        content: Text('전적 초기화 완료'),
                                        duration: Duration(milliseconds: 1200),
                                        backgroundColor: Colors.orangeAccent,
                                      ),
                                    );
                                  },
                                  child: const Text('전적 초기화'),
                                ),
                                const SizedBox(height: 8),
                                FilledButton.tonal(
                                  onPressed: () async {
                                    await ref
                                        .read(gamificationRepositoryProvider)
                                        .addTestStar();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('별 +1'),
                                        duration: Duration(milliseconds: 800),
                                        backgroundColor: Colors.amber,
                                      ),
                                    );
                                  },
                                  child: const Text('별 추가'),
                                ),
                              ],
                            ),
                          ),
                        if (isAdmin) ...[
                          SizedBox(height: inset * 0.75),

                          // Cloud AI 키 관리 섹션 — 관리자만 (일반 사용자는 서버 AI)
                          Consumer(
                            builder: (context, ref, _) {
                              final preferred = ref.watch(
                                preferredCloudAiProviderProvider,
                              );
                              final active = resolveActiveCloudProvider(ref);

                              return _SettingsSection(
                                icon: Icons.key_outlined,
                                title: l10n.settingsCloudAiApiKeyTitle,
                                subtitle: l10n.settingsCloudAiApiKeySubtitle,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '현재 기본: ${cloudAiProviderLabel(active)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.lightGreenAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    ...CloudAIProvider.values.map((provider) {
                                      final configured = cloudApiKeyIsSet(
                                        ref,
                                        provider,
                                      );
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 3,
                                        ),
                                        child: Text(
                                          '${cloudAiProviderLabel(provider)}: ${cloudAiKeyStatus(ref, provider)}'
                                          '${preferred == provider ? ' (기본)' : ''}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: configured
                                                ? Colors.greenAccent
                                                : Colors.orangeAccent,
                                          ),
                                        ),
                                      );
                                    }),
                                    const SizedBox(height: 8),
                                    StarBurstButton(
                                      onPressed: () async {
                                        final nav = Navigator.of(context);
                                        nav.pop();
                                        await openCloudApiKeyScreen(
                                          context,
                                          initialProvider: preferred ?? active,
                                        );
                                      },
                                      scale: ButtonScale.small,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 10,
                                      ),
                                      borderRadius: 20,
                                      backgroundColor: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.settings, size: 16),
                                          const SizedBox(width: 6),
                                          Text(
                                            l10n.settingsCloudAiManageButton,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                        SizedBox(height: inset * 0.75),
                        _SettingsSection(
                          icon: Icons.info_outline,
                          title: l10n.settingsAboutTitle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.settingsAppVersion(
                                  ref
                                          .watch(installedVersionLabelProvider)
                                          .value ??
                                      AppLaunchConfig.versionLabel,
                                ),
                                style: AppTypography.statValue(context),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppLaunchConfig.packageId,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.45),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _AboutLinkRow(
                                label: l10n.settingsSupportEmail,
                                value: AppLaunchConfig.hasSupportEmail
                                    ? AppLaunchConfig.supportEmail
                                    : l10n.settingsSupportEmailPending,
                                enabled: AppLaunchConfig.hasSupportEmail,
                                onTap: AppLaunchConfig.hasSupportEmail
                                    ? () => _launchExternalUrl(
                                        context,
                                        Uri(
                                          scheme: 'mailto',
                                          path: AppLaunchConfig.supportEmail,
                                        ),
                                        l10n.settingsPolicyOpenFailed,
                                      )
                                    : null,
                                onLongPress: AppLaunchConfig.hasSupportEmail
                                    ? () {
                                        Clipboard.setData(
                                          ClipboardData(
                                            text: AppLaunchConfig.supportEmail,
                                          ),
                                        );
                                      }
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              _AboutLinkRow(
                                label: l10n.settingsPrivacyPolicy,
                                value: AppLaunchConfig.hasPrivacyPolicy
                                    ? AppLaunchConfig.privacyPolicyUrl
                                    : l10n.settingsPolicyPending,
                                enabled: AppLaunchConfig.hasPrivacyPolicy,
                                onTap: AppLaunchConfig.hasPrivacyPolicy
                                    ? () => _launchExternalUrl(
                                        context,
                                        Uri.parse(
                                          AppLaunchConfig.privacyPolicyUrl,
                                        ),
                                        l10n.settingsPolicyOpenFailed,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              _AboutLinkRow(
                                label: l10n.settingsTermsOfService,
                                value: AppLaunchConfig.hasTermsOfService
                                    ? AppLaunchConfig.termsOfServiceUrl
                                    : l10n.settingsPolicyPending,
                                enabled: AppLaunchConfig.hasTermsOfService,
                                onTap: AppLaunchConfig.hasTermsOfService
                                    ? () => _launchExternalUrl(
                                        context,
                                        Uri.parse(
                                          AppLaunchConfig.termsOfServiceUrl,
                                        ),
                                        l10n.settingsPolicyOpenFailed,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _launchExternalUrl(
  BuildContext context,
  Uri uri,
  String errorMessage,
) async {
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorMessage)));
  }
}

class _AboutLinkRow extends StatelessWidget {
  const _AboutLinkRow({
    required this.label,
    required this.value,
    required this.enabled,
    this.onTap,
    this.onLongPress,
  });

  final String label;
  final String value;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final valueStyle = TextStyle(
      fontSize: 12,
      color: enabled ? Colors.lightBlueAccent : Colors.white54,
      decoration: enabled ? TextDecoration.underline : null,
      decorationColor: Colors.lightBlueAccent.withValues(alpha: 0.6),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.chalkLabel(context)),
        const SizedBox(height: 2),
        InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Text(
            value,
            style: valueStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3D6B52),
            const Color(0xFF2F4F3E).withValues(alpha: 0.95),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(
              Icons.settings_outlined,
              color: Colors.amberAccent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: AppTypography.chalkTitle(context)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onClose,
            icon: Icon(
              Icons.close_rounded,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: Colors.amberAccent.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.chalkTitle(
                    context,
                  ).copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: AppTypography.chalkLabel(context)),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return StarBurstButton(
      onPressed: onTap,
      scale: ButtonScale.small,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 20,
      backgroundColor: selected
          ? const Color(0xFF7CB342).withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.08),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected) ...[
            const Icon(
              Icons.check_rounded,
              size: 16,
              color: Colors.lightGreenAccent,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: AppTypography.buttonLabel(context, scale: ButtonScale.small),
          ),
        ],
      ),
    );
  }
}

/// 계정 삭제 확인 — 「삭제」 입력 필수.
class _AccountDeleteConfirmDialog extends StatefulWidget {
  const _AccountDeleteConfirmDialog();

  @override
  State<_AccountDeleteConfirmDialog> createState() =>
      _AccountDeleteConfirmDialogState();
}

class _AccountDeleteConfirmDialogState
    extends State<_AccountDeleteConfirmDialog> {
  final _controller = TextEditingController();
  bool get _canConfirm => _controller.text.trim() == '삭제';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('계정 삭제'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '클라우드에 저장된 계정·친구·우편·아이디코드 등이 삭제됩니다.\n'
              '기기의 학습 기록(점수·오답·지문 등)은 그대로 남습니다.\n'
              '이 작업은 되돌릴 수 없습니다.',
              style: TextStyle(height: 1.4),
            ),
            const SizedBox(height: 16),
            const Text(
              '계속하려면 아래에 「삭제」를 입력하세요.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: '삭제',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_canConfirm) Navigator.of(context).pop(true);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: _canConfirm ? () => Navigator.of(context).pop(true) : null,
          style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          child: const Text('계정 삭제'),
        ),
      ],
    );
  }
}
