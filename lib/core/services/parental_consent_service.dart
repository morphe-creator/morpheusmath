import 'dart:convert';
import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/guardian_email_quota_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 현재 동의문 버전. 문구가 실질적으로 바뀌면 버전을 올린다.
const String kCurrentParentalConsentVersion = 'v1_20261231';

/// 기본 확인 방법 식별자 (추후 휴대폰 본인인증 등으로 교체 가능).
const String kGmailAppsScriptReplyMethod = 'gmail_apps_script_reply';

enum ParentalConsentStatus { none, pending, consented, revoked, expired }

/// 최소한의 보호자 동의 기록.
/// 학습 기록·공개 프로필·타인 노출 화면에는 절대 저장하지 않는다.
class ParentalConsentRecord {
  const ParentalConsentRecord({
    required this.status,
    required this.consentVersion,
    required this.verificationMethod,
    required this.targetInviteCode,
    this.targetUid,
    this.consentedAt,
    this.revokedAt,
    this.parentIdentifierMasked,
    this.requestId,
    this.statusPollSecret,
    this.linkedUid,
    this.purpose = 'online_consent',
    this.linkPending = false,
  });

  final ParentalConsentStatus status;
  final String consentVersion;
  final String verificationMethod;
  final String targetInviteCode;
  final String? targetUid;
  final DateTime? consentedAt;
  final DateTime? revokedAt;
  final String? parentIdentifierMasked;
  final String? requestId;
  final String? statusPollSecret;

  /// 서버에서 이 동의가 연결된 계정 uid. 연결 전에는 null.
  final String? linkedUid;

  /// online_consent 또는 age_change.
  final String purpose;

  /// 로그인했지만 서버 연결이 아직 끝나지 않아 다음 로그인 때 다시 시도해야 하는지.
  final bool linkPending;

  bool get isActive =>
      purpose != 'age_change' &&
      status == ParentalConsentStatus.consented &&
      consentedAt != null &&
      consentVersion.isNotEmpty &&
      verificationMethod.isNotEmpty &&
      targetInviteCode.isNotEmpty;

  Map<String, Object?> toJson() => {
    'status': status.name,
    'consentVersion': consentVersion,
    'verificationMethod': verificationMethod,
    'targetInviteCode': targetInviteCode,
    if (targetUid != null) 'targetUid': targetUid,
    if (consentedAt != null)
      'consentedAt': consentedAt!.toUtc().toIso8601String(),
    if (revokedAt != null) 'revokedAt': revokedAt!.toUtc().toIso8601String(),
    if (parentIdentifierMasked != null)
      'parentIdentifierMasked': parentIdentifierMasked,
    if (requestId != null) 'requestId': requestId,
    if (statusPollSecret != null) 'statusPollSecret': statusPollSecret,
    if (linkedUid != null) 'linkedUid': linkedUid,
    'purpose': purpose,
    if (linkPending) 'linkPending': true,
  };

  static ParentalConsentRecord? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final statusName = raw['status']?.toString();
    ParentalConsentStatus? status;
    for (final v in ParentalConsentStatus.values) {
      if (v.name == statusName) {
        status = v;
        break;
      }
    }
    if (status == null) return null;
    final version = raw['consentVersion']?.toString().trim() ?? '';
    final method = raw['verificationMethod']?.toString().trim() ?? '';
    final inviteCode = raw['targetInviteCode']?.toString().trim() ?? '';
    if (version.isEmpty || method.isEmpty || inviteCode.isEmpty) return null;
    DateTime? parseDt(Object? v) =>
        v is String ? DateTime.tryParse(v)?.toUtc() : null;
    return ParentalConsentRecord(
      status: status,
      consentVersion: version,
      verificationMethod: method,
      targetInviteCode: inviteCode,
      targetUid: raw['targetUid']?.toString(),
      consentedAt: parseDt(raw['consentedAt']),
      revokedAt: parseDt(raw['revokedAt']),
      parentIdentifierMasked: raw['parentIdentifierMasked']?.toString(),
      requestId: raw['requestId']?.toString(),
      statusPollSecret: raw['statusPollSecret']?.toString(),
      linkedUid: raw['linkedUid']?.toString() ?? raw['targetUid']?.toString(),
      purpose: raw['purpose']?.toString() == 'age_change'
          ? 'age_change'
          : 'online_consent',
      linkPending: raw['linkPending'] == true,
    );
  }
}

class ParentalConsentRequestResult {
  const ParentalConsentRequestResult({
    required this.accepted,
    this.record,
    this.quotaNotice,
    this.errorMessage,
    this.expiresAt,
  });

