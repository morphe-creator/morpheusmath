import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/settings/presentation/parental_consent_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 보호자 동의가 아직 없는 학생에게 앱을 켤 때마다 로비에서 한 번 보여 주는 안내.
/// 디자인은 학습 중도 이탈 추천 팝업(mid_exit_support_dialog.dart)과 같은 종이 크롬을 쓴다.
abstract final class LobbyParentalConsentPrompt {
  static bool _handled = false;
  static bool _checking = false;

  @visibleForTesting
  static void resetForTest() {
    _handled = false;
    _checking = false;
  }

  /// 이번 실행에서 이미 동의 화면을 보았으면 로비 팝업을 다시 띄우지 않는다.
  static void markConsentScreenSeen() {
    if (FamilyAccessPolicy.isRestrictedAgeLocalOnly) _handled = true;
  }

  static bool _isPending(SharedPreferences prefs) {
    final record =
        FamilyAccessPolicy.consentRecord ?? ParentalConsentRepository(prefs).load();
    return record != null &&
        record.purpose != 'age_change' &&
        record.status == ParentalConsentStatus.pending;
  }

  /// 팝업이 닫히고, 동의 화면으로 이동했다면 그 화면에서 돌아올 때까지 기다린다.
  static Future<void> maybeShow(
    BuildContext context, {
    required SharedPreferences prefs,
    ParentalConsentVerifier? verifier,
    VoidCallback? onPolicyChanged,
    String? existingInviteCode,
    String? studentOwnEmail,
  }) async {
    if (_handled || _checking) return;
    if (!FamilyAccessPolicy.isRestrictedAgeLocalOnly) return;

    _checking = true;
    try {
      await ParentalConsentResumeSync.syncIfPending(
        prefs,
        verifier: verifier,
        force: true,
      ).timeout(const Duration(seconds: 3));
    } catch (_) {
      // 네트워크가 실패하거나 늦으면 기기에 저장된 상태를 기준으로 안내한다.
    } finally {
      _checking = false;
    }

    if (!context.mounted || _handled) return;
    if (!FamilyAccessPolicy.isRestrictedAgeLocalOnly) return;

    _handled = true;
    final openConsent = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x99000000),
      builder: (_) => LobbyParentalConsentDialog(pending: _isPending(prefs)),
    );
    if (openConsent != true || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ParentalConsentScreen(
          prefs: prefs,
          verifier: verifier,
          existingInviteCode: existingInviteCode,
          studentOwnEmail: studentOwnEmail,
          onPolicyChanged: onPolicyChanged,
        ),
      ),
    );
  }
}

class LobbyParentalConsentDialog extends StatefulWidget {
  const LobbyParentalConsentDialog({super.key, required this.pending});

  final bool pending;

  static const title = '부모님 동의가 필요해요';
  static const offlineBody = '기기 안에서 하는 학습은 지금도 할 수 있어요.';
  static String displayBody(double screenWidth) {
    final first = screenWidth >= 800
        ? '만 14세 미만은 부모님 동의가 있어야\n로그인, 진도 저장 같은 온라인 기능을 쓸 수 있어요.'
        : '만 14세 미만은 부모님 동의가 있어야\n로그인, 진도 저장 같은\n온라인 기능을 쓸 수 있어요.';
    return '$first\n$offlineBody';
  }

  static const pendingBody = '부모님 답장을 기다리고 있어요. 답장 뒤 반영까지 최대 5분 정도 걸려요.';

  @override
  State<LobbyParentalConsentDialog> createState() =>
      _LobbyParentalConsentDialogState();
}

class _LobbyParentalConsentDialogState
    extends State<LobbyParentalConsentDialog> {
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    FamilyAccessPolicy.policyRevision.addListener(_onPolicyChanged);
  }

  @override
  void dispose() {
    FamilyAccessPolicy.policyRevision.removeListener(_onPolicyChanged);
    super.dispose();
  }

  void _close(bool open) {
    if (_closed || !mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    _closed = true;
    Navigator.of(context).pop(open);
  }

  void _onPolicyChanged() {
    if (!FamilyAccessPolicy.isRestrictedAgeLocalOnly) _close(false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 360;
    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Dialog(
        key: const ValueKey('lobby-parental-consent-dialog'),
        backgroundColor: EyChrome.paperCard,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: EyChrome.line, width: 1.4),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 720, maxHeight: size.height - 24),
          child: Padding(
            padding: compact
                    ? const EdgeInsets.fromLTRB(16, 12, 16, 10)
                    : const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ElemHollongAvatar(size: compact ? 44 : 64),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: compact ? 8 : 12,
                        ),
                        decoration: BoxDecoration(
                          color: EyChrome.teacherBubble,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: EyChrome.keyBorder.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Text(
                          LobbyParentalConsentDialog.title,
                          key: ValueKey('lobby-parental-consent-title'),
                          style: TextStyle(
                            color: EyChrome.teacherInk,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 8 : 14),
                Text(
                  LobbyParentalConsentDialog.displayBody(size.width),
                  key: ValueKey('lobby-parental-consent-body'),
                  style: TextStyle(
                    color: EyChrome.ink,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
                if (widget.pending) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.fromLTRB(12, compact ? 7 : 10, 12, compact ? 7 : 10),
                    decoration: BoxDecoration(
                      color: EyChrome.choiceSelected,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.mark_email_unread_outlined,
                          size: 20,
                          color: EyChrome.seal,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            LobbyParentalConsentDialog.pendingBody,
                            key: ValueKey('lobby-parental-consent-pending'),
                            style: TextStyle(
                              color: EyChrome.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: compact ? 10 : 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      key: const ValueKey('lobby-parental-consent-later'),
                      style: EyChrome.outlined().copyWith(
                        foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                        side: const WidgetStatePropertyAll(
                          BorderSide(color: EyChrome.seal, width: 1.4),
                        ),
                        minimumSize: const WidgetStatePropertyAll(Size(112, 44)),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        ),
                      ),
                      onPressed: () => _close(false),
                      child: const Text(
                        '나중에',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const ValueKey('lobby-parental-consent-open'),
                      style: EyChrome.filled().copyWith(
                        minimumSize: const WidgetStatePropertyAll(Size(156, 44)),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        ),
                      ),
                      onPressed: () => _close(true),
                      child: Text(
                        widget.pending ? '요청 상태 보기' : '동의 요청하기',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
