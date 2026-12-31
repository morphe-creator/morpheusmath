import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FamilyAgeBand { under6, age6to12, age13, age14to17, adult, unknown }

/// Local, versioned classification + cached parental consent state.
/// Unknown/invalid storage is fail-closed. No DOB or raw parent email stored here.
abstract final class FamilyAccessPolicy {
  static const selectionKey = 'family_age_band_v1';
  static FamilyAgeBand? _selection;
  static ParentalConsentRecord? _consent;

  /// 동의 상태가 바뀔 때 값이 올라간다. 이미 떠 있는 화면(설정 등)이 다시 그리도록 듣는다.
  static final ValueNotifier<int> policyRevision = ValueNotifier<int>(0);

  static void notifyPolicyChanged() {
    policyRevision.value++;
  }

  static bool get hasSelection => _selection != null;
  static FamilyAgeBand get band => _selection ?? FamilyAgeBand.unknown;
  static ParentalConsentRecord? get consentRecord => _consent;

  /// 만 14세 이상(14–17세, 18세 이상).
  static bool get isAdultOrTeen =>
      band == FamilyAgeBand.age14to17 || band == FamilyAgeBand.adult;

  /// 만 13세 이하 또는 응답하지 않음.
  static bool get isRestrictedAge => !isAdultOrTeen;

  /// 제한 연령에서 보호자 동의가 확인된 상태인지.
  static String? _currentUid;
  static String? _deniedUid;

  static String? get currentUid => _currentUid;

  /// 로그인 계정·동의·연령이 바뀔 때마다 올라간다. 기다린 응답이 이전 세대면 버린다.
  static int _consentEpoch = 0;
  static int get consentEpoch => _consentEpoch;

  static void bumpConsentEpoch() {
    _consentEpoch++;
  }

  static void noteCurrentUid(String? uid) {
    final clean = uid?.trim();
    final next = (clean == null || clean.isEmpty) ? null : clean;
    if (next != _currentUid) bumpConsentEpoch();
    _currentUid = next;
  }

  /// 제한 연령에서 보호자 동의가 확인된 상태인지.
  /// 동의가 다른 계정에 묶여 있으면, 지금 로그인한 다른 계정에는 적용하지 않는다.
  /// 로그아웃 상태(현재 uid 없음)에서는 같은 기기의 학생이 다시 로그인할 수 있게 유지한다.
  static bool get hasParentalConsent {
    if (!isRestrictedAge) return false;
    final consent = _consent;
    if (consent == null || !consent.isActive) return false;
    final current = _currentUid;
    // 로그아웃 상태에서는 부모 동의가 확인된 기기가 다시 로그인할 수 있게 둔다.
    // 로그인된 계정에서는 이 계정에 정확히 연결되고 연결이 끝난 동의만 인정한다.
    if (current == null) return true;
    return consentLinkedTo(current);
  }

  /// 서버에서 확인된 동의가 [uid]에 정확히 연결되어 있고, 연결 재시도 중이 아닌지.
  static bool consentLinkedTo(String uid) {
    final consent = _consent;
    if (consent == null || !consent.isActive || consent.linkPending) return false;
    if (_deniedUid != null && _deniedUid == uid) return false;
    final bound = consent.linkedUid?.trim();
    return bound != null && bound.isNotEmpty && bound == uid;
  }

  /// 온라인 데이터 읽기·쓰기 허용 여부.
  /// 14세 이상은 기존과 같다. 제한 연령은 현재 로그인 계정이 확인되고
  /// 그 계정에 동의가 정확히 연결된 경우에만 허용한다.
  static bool get onlineDataAllowed {
    if (isAdultOrTeen) return true;
    if (!hasSelection || !isRestrictedAge) return false;
    final current = _currentUid;
    if (current == null || current.isEmpty) return false;
    return consentLinkedTo(current);
  }

  /// 특정 계정 [uid]가 지금 온라인 데이터를 다뤄도 되는지.
  static bool onlineDataAllowedFor(String? uid) {
    if (isAdultOrTeen) return true;
    final clean = uid?.trim();
    if (clean == null || clean.isEmpty) return false;
    if (!hasSelection || !isRestrictedAge) return false;
    final current = _currentUid;
    if (current != null && current != clean) return false;
    return consentLinkedTo(clean);
  }

  /// 제한 연령(선택됨)이면서 아직 보호자 동의가 없는 로컬 전용 모드인지.
  static bool get isRestrictedAgeLocalOnly =>
      hasSelection && isRestrictedAge && !hasParentalConsent;

  /// 로그인·진도 저장·선생님/보호자 연결 등 핵심 온라인 학습 기능 허용 여부.
  static bool get coreOnlineAllowed => isAdultOrTeen || hasParentalConsent;

  /// 친구 추가/친구 관계 허용 여부 (보호자 동의 후에도 13세 이하는 계속 닫음).
  static bool get socialFriendsAllowed => isAdultOrTeen;

  /// 온라인 대결/대결 랭킹 허용 여부 (보호자 동의 후에도 13세 이하는 계속 닫음).
  static bool get onlineDuelAllowed => isAdultOrTeen;

  /// 상점·인앱 결제·구매 복원·광고 보상 허용 여부 (보호자 동의 후에도 13세 이하는 계속 닫음).
  static bool get commerceAndAdsAllowed => isAdultOrTeen;

  /// 외부 AI·발음 녹음 전송·원격 음성/인식 허용 여부 (보호자 동의 후에도 13세 이하는 계속 닫음).
  static bool get externalAiAndMediaAllowed => isAdultOrTeen;