  final bool accepted;
  final ParentalConsentRecord? record;
  final GuardianEmailQuotaNotice? quotaNotice;
  final String? errorMessage;
  final DateTime? expiresAt;
}

class ParentalConsentStatusResult {
  const ParentalConsentStatusResult({
    required this.record,
    this.quotaNotice,
    this.errorMessage,
  });

  final ParentalConsentRecord? record;
  final GuardianEmailQuotaNotice? quotaNotice;
  final String? errorMessage;
}

/// 부모 확인 단계를 동의 화면·동의 기록·기능 개방 로직과 분리하는 작은 인터페이스.
/// 현재는 Gmail Apps Script 답장 확인(Firebase Functions 경유)을 쓰며,
/// 추후 휴대폰 본인인증 등으로 이 구현체만 교체할 수 있다.
abstract interface class ParentalConsentVerifier {
  String get methodId;

  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  });

  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  });

  Future<void> revokeConsent({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  });
}

/// 이메일 형식 검사 및 마스킹 유틸.
abstract final class ParentalConsentValidator {
  static final _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static String normalizeEmail(String raw) => raw.trim().toLowerCase();

  static String? validateParentEmail(
    String rawParentEmail, {
    String? studentOwnEmail,
  }) {
    final parent = normalizeEmail(rawParentEmail);
    if (parent.isEmpty || !_emailRegex.hasMatch(parent)) {
      return '올바른 보호자 이메일 주소를 입력해 주세요.';
    }
    if (studentOwnEmail != null && studentOwnEmail.trim().isNotEmpty) {
      if (parent == normalizeEmail(studentOwnEmail)) {
        return '학생 본인의 이메일은 보호자 동의에 사용할 수 없어요.';
      }
    }
    return null;
  }

  static String maskEmail(String rawEmail) {
    final normalized = normalizeEmail(rawEmail);
    final at = normalized.indexOf('@');
    if (at <= 0) return '***';
    final local = normalized.substring(0, at);
    final domain = normalized.substring(at);
    final visible = local.length <= 2
        ? local.substring(0, 1)
        : local.substring(0, 2);
    return '$visible***$domain';
  }
}

/// 로컬 동의 기록 저장소. (학습 기록 키와 분리된 전용 키 사용)
class ParentalConsentRepository {
  ParentalConsentRepository(this._prefs);

  static const String recordKey = 'parental_consent_record_v1';
  static const String localTargetCodeKey = 'parental_consent_local_target_v1';
  static const String ageChangeKey = 'parental_age_change_request_v1';

  final SharedPreferences _prefs;

