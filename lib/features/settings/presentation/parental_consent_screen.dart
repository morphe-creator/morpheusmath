import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/guardian_email_quota_notice.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_pin_gate.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_parental_consent_dialog.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_pin_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 만 13세 이하(및 미응답) 학생을 위한 보호자 이메일 동의 화면.
/// - 수집 항목·목적·보관 기간·거부 권리를 명확히 안내한다.
/// - 실제 확인 단계는 [ParentalConsentVerifier] 인터페이스로 분리되어 추후 교체 가능하다.
/// - 앱 내부 인증번호 입력으로 통과하는 우회는 제공하지 않는다.
class ParentalConsentScreen extends StatefulWidget {
  const ParentalConsentScreen({
    super.key,
    required this.prefs,
    this.verifier,
    this.existingInviteCode,
    this.studentOwnEmail,
    this.onPolicyChanged,
  });

  final SharedPreferences prefs;
  final ParentalConsentVerifier? verifier;
  final String? existingInviteCode;
  final String? studentOwnEmail;
  final VoidCallback? onPolicyChanged;

  @override
  State<ParentalConsentScreen> createState() => _ParentalConsentScreenState();
}

class _ParentalConsentScreenState extends State<ParentalConsentScreen>
    with WidgetsBindingObserver {
  final _emailCtrl = TextEditingController();
  late final ParentalConsentVerifier _verifier;
  late final ParentalConsentRepository _repo;

  bool _acknowledged = false;
  bool _busy = false;
  String? _targetCode;
  String? _statusMessage;
  String? _errorMessage;
  GuardianEmailQuotaNotice? _quotaNotice;
  ParentalConsentRecord? _record;

  @override
  void initState() {
    super.initState();
    _verifier = widget.verifier ?? FirebaseEmailReplyConsentVerifier();
    _repo = ParentalConsentRepository(widget.prefs);
    _record = FamilyAccessPolicy.consentRecord ?? _repo.load();
    LobbyParentalConsentPrompt.markConsentScreenSeen();
    _initTargetCode();
    WidgetsBinding.instance.addObserver(this);
    FamilyAccessPolicy.policyRevision.addListener(_onPolicyRevision);
    _syncWaitingTimer();
  }

  Timer? _waitingTimer;
  bool _autoChecking = false;
  bool _foreground = true;

  /// 동의 대기 중이고 이 화면이 보이는 동안(앱이 앞에 있을 때)만 주기적으로 확인한다.
  void _syncWaitingTimer() {
    final waiting = mounted &&
        _foreground &&
        _record?.isActive != true &&
        ParentalConsentResumeSync.isAwaitingParentReply(widget.prefs);
    if (!waiting) {
      _waitingTimer?.cancel();
      _waitingTimer = null;
      return;
    }
    _waitingTimer ??= Timer.periodic(
      ParentalConsentResumeSync.waitingScreenInterval,
      (_) => unawaited(_autoCheckStatus()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      unawaited(_autoCheckStatus());
      _syncWaitingTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _foreground = false;
      _syncWaitingTimer();
    }
  }

  /// 다른 곳(앱 복귀 확인 등)에서 동의 상태가 바뀌면 이 화면도 다시 그린다.
  void _onPolicyRevision() {
    if (!mounted) return;
    final latest = FamilyAccessPolicy.consentRecord ?? _repo.load();
    final becameActive = latest?.isActive == true && _record?.isActive != true;
    setState(() {
      _record = latest;
      if (becameActive) {
        _statusMessage =
            '보호자 동의가 확인되었어요! 이제 로그인·진도 저장·선생님 연결을 이용할 수 있습니다.';
      }
    });
    if (becameActive) widget.onPolicyChanged?.call();
    _syncWaitingTimer();
  }

  /// 자동 확인. 실패하거나 아직 대기 중이면 화면 문구를 바꾸지 않는다.
  Future<void> _autoCheckStatus() async {
    if (!mounted || _busy || _autoChecking) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    if (!ParentalConsentResumeSync.isAwaitingParentReply(widget.prefs)) {
      _syncWaitingTimer();
      return;
    }
    _autoChecking = true;
    try {
      final unlocked = await ParentalConsentResumeSync.syncIfPending(
        widget.prefs,
        verifier: _verifier,
      );
      if (!mounted) return;
      if (unlocked) {
        setState(() {
          _record = FamilyAccessPolicy.consentRecord ?? _repo.load();
          _statusMessage = ParentalConsentResumeSync.lastOnlinePrepareSucceeded
              ? '보호자 동의가 확인되었어요! 이제 로그인·진도 저장·선생님 연결을 이용할 수 있습니다.'
              : '보호자 동의는 확인되었어요. 온라인 연결은 잠시 뒤 다시 확인해 주세요.';
        });
        widget.onPolicyChanged?.call();
      }
    } finally {
      _autoChecking = false;
      _syncWaitingTimer();
    }
  }

  Future<void> _initTargetCode() async {
    final code = await _repo.resolveTargetCode(
      existingInviteCode: widget.existingInviteCode ?? _record?.targetInviteCode,
    );
    if (!mounted) return;
    setState(() => _targetCode = code);
  }

  @override
  void dispose() {
    _waitingTimer?.cancel();
    _waitingTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    FamilyAccessPolicy.policyRevision.removeListener(_onPolicyRevision);
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestEmail() async {
    if (_busy) return;
    if (!_acknowledged) {
      setState(() => _errorMessage = '먼저 보호자 안내 사항을 확인하고 체크해 주세요.');
      return;
    }
    final target = _targetCode ??
        await _repo.resolveTargetCode(existingInviteCode: widget.existingInviteCode);
    final email = _emailCtrl.text.trim();
    final err = ParentalConsentValidator.validateParentEmail(
      email,
      studentOwnEmail: widget.studentOwnEmail,
    );
    if (err != null) {
      setState(() => _errorMessage = err);
      return;
    }
    setState(() {
      _busy = true;
      _errorMessage = null;
      _statusMessage = null;
    });
    final res = await _verifier.requestConsent(
      parentContact: email,
      targetInviteCode: target,
      consentVersion: kCurrentParentalConsentVersion,
      studentOwnEmail: widget.studentOwnEmail,
    );
    if (!mounted) return;
    if (res.accepted && res.record != null) {
      await FamilyAccessPolicy.applyConsentRecord(widget.prefs, res.record!);
      widget.onPolicyChanged?.call();
      setState(() {
        _busy = false;
        _record = res.record;
        _quotaNotice = res.quotaNotice;
        _statusMessage =
            '보호자 이메일로 동의 안내 메일을 보냈어요. 메일 내용을 확인하신 뒤 "동의합니다"라고 직접 답장해 주세요.';
      });
      _syncWaitingTimer();
    } else {
      setState(() {
        _busy = false;
        _quotaNotice = res.quotaNotice;
        _errorMessage = res.errorMessage ?? '보호자 동의 메일을 보내지 못했어요.';
      });
    }
  }

  Future<void> _refreshStatus() async {
    if (_busy) return;
    final target = _targetCode ??
        _record?.targetInviteCode ??
        await _repo.resolveTargetCode(existingInviteCode: widget.existingInviteCode);
    setState(() {
      _busy = true;
      _errorMessage = null;
      _statusMessage = null;
    });
    final res = await _verifier.fetchStatus(
      targetInviteCode: target,
      requestId: _record?.requestId,
      statusPollSecret: _record?.statusPollSecret,
    );
    if (!mounted) return;
    if (res.record != null &&
        !ParentalConsentResumeSync.responseMatchesLocal(
          local: _record ?? _repo.load(),
          remote: res.record!,
          targetInviteCode: target,
        )) {
      setState(() {
        _busy = false;
        _errorMessage = '동의 요청 정보가 맞지 않아 상태를 바꾸지 않았어요.';
      });
      return;
    }
    if (res.record != null) {
      await FamilyAccessPolicy.applyConsentRecord(widget.prefs, res.record!);
      var onlineReady = false;
      if (FamilyAccessPolicy.coreOnlineAllowed) {
        try {
          onlineReady = await FirebaseBootstrap.ensureInitialized()
              .timeout(const Duration(seconds: 2));
        } catch (_) {
          onlineReady = false;
        }
      }
      widget.onPolicyChanged?.call();
      setState(() {
        _busy = false;
        _record = res.record;
        _quotaNotice = res.quotaNotice;
        _statusMessage = res.record!.isActive
            ? (onlineReady
                ? '보호자 동의가 확인되었어요! 이제 로그인·진도 저장·선생님 연결을 이용할 수 있습니다.'
                : '보호자 동의는 확인되었어요. 온라인 연결은 잠시 뒤 다시 확인해 주세요.')
            : res.record!.status == ParentalConsentStatus.pending
                ? '아직 보호자 답장이 확인되지 않았어요. 답장 후 몇 분 뒤 다시 확인해 주세요.'
                : '동의 상태가 업데이트되었습니다.';
      });
    } else {
      setState(() {
        _busy = false;
        _quotaNotice = res.quotaNotice;
        _errorMessage = res.errorMessage ?? '동의 상태를 확인하지 못했어요.';
      });
    }
  }

  Future<void> _revoke() async {
    if (_busy) return;
    final target = _targetCode ?? _record?.targetInviteCode ?? '';
    setState(() {
      _busy = true;
      _errorMessage = null;
      _statusMessage = null;
    });
    await _verifier.revokeConsent(
      targetInviteCode: target,
      requestId: _record?.requestId,
      statusPollSecret: _record?.statusPollSecret,
    );
    await FamilyAccessPolicy.revokeConsentLocally(widget.prefs);
    widget.onPolicyChanged?.call();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _record = FamilyAccessPolicy.consentRecord;
      _statusMessage =
          '보호자 동의를 철회했어요. 기기 안의 기존 학습 진도와 별은 삭제되지 않으며, 로컬 모드로 계속 학습할 수 있습니다.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final active = _record?.isActive == true;
    final pending = _record?.status == ParentalConsentStatus.pending;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F4EE),
      appBar: AppBar(
        title: const Text('보호자 동의 안내'),
        backgroundColor: const Color(0xFF1D3557),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _NoticeCard(targetCode: _targetCode),
                  const SizedBox(height: 12),
                  if (_quotaNotice != null && _quotaNotice!.blocked) ...[
                    GuardianEmailQuotaBanner(notice: _quotaNotice!),
                    const SizedBox(height: 12),
                  ],
                  if (active)
                    _ConsentedCard(
                      record: _record!,
                      busy: _busy,
                      onRevoke: _revoke,
                    )
                  else ...[
                    Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFE2DDD0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CheckboxListTile(
                              key: const ValueKey('parental-consent-ack'),
                              value: _acknowledged,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              onChanged: _busy
                                  ? null
                                  : (v) => setState(() => _acknowledged = v ?? false),
                              title: const Text(
                                '보호자(법정대리인)로서 위 수집 항목·이용 목적·보관 기간 및 거부 권리를 확인했습니다.',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              key: const ValueKey('parental-consent-email'),
                              controller: _emailCtrl,
                              enabled: !_busy,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: '보호자 이메일 주소',
                                hintText: 'parent@example.com',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.icon(
                                  key: const ValueKey('parental-consent-send'),
                                  onPressed: _busy ? null : _requestEmail,
                                  icon: const Icon(Icons.mail_outline, size: 18),
                                  label: Text(pending ? '동의 메일 다시 보내기' : '보호자 동의 메일 보내기'),
                                ),
                                if (pending)
                                  OutlinedButton.icon(
                                    key: const ValueKey('parental-consent-refresh'),
                                    onPressed: _busy ? null : _refreshStatus,
                                    icon: const Icon(Icons.refresh, size: 18),
                                    label: const Text('동의 확인 새로고침'),
                                  ),
                              ],
                            ),
                            if (pending) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF2FA),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '보낸 주소: ${_record?.parentIdentifierMasked ?? "-"}\n'
                                  '모페스쿨에서 보낸 메일의 동의 내용을 확인하신 뒤, 해당 메일에 직접 "동의합니다"라고 답장해 주세요. '
                                  '부모님이 답장하신 뒤 앱에 반영되기까지 최대 5분 정도 걸려요. '
                                  '앱에 인증번호를 입력하는 방식이 아닙니다.',
                                  style: const TextStyle(fontSize: 12, height: 1.4),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_busy) ...[
                    const SizedBox(height: 12),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _statusMessage!,
                      style: const TextStyle(
                        color: Color(0xFF1B5E20),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFB71C1C),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.targetCode});

  final String? targetCode;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2DDD0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '만 14세 미만 온라인 학습 이용을 위한 보호자 동의 안내',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1D3557),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '• 대상 학습자 식별코드: ${targetCode ?? "확인 중"}',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              '• 수집·저장 항목: 로그인 계정 식별자(UID), 학습자 아이디코드, 닉네임, 학습 진도·점수, 선생님·보호자 연결 정보, 보호자 동의 기록(동의 시각·동의문 버전·확인 방법·보호자 이메일 해시). '
              '보호자 이메일은 동의 확인 기록에만 최소 보관되며 학습 기록과 다른 사용자 화면에는 노출되지 않습니다.\n'
              '• 이용 목적: 기기 간 학습 진도 저장·복원, 선생님 숙제·진도 연결, 보호자 학습 분석 리포트 연결, 만 14세 미만 법정대리인 동의 확인.\n'
              '• 보관 기간: 회원 탈퇴 또는 보호자 동의 철회 시까지 (세부 법정 보관 기간은 개인정보 처리방침 확정본 기준).\n'
              '• 거부할 권리: 동의를 거부하거나 설정에서 언제든 철회할 수 있으며, 동의하지 않아도 기기 안에서 로컬 학습과 별 적립·사용을 그대로 이용할 수 있습니다.\n'
              '• 동의 후에도 계속 닫히는 기능: 친구 추가, 온라인 대결, 상점/결제, 광고, 외부 AI, 발음 녹음 전송.',
              style: TextStyle(fontSize: 12.5, height: 1.45, color: Color(0xFF333333)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentedCard extends StatelessWidget {
  const _ConsentedCard({
    required this.record,
    required this.busy,
    required this.onRevoke,
  });

  final ParentalConsentRecord record;
  final bool busy;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final dt = record.consentedAt?.toLocal();
    final dtText = dt == null
        ? '-'
        : '${dt.year}-${dt.month.toString().padLeft(2, "0")}-${dt.day.toString().padLeft(2, "0")} '
            '${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}';
    return Card(
      color: const Color(0xFFEAF7EE),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFA5D6A7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '보호자 동의가 완료되었습니다',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '• 확인 방법: ${record.verificationMethod}\n'
              '• 동의문 버전: ${record.consentVersion}\n'
              '• 동의 시각: $dtText\n'
              '• 대상 식별코드: ${record.targetInviteCode}',
              style: const TextStyle(fontSize: 12.5, height: 1.45),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('parental-consent-revoke'),
              onPressed: busy ? null : onRevoke,
              icon: const Icon(Icons.cancel_outlined, size: 18),
              label: const Text('보호자 동의 철회'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 설정에서 보호자 PIN 확인 뒤 연령대 수정 및 보호자 동의 철회를 수행하는 다이얼로그.
/// 학생이 보호자 확인 없이 13세 이하에서 14세 이상으로 연령대를 올리지 못하게 막는다.
class GuardianAgeManagementDialog extends StatefulWidget {
  const GuardianAgeManagementDialog({
    super.key,
    required this.prefs,
    this.verifier,
    this.existingInviteCode,
    this.studentOwnEmail,
    this.onPolicyChanged,
  });

  final SharedPreferences prefs;
  final ParentalConsentVerifier? verifier;
  final String? existingInviteCode;
  final String? studentOwnEmail;
  final VoidCallback? onPolicyChanged;

  @override
  State<GuardianAgeManagementDialog> createState() =>
      _GuardianAgeManagementDialogState();
}

class _GuardianAgeManagementDialogState
    extends State<GuardianAgeManagementDialog> {
  bool _unlocked = false;
  bool _pinExistedAtOpen = false;
  bool _pinVerified = false;
  bool _ageChangeConfirmed = false;
  final _ageEmailCtrl = TextEditingController();
  FamilyAgeBand _selected = FamilyAccessPolicy.band;
  bool _busy = false;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _pinExistedAtOpen = GuardianPinRepository(widget.prefs).hasPin;
    if (!_pinExistedAtOpen) _unlocked = true;
    _ageChangeConfirmed = widget.prefs.getBool('parental_age_change_confirmed_v1') == true;
  }

  @override
  void dispose() {
    _ageEmailCtrl.dispose();
    super.dispose();
  }


  Future<void> _sendAgeChangeEmail() async {
    if (_busy) return;
    final email = _ageEmailCtrl.text.trim();
    final err = ParentalConsentValidator.validateParentEmail(
      email,
      studentOwnEmail: widget.studentOwnEmail,
    );
    if (err != null) {
      setState(() => _notice = err);
      return;
    }
    setState(() => _busy = true);
    final repo = ParentalConsentRepository(widget.prefs);
    final target = await repo.resolveTargetCode(
      existingInviteCode: widget.existingInviteCode,
    );
    final verifier = widget.verifier ?? FirebaseEmailReplyConsentVerifier();
    final res = await verifier.requestConsent(
      parentContact: email,
      targetInviteCode: target,
      consentVersion: kCurrentParentalConsentVersion,
      studentOwnEmail: widget.studentOwnEmail,
      purpose: 'age_change',
    );
    if (res.accepted && res.record != null) {
      await widget.prefs.setString(
        ParentalConsentRepository.ageChangeKey,
        jsonEncode(res.record!.toJson()),
      );
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = res.accepted
          ? '보호자 메일로 연령대 변경 확인 메일을 보냈어요. 보호자가 「동의합니다」라고 답장한 뒤 확인해 주세요.'
          : (res.errorMessage ?? '연령대 변경 메일을 보내지 못했어요.');
    });
  }

  Future<void> _refreshAgeChange() async {
    if (_busy) return;
    final raw = widget.prefs.getString(ParentalConsentRepository.ageChangeKey);
    if (raw == null || raw.isEmpty) {
      setState(() => _notice = '먼저 연령대 변경 확인 메일을 보내 주세요.');
      return;
    }
    ParentalConsentRecord? pending;
    try {
      pending = ParentalConsentRecord.tryParse(jsonDecode(raw));
    } catch (_) {}
    if (pending == null) {
      setState(() => _notice = '연령대 변경 요청을 다시 보내 주세요.');
      return;
    }
    setState(() => _busy = true);
    final verifier = widget.verifier ?? FirebaseEmailReplyConsentVerifier();
    final res = await verifier.fetchStatus(
      targetInviteCode: pending.targetInviteCode,
      requestId: pending.requestId,
      statusPollSecret: pending.statusPollSecret,
    );
    final ok = res.record?.status == ParentalConsentStatus.consented &&
        res.record?.purpose == 'age_change';
    if (ok) {
      await widget.prefs.setBool('parental_age_change_confirmed_v1', true);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ageChangeConfirmed = ok || _ageChangeConfirmed;
      _notice = ok
          ? '보호자 메일로 연령대 변경이 확인되었어요. 이제 14세 이상으로 바꿀 수 있어요.'
          : '아직 연령대 변경 답장이 확인되지 않았어요.';
    });
  }

  bool _isRaise(FamilyAgeBand band) {
    final targetAdult = band == FamilyAgeBand.age14to17 || band == FamilyAgeBand.adult;
    return FamilyAccessPolicy.isRestrictedAge && targetAdult;
  }

  bool get _mayRaise => (_pinExistedAtOpen && _pinVerified) || _ageChangeConfirmed;

  Future<void> _applyBand(FamilyAgeBand band) async {
    if (_busy) return;
    if (_isRaise(band) && !_mayRaise) {
      setState(() {
        _notice = '14세 이상으로 올리려면 기존 보호자 PIN 확인 또는 보호자 메일 답장(연령대 변경)이 필요해요. 지금 새로 만든 PIN만으로는 올릴 수 없어요.';
      });
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    final raised = _isRaise(band);
    await FamilyAccessPolicy.select(widget.prefs, band);
    if (raised) {
      await widget.prefs.remove('parental_age_change_confirmed_v1');
      await widget.prefs.remove(ParentalConsentRepository.ageChangeKey);
      _ageChangeConfirmed = false;
    }
    if (FamilyAccessPolicy.coreOnlineAllowed) {
      Future<void>(() async {
        try {
          await FirebaseBootstrap.ensureInitialized();
        } catch (_) {}
      });
    }
    widget.onPolicyChanged?.call();
    if (!mounted) return;
    setState(() {
      _selected = band;
      _busy = false;
      _notice =
          '연령대를 "${FamilyAccessPolicy.bandLabelKo(band)}"(으)로 저장했어요. 기존 기기 진도와 별은 그대로 유지됩니다.';
    });
  }

  Future<void> _revokeConsent() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    final verifier = widget.verifier ?? FirebaseEmailReplyConsentVerifier();
    final rec = FamilyAccessPolicy.consentRecord;
    await verifier.revokeConsent(
      targetInviteCode: rec?.targetInviteCode ?? widget.existingInviteCode ?? '',
      requestId: rec?.requestId,
      statusPollSecret: rec?.statusPollSecret,
    );
    await FamilyAccessPolicy.revokeConsentLocally(widget.prefs);
    widget.onPolicyChanged?.call();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = '보호자 동의를 철회했어요. 기기 내 로컬 학습과 별은 그대로 유지됩니다.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF6F4EE),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      '연령대 · 보호자 동의 관리',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D3557),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: _unlocked
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '현재 연령대: ${FamilyAccessPolicy.bandLabelKo(_selected)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D3557),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final band in FamilyAgeBand.values)
                                ChoiceChip(
                                  key: ValueKey('age-band-${band.name}'),
                                  label: Text(FamilyAccessPolicy.bandLabelKo(band)),
                                  selected: _selected == band,
                                  onSelected: _busy ? null : (_) => _applyBand(band),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (FamilyAccessPolicy.isRestrictedAge) ...[
                            FilledButton.icon(
                              onPressed: _busy
                                  ? null
                                  : () async {
                                      await Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => ParentalConsentScreen(
                                            prefs: widget.prefs,
                                            verifier: widget.verifier,
                                            existingInviteCode:
                                                widget.existingInviteCode,
                                            studentOwnEmail:
                                                widget.studentOwnEmail,
                                            onPolicyChanged: () {
                                              widget.onPolicyChanged?.call();
                                              if (mounted) setState(() {});
                                            },
                                          ),
                                        ),
                                      );
                                      if (mounted) setState(() {});
                                    },
                              icon: const Icon(Icons.verified_user_outlined, size: 18),
                              label: Text(
                                FamilyAccessPolicy.hasParentalConsent
                                    ? '보호자 동의 정보 보기'
                                    : '보호자 이메일 동의 진행하기',
                              ),
                            ),
                            if (FamilyAccessPolicy.hasParentalConsent) ...[
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                key: const ValueKey('guardian-age-revoke'),
                                onPressed: _busy ? null : _revokeConsent,
                                icon: const Icon(Icons.cancel_outlined, size: 18),
                                label: const Text('보호자 동의 철회하기'),
                              ),
                            ],
                          ],

                          if (FamilyAccessPolicy.isRestrictedAge && !_mayRaise) ...[
                            const SizedBox(height: 12),
                            const Text(
                              '연령대 변경: 14세 이상으로 올리려면 보호자 메일로 「연령대 변경」 확인을 받아 주세요. 온라인 이용 동의와는 다른 요청입니다.',
                              style: TextStyle(fontSize: 12.5, height: 1.35),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              key: const ValueKey('age-change-email'),
                              controller: _ageEmailCtrl,
                              enabled: !_busy,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: '보호자 이메일 (연령대 변경)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton(
                                  key: const ValueKey('age-change-send'),
                                  onPressed: _busy ? null : _sendAgeChangeEmail,
                                  child: const Text('연령대 변경 확인 메일 보내기'),
                                ),
                                OutlinedButton(
                                  key: const ValueKey('age-change-refresh'),
                                  onPressed: _busy ? null : _refreshAgeChange,
                                  child: const Text('연령대 변경 답장 확인'),
                                ),
                              ],
                            ),
                          ],
                          if (_notice != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _notice!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF1B5E20),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  : GuardianPinGate(
                      onUnlocked: () => setState(() {
                        _unlocked = true;
                        _pinVerified = _pinExistedAtOpen;
                      }),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