  /// 기존 호출부 호환용: 핵심 온라인 학습 기능(로그인·진도 저장·선생님/보호자 연결) 가능 여부.
  /// 친구·대결·결제·광고·외부 AI·발음 녹음 전송은 각 기능별 게터를 사용한다.
  static bool get onlineAllowed => coreOnlineAllowed;

  static void load(SharedPreferences prefs) {
    final raw = prefs.get(selectionKey);
    _selection = null;
    for (final value in FamilyAgeBand.values) {
      if (raw == value.name) _selection = value;
    }
    _consent = ParentalConsentRepository(prefs).load();
    _deniedUid = prefs.getString(ParentalConsentAccountBinder.deniedUidKey);
  }

  static Future<void> select(SharedPreferences prefs, FamilyAgeBand band) async {
    if (!await prefs.setString(selectionKey, band.name)) {
      throw StateError('Age preference not saved.');
    }
    _selection = band;
    bumpConsentEpoch();
  }

  static Future<void> applyConsentRecord(
    SharedPreferences prefs,
    ParentalConsentRecord record,
  ) async {
    await ParentalConsentRepository(prefs).save(record);
    _consent = record;
    bumpConsentEpoch();
    notifyPolicyChanged();
  }

  static Future<void> revokeConsentLocally(SharedPreferences prefs) async {
    final prev = _consent;
    if (prev != null) {
      final revoked = ParentalConsentRecord(
        status: ParentalConsentStatus.revoked,
        consentVersion: prev.consentVersion,
        verificationMethod: prev.verificationMethod,
        targetInviteCode: prev.targetInviteCode,
        targetUid: prev.targetUid,
        consentedAt: prev.consentedAt,
        revokedAt: DateTime.now().toUtc(),
        parentIdentifierMasked: prev.parentIdentifierMasked,
        requestId: prev.requestId,
      );
      await ParentalConsentRepository(prefs).save(revoked);
      _consent = revoked;
    } else {
      await ParentalConsentRepository(prefs).clear();
      _consent = null;
    }
    bumpConsentEpoch();
    notifyPolicyChanged();
  }

  static bool _matchesAny(String path, List<String> prefixes) =>
      prefixes.any((prefix) => path == prefix || path.startsWith('$prefix/'));

  static const _coreOnlineRoutes = [
    '/progress-friends',
    '/admin',
  ];

  static const _duelRoutes = [
    '/duel/online',
    '/duel/friends',
    '/duel/create',
    '/duel/lobby',
    '/duel/play',
    '/duel/result',
  ];

  static const _commerceRoutes = ['/shop'];
  static const _externalAiRoutes = ['/ai-wrong-note'];

  /// 기존 호환용: 온라인 전용 라우트 목록 판별.
  static bool isOnlineOnlyRoute(String path) =>
      _matchesAny(path, _coreOnlineRoutes) ||
      _matchesAny(path, _duelRoutes) ||
      _matchesAny(path, _commerceRoutes) ||
      _matchesAny(path, _externalAiRoutes);

  /// 현재 연령대 + 보호자 동의 상태에서 해당 경로 진입이 차단되는지.
  static bool isRouteBlocked(String path) {
    if (_matchesAny(path, _duelRoutes)) return !onlineDuelAllowed;
    if (_matchesAny(path, _commerceRoutes)) return !commerceAndAdsAllowed;
    if (_matchesAny(path, _externalAiRoutes)) return !externalAiAndMediaAllowed;
    if (_matchesAny(path, _coreOnlineRoutes)) return !coreOnlineAllowed;
    return false;
  }

  static void requireOnline() {
    if (!coreOnlineAllowed) {
      throw StateError('이 학습 모드에서는 온라인 기능을 이용할 수 없어요.');
    }
  }

  static void requireExternalAi() {
    if (!externalAiAndMediaAllowed) {
      throw StateError('현재 연령 설정에서는 AI 기능을 이용할 수 없어요.');
    }
  }

  static String bandLabelKo(FamilyAgeBand b) => switch (b) {
        FamilyAgeBand.under6 => '5세 이하',
        FamilyAgeBand.age6to12 => '6–12세',
        FamilyAgeBand.age13 => '13세',
        FamilyAgeBand.age14to17 => '14–17세',
        FamilyAgeBand.adult => '18세 이상',
        FamilyAgeBand.unknown => '응답하지 않음',
      };
}

/// Neutral display, equal choices. The age selection isn't verification.
class FamilyAgeSelectionScreen extends StatefulWidget {
  const FamilyAgeSelectionScreen({super.key, required this.onSelected});
  final Future<void> Function(FamilyAgeBand) onSelected;
  @override
  State<FamilyAgeSelectionScreen> createState() =>
      _FamilyAgeSelectionScreenState();
}

class _FamilyAgeSelectionScreenState extends State<FamilyAgeSelectionScreen> {
  bool _busy = false;
  String? _error;
  Future<void> _choose(FamilyAgeBand band) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSelected(band);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '다시 시도해 주세요. / Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      '현재 나이를 선택해 주세요. / Select your current age.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final row in const [
                          (FamilyAgeBand.under6, '5세 이하 / 5 or younger'),
                          (FamilyAgeBand.age6to12, '6–12세'),
                          (FamilyAgeBand.age13, '13세'),
                          (FamilyAgeBand.age14to17, '14–17세'),
                          (FamilyAgeBand.adult, '18세 이상 / 18 or older'),
                          (
                            FamilyAgeBand.unknown,
                            '응답하지 않음 / Prefer not to say'
                          ),
                        ])
                          OutlinedButton(
                            onPressed: _busy ? null : () => _choose(row.$1),
                            child: Text(row.$2),
                          ),
                      ],
                    ),
                    if (_error != null) Text(_error!, textAlign: TextAlign.center),
                    if (_busy)
                      const Center(child: CircularProgressIndicator()),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