  ParentalConsentRecord? load() {
    final raw = _prefs.getString(recordKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return ParentalConsentRecord.tryParse(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(ParentalConsentRecord record) async {
    await _prefs.setString(recordKey, jsonEncode(record.toJson()));
  }

  Future<void> clear() async {
    await _prefs.remove(recordKey);
  }

  /// 아직 서버 아이디코드가 없는 신규 13세 이하 학생을 위한 기기 전용 대상 식별자.
  /// 기존 아이디코드가 있으면 그 값을 우선 사용한다.
  Future<String> resolveTargetCode({String? existingInviteCode}) async {
    final clean = existingInviteCode?.trim();
    if (clean != null && clean.isNotEmpty) return clean;
    final cached = _prefs.getString(localTargetCodeKey)?.trim();
    if (cached != null && cached.isNotEmpty) return cached;
    final rng = Random.secure();
    final generated =
        'LOCAL-${List<int>.generate(16, (_) => rng.nextInt(256)).map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';
    await _prefs.setString(localTargetCodeKey, generated);
    return generated;
  }
}

/// Firebase Functions -> Google Apps Script(morpheschool@gmail.com) 답장 확인 구현체.
/// 앱에는 메일 발송 비밀값을 절대 넣지 않는다.
class FirebaseEmailReplyConsentVerifier
    implements ParentalConsentVerifier, ParentalConsentAccountLinker {
  FirebaseEmailReplyConsentVerifier({this.region = 'asia-northeast3'});

  final String region;

  @override
  String get methodId => kGmailAppsScriptReplyMethod;

  Map<String, Object?> _asMap(Object? data) {
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  @override
  Future<ParentalConsentRequestResult> requestConsent({
    required String parentContact,
    required String targetInviteCode,
    required String consentVersion,
    String? studentOwnEmail,
    String purpose = 'online_consent',
  }) async {
    final validationError = ParentalConsentValidator.validateParentEmail(
      parentContact,
      studentOwnEmail: studentOwnEmail,
    );
    if (validationError != null) {
      return ParentalConsentRequestResult(
        accepted: false,
        errorMessage: validationError,
      );
    }
    final ready = await FirebaseBootstrap.ensureInitializedForParentalConsent();
    if (!ready) {
      return const ParentalConsentRequestResult(
        accepted: false,
        errorMessage: '서버 연결을 준비할 수 없습니다. 인터넷 연결을 확인해 주세요.',
      );
    }
    try {
      final callable = FirebaseFunctions.instanceFor(
        region: region,
      ).httpsCallable('requestParentalConsentEmail');
      final response = await callable.call(<String, Object?>{
        'parentEmail': ParentalConsentValidator.normalizeEmail(parentContact),
        'targetInviteCode': targetInviteCode.trim(),
        'consentVersion': consentVersion,
        'purpose': purpose == 'age_change' ? 'age_change' : 'online_consent',
        if (studentOwnEmail != null && studentOwnEmail.trim().isNotEmpty)
          'studentEmail': ParentalConsentValidator.normalizeEmail(
            studentOwnEmail,
          ),
      });
      final map = _asMap(response.data);
      final quotaMap = _asMap(map['quota']);
      final quotaNotice = quotaMap.isNotEmpty
          ? GuardianEmailQuotaNotice.fromServer(quotaMap)
          : null;
      if (map['accepted'] != true) {
        return ParentalConsentRequestResult(
          accepted: false,
          quotaNotice: quotaNotice,
          errorMessage:
              map['message']?.toString() ??
              quotaNotice?.message ??
              '보호자 동의 메일을 보내지 못했습니다.',
        );
      }
      final record = ParentalConsentRecord(
        status: ParentalConsentStatus.pending,
        consentVersion: consentVersion,
        verificationMethod: map['verificationMethod']?.toString() ?? methodId,
        targetInviteCode: targetInviteCode.trim(),
        purpose: purpose == 'age_change' ? 'age_change' : 'online_consent',
        parentIdentifierMasked: ParentalConsentValidator.maskEmail(
          parentContact,
        ),
        requestId: map['requestId']?.toString(),
        statusPollSecret: map['statusPollSecret']?.toString(),
      );
      final expiresRaw = map['expiresAt']?.toString();
      return ParentalConsentRequestResult(
        accepted: true,
        record: record,
        quotaNotice: quotaNotice,
        expiresAt: expiresRaw != null ? DateTime.tryParse(expiresRaw) : null,
      );
    } on FirebaseFunctionsException catch (e) {
      return ParentalConsentRequestResult(
        accepted: false,
        errorMessage: e.message ?? '동의 메일 요청 중 오류가 발생했습니다. (${e.code})',
      );
    } catch (_) {
      return const ParentalConsentRequestResult(
        accepted: false,
        errorMessage: '동의 메일 요청 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.',
      );
    }
  }

  @override
  Future<ParentalConsentStatusResult> fetchStatus({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {
    final ready = await FirebaseBootstrap.ensureInitializedForParentalConsent();
    if (!ready) {
      return const ParentalConsentStatusResult(
        record: null,
        errorMessage: '서버 연결을 준비할 수 없습니다. 인터넷 연결을 확인해 주세요.',
      );
    }
    try {
      final callable = FirebaseFunctions.instanceFor(
        region: region,
      ).httpsCallable('getParentalConsentStatus');
      final response = await callable.call(<String, Object?>{
        'targetInviteCode': targetInviteCode.trim(),
        if (requestId != null && requestId.isNotEmpty) 'requestId': requestId,
        if (statusPollSecret != null && statusPollSecret.isNotEmpty)
          'statusPollSecret': statusPollSecret,
      });
      final map = _asMap(response.data);
      final quotaMap = _asMap(map['quota']);
      final quotaNotice = quotaMap.isNotEmpty
          ? GuardianEmailQuotaNotice.fromServer(quotaMap)
          : null;
      final recMap = _asMap(map['record']);
      final parsed = recMap.isNotEmpty
          ? ParentalConsentRecord.tryParse({
              ...recMap,
              'statusPollSecret': ?statusPollSecret,
            })
          : null;
      return ParentalConsentStatusResult(
        record: parsed,
        quotaNotice: quotaNotice,
      );
    } on FirebaseFunctionsException catch (e) {
      return ParentalConsentStatusResult(
        record: null,
        errorMessage: e.message ?? '동의 상태를 확인하지 못했습니다. (${e.code})',
      );
    } catch (_) {
      return const ParentalConsentStatusResult(
        record: null,
        errorMessage: '동의 상태를 확인하지 못했습니다. 잠시 후 다시 시도해 주세요.',
      );
    }
  }

  @override
  Future<void> revokeConsent({
    required String targetInviteCode,
    String? requestId,
    String? statusPollSecret,
  }) async {
    final ready = await FirebaseBootstrap.ensureInitializedForParentalConsent();
    if (!ready) return;
    try {
      final callable = FirebaseFunctions.instanceFor(
        region: region,
      ).httpsCallable('revokeParentalConsent');
      await callable.call(<String, Object?>{
        'targetInviteCode': targetInviteCode.trim(),
        if (requestId != null && requestId.isNotEmpty) 'requestId': requestId,
        if (statusPollSecret != null && statusPollSecret.isNotEmpty)
          'statusPollSecret': statusPollSecret,
      });
    } catch (_) {
      // 오프라인에서도 로컬 철회는 즉시 반영한다.
    }
  }

  @override
  Future<ParentalConsentLinkResult> linkToAccount({
    required String requestId,
    required String statusPollSecret,
  }) async {
    final ready = await FirebaseBootstrap.ensureInitializedForParentalConsent();
    if (!ready) {
      return const ParentalConsentLinkResult(
        linked: false,
        networkFailed: true,
      );
    }
    try {
      final callable = FirebaseFunctions.instanceFor(
        region: region,
      ).httpsCallable('linkParentalConsentToAccount');
      final response = await callable.call(<String, Object?>{
        'requestId': requestId,
        'statusPollSecret': statusPollSecret,
      });
      final map = _asMap(response.data);
      return ParentalConsentLinkResult(
        linked: map['linked'] == true,
        reason: map['reason']?.toString(),
        targetUid: map['targetUid']?.toString(),
        targetInviteCode: map['targetInviteCode']?.toString(),
      );
    } catch (_) {
      return const ParentalConsentLinkResult(
        linked: false,
        networkFailed: true,
      );
    }
  }

  @override
  Future<ParentalConsentRecord?> fetchAccountConsent({
    required String targetInviteCode,
  }) async {
    final ready = await FirebaseBootstrap.ensureInitializedForParentalConsent();
    if (!ready) return null;
    try {
      final callable = FirebaseFunctions.instanceFor(
        region: region,
      ).httpsCallable('getParentalConsentStatus');
      final response = await callable.call(<String, Object?>{
        'targetInviteCode': targetInviteCode.trim().isEmpty
            ? '-'
            : targetInviteCode.trim(),
      });
      final map = _asMap(response.data);
      final rec = _asMap(map['record']);
      if (rec.isEmpty) return null;
      return ParentalConsentRecord.tryParse(rec);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deleteAccountRecords({String? expectedUid}) async {
    final ready = await FirebaseBootstrap.ensureInitializedForParentalConsent();
    if (!ready) {
      throw StateError('동의 기록을 지울 수 없어 계정 삭제를 보류했습니다. 다시 시도해 주세요.');
    }
    final callable = FirebaseFunctions.instanceFor(
      region: region,
    ).httpsCallable('deleteMyParentalConsentRecords');
    if (expectedUid != null &&
        FirebaseAuth.instance.currentUser?.uid != expectedUid) {
      throw StateError('Account changed before consent deletion');
    }
    await callable.call(<String, Object?>{});
    if (expectedUid != null &&
        FirebaseAuth.instance.currentUser?.uid != expectedUid) {
      throw StateError('Account changed during consent deletion');
    }
  }
}

class ParentalConsentLinkResult {
  const ParentalConsentLinkResult({
    required this.linked,
    this.reason,
    this.targetUid,
    this.targetInviteCode,
    this.networkFailed = false,
  });

  final bool linked;
  final String? reason;
  final String? targetUid;
  final String? targetInviteCode;
  final bool networkFailed;
}

/// 로그인 직후 동의를 계정에 연결하고, 계정 전환·삭제 때 로컬 동의를 정리한다.
class ParentalConsentAccountBinder {
  ParentalConsentAccountBinder(this._prefs, {ParentalConsentVerifier? verifier})
    : _verifier = verifier ?? FirebaseEmailReplyConsentVerifier();

  final SharedPreferences _prefs;
  final ParentalConsentVerifier _verifier;

  static const pendingKey = 'parental_consent_link_pending_v1';
  static const deniedUidKey = 'parental_consent_denied_uid_v1';
  static const attemptUidKey = 'parental_consent_link_attempt_uid_v1';

  /// 계정 연결이 끝나 이 [uid]로 온라인 데이터를 다뤄도 되면 true.
  /// 14세 이상은 항상 true. 제한 연령은 연결 실패·대기·다른 계정이면 false.
  Future<bool> onSignedIn(String uid, {String? inviteCode}) async {
    FamilyAccessPolicy.noteCurrentUid(uid);
    final epoch = FamilyAccessPolicy.consentEpoch;
    final repo = ParentalConsentRepository(_prefs);
    final local = repo.load();
    if (local == null) {
      // 이미 로그인한 제한 연령 계정만 서버 동의 문서로 복구한다.
      // 14세 이상 로그인마다 동의 조회를 하지 않는다.
      if (FamilyAccessPolicy.hasSelection &&
          FamilyAccessPolicy.isRestrictedAge) {
        await _restoreFromServer(uid, inviteCode, epoch);
      }
      return _syncAllowed(uid);
    }
    if (local.purpose == 'age_change') return true;
    if (local.status != ParentalConsentStatus.consented)
      return _syncAllowed(uid);

    final bound = local.linkedUid;
    if (bound != null && bound.isNotEmpty && bound != uid) {
      // 다른 계정: 이전 학생의 동의를 새 계정에 적용하지 않는다.
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    final attempted = _prefs.getString(attemptUidKey)?.trim();
    if ((bound == null || bound.isEmpty) &&
        attempted != null &&
        attempted.isNotEmpty &&
        attempted != uid) {
      // 연결이 끝나기 전에 다른 계정이 로그인해도 이 동의를 가져가지 못한다.
      await _prefs.setString(deniedUidKey, uid);
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    if (_prefs.getString(deniedUidKey) == uid && bound != uid) {
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    if (bound == uid &&
        !local.linkPending &&
        _prefs.getBool(pendingKey) != true) {
      return _syncAllowed(uid);
    }
    final requestId = local.requestId;
    final secret = local.statusPollSecret;
    if (requestId == null ||
        requestId.isEmpty ||
        secret == null ||
        secret.isEmpty) {
      return _syncAllowed(uid);
    }
    final linker = _verifier;
    if (linker is! ParentalConsentAccountLinker) return _syncAllowed(uid);
    if (bound == null || bound.isEmpty) {
      await _prefs.setString(attemptUidKey, uid);
    }
    final result = await (linker as ParentalConsentAccountLinker).linkToAccount(
      requestId: requestId,
      statusPollSecret: secret,
    );
    if (epoch != FamilyAccessPolicy.consentEpoch ||
        FamilyAccessPolicy.currentUid != uid) {
      // 기다리는 동안 로그아웃·철회·계정 전환이 있었으면 늦은 응답을 버린다.
      return false;
    }
    final linkedUid = result.targetUid?.trim();
    if (result.linked &&
        (linkedUid == null || linkedUid.isEmpty || linkedUid != uid)) {
      // 서버가 이 계정으로 연결했다고 확인해 주지 않으면 성공으로 보지 않는다.
      await _prefs.setBool(pendingKey, true);
      await repo.save(_copyLinkState(local, linkPending: true));
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    if (result.linked &&
        result.targetInviteCode != null &&
        result.targetInviteCode!.trim().isNotEmpty &&
        !_inviteCompatible(local.targetInviteCode, result.targetInviteCode!)) {
      await _prefs.setString(deniedUidKey, uid);
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    if (result.networkFailed) {
      await _prefs.setBool(pendingKey, true);
      await repo.save(
        ParentalConsentRecord(
          status: local.status,
          consentVersion: local.consentVersion,
          verificationMethod: local.verificationMethod,
          targetInviteCode: local.targetInviteCode,
          targetUid: local.targetUid,
          consentedAt: local.consentedAt,
          revokedAt: local.revokedAt,
          parentIdentifierMasked: local.parentIdentifierMasked,
          requestId: local.requestId,
          statusPollSecret: local.statusPollSecret,
          linkedUid: local.linkedUid,
          purpose: local.purpose,
          linkPending: true,
        ),
      );
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    if (!result.linked) {
      await _prefs.remove(pendingKey);
      if (result.reason == 'already_linked' ||
          result.reason == 'code_mismatch') {
        await _prefs.setString(deniedUidKey, uid);
        // 이 계정에는 적용하지 않는다. 기록은 남겨 원래 계정이 다시 로그인하면 쓸 수 있게 한다.
        await repo.save(
          ParentalConsentRecord(
            status: local.status,
            consentVersion: local.consentVersion,
            verificationMethod: local.verificationMethod,
            targetInviteCode: local.targetInviteCode,
            targetUid: local.targetUid,
            consentedAt: local.consentedAt,
            parentIdentifierMasked: local.parentIdentifierMasked,
            requestId: local.requestId,
            statusPollSecret: local.statusPollSecret,
            linkedUid: local.linkedUid,
            purpose: local.purpose,
          ),
        );
      } else if (result.reason == 'revoked' || result.reason == 'expired') {
        await FamilyAccessPolicy.revokeConsentLocally(_prefs);
      }
      FamilyAccessPolicy.load(_prefs);
      return false;
    }
    await _prefs.remove(pendingKey);
    await _prefs.remove(attemptUidKey);
    if (_prefs.getString(deniedUidKey) == uid) {
      await _prefs.remove(deniedUidKey);
    }
    await repo.save(
      ParentalConsentRecord(
        status: ParentalConsentStatus.consented,
        consentVersion: local.consentVersion,
        verificationMethod: local.verificationMethod,
        targetInviteCode:
            result.targetInviteCode ?? inviteCode ?? local.targetInviteCode,
        targetUid: uid,
        consentedAt: local.consentedAt,
        parentIdentifierMasked: local.parentIdentifierMasked,
        requestId: local.requestId,
        statusPollSecret: local.statusPollSecret,
        linkedUid: uid,
        purpose: 'online_consent',
        linkPending: false,
      ),
    );
    FamilyAccessPolicy.load(_prefs);
    return _syncAllowed(uid);
  }

  bool _syncAllowed(String uid) {
    if (FamilyAccessPolicy.isAdultOrTeen) return true;
    return FamilyAccessPolicy.consentLinkedTo(uid);
  }

  static bool _inviteCompatible(String localCode, String remoteCode) {
    final local = localCode.trim().toUpperCase();
    final remote = remoteCode.trim().toUpperCase();
    if (local.isEmpty || remote.isEmpty) return false;
    if (local == remote) return true;
    // 로그인 전 임시 코드는 연결 뒤 계정 아이디코드로 바뀔 수 있다.
    return local.startsWith('LOCAL-');
  }

  static ParentalConsentRecord _copyLinkState(
    ParentalConsentRecord local, {
    required bool linkPending,
  }) {
    return ParentalConsentRecord(
      status: local.status,
      consentVersion: local.consentVersion,
      verificationMethod: local.verificationMethod,
      targetInviteCode: local.targetInviteCode,
      targetUid: local.targetUid,
      consentedAt: local.consentedAt,
      revokedAt: local.revokedAt,
      parentIdentifierMasked: local.parentIdentifierMasked,
      requestId: local.requestId,
      statusPollSecret: local.statusPollSecret,
      linkedUid: local.linkedUid,
      purpose: local.purpose,
      linkPending: linkPending,
    );
  }

  Future<void> _restoreFromServer(
    String uid,
    String? inviteCode,
    int epoch,
  ) async {
    final linker = _verifier;
    if (linker is! ParentalConsentAccountLinker) return;
    final restored = await (linker as ParentalConsentAccountLinker)
        .fetchAccountConsent(targetInviteCode: inviteCode ?? '');
    if (epoch != FamilyAccessPolicy.consentEpoch ||
        FamilyAccessPolicy.currentUid != uid) {
      return;
    }
    if (restored == null || !restored.isActive) return;
    final restoredUid = restored.linkedUid?.trim();
    if (restoredUid == null || restoredUid.isEmpty || restoredUid != uid)
      return;
    if (restored.purpose == 'age_change') return;
    await ParentalConsentRepository(_prefs).save(
      ParentalConsentRecord(
        status: restored.status,
        consentVersion: restored.consentVersion,
        verificationMethod: restored.verificationMethod,
        targetInviteCode: restored.targetInviteCode,
        targetUid: uid,
        consentedAt: restored.consentedAt,
        parentIdentifierMasked: restored.parentIdentifierMasked,
        requestId: restored.requestId,
        linkedUid: uid,
        purpose: 'online_consent',
      ),
    );
    FamilyAccessPolicy.load(_prefs);
  }

  Future<void> onSignedOut() async {
    FamilyAccessPolicy.noteCurrentUid(null);
    FamilyAccessPolicy.load(_prefs);
  }

  Future<void> onAccountDeleted(
    String? uid, {
    bool enforceCurrentUid = false,
  }) async {
    final linker = _verifier;
    if (linker is ParentalConsentAccountLinker) {
      await (linker as ParentalConsentAccountLinker).deleteAccountRecords(
        expectedUid: enforceCurrentUid ? uid : null,
      );
    }
    await ParentalConsentRepository(_prefs).clear();
    await _prefs.remove(ParentalConsentRepository.localTargetCodeKey);
    await _prefs.remove(pendingKey);
    await _prefs.remove(attemptUidKey);
    await _prefs.remove(deniedUidKey);
    await _prefs.remove('parental_age_change_confirmed_v1');
    await _prefs.remove(ParentalConsentRepository.ageChangeKey);
    FamilyAccessPolicy.noteCurrentUid(null);
    FamilyAccessPolicy.load(_prefs);
  }
}

/// 계정 연결·복구·삭제에 필요한 서버 호출. 확인 방법 구현체가 지원할 때만 쓴다.
abstract interface class ParentalConsentAccountLinker {
  Future<ParentalConsentLinkResult> linkToAccount({
    required String requestId,
    required String statusPollSecret,
  });

  Future<ParentalConsentRecord?> fetchAccountConsent({
    required String targetInviteCode,
  });

  Future<void> deleteAccountRecords({String? expectedUid});
}

/// 제한 상태로 시작한 세션에서 보호자 답장이 확인되면, 앱을 다시 켜지 않아도
/// 제한을 풀기 위한 상태 동기화.
///
/// - 앱이 포그라운드로 돌아올 때([checkOnResume])
/// - 동의 대기 화면이 떠 있는 동안 주기적으로
/// 기존 [ParentalConsentVerifier.fetchStatus](= getParentalConsentStatus)를 재사용한다.
/// 대기(pending) 중인 요청이 있을 때만 서버를 부르고, 호출 간격을 [minInterval] 이상으로 둔다.
abstract final class ParentalConsentResumeSync {
  /// 자동 확인 사이의 최소 간격. 이보다 짧은 간격의 자동 호출은 건너뛴다.
  static const Duration minInterval = Duration(seconds: 30);

  /// 동의 대기 화면에서 주기적으로 확인하는 간격.
  static const Duration waitingScreenInterval = Duration(seconds: 45);

  static DateTime? _lastCheckAt;
  static Future<bool>? _inFlight;

  /// 테스트에서 시계를 바꿀 때 쓴다. 기본은 현재 시각.
  static DateTime Function() clock = DateTime.now;

  static void resetForTest() {
    _lastCheckAt = null;
    _inFlight = null;
    clock = DateTime.now;
  }

  /// 지금 보호자 답장을 기다리는 중인지. 제한 연령이고, 아직 동의가 없고,
  /// 온라인 동의 요청이 대기(pending) 상태일 때만 true.
  static bool isAwaitingParentReply(SharedPreferences prefs) {
    if (!FamilyAccessPolicy.hasSelection ||
        !FamilyAccessPolicy.isRestrictedAge) {
      return false;
    }
    if (FamilyAccessPolicy.hasParentalConsent) return false;
    final record =
        FamilyAccessPolicy.consentRecord ??
        ParentalConsentRepository(prefs).load();
    if (record == null) return false;
    return record.purpose != 'age_change' &&
        record.status == ParentalConsentStatus.pending;
  }

  /// 앱이 포그라운드로 돌아왔을 때 호출한다. 대기 중이 아니면 서버를 부르지 않는다.
  static Future<bool> checkOnResume(
    SharedPreferences prefs, {
    ParentalConsentVerifier? verifier,
  }) {
    return syncIfPending(prefs, verifier: verifier);
  }

  /// 대기 중이면 서버 상태를 확인하고, 동의가 확인되었으면 저장하고 제한을 푼다.
  /// 제한이 풀렸으면 true.
  static Future<bool> syncIfPending(
    SharedPreferences prefs, {
    ParentalConsentVerifier? verifier,
    bool force = false,
  }) {
    final running = _inFlight;
    if (running != null) return running;
    if (!isAwaitingParentReply(prefs)) return Future<bool>.value(false);
    final now = clock();
    final last = _lastCheckAt;
    if (!force && last != null && now.difference(last) < minInterval) {
      return Future<bool>.value(false);
    }
    _lastCheckAt = now;
    final future = _run(prefs, verifier ?? FirebaseEmailReplyConsentVerifier());
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
  }

  static Future<bool> _run(
    SharedPreferences prefs,
    ParentalConsentVerifier verifier,
  ) async {
    final repo = ParentalConsentRepository(prefs);
    final local = FamilyAccessPolicy.consentRecord ?? repo.load();
    if (local == null) return false;
    final epoch = FamilyAccessPolicy.consentEpoch;
    final uidAtStart = FamilyAccessPolicy.currentUid;
    final target = local.targetInviteCode.trim().isNotEmpty
        ? local.targetInviteCode
        : await repo.resolveTargetCode();
    ParentalConsentStatusResult res;
    try {
      res = await verifier.fetchStatus(
        targetInviteCode: target,
        requestId: local.requestId,
        statusPollSecret: local.statusPollSecret,
      );
    } catch (_) {
      return false;
    }
    if (epoch != FamilyAccessPolicy.consentEpoch ||
        uidAtStart != FamilyAccessPolicy.currentUid) {
      return false;
    }
    final remote = res.record;
    if (remote == null) return false;
    if (remote.purpose == 'age_change') return false;
    if (remote.status != ParentalConsentStatus.consented || !remote.isActive) {
      return false;
    }
    if (!_sameRequest(local, remote, target)) return false;
    final remoteUid = remote.linkedUid?.trim();
    if (uidAtStart != null &&
        remoteUid != null &&
        remoteUid.isNotEmpty &&
        remoteUid != uidAtStart) {
      return false;
    }
    // 확인하는 사이에 철회되었거나 다른 요청으로 바뀌었으면 덮어쓰지 않는다.
    if (!isAwaitingParentReply(prefs)) {
      return FamilyAccessPolicy.coreOnlineAllowed;
    }
    final current = FamilyAccessPolicy.consentRecord ?? repo.load();
    if (current == null ||
        current.status != ParentalConsentStatus.pending ||
        current.requestId != local.requestId ||
        current.targetInviteCode != local.targetInviteCode) {
      return false;
    }
    final merged = _keepLocalSecrets(remote, local);
    await FamilyAccessPolicy.applyConsentRecord(prefs, merged);
    if (!FamilyAccessPolicy.coreOnlineAllowed) return false;
    lastOnlinePrepareSucceeded = true;
    try {
      final ready = await FirebaseBootstrap.ensureInitialized().timeout(
        const Duration(seconds: 4),
      );
      lastOnlinePrepareSucceeded = ready && FirebaseBootstrap.isReady;
    } catch (_) {
      lastOnlinePrepareSucceeded = false;
    }
    return true;
  }

  /// 마지막 자동 확인에서 온라인 준비까지 끝났는지. 동의 저장과 별개다.
  static bool lastOnlinePrepareSucceeded = true;

  /// 수동 새로고침 응답이 지금 기기의 요청·대상과 같은지.
  static bool responseMatchesLocal({
    required ParentalConsentRecord? local,
    required ParentalConsentRecord remote,
    required String targetInviteCode,
  }) {
    if (local == null) return false;
    final localId = local.requestId?.trim() ?? '';
    final remoteId = remote.requestId?.trim() ?? '';
    if (localId.isEmpty || remoteId.isEmpty || localId != remoteId)
      return false;
    final remoteTarget = remote.targetInviteCode.trim().toUpperCase();
    final expected = targetInviteCode.trim().toUpperCase();
    if (remoteTarget.isEmpty || expected.isEmpty) return false;
    return remoteTarget == expected ||
        local.targetInviteCode.trim().toUpperCase() == remoteTarget;
  }

  static bool _sameRequest(
    ParentalConsentRecord local,
    ParentalConsentRecord remote,
    String target,
  ) {
    final localId = local.requestId?.trim() ?? '';
    final remoteId = remote.requestId?.trim() ?? '';
    if (localId.isEmpty || remoteId.isEmpty || localId != remoteId)
      return false;
    final remoteTarget = remote.targetInviteCode.trim();
    final localTarget = target.trim();
    if (remoteTarget.isEmpty || localTarget.isEmpty) return false;
    return remoteTarget.toUpperCase() == localTarget.toUpperCase();
  }

  /// 서버 응답에 빠진 요청 식별값·확인용 비밀값은 로컬 기록에서 이어받는다.
  static ParentalConsentRecord _keepLocalSecrets(
    ParentalConsentRecord remote,
    ParentalConsentRecord local,
  ) {
    final json = <String, Object?>{...remote.toJson()};
    if ((remote.statusPollSecret == null || remote.statusPollSecret!.isEmpty) &&
        local.statusPollSecret != null) {
      json['statusPollSecret'] = local.statusPollSecret;
    }
    if (remote.linkedUid == null && local.linkedUid != null) {
      json['linkedUid'] = local.linkedUid;
    }
    return ParentalConsentRecord.tryParse(json) ?? remote;
  }
}
