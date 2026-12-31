import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/horong_daily_mission_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_teacher_summary.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/account_entitlement_guard.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/display_name_helper.dart';
import 'package:morpheusmath/core/services/device_session_service.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/parental_consent_service.dart';
import 'package:morpheusmath/core/services/entitlement_sync_codec.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_cloud_progress.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_cloud_progress.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/private_progress_uploader.dart';
import 'package:morpheusmath/features/social/data/guest_iap_vault.dart';
import 'package:morpheusmath/features/social/data/progress_ownership.dart';
import 'package:morpheusmath/features/social/data/revised_classroom_progress.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final cloudSyncServiceProvider = Provider<CloudSyncService>((ref) {
  // 모든 로그아웃 경로(signOut)가 Firebase 로그아웃 전에 이 설치의 기기 선점을 비우도록 연결한다.
  final service = CloudSyncService(
    prefs: ref.watch(sharedPreferencesProvider),
    gamification: ref.watch(gamificationRepositoryProvider),
    scores: ref.watch(trainingScoreRepositoryProvider),
    wordScores: ref.watch(wordScoreRepositoryProvider),
    grammarScores: ref.watch(grammarScoreRepositoryProvider),
  );
  GamificationRepository.deferServerGrants = () => service.isCloudAvailable;
  if (FirebaseBootstrap.isReady) {
    GamificationRepository.signedInCheck = () => service.isCloudAvailable;
  }
  void onKoreanVocabularyChanged() {
    service.markKoreanVocabularyChanged();
  }

  void onNonfictionChanged() {
    service.markNonfictionChanged();
  }

  void onLessonStarsChanged(String key) {
    if (key.startsWith(NonfictionCloudProgress.keyPrefix)) {
      service.markNonfictionChanged();
    }
  }

  Future<void> releaseDeviceBeforeSignOut() async {
    await service.releaseActiveDeviceIfOwned();
  }

  GoogleAuthService.beforeSignOutReleaseDevice = releaseDeviceBeforeSignOut;
  KoreanVocabularyCloudProgress.onChanged = onKoreanVocabularyChanged;
  NonfictionCloudProgress.onChanged = onNonfictionChanged;
  LessonMasteryStore.onBestStarsChanged = onLessonStarsChanged;
  ref.onDispose(() {
    if (identical(
      KoreanVocabularyCloudProgress.onChanged,
      onKoreanVocabularyChanged,
    )) {
      KoreanVocabularyCloudProgress.onChanged = null;
    }
    if (identical(NonfictionCloudProgress.onChanged, onNonfictionChanged)) {
      NonfictionCloudProgress.onChanged = null;
    }
    if (identical(
      LessonMasteryStore.onBestStarsChanged,
      onLessonStarsChanged,
    )) {
      LessonMasteryStore.onBestStarsChanged = null;
    }
    if (identical(
      GoogleAuthService.beforeSignOutReleaseDevice,
      releaseDeviceBeforeSignOut,
    )) {
      GoogleAuthService.beforeSignOutReleaseDevice = null;
    }
    service.dispose();
  });
  return service;
});

/// 별·진도 요약 ↔ Firestore 동기화 · 로컬 설정 스냅샷.
class CloudSyncService {
  CloudSyncService({
    required SharedPreferences prefs,
    required GamificationRepository gamification,
    required TrainingScoreRepository scores,
    required WordScoreRepository wordScores,
    required GrammarScoreRepository grammarScores,
    @visibleForTesting Duration? debounce,
    @visibleForTesting bool Function()? cloudAvailableOverride,
    @visibleForTesting Future<void> Function()? pushOverride,
    @visibleForTesting FirebaseFirestore? firestoreOverride,
    @visibleForTesting User? userOverride,
    @visibleForTesting ParentalConsentVerifier? consentVerifierOverride,
  }) : _prefs = prefs,
       _debounce = debounce ?? pushDebounce,
       _cloudAvailableOverride = cloudAvailableOverride,
       _pushOverride = pushOverride,
       _firestoreOverride = firestoreOverride,
       _userOverride = userOverride,
       _consentVerifierOverride = consentVerifierOverride,
       _pushDirty = prefs.getBool(summaryDirtyKey) ?? false,
       _koreanVocabDirty = prefs.getBool(koreanVocabDirtyKey) ?? false,
       _gamification = gamification,
       _scores = scores,
       _wordScores = wordScores,
       _grammarScores = grammarScores,
       _scienceScores = ScienceScoreRepository(prefs),
       _ownership = ProgressOwnership(prefs);

  final SharedPreferences _prefs;

  /// 대결 등에서 내 공개 이름(닉네임, 없으면 '학습자')을 정할 때 쓴다.
  SharedPreferences get prefsForDisplayName => _prefs;
  final GamificationRepository _gamification;
  final TrainingScoreRepository _scores;
  final WordScoreRepository _wordScores;
  final GrammarScoreRepository _grammarScores;
  final ScienceScoreRepository _scienceScores;
  final ProgressOwnership _ownership;

  /// 진도 요약(users/{uid}.progress) 자동 업로드를 묶는 기본 대기 시간: 5분.
  /// 첫 변경 뒤 5분이 지나면 한 번만 쓴다(그 사이 변경은 같은 쓰기에 묶인다).
  /// 5분을 기다리지 않고 함께 나가는 경우(변경이 있을 때만, 쓰기 1회):
  /// 별 사용·지급 전송, 광고 보상, 로비·출석 별 수령, 앱 백그라운드·종료 전환,
  /// 로그아웃, 수동 저장, 숙제 보내기.
  static const Duration pushDebounce = Duration(minutes: 5);

  /// 전송 실패 뒤 다시 시도하기까지의 대기 시간.
  static const Duration pushRetryDelay = Duration(seconds: 60);

  /// 아직 서버에 못 올린 요약 변경이 있는지(앱이 꺼져도 남도록 기기에 저장).
  static const String summaryDirtyKey = 'cloud_summary_dirty_v1';

  /// 국어 어휘 전용 전체 기록을 아직 서버에 못 올렸는지.
  static const String koreanVocabDirtyKey = 'cloud_korean_vocab_dirty_v1';

  /// 서버(users/{uid}.treePasses)에 이미 올린 트리 이용권 필드 이름(쉼표 구분).
  static const String treePassesSyncedKey = 'cloud_tree_passes_synced_v1';

  /// 서버에 이미 올린 한글 유료 단계와 직접 해금 id 집합(JSON).
  static const String entitlementSetsSyncedKey =
      StorageKeys.cloudEntitlementSetsSyncedV1;

  /// 기기 prefs 키 → users/{uid}.treePasses 안의 필드 이름. 이용권은 켜기만 하고 끄지 않는다.
  static const Map<String, String> _treePassFields =
      EntitlementSyncCodec.boolFieldByStorageKey;

  final Duration _debounce;
  final bool Function()? _cloudAvailableOverride;
  final Future<void> Function()? _pushOverride;
  final FirebaseFirestore? _firestoreOverride;
  final User? _userOverride;
  final ParentalConsentVerifier? _consentVerifierOverride;
  Timer? _pushDebounce;
  bool _pushDirty;
  bool _koreanVocabDirty;
  bool _pushInFlight = false;
  String? _pendingStarSnapshotReason;
  String? _pendingStarSnapshotEventId;

  FirebaseFirestore? get _db {
    if (!FamilyAccessPolicy.onlineDataAllowed &&
        FamilyAccessPolicy.hasSelection) {
      return null;
    }
    final override = _firestoreOverride;
    if (override != null) return override;
    if (!FirebaseBootstrap.isReady) return null;
    return FirebaseFirestore.instance;
  }

  User? get _user {
    final override = _userOverride;
    if (override != null) return override;
    if (!FirebaseBootstrap.isReady) return null;
    return FirebaseAuth.instance.currentUser;
  }

  /// 동의 연결처럼 계정 관리에 쓰는 로그인 사용자.
  /// 데이터 업로드 게이트([_db], [isCloudAvailable])와 분리한다.
  /// Firebase가 초기화되어 있으면 정책상 [FirebaseBootstrap.isReady]가 닫혀 있어도 읽는다.
  User? get _authUser {
    final override = _userOverride;
    if (override != null) return override;
    if (!FirebaseBootstrap.isInitialized) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  bool get isCloudAvailable =>
      _cloudAvailableOverride?.call() ?? (_db != null && _user != null);

  /// 요약 변경 표시. 기기에도 남겨 앱이 5분 안에 꺼져도 다음 실행에서 올린다.
  void _setDirty(bool value) {
    if (_pushDirty == value) return;
    _pushDirty = value;
    unawaited(_prefs.setBool(summaryDirtyKey, value));
  }

  @visibleForTesting
  bool get hasPendingSummaryPush => _pushDirty;

  @visibleForTesting
  bool get hasPendingKoreanVocabularyPush => _koreanVocabDirty;

  void _setKoreanVocabDirty(bool value) {
    if (_koreanVocabDirty == value) return;
    _koreanVocabDirty = value;
    unawaited(_prefs.setBool(koreanVocabDirtyKey, value));
  }

  /// 국어 어휘 로컬 기록 변경을 공개 요약과 계정 전용 전체 백업에 함께 예약한다.
  void markKoreanVocabularyChanged() {
    _setKoreanVocabDirty(true);
    schedulePush();
  }

  void markNonfictionChanged() {
    _setDirty(true);
    schedulePush();
  }

  /// 서버에 실제로 닿는지(캐시가 아니라 서버 응답) 확인한다. 오프라인이면 false.
  /// 권한·문서 오류처럼 서버가 응답한 실패는 '닿음'으로 본다.
  Future<bool> isServerReachable({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return false;
    try {
      await db
          .collection('users')
          .doc(user.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(timeout);
      return true;
    } on TimeoutException {
      return false;
    } on FirebaseException catch (e) {
      return e.code != 'unavailable' && e.code != 'deadline-exceeded';
    } catch (_) {
      return false;
    }
  }

  String? get currentUid => _user?.uid;

  /// 지금 보이는 진도·별이 로그인한 계정 몫인지.
  bool get isAccountAdopted {
    final uid = _user?.uid;
    return uid != null && _ownership.ownerUid == uid;
  }

  /// 기기에 다른 계정의 진도가 남아 있으면 현재 로그인 uid, 아니면 null.
  /// null이 아니면 사용자가 선택하기 전까지 진도 병합·업로드를 하지 않는다.
  String? get ownerConflictUid {
    final uid = _user?.uid;
    return _ownership.hasConflict(uid) ? uid : null;
  }

  /// 이 기기에서 이미 이 계정의 진도를 쓰고 있을 때만 true.
  /// 로그아웃 진도를 계정에 붙이지 않는다. 전환은 [adoptAccountIfNeeded]가 한다.
  Future<bool> _progressAllowed(User user) async =>
      _ownership.ownerUid == user.uid;

  bool _pendingTeacherAttachNotice = false;

  bool get pendingTeacherAttachNotice => _pendingTeacherAttachNotice;

  void clearTeacherAttachNotice() => _pendingTeacherAttachNotice = false;

  GuestIapVault get _guestIap => GuestIapVault(_prefs);

  bool get shouldAskGuestStarTransfer => _guestIap.shouldAskTransfer();

  int get pendingGuestStarTransferAmount => _guestIap.pendingStars;

  /// 서버에 닿을 때만 현재 진도를 게스트/이전 계정에 보관하고 이 계정 진도·별을 불러온다.
  Future<void> adoptAccountIfNeeded(String uid) =>
      _ownership.adoptAccount(uid, isReachable: isServerReachable);

  void _rememberTeacherAttachNotice(User user) {
    final hadSub = TeacherEntitlement.isLocalSubActive(_prefs);
    final owner = AccountEntitlementGuard.ownerUid(_prefs);
    _pendingTeacherAttachNotice = hadSub && owner != user.uid;
  }

  /// 게스트 만능별 구매를 이 계정 서버 잔액에 더하고 게스트 보관분에서 뺀다.
  Future<int> transferGuestPurchasedStars() async {
    return transferGuestStars(
      vault: _guestIap,
      ownership: _ownership,
      grantToServer: (record) => PurchaseRecorder(_prefs).grantStarsForPurchase(
        productId: record.productId,
        purchaseToken: record.purchaseToken,
        orderId: record.orderId,
      ),
      applyToAccount: (serverBalance, stars) =>
          _gamification.applyServerBalances(red: serverBalance),
    );
  }

  Future<void> declineGuestStarTransfer() async {
    await _guestIap.markTransferAsked();
  }

  /// 캐시된 전용 아이디코드 (오프라인 표시용).
  String? get cachedInviteCode {
    final c = _prefs.getString(StorageKeys.userInviteCodeCache);
    if (c == null || c.isEmpty) return null;
    return c;
  }

  DateTime? get lastLocalSnapshotAt {
    final raw = _prefs.getString(StorageKeys.progressLocalSnapshotAt);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  ProgressSummary? loadLocalSnapshot() {
    final raw = _prefs.getString(StorageKeys.progressLocalSnapshot);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      return ProgressSummary.fromMap(Map<String, dynamic>.from(map));
    } catch (_) {
      return null;
    }
  }

  Set<String> _syncedTreePassFields() =>
      (_prefs.getString(treePassesSyncedKey) ?? '')
          .split(',')
          .where((e) => e.isNotEmpty)
          .toSet();

  Map<String, bool> _localTreePasses() => <String, bool>{
    for (final key in _treePassFields.keys) key: _prefs.getBool(key) ?? false,
  };

  Map<String, int> _localHangulPaid() => EntitlementSyncCodec.decodeHangulPaid(
    _prefs.getString(StorageKeys.hangulPaidLevelUnlock),
  );

  Set<String> _localDirectUnlocks() =>
      ContentProgression.directUnlockIds(_prefs);

  Set<String> _localElemLabTrees() =>
      EntitlementSyncCodec.normalizeElemLabTrees(
        _prefs.getStringList(StorageKeys.elemLabTreeOwnedIds),
      );

  EntitlementSetSyncState _syncedEntitlementSets() =>
      EntitlementSyncCodec.decodeSyncState(
        _prefs.getString(entitlementSetsSyncedKey),
      );

  Future<void> _saveSyncedEntitlementSets(EntitlementSetSyncState state) =>
      _prefs.setString(
        entitlementSetsSyncedKey,
        EntitlementSyncCodec.encodeSyncState(state),
      );

  /// 이 기기에는 있지만 아직 서버에 못 올린 트리 이용권 필드.
  Set<String> _pendingTreePassFields() {
    return EntitlementSyncCodec.pendingBoolFields(
      localOwnedByStorageKey: _localTreePasses(),
      syncedFields: _syncedTreePassFields(),
    );
  }

  Map<String, int> _pendingHangulPaid() {
    final synced = _syncedEntitlementSets();
    return EntitlementSyncCodec.pendingHangulPaid(
      local: _localHangulPaid(),
      synced: synced.hangulPaid,
    );
  }

  Set<String> _pendingDirectUnlocks() {
    final synced = _syncedEntitlementSets();
    return EntitlementSyncCodec.pendingDirectUnlocks(
      local: _localDirectUnlocks(),
      synced: synced.directUnlocks,
    );
  }

  Set<String> _pendingElemLabTrees() {
    final synced = _syncedEntitlementSets();
    return EntitlementSyncCodec.pendingElemLabTrees(
      local: _localElemLabTrees(),
      synced: synced.elemLabTrees,
    );
  }

  /// 테스트·화면에서 "아직 못 올린 이용권이 있는지" 볼 때 쓴다.
  bool get hasPendingTreePasses =>
      _pendingTreePassFields().isNotEmpty ||
      _pendingHangulPaid().isNotEmpty ||
      _pendingDirectUnlocks().isNotEmpty ||
      _pendingElemLabTrees().isNotEmpty;

  /// 기기에 있는 트리 이용권을 users/{uid}.treePasses 에 올린다(merge, 여러 번 불러도 안전).
  /// 오프라인이면 false 를 돌려주고, 올리지 못한 이용권은 다음 flushPushNow/로그인 때 다시 올린다.
  Future<bool> pushTreePasses() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return false;
    await _bindEntitlementOwner(user);
    final pending = _pendingTreePassFields();
    final localHangul = _localHangulPaid();
    final pendingHangul = _pendingHangulPaid();
    final localDirect = _localDirectUnlocks();
    final pendingDirect = _pendingDirectUnlocks();
    final localElem = _localElemLabTrees();
    final pendingElem = _pendingElemLabTrees();
    if (localDirect.length > EntitlementSyncCodec.maxDirectUnlocks) {
      debugPrint(
        'CloudSyncService.pushTreePasses: direct unlock cap '
        '${EntitlementSyncCodec.maxDirectUnlocks}/${localDirect.length}',
      );
    }
    if (pending.isEmpty &&
        pendingHangul.isEmpty &&
        pendingDirect.isEmpty &&
        pendingElem.isEmpty) {
      return true;
    }
    try {
      if (!await _progressAllowed(user)) return false;
      final userRef = db.collection('users').doc(user.uid);
      var uploadedHangul = <String, int>{};
      var uploadedElem = <String>{};
      await db
          .runTransaction<void>((transaction) async {
            final snapshot = await transaction.get(userRef);
            final serverData = snapshot.data() ?? <String, dynamic>{};
            final rawTree = serverData['treePasses'];
            final serverTree = rawTree is Map
                ? Map<String, dynamic>.from(rawTree)
                : <String, dynamic>{};
            uploadedHangul = EntitlementSyncCodec.mergeHangulPaid(
              EntitlementSyncCodec.normalizeHangulPaid(
                serverTree['hangulPaid'],
              ),
              localHangul,
            );
            uploadedElem = EntitlementSyncCodec.mergeElemLabTrees(
              EntitlementSyncCodec.normalizeElemLabTrees(
                serverTree['elemLabTrees'] is Iterable
                    ? serverTree['elemLabTrees'] as Iterable<Object?>
                    : null,
              ),
              localElem,
            );
            final now = DateTime.now().toIso8601String();
            final write = <String, dynamic>{};
            if (pending.isNotEmpty ||
                pendingHangul.isNotEmpty ||
                pendingElem.isNotEmpty) {
              write['treePasses'] = <String, dynamic>{
                for (final field in pending) field: true,
                if (pendingHangul.isNotEmpty) 'hangulPaid': uploadedHangul,
                if (pendingElem.isNotEmpty)
                  'elemLabTrees': (uploadedElem.toList()..sort()),
              };
              write['treePassesUpdatedAt'] = now;
            }
            if (pendingDirect.isNotEmpty) {
              write['directUnlocks'] = FieldValue.arrayUnion(
                pendingDirect.toList(growable: false),
              );
              write['directUnlocksUpdatedAt'] = now;
            }
            transaction.set(userRef, write, SetOptions(merge: true));
          })
          .timeout(const Duration(seconds: 8));

      if (pending.isNotEmpty) {
        await _prefs.setString(
          treePassesSyncedKey,
          {..._syncedTreePassFields(), ...pending}.join(','),
        );
      }
      final synced = _syncedEntitlementSets();
      await _saveSyncedEntitlementSets(
        EntitlementSetSyncState(
          hangulPaid: pendingHangul.isEmpty
              ? synced.hangulPaid
              : EntitlementSyncCodec.mergeHangulPaid(
                  synced.hangulPaid,
                  uploadedHangul,
                ),
          directUnlocks: <String>{...synced.directUnlocks, ...pendingDirect},
          elemLabTrees: pendingElem.isEmpty
              ? synced.elemLabTrees
              : <String>{...synced.elemLabTrees, ...uploadedElem},
        ),
      );
      return true;
    } catch (e) {
      debugPrint('CloudSyncService.pushTreePasses: $e');
      return false;
    }
  }

  /// 기기의 이용권 플래그가 현재 로그인한 계정 것이 되도록 맞춘다.
  /// 다른 계정의 이용권이 남아 있으면 그 계정 몫으로 보관하고 비운다(계정 전환·로그아웃 누락 대비).
  Future<void> _bindEntitlementOwner(User user) async {
    try {
      await AccountEntitlementGuard.bindTo(_prefs, user.uid);
    } catch (e) {
      debugPrint('CloudSyncService._bindEntitlementOwner: $e');
    }
  }

  /// 서버에 기록된 트리 이용권을 이 기기에 복원한다(계정을 따라가도록).
  Future<void> _restoreTreePasses(Map<String, dynamic> data) async {
    final localOwned = _localTreePasses();
    final localHangul = _localHangulPaid();
    final localDirect = _localDirectUnlocks();
    final localElem = _localElemLabTrees();
    final plan = EntitlementSyncCodec.restorePlan(
      localOwnedByStorageKey: localOwned,
      localHangulPaid: localHangul,
      localDirectUnlocks: localDirect,
      serverData: data,
      localElemLabTrees: localElem,
    );
    for (final entry in plan.ownedByStorageKey.entries) {
      if (entry.value && !(localOwned[entry.key] ?? false)) {
        await _prefs.setBool(entry.key, true);
      }
    }
    if (plan.hangulPaid.isNotEmpty) {
      await _prefs.setString(
        StorageKeys.hangulPaidLevelUnlock,
        jsonEncode(plan.hangulPaid),
      );
    }
    if (plan.directUnlocks.isNotEmpty) {
      await ContentProgression.addDirectUnlocks(_prefs, plan.directUnlocks);
    }

    if (plan.elemLabTrees.isNotEmpty) {
      await LessonMasteryStore(
        _prefs,
      ).addElemLabOwnedTreeIds(plan.elemLabTrees);
    }
    if (plan.restoredBoolFields.isNotEmpty) {
      await _prefs.setString(
        treePassesSyncedKey,
        {..._syncedTreePassFields(), ...plan.restoredBoolFields}.join(','),
      );
    }

    final rawTree = data['treePasses'];
    final tree = rawTree is Map
        ? Map<String, dynamic>.from(rawTree)
        : <String, dynamic>{};
    final serverHangul = EntitlementSyncCodec.normalizeHangulPaid(
      tree['hangulPaid'],
    );
    final rawDirect = data['directUnlocks'];
    final serverDirect = EntitlementSyncCodec.normalizeDirectUnlocks(
      rawDirect is Iterable ? rawDirect.cast<Object?>() : null,
    );
    final serverElem = EntitlementSyncCodec.normalizeElemLabTrees(
      tree['elemLabTrees'] is Iterable
          ? tree['elemLabTrees'] as Iterable<Object?>
          : null,
    );
    final synced = _syncedEntitlementSets();
    await _saveSyncedEntitlementSets(
      EntitlementSetSyncState(
        hangulPaid: EntitlementSyncCodec.mergeHangulPaid(
          synced.hangulPaid,
          serverHangul,
        ),
        directUnlocks: <String>{...synced.directUnlocks, ...serverDirect},
        elemLabTrees: <String>{...synced.elemLabTrees, ...serverElem},
      ),
    );
  }

  String get _devicePlatform {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.windows => 'windows',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  /// 대화형 로그인 직후에만 이 설치를 계정의 활성 기기로 선점한다.
  Future<bool> claimActiveDevice() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return false;
    final localId = await DeviceIdentity.getOrCreate(_prefs);
    await _prefs.setString(StorageKeys.deviceClaimPendingUid, user.uid);
    try {
      await db
          .collection('users')
          .doc(user.uid)
          .set({
            'activeDeviceId': localId,
            'activeDeviceAt': DateTime.now().toIso8601String(),
            'activeDevicePlatform': _devicePlatform,
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
      if (_prefs.getString(StorageKeys.deviceClaimPendingUid) == user.uid) {
        await _prefs.remove(StorageKeys.deviceClaimPendingUid);
      }
      return true;
    } catch (e) {
      debugPrint('CloudSyncService.claimActiveDevice: $e');
      return false;
    }
  }

  /// 로그아웃 직전: 서버의 활성 기기가 이 설치일 때만 선점을 비운다.
  /// 다른 기기가 이미 선점했으면(중복 로그인 안내로 로그아웃하는 경우 등) 건드리지 않는다.
  /// 네트워크 오류 등으로 실패해도 로그아웃은 계속되도록 예외를 삼킨다.
  /// 반드시 [FirebaseAuth] 로그아웃 전에 호출해야 한다(인증이 살아 있어야 본인 문서를 쓸 수 있다).
  Future<bool> releaseActiveDeviceIfOwned() async {
    try {
      final user = _user;
      final db = _db;
      if (user == null || db == null) return false;
      // 로그아웃하는 설치에 남은 선점 보류 기록은 정리한다.
      if (_prefs.getString(StorageKeys.deviceClaimPendingUid) == user.uid) {
        await _prefs.remove(StorageKeys.deviceClaimPendingUid);
      }
      final localId =
          _prefs.getString(StorageKeys.deviceInstallId)?.trim() ?? '';
      if (localId.isEmpty) return false;
      final ref = db.collection('users').doc(user.uid);
      return await db
          .runTransaction<bool>((tx) async {
            final snapshot = await tx.get(ref);
            if (!snapshot.exists) return false;
            final raw = snapshot.data()?['activeDeviceId'];
            final remote = raw is String ? raw.trim() : '';
            if (remote != localId) return false;
            tx.update(ref, {
              'activeDeviceId': FieldValue.delete(),
              'activeDeviceAt': FieldValue.delete(),
              'activeDevicePlatform': FieldValue.delete(),
            });
            return true;
          })
          .timeout(const Duration(seconds: 6));
    } catch (e) {
      debugPrint('CloudSyncService.releaseActiveDeviceIfOwned: $e');
      return false;
    }
  }

  /// 앱 시작·복귀 때 서버의 활성 기기를 비교한다. 읽기 실패·오프라인은 무시한다.
  Future<DeviceSessionDecision> checkActiveDevice() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return DeviceSessionDecision.ignore;
    final localId = await DeviceIdentity.getOrCreate(_prefs);
    try {
      final snapshot = await db
          .collection('users')
          .doc(user.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      final rawServerId = snapshot.data()?['activeDeviceId'];
      final decision = decideDeviceSession(
        serverId: rawServerId is String ? rawServerId : null,
        localId: localId,
        claimPendingForUid: _prefs.getString(StorageKeys.deviceClaimPendingUid),
        uid: user.uid,
        reachable: true,
      );
      if (decision == DeviceSessionDecision.claim ||
          decision == DeviceSessionDecision.retryClaim) {
        return await claimActiveDevice()
            ? DeviceSessionDecision.ok
            : DeviceSessionDecision.ignore;
      }
      return decision;
    } catch (e) {
      debugPrint('CloudSyncService.checkActiveDevice: $e');
      return DeviceSessionDecision.ignore;
    }
  }

  /// 로그인 직후: 프로필 보장 + 로컬↔클라우드 병합 후 푸시.
  /// [claimDevice]는 사용자가 직접 로그인한 경우에만 true로 넘긴다.
  Future<void> onSignedIn({bool claimDevice = false}) async {
    // 연결 준비는 데이터 업로드 가능 여부와 분리한다.
    // 미연결 제한 연령은 _db가 닫혀 isCloudAvailable이 false여도
    // 동의 연결(linkParentalConsentToAccount)은 먼저 시도한다.
    final signingIn = _authUser;
    final restrictedSelected =
        FamilyAccessPolicy.hasSelection && FamilyAccessPolicy.isRestrictedAge;
    if (signingIn != null) {
      var consentLinked = true;
      try {
        consentLinked = await ParentalConsentAccountBinder(
          _prefs,
          verifier: _consentVerifierOverride,
        ).onSignedIn(signingIn.uid, inviteCode: cachedInviteCode);
      } catch (e) {
        consentLinked = false;
        debugPrint('CloudSyncService.onSignedIn consent link failed: $e');
      }
      if (restrictedSelected &&
          (!consentLinked ||
              !FamilyAccessPolicy.onlineDataAllowedFor(signingIn.uid))) {
        debugPrint(
          'CloudSyncService.onSignedIn: consent not linked - keep local only',
        );
        return;
      }
      if (_authUser?.uid != signingIn.uid) {
        debugPrint(
          'CloudSyncService.onSignedIn: account changed during consent link',
        );
        return;
      }
    }
    if (!isCloudAvailable) {
      debugPrint('CloudSyncService.onSignedIn: cloud unavailable');
      return;
    }
    try {
      debugPrint(
        'CloudSyncService.onSignedIn: uid=${_user?.uid} email=${_user?.email}',
      );
      if (signingIn != null) {
        _rememberTeacherAttachNotice(signingIn);
        await _bindEntitlementOwner(signingIn);
        try {
          await adoptAccountIfNeeded(signingIn.uid);
        } on ProgressOfflineException {
          debugPrint(
            'CloudSyncService.onSignedIn: offline — keep current progress',
          );
        }
      }
      // 프로필 호출이 오프라인 등으로 먼저 실패해도 "이 기기가 선점 중"이라는 기록은
      // 남겨 둔다. 그래야 다음 확인에서 불일치로 보고 스스로 로그아웃하지 않는다.
      final claimingUser = _user;
      if (claimDevice && claimingUser != null) {
        await _prefs.setString(
          StorageKeys.deviceClaimPendingUid,
          claimingUser.uid,
        );
      }
      final code = await ensureUserProfile();
      final accountUser = _user;
      if (accountUser != null) await _writePrivateAccount(accountUser);
      debugPrint('CloudSyncService.onSignedIn: inviteCode=$code');
      // 프로필 처리 뒤에 실제로 선점한다. 실패하면 pending이 남아 다음 확인 때 재시도한다.
      if (claimDevice) await claimActiveDevice();
      final signedUser = _user;
      final progressOk =
          signedUser != null && await _progressAllowed(signedUser);
      if (!progressOk) {
        debugPrint(
          'CloudSyncService.onSignedIn: skip star/progress sync until adopted',
        );
        return;
      }
      await _flushPendingStarSpends();
      await pullAndMergeStars();
      // 로그인 시에는 서버 진도를 가져와 병합만 한다(소유 확인 후). 전용 백업 업로드는 하지 않는다.
      await pullAndMergeProgress();
      await pushAll();
      await saveProgressToSettings();
      await pushTreePasses();
      await PurchaseRecorder(_prefs).flush();
    } catch (e, st) {
      debugPrint('CloudSyncService.onSignedIn: $e\n$st');
    }
  }

  Map<String, dynamic> _profileNameFields(
    User user, {
    bool deleteNicknameIfEmpty = true,
    bool forCreate = false,
  }) {
    final custom = _prefs.getString(StorageKeys.customDisplayName)?.trim();
    // 친구가 읽을 수 있는 users/{uid}에는 공개 이름만 둔다.
    // 닉네임이 없으면 '학습자'. 구글 이름·이메일로 대신하지 않는다.
    final social = resolveDisplayName(_prefs, user: user);
    final map = <String, dynamic>{
      'displayName': social,
      // 예전 버전이 올려 둔 이메일·구글 이름·사진 주소는 내 문서에서 지운다.
      if (!forCreate) 'email': FieldValue.delete(),
      if (!forCreate) 'googleDisplayName': FieldValue.delete(),
      if (!forCreate) 'photoUrl': FieldValue.delete(),
    };
    if (custom != null && custom.isNotEmpty) {
      map['nickname'] = custom;
    } else if (deleteNicknameIfEmpty) {
      map['nickname'] = FieldValue.delete();
    }
    return map;
  }

  /// 서버에 아직 없는 프로필 모양만 채운다(서버에 값이 있으면 덮어쓰지 않는다).
  /// 온보딩을 마친 기기에서만 올린다.
  Map<String, String> _lookFieldsToBackfill(Map<String, dynamic> serverData) {
    if (!(_prefs.getBool(StorageKeys.profileSetupComplete) ?? false)) {
      return <String, String>{};
    }
    return ProfileRepository(_prefs).serverLookFields()
      ..removeWhere((key, _) => '${serverData[key] ?? ''}'.trim().isNotEmpty);
  }

  /// 프로필 모양(캐릭터·배경·액자)을 users/{uid}에 올린다. 사용자가 고르거나 바꿀 때 부른다.
  /// 비어 있거나 모르는 값은 올리지 않아 서버 값을 지우지 않는다. 오프라인이면 조용히 넘어간다.
  Future<void> saveProfileLook() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return;
    final fields = ProfileRepository(_prefs).serverLookFields();
    if (fields.isEmpty) return;
    try {
      await db
          .collection('users')
          .doc(user.uid)
          .set(fields, SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('CloudSyncService.saveProfileLook: $e');
    }
  }

  /// 커스텀 표시 이름 저장 (prefs + 클라우드). [name] 빈 문자열이면 클리어.
  /// FirebaseAuth.updateDisplayName 은 호출하지 않음.
  Future<String?> saveCustomDisplayName(String name) async {
    final err = validateCustomDisplayName(name);
    if (err != null) return err;
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      await _prefs.remove(StorageKeys.customDisplayName);
    } else {
      await _prefs.setString(StorageKeys.customDisplayName, trimmed);
    }
    final user = _user;
    final db = _db;
    if (user != null && db != null) {
      await db
          .collection('users')
          .doc(user.uid)
          .set(_profileNameFields(user), SetOptions(merge: true));
    }
    return null;
  }

  /// 프로필 보장 후 초대(아이디) 코드 반환.
  Future<String?> ensureUserProfile() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return null;

    final ref = db.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) {
      final data = snap.data() ?? {};
      var code = (data['inviteCode'] as String?) ?? '';
      if (code.isEmpty) {
        // inviteIndex 에 이미 있는 코드와 겹치지 않는 코드를 고른다(최대 5회).
        code =
            await _pickUnusedInviteCode(user.uid) ??
            _generateInviteCode(user.uid);
        await ref.set({'inviteCode': code}, SetOptions(merge: true));
      }
      try {
        // 인덱스가 다른 계정 것이면(드물게 코드가 겹친 경우) 규칙상 코드를 바꿀 수
        // 없으므로 기록만 남기고, 비어 있으면 등록, 내 것이면 그대로 둔다.
        await _ensureInviteIndex(code, user.uid);
        await _removeOwnEmailIndex(user.email, user.uid);
      } catch (e, st) {
        debugPrint('CloudSyncService.ensureUserProfile index: $e\n$st');
        // 프로필·코드는 유지. 인덱스만 실패해도 코드는 반환.
      }
      await _prefs.setString(StorageKeys.userInviteCodeCache, code);
      // 로컬 닉네임이 비어 있으면(업데이트·재설치로 유실) 서버 닉네임을 복원한다.
      // 그대로 두면 아래 set 이 서버 nickname 을 지워 버린다.
      final localNick =
          _prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
      final serverNick = '${data['nickname'] ?? ''}'.trim();
      if (localNick.isEmpty && serverNick.isNotEmpty) {
        await _prefs.setString(StorageKeys.customDisplayName, serverNick);
      }
      // 표시 정보 최신화 (커스텀 nickname 있으면 displayName 유지)
      await ref.set({
        ..._profileNameFields(user),
        ..._lookFieldsToBackfill(data),
      }, SetOptions(merge: true));
      return code;
    }

    final code =
        await _pickUnusedInviteCode(user.uid) ?? _generateInviteCode(user.uid);
    await ref.set({
      ..._profileNameFields(
        user,
        deleteNicknameIfEmpty: false,
        forCreate: true,
      ),
      ..._lookFieldsToBackfill(const <String, dynamic>{}),
      'inviteCode': code,
      'createdAt': DateTime.now().toIso8601String(),
      'progress': _cloudProgressMap(buildLocalProgress()),
    });
    await _prefs.setString(StorageKeys.userInviteCodeCache, code);
    try {
      await _writeInviteIndex(code, user.uid);
      await _removeOwnEmailIndex(user.email, user.uid);
    } catch (e, st) {
      debugPrint('CloudSyncService.ensureUserProfile index: $e\n$st');
    }
    return code;
  }

  Future<void> _writeInviteIndex(String code, String uid) async {
    final db = _db;
    if (db == null || code.isEmpty) return;
    await db.collection('inviteIndex').doc(code.toUpperCase()).set({
      'uid': uid,
    });
  }

  static const int _inviteCodeMaxAttempts = 5;

  /// inviteIndex 에 아직 없는(또는 이미 내 것인) 아이디코드를 고른다.
  /// 최대 [_inviteCodeMaxAttempts]회 새로 뽑아 보고, 모두 겹치거나 조회에 실패하면
  /// null 을 돌려 호출한 쪽이 기존 방식으로 코드를 만들게 한다.
  Future<String?> _pickUnusedInviteCode(String uid) async {
    final db = _db;
    if (db == null) return null;
    for (var attempt = 0; attempt < _inviteCodeMaxAttempts; attempt++) {
      final candidate = _generateInviteCode(uid);
      try {
        final idx = await db
            .collection('inviteIndex')
            .doc(candidate.toUpperCase())
            .get();
        if (!idx.exists || idx.data()?['uid'] == uid) return candidate;
        debugPrint(
          'CloudSyncService invite code collision: $candidate (attempt ${attempt + 1})',
        );
      } catch (e) {
        debugPrint('CloudSyncService invite index check: $e');
        return null;
      }
    }
    return null;
  }

  /// 기존 코드의 inviteIndex 를 확인한다. 없으면 등록하고, 다른 계정 것이면
  /// 덮어쓰지 않고 기록만 남긴다(규칙상 이미 정해진 inviteCode 는 바꿀 수 없음).
  Future<void> _ensureInviteIndex(String code, String uid) async {
    final db = _db;
    if (db == null || code.isEmpty) return;
    final idx = await db
        .collection('inviteIndex')
        .doc(code.toUpperCase())
        .get();
    if (idx.exists) {
      final owner = idx.data()?['uid'];
      if (owner != uid) {
        debugPrint(
          'CloudSyncService invite index $code belongs to another account',
        );
      }
      return;
    }
    await _writeInviteIndex(code, uid);
  }

  static String? normalizeEmail(String? raw) {
    final e = raw?.trim().toLowerCase() ?? '';
    if (e.isEmpty || !e.contains('@')) return null;
    return e;
  }

  /// 이메일로 남을 찾는 기능은 쓰지 않는다. 예전 버전이 만든 내 emailIndex 항목이
  /// 있으면 지운다(로그인한 누구나 읽을 수 있어 이메일이 드러나기 때문).
  Future<void> _removeOwnEmailIndex(String? email, String uid) async {
    final db = _db;
    final key = normalizeEmail(email);
    if (db == null || key == null) return;
    try {
      final ref = db.collection('emailIndex').doc(key);
      final idx = await ref.get();
      if (idx.exists && idx.data()?['uid'] == uid) {
        await ref.delete();
      }
    } catch (e) {
      debugPrint('CloudSyncService emailIndex cleanup: $e');
    }
  }

  /// 이메일·구글 이름·사진 주소는 본인만 읽는 users/{uid}/private/account 에 둔다.
  /// 규칙이 아직 배포되지 않아 거부되면 조용히 넘어간다(로그인·동기화는 계속).
  Future<void> _writePrivateAccount(User user) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection('users')
          .doc(user.uid)
          .collection('private')
          .doc('account')
          .set({
            'email': user.email ?? '',
            'googleDisplayName': (user.displayName ?? '').trim(),
            'photoUrl': user.photoURL ?? '',
            'updatedAt': DateTime.now().toIso8601String(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('CloudSyncService private account: $e');
    }
  }

  ProgressSummary buildLocalProgress() {
    final mathAll = _scores.getAllBestRecords();
    final wordAll = _wordScores.getAllBestRecords();
    final grammarAll = _grammarScores.getAllBestRecords();
    final koreanVocab = KoreanVocabularyCloudProgress.summary(_prefs);
    final now = DateTime.now();

    List<RecentLevelEntry> topRecent(
      Map<String, ({int score, String? grade})> entries,
    ) {
      final list = entries.entries.toList()
        ..sort((a, b) => b.value.score.compareTo(a.value.score));
      return list
          .take(50)
          .map(
            (e) => RecentLevelEntry(
              levelId: e.key,
              grade: e.value.grade,
              score: e.value.score,
            ),
          )
          .toList();
    }

    final mathMap = {
      for (final e in mathAll.entries)
        e.key: (score: e.value.score, grade: e.value.grade?.name),
    };
    final wordMap = {
      for (final e in wordAll.entries)
        e.key: (score: e.value.score, grade: e.value.grade?.name),
    };
    final grammarMap = {
      for (final e in grammarAll.entries)
        e.key: (score: e.value.score, grade: null as String?),
    };

    final mathRecent = topRecent(mathMap);
    final wordRecent = topRecent(wordMap);
    final grammarRecent = topRecent(grammarMap);

    final math = SubjectProgress(
      levelsCompleted: mathAll.length,
      bestAvgScore: mathMap.isEmpty
          ? 0
          : (mathMap.values.fold<int>(0, (n, e) => n + e.score) /
                    mathMap.length)
                .round(),
      recentLevels: mathRecent,
    );
    final word = SubjectProgress(
      levelsCompleted: wordAll.length,
      bestAvgScore: wordMap.isEmpty
          ? 0
          : (wordMap.values.fold<int>(0, (n, e) => n + e.score) /
                    wordMap.length)
                .round(),
      recentLevels: wordRecent,
    );
    final grammar = SubjectProgress(
      levelsCompleted: grammarAll.length,
      bestAvgScore: grammarMap.isEmpty
          ? 0
          : (grammarMap.values.fold<int>(0, (n, e) => n + e.score) /
                    grammarMap.length)
                .round(),
      recentLevels: grammarRecent,
    );

    final extra = SchoolRecordRepository(_prefs);
    final scienceAll = ScienceScoreRepository(_prefs).getAllBestRecords();
    final science = SubjectProgress(
      levelsCompleted: scienceAll.length,
      bestAvgScore: scienceAll.isEmpty
          ? 0
          : (scienceAll.values.fold<int>(0, (n, e) => n + e.percent) /
                    scienceAll.length)
                .round(),
      recentLevels:
          (scienceAll.entries.toList()
                ..sort((a, b) => b.value.percent.compareTo(a.value.percent)))
              .take(50)
              .map(
                (e) => RecentLevelEntry(levelId: e.key, score: e.value.percent),
              )
              .toList(),
    );
    final entranceState = EntranceExamRepository(_prefs).load();
    final grade = LearnerGradeRepository(_prefs).load();
    return ProgressSummary(
      totalXp: _gamification.totalXP,
      streak: _gamification.currentStreak,
      mathLevelsCompleted: mathAll.length,
      redStars: _gamification.redStars,
      blueStars: _gamification.blueStars,
      yellowStars: _gamification.yellowStars,
      recentLevels: mathRecent,
      math: math,
      word: word,
      grammar: grammar,
      science: science,
      korean: extra.summary('korean'),
      koreanVocab: koreanVocab,
      history: extra.summary('history'),
      social: extra.summary('social'),
      entranceExam: buildEntranceExamTeacherSummary(
        state: entranceState,
        grade: grade,
      ),
      memoryOrbCount: HorongDailyMissionRepository(_prefs).load().orbCount,
      updatedAt: now,
    );
  }

  /// 설정에 진도 스냅샷 저장 (로컬).
  Future<ProgressSummary> saveProgressToSettings() async {
    final progress = buildLocalProgress();
    await _prefs.setString(
      StorageKeys.progressLocalSnapshot,
      jsonEncode(progress.toMap()),
    );
    await _prefs.setString(
      StorageKeys.progressLocalSnapshotAt,
      DateTime.now().toIso8601String(),
    );
    debugPrint(
      'CloudSyncService.saveProgressToSettings: math=${progress.math.levelsCompleted} '
      'word=${progress.word.levelsCompleted} grammar=${progress.grammar.levelsCompleted}',
    );
    return progress;
  }

  /// 기기 변경 대비: 클라우드와 로컬 중 큰 값 유지 후 양쪽 반영.
  Future<void> pullAndMergeStars() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return;

    // 기기에서 쓴·얻은 별을 먼저 서버에 보낸다. 남은 게 있으면 서버 값으로 덮지 않는다.
    await _flushPendingStarSpends();
    final starsPending = _gamification.pendingStarSyncEvents().isNotEmpty;

    final snap = await db.collection('users').doc(user.uid).get();
    final data = snap.data();
    if (data == null) return;

    // 트리 이용권(종합사회·세계사)은 계정에 붙어 있다. 소유 확인 후 이 기기에 복원한다.
    // 복원 전에 다른 계정의 이용권이 기기에 남아 있지 않도록 먼저 격리한다.
    await _bindEntitlementOwner(user);
    if (await _progressAllowed(user)) await _restoreTreePasses(data);

    final progress = ProgressSummary.fromMap(
      data['progress'] is Map
          ? Map<String, dynamic>.from(data['progress'] as Map)
          : null,
    );

    // 별 잔액은 서버가 권위자다. 서버에 값이 없는 레거시 계정만 로컬을 유지한다.
    final cloudProgress = data['progress'];
    final red = cloudProgress is Map && cloudProgress['redStars'] is num
        ? progress.redStars
        : _gamification.redStars;
    final blue = cloudProgress is Map && cloudProgress['blueStars'] is num
        ? progress.blueStars
        : _gamification.blueStars;
    final yellow = cloudProgress is Map && cloudProgress['yellowStars'] is num
        ? progress.yellowStars
        : _gamification.yellowStars;

    // 조회하는 사이에 새로 쓴 별이 있을 수 있으니 적용 직전에 대기열을 다시 확인한다.
    final applied =
        !starsPending &&
        await _gamification.applyServerBalances(
          red: red,
          blue: blue,
          yellow: yellow,
        );
    if (!applied) {
      debugPrint(
        'CloudSyncService.pullAndMergeStars: pending star events — keep local',
      );
    }

    if (progress.totalXp > _gamification.totalXP) {
      await _prefs.setInt(StorageKeys.totalXP, progress.totalXp);
    }
    if (progress.streak > _gamification.currentStreak) {
      await _prefs.setInt(StorageKeys.currentStreak, progress.streak);
    }

    final code = data['inviteCode']?.toString();
    if (code != null && code.isNotEmpty) {
      await _prefs.setString(StorageKeys.userInviteCodeCache, code);
    }

    final billingRaw = data['billing'];
    if (billingRaw is Map) {
      final billing = Map<String, dynamic>.from(billingRaw);
      if (billing['teacherSubActive'] == true) {
        final product = billing['teacherSubProductId']?.toString();
        await TeacherEntitlement.setStoreEntitlement(
          _prefs,
          active: true,
          productId: product != null && product.isNotEmpty
              ? product
              : IapConfig.teacherMonthlyProductId,
        );
      }
    }
  }

  /// 로그인·재설치 시 전용 전체 기록과 기존 공개 요약을 로컬에 병합한다.
  ///
  /// 예전 버전은 users/{uid}.progress 에 최근 50개만 저장했으므로, 전용
  /// 백업이 없는 계정은 그 범위라도 복원한다. 새 버전부터는 privateProgress
  /// 문서에 레벨별 최고 기록 전체를 저장한다.
  Future<void> pullAndMergeProgress() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return;

    try {
      final profile = await db.collection('users').doc(user.uid).get();
      final profileData = profile.data() ?? <String, dynamic>{};
      final privateCollection = db
          .collection('users')
          .doc(user.uid)
          .collection('privateProgress');
      final privateBySubject = <String, Map<String, dynamic>>{};
      try {
        final privateSnapshot = await privateCollection.get();
        privateBySubject.addEntries(
          privateSnapshot.docs.map(
            (doc) => MapEntry(doc.id, Map<String, dynamic>.from(doc.data())),
          ),
        );
      } catch (e, st) {
        // 규칙 배포 전·일시적 권한 오류가 있어도 레거시 공개 요약 복원은 계속한다.
        debugPrint('CloudSyncService.pullAndMergeProgress private: $e\n$st');
      }

      final math = privateBySubject['math'];
      final word = privateBySubject['word'];
      final grammar = privateBySubject['grammar'];
      final science = privateBySubject['science'];
      final school = privateBySubject['school'];
      final koreanVocab = privateBySubject['koreanVocab'];
      final nonfiction = privateBySubject['nonfiction'];
      final schoolRepo = SchoolRecordRepository(_prefs);
      if (math?['records'] is Map) {
        await _scores.mergeStoredRecords(
          Map<String, dynamic>.from(math!['records'] as Map),
        );
      }
      if (word?['records'] is Map) {
        await _wordScores.mergeStoredRecords(
          Map<String, dynamic>.from(word!['records'] as Map),
        );
      }
      if (grammar?['records'] is Map) {
        await _grammarScores.mergeStoredRecords(
          Map<String, dynamic>.from(grammar!['records'] as Map),
        );
      }
      if (grammar?['theoryCompletedIds'] is List) {
        await _grammarScores.mergeTheoryCompletedIds(
          (grammar!['theoryCompletedIds'] as List).map((e) => e.toString()),
        );
      }
      if (science?['records'] is Map) {
        await _scienceScores.mergeStoredRecords(
          Map<String, dynamic>.from(science!['records'] as Map),
        );
      }
      if (school?['records'] is Map &&
          _user?.uid == user.uid &&
          !_ownership.hasConflict(user.uid)) {
        final records = Map<String, dynamic>.from(school!['records'] as Map);
        await RevisedClassroomProgress.restore(
          _prefs,
          records.remove(RevisedClassroomProgress.section),
        );
        await schoolRepo.mergeStoredRecords(records);
      }
      if (koreanVocab != null) {
        await KoreanVocabularyCloudProgress.mergeRemote(_prefs, koreanVocab);
      }
      if (nonfiction != null) {
        await NonfictionCloudProgress.mergeRemote(_prefs, nonfiction);
      }

      // privateProgress가 아직 없는 기존 계정은 공개 요약에서 복원 가능한
      // 최근 기록을 먼저 살린다. 이후 pushAll이 전체 백업으로 승격한다.
      // 과목별로 백업 유무를 따로 판단해 부분적으로 저장된 계정도 복원한다.
      if (profileData['progress'] is Map) {
        final legacy = ProgressSummary.fromMap(
          Map<String, dynamic>.from(profileData['progress'] as Map),
        );
        if (privateBySubject['math'] == null) {
          await _mergeRecentFallback(_scores, legacy.math.recentLevels);
        }
        if (privateBySubject['word'] == null) {
          await _mergeRecentFallback(_wordScores, legacy.word.recentLevels);
        }
        if (privateBySubject['grammar'] == null) {
          await _mergeRecentFallback(
            _grammarScores,
            legacy.grammar.recentLevels,
          );
        }
        final scienceRecords = <String, dynamic>{
          for (final e in legacy.science.recentLevels)
            if (e.score != null)
              e.levelId: {'correct': e.score, 'total': 100, 'percent': e.score},
        };
        if (privateBySubject['science'] == null) {
          await _scienceScores.mergeStoredRecords(scienceRecords);
        }
        if (privateBySubject['school'] == null) {
          await schoolRepo.mergeStoredRecords({
            'korean': _legacySchoolRecords(legacy.korean.recentLevels),
            'history': _legacySchoolRecords(legacy.history.recentLevels),
            'social': _legacySchoolRecords(legacy.social.recentLevels),
          });
        }
        if (privateBySubject['koreanVocab'] == null) {
          await KoreanVocabularyCloudProgress.mergePublicFallback(
            _prefs,
            legacy.koreanVocab.recentLevels,
          );
        }
      }

      // 서버 요약이 이미 새 패치의 빈 로컬 상태로 덮였더라도, 같은 기기에
      // 남아 있는 이전 로컬 스냅샷이 있으면 마지막으로 복구 후보로 사용한다.
      final localSnapshot = loadLocalSnapshot();
      if (localSnapshot != null) {
        await _mergeRecentFallback(_scores, localSnapshot.math.recentLevels);
        await _mergeRecentFallback(
          _wordScores,
          localSnapshot.word.recentLevels,
        );
        await _mergeRecentFallback(
          _grammarScores,
          localSnapshot.grammar.recentLevels,
        );
        await _scienceScores.mergeStoredRecords({
          for (final e in localSnapshot.science.recentLevels)
            if (e.score != null)
              e.levelId: {'correct': e.score, 'total': 100, 'percent': e.score},
        });
        await schoolRepo.mergeStoredRecords({
          'korean': _legacySchoolRecords(localSnapshot.korean.recentLevels),
          'history': _legacySchoolRecords(localSnapshot.history.recentLevels),
          'social': _legacySchoolRecords(localSnapshot.social.recentLevels),
        });
        await KoreanVocabularyCloudProgress.mergePublicFallback(
          _prefs,
          localSnapshot.koreanVocab.recentLevels,
        );
      }

      // 전용 문서가 없던 기존 사용자 또는 기기에만 추가 기록이 있던 사용자는
      // 로그인 뒤 5분 묶음 전송으로 전체 기록을 서버 문서에 승격한다.
      if (KoreanVocabularyCloudProgress.hasLocalData(_prefs) &&
          (koreanVocab == null ||
              !KoreanVocabularyCloudProgress.remoteMatchesLocal(
                _prefs,
                koreanVocab,
              ))) {
        markKoreanVocabularyChanged();
      }
      if (NonfictionCloudProgress.hasLocalData(_prefs) &&
          (nonfiction == null ||
              !NonfictionCloudProgress.remoteMatchesLocal(
                _prefs,
                nonfiction,
              ))) {
        markNonfictionChanged();
      }
    } catch (e, st) {
      // 복구 실패가 로그인·오프라인 학습을 막지 않도록 기존 로컬 기록을 유지한다.
      debugPrint('CloudSyncService.pullAndMergeProgress: $e\n$st');
    }
  }

  Future<void> _mergeRecentFallback(
    Object repository,
    List<RecentLevelEntry> entries,
  ) async {
    final records = <String, dynamic>{
      for (final e in entries)
        if (e.score != null)
          e.levelId: {
            'score': e.score,
            if (e.grade != null) 'grade': e.grade,
            if (e.at != null) 'playedAt': e.at!.toIso8601String(),
          },
    };
    if (records.isEmpty) return;
    if (repository is TrainingScoreRepository) {
      await repository.mergeStoredRecords(records);
    } else if (repository is WordScoreRepository) {
      await repository.mergeStoredRecords(records);
    } else if (repository is GrammarScoreRepository) {
      await repository.mergeStoredRecords(records);
    }
  }

  Map<String, dynamic> _legacySchoolRecords(List<RecentLevelEntry> entries) => {
    for (final e in entries)
      if (e.score != null)
        e.levelId: {
          'score': e.score,
          if (e.at != null) 'at': e.at!.toIso8601String(),
        },
  };

  /// 진도 요약에 어느 과목의 완료 레벨·최고 기록도 없으면 true.
  @visibleForTesting
  static bool isProgressSummaryEmpty(ProgressSummary s) {
    final subjects = [
      s.math,
      s.word,
      s.grammar,
      s.science,
      s.korean,
      s.koreanVocab,
      s.history,
      s.social,
    ];
    final entranceEmpty =
        s.entranceExam == null || !s.entranceExam!.hasAnyCompleted;
    return s.mathLevelsCompleted == 0 &&
        s.recentLevels.isEmpty &&
        subjects.every(
          (p) => p.levelsCompleted == 0 && p.recentLevels.isEmpty,
        ) &&
        entranceEmpty;
  }

  /// 로컬 진도(점수·레벨·이론 완료)가 비었는데 서버 요약에는 진도가 있으면 true.
  /// 이때는 올리지 않고 먼저 서버에서 가져와 합쳐야 한다.
  @visibleForTesting
  static bool shouldSkipPushForEmptyLocal({
    required ProgressSummary local,
    required bool localHasTheory,
    required Object? serverProgress,
  }) {
    if (localHasTheory || !isProgressSummaryEmpty(local)) return false;
    if (serverProgress is! Map) return false;
    final server = ProgressSummary.fromMap(
      Map<String, dynamic>.from(serverProgress),
    );
    return !isProgressSummaryEmpty(server);
  }

  Future<void> pushAll() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return;

    // 다른 계정의 로컬 진도가 남아 있으면 선택 전까지 올리지 않는다.
    if (!await _progressAllowed(user)) return;

    var progress = buildLocalProgress();
    final existing = await db.collection('users').doc(user.uid).get();
    final existingProgress = existing.data()?['progress'];
    // 빈 로컬 상태가 서버의 진도 요약을 덮어쓰지 않도록 막는다.
    // 서버에 진도가 있고 로컬이 비었으면 먼저 서버에서 가져와 합친 뒤에만 올린다.
    if (shouldSkipPushForEmptyLocal(
      local: progress,
      localHasTheory: _grammarScores.theoryCompletedIds().isNotEmpty,
      serverProgress: existingProgress,
    )) {
      debugPrint(
        'CloudSyncService.pushAll: local empty, server has progress -> pull first',
      );
      await pullAndMergeProgress();
      progress = buildLocalProgress();
      if (shouldSkipPushForEmptyLocal(
        local: progress,
        localHasTheory: _grammarScores.theoryCompletedIds().isNotEmpty,
        serverProgress: existingProgress,
      )) {
        return;
      }
    }
    final cloudProgress = _cloudProgressMap(progress);
    if (existingProgress is Map) {
      for (final key in const ['redStars', 'blueStars', 'yellowStars']) {
        if (existingProgress[key] is num) {
          cloudProgress[key] = existingProgress[key];
        }
      }
    }
    await db.collection('users').doc(user.uid).set({
      // 기기 닉네임이 비었다고 서버 닉네임을 지우지 않는다.
      ..._profileNameFields(user, deleteNicknameIfEmpty: false),
      'progress': cloudProgress,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  /// 설정의 '서버에 진도 저장' 버튼에서만 호출한다(자동 push 경로에서는 부르지 않는다).
  /// 오프라인·권한·용량 초과 같은 실패는 예외로 알린다. 반환: 과목 → 저장 바이트 수.
  Future<Map<String, int>> savePrivateProgressToServer() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) {
      throw ProgressSaveException('구글 로그인 후 서버에 저장할 수 있어요.');
    }
    if (!await _progressAllowed(user)) throw ProgressOwnerConflictException();
    return _pushPrivateProgress(db, user.uid);
  }

  /// 계정 불일치 선택 결과 적용.
  /// [useServer]=true: 이전 소유자 진도를 백업하고 이 계정의 서버 진도를 불러온다.
  /// false: 이 기기 진도를 이 계정 것으로 쓴다(이전 소유자 진도는 백업).
  Future<void> resolveOwnerConflict({required bool useServer}) async {
    final user = _user;
    if (user == null) return;
    if (useServer) {
      // 서버에 닿을 때만 바꾼다. 오프라인이면 전역 진도를 지우기 전에 예외로 알린다.
      await _ownership.useServerIfReachable(user.uid, isServerReachable);
      try {
        await pullAndMergeProgress().timeout(const Duration(seconds: 15));
      } on TimeoutException {
        debugPrint('CloudSyncService.resolveOwnerConflict: pull timeout');
      }
    } else {
      await _ownership.keepForNewAccount(user.uid);
    }
    try {
      await pushAll().timeout(const Duration(seconds: 15));
      await saveProgressToSettings();
    } catch (e, st) {
      debugPrint('CloudSyncService.resolveOwnerConflict: $e\n$st');
    }
  }

  Future<Map<String, int>> _pushPrivateProgress(
    FirebaseFirestore db,
    String uid,
  ) async {
    final base = db.collection('users').doc(uid).collection('privateProgress');
    // 서버에 닿는지 먼저 확인한다. 오프라인이면 쓰기를 대기열에 넣지 않고 바로 알린다.
    try {
      await db
          .collection('users')
          .doc(uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      throw ProgressOfflineException(e);
    }
    // 다른 기기에서 먼저 기록한 레벨을 빈 맵으로 덮지 않도록 서버 백업을 병합한다.
    // 읽기에 실패하면 빈 기록을 쓰지 않는다.
    try {
      final existing = await base.get(const GetOptions(source: Source.server));
      if (_user?.uid != uid || _ownership.hasConflict(uid)) {
        throw ProgressOwnerConflictException();
      }
      for (final doc in existing.docs) {
        final data = doc.data();
        if (doc.id == 'koreanVocab') {
          await KoreanVocabularyCloudProgress.mergeRemote(_prefs, data);
        }
        if (doc.id == 'nonfiction') {
          await NonfictionCloudProgress.mergeRemote(_prefs, data);
        }
        final records = data['records'];
        if (records is Map) {
          final stored = Map<String, dynamic>.from(records);
          switch (doc.id) {
            case 'math':
              await _scores.mergeStoredRecords(stored);
              break;
            case 'word':
              await _wordScores.mergeStoredRecords(stored);
              break;
            case 'grammar':
              await _grammarScores.mergeStoredRecords(stored);
              break;
            case 'science':
              await _scienceScores.mergeStoredRecords(stored);
              break;
            case 'school':
              await RevisedClassroomProgress.restore(
                _prefs,
                stored.remove(RevisedClassroomProgress.section),
              );
              await SchoolRecordRepository(_prefs).mergeStoredRecords(stored);
              break;
          }
        }
        if (doc.id == 'grammar' && data['theoryCompletedIds'] is List) {
          await _grammarScores.mergeTheoryCompletedIds(
            (data['theoryCompletedIds'] as List).map((e) => e.toString()),
          );
        }
      }
    } catch (e, st) {
      debugPrint('CloudSyncService.pushPrivateProgress merge: $e\n$st');
      if (e is ProgressSaveException) rethrow;
      throw ProgressOfflineException(e);
    }
    final classroom = RevisedClassroomProgress.export(_prefs);
    final school = SchoolRecordRepository(_prefs).exportAll()
      ..remove(RevisedClassroomProgress.section);
    if (classroom.isNotEmpty)
      school[RevisedClassroomProgress.section] = classroom;
    final docs = <String, Map<String, dynamic>>{
      'math': {
        'records': {
          for (final e in _scores.getAllBestRecords().entries)
            e.key: e.value.toJson(),
        },
      },
      'word': {
        'records': {
          for (final e in _wordScores.getAllBestRecords().entries)
            e.key: e.value.toJson(),
        },
      },
      'grammar': {
        'records': {
          for (final e in _grammarScores.getAllBestRecords().entries)
            e.key: e.value.toJson(),
        },
        'theoryCompletedIds': _grammarScores
            .exportTheoryCompletedIds()
            .toList(),
      },
      'science': {
        'records': {
          for (final e in _scienceScores.getAllBestRecords().entries)
            e.key: e.value.toJson(),
        },
      },
      'school': {'records': school},
      'koreanVocab': KoreanVocabularyCloudProgress.export(_prefs),
      'nonfiction': NonfictionCloudProgress.export(_prefs),
    };
    final stamp = DateTime.now().toIso8601String();
    final sizes = await const PrivateProgressUploader().upload(
      docs: docs,
      write: (subject, data) async {
        if (_user?.uid != uid || _ownership.hasConflict(uid)) {
          throw ProgressOwnerConflictException();
        }
        final target = base.doc(subject);
        if (subject != 'school') {
          await target.set({
            ...data,
            'updatedAt': stamp,
          }, SetOptions(merge: true));
          return;
        }
        await db.runTransaction((transaction) async {
          final snapshot = await transaction.get(target);
          if (_user?.uid != uid || _ownership.hasConflict(uid)) {
            throw ProgressOwnerConflictException();
          }
          final previous = snapshot.data()?['records'];
          final merged = Map<String, dynamic>.from(data['records'] as Map);
          final exact = RevisedClassroomProgress.mergeRecords(
            previous is Map ? previous[RevisedClassroomProgress.section] : null,
            classroom,
          );
          if (exact.isNotEmpty)
            merged[RevisedClassroomProgress.section] = exact;
          final payload = {'records': merged, 'updatedAt': stamp};
          final bytes = PrivateProgressUploader.sizeOf(payload) + 64;
          if (bytes > PrivateProgressUploader.maxDocBytes) {
            throw ProgressTooLargeException(subject, bytes);
          }
          if (merged.isNotEmpty) {
            transaction.set(target, payload, SetOptions(merge: true));
          }
        });
      },
    );
    _setKoreanVocabDirty(false);
    return sizes;
  }

  /// 자동 동기화에서는 국어 어휘 문서만 따로 저장해 다른 과목의 큰 문서를
  /// 매 문제마다 다시 쓰지 않는다.
  Future<void> _pushKoreanVocabularyProgress() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return;
    if (!await _progressAllowed(user)) throw ProgressOwnerConflictException();
    final ref = db
        .collection('users')
        .doc(user.uid)
        .collection('privateProgress')
        .doc('koreanVocab');
    try {
      final existing = await ref.get();
      final data = existing.data();
      if (data != null) {
        await KoreanVocabularyCloudProgress.mergeRemote(
          _prefs,
          Map<String, dynamic>.from(data),
        );
      }
    } catch (e, st) {
      // 읽기 실패 뒤 바로 쓰면 다른 기기 기록을 덮을 수 있으므로 다음 동기화로 미룬다.
      debugPrint('CloudSyncService.pushKoreanVocabulary read: $e\n$st');
      rethrow;
    }
    final stamp = DateTime.now().toIso8601String();
    await const PrivateProgressUploader().upload(
      docs: {'koreanVocab': KoreanVocabularyCloudProgress.export(_prefs)},
      write: (_, data) =>
          ref.set({...data, 'updatedAt': stamp}, SetOptions(merge: true)),
    );
  }

  /// 별 잔액은 Cloud Functions만 기록한다. 클라이언트 진도 푸시에서 제거한다.
  Map<String, dynamic> _cloudProgressMap(ProgressSummary progress) {
    final map = progress.toMap();
    map.remove('redStars');
    map.remove('blueStars');
    map.remove('yellowStars');
    return map;
  }

  /// 설정 저장 + 클라우드 푸시 (로그인 시).
  Future<String?> saveProgressEverywhere() async {
    if (isCloudAvailable && ownerConflictUid != null) {
      throw ProgressOwnerConflictException();
    }
    final local = await saveProgressToSettings();
    if (!isCloudAvailable) {
      return '로컬 설정에 저장했습니다. (클라우드 로그인 시 동기화됩니다)\n'
          '수학 ${local.math.levelsCompleted} · 단어 ${local.word.levelsCompleted} · '
          '문법 ${local.grammar.levelsCompleted}';
    }
    // 서버에 닿는지 먼저 확인한다. 오프라인이면 쓰기를 시작하지 않고 바로 알린다.
    // 전체 40초 안에 끝나지 않아도 같은 예외로 끝내 화면이 '저장 중'에 갇히지 않게 한다.
    final sizes = await runProgressSaveGuarded<Map<String, int>>(
      isReachable: isServerReachable,
      action: () async {
        await ensureUserProfile().timeout(const Duration(seconds: 15));
        await pushAll().timeout(const Duration(seconds: 15));
        return savePrivateProgressToServer();
      },
    );
    final maxBytes = sizes.values.fold<int>(0, (a, b) => a > b ? a : b);
    return '서버 백업 대상 진도를 저장했습니다. '
        '(가장 큰 문서 ${(maxBytes / 1024).ceil()}KB / 한도 '
        '${PrivateProgressUploader.maxDocBytes ~/ 1024}KB)\n'
        '문법 ${local.grammar.levelsCompleted} · 과학 ${local.science.levelsCompleted}\n'
        '국어 문법 ${local.korean.levelsCompleted} · '
        '국어 어휘 ${local.koreanVocab.levelsCompleted} · '
        '역사 ${local.history.levelsCompleted} · '
        '사회 ${local.social.levelsCompleted}';
  }

  /// 로컬 변경을 표시만 하고, 첫 변경 뒤 [pushDebounce](5분) 안의 변경을 묶어 한 번 업로드.
  /// 타이머를 연장하지 않는다(계속 플레이해도 최대 5분 안에 올라간다).
  void schedulePush() {
    _setDirty(true);
    if (!isCloudAvailable) return;
    if (_pushDebounce?.isActive == true) return;
    _pushDebounce = Timer(_debounce, () {
      unawaited(flushPushNow(reason: 'debounce'));
    });
  }

  /// 서버와 이미 통신한 순간(별 사용·지급 전송, 별 수령 등)에 부른다.
  /// 대기 중인 요약 변경이 있을 때만 한 번 올린다. 변경이 없으면 아무 것도 안 한다.
  Future<void> flushSummaryIfDirty({String reason = 'piggyback'}) async {
    if (!_pushDirty || !isCloudAvailable) return;
    await flushPushNow(reason: 'piggyback-$reason');
  }

  /// 앱 백그라운드·로그아웃·광고 보상 등 — 대기 중인 푸시를 즉시 전송.
  /// 대기 중인 별 사용·지급을 먼저 서버에 보내고, 대기열이 비면 서버에서 직접 읽은
  /// 잔액(users/{uid}.progress)으로 기기를 맞춘다. 기기 값은 서버에 올리지 않는다.
  /// 오프라인 플레이로는 별이 늘 수 없으므로 기기 값이 더 크면 서버 값으로 강제 교정.
  Future<bool> reconcileStarsWithServer() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return false;
    try {
      await _flushPendingStarSpends();
      if (_gamification.pendingStarSyncEvents().isNotEmpty) return false;
      final snap = await db
          .collection('users')
          .doc(user.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 8));
      return await _gamification.applyServerProgressMap(
        snap.data()?['progress'],
      );
    } catch (e, st) {
      debugPrint('CloudSyncService.reconcileStarsWithServer: $e\n$st');
      return false;
    }
  }

  Future<void> flushPushNow({String reason = 'manual'}) async {
    _pushDebounce?.cancel();
    _pushDebounce = null;
    if (reason == 'iap' || reason == 'ad-reward') {
      _pendingStarSnapshotReason ??= reason;
      _pendingStarSnapshotEventId ??=
          'star_${DateTime.now().microsecondsSinceEpoch}';
    }
    if (!isCloudAvailable) return;
    // 요약 쓰기를 꼭 하는 경우: 사용자가 직접 한 저장·숙제 보내기, 로그아웃.
    // 그 외(디바운스·라이프사이클·광고·IAP·앱 복귀·재연결·피기백)는 변경이 있을 때만 쓴다.
    final forceSummary =
        reason == 'manual' || reason == 'homework' || reason == 'sign-out';
    // 광고·IAP는 요약과 별개로 별 잔액 기록과 서버 교정은 해야 한다.
    final starEvent = reason == 'ad-reward' || reason == 'iap';
    final reconcile =
        reason == 'manual' || reason == 'resume' || reason == 'reconnect';
    final hasPendingStarSpends = _gamification
        .pendingStarSyncEvents()
        .isNotEmpty;
    if (!_pushDirty &&
        !_koreanVocabDirty &&
        !forceSummary &&
        !starEvent &&
        !reconcile &&
        !hasPendingStarSpends &&
        !hasPendingTreePasses) {
      return;
    }
    if (_pushInFlight) {
      // 진행 중인 전송이 끝난 뒤 다시 시도되도록 변경 표시를 남긴다(변경이 있었을 때만).
      if (_pushDirty || _koreanVocabDirty || forceSummary) _setDirty(true);
      return;
    }
    final summaryDue = _pushDirty || forceSummary;
    final koreanVocabDue = _koreanVocabDirty;
    _pushInFlight = true;
    _setDirty(false);
    try {
      await _flushPendingStarSpends();
      await pushTreePasses();
      if (summaryDue) await (_pushOverride ?? pushAll)();
      if (koreanVocabDue && _pushOverride == null) {
        await _pushKoreanVocabularyProgress();
        _setKoreanVocabDirty(false);
      }
      // 재연결·앱 복귀·수동: 서버 잔액으로 기기 별을 교정(늘어난 별은 서버 값으로 내려감).
      if (reconcile) {
        await reconcileStarsWithServer();
      }
      final snapshotReason = _pendingStarSnapshotReason;
      if (snapshotReason != null) {
        final recorded = await _recordStarBalanceSnapshot(
          snapshotReason,
          _pendingStarSnapshotEventId!,
        );
        if (recorded) {
          _pendingStarSnapshotReason = null;
          _pendingStarSnapshotEventId = null;
        } else {
          _setDirty(true);
        }
      }
      debugPrint('CloudSyncService.flushPushNow: ok ($reason)');
    } catch (e, st) {
      _setDirty(true);
      if (koreanVocabDue) _setKoreanVocabDirty(true);
      debugPrint('CloudSyncService.flushPushNow($reason): $e\n$st');
    } finally {
      _pushInFlight = false;
      if ((_pushDirty || _koreanVocabDirty) && isCloudAvailable) {
        _pushDebounce?.cancel();
        final retryReason = _pendingStarSnapshotReason ?? 'debounce-retry';
        _pushDebounce = Timer(pushRetryDelay, () {
          unawaited(flushPushNow(reason: retryReason));
        });
      }
    }
  }

  /// 대기 중인 별 사용을 서버에 반영한다. 큐가 비었으면 true.
  /// 실제로 서버에 보낸 것이 있으면, 대기 중인 요약 변경도 함께 올린다(변경이 있을 때만, 쓰기 1회).
  Future<bool> flushPendingStarSpends() async {
    final sent = await _flushPendingStarSpends();
    if (sent) await flushSummaryIfDirty(reason: 'star-send');
    return _gamification.pendingStarSyncEvents().isEmpty;
  }

  /// 별 사용·지급 대기열을 시간순으로 서버에 보낸다. eventId 로 서버가 중복을 막는다.
  /// 반환: 서버에 이벤트를 하나라도 보냈으면 true.
  Future<bool> _flushPendingStarSpends() async {
    if (!isCloudAvailable) return false;
    final pending = _gamification.pendingStarSyncEvents();
    if (pending.isEmpty) {
      await _ensureStarSeed();
      return false;
    }
    final recorder = PurchaseRecorder(_prefs);
    final spends = <String>{};
    final grants = <String>{};
    Map<String, Object?>? lastGrant;
    final spendBalances = <String, int>{};
    for (final event in pending) {
      final id = event['eventId']?.toString();
      if (id == null || id.isEmpty) continue;
      try {
        if (event['type'] == 'grant') {
          final res = await recorder.claimStudyStars(event);
          if (res['status'] == 'retry') break; // 사용 기록이 아직 없으면 순서를 지켜 다음에.
          // 기기에 미리 더하지 않은 노랑·만능 지급: 서버가 승인했는데 서버에 그 색 잔액이
          // 아직 없으면(시드 전) 여기서 기기에 더한다. 잔액이 있으면 아래에서 서버 값을 받는다.
          final gKind = StarKind.values
              .where((k) => k.name == event['kind'])
              .firstOrNull;
          final gAmount = res['amount'];
          if (event['deferred'] == true &&
              res['status'] == 'granted' &&
              gKind != null &&
              res['${gKind.name}Known'] != true &&
              gAmount is num) {
            await _gamification.applyConfirmedDeferredGrant(
              gKind,
              gAmount.toInt(),
            );
          }
          grants.add(id);
          lastGrant = res;
        } else {
          final payload = Map<String, dynamic>.from(event)..remove('type');
          final res = await recorder.recordStarSpendEvent(payload);
          spends.add(id);
          final bal = res['balance'];
          final kind = event['kind']?.toString();
          if (bal is num && kind != null) {
            spendBalances['${kind}Stars'] = bal.toInt();
          }
          if (lastGrant != null && kind != null && bal is num) {
            lastGrant = {
              ...lastGrant,
              '${kind}Stars': bal.toInt(),
              '${kind}Known': true,
            };
          }
        }
      } catch (e, st) {
        debugPrint('CloudSyncService._flushPendingStarSpends: $e\n$st');
        break;
      }
    }
    await _gamification.markStarSpendEventsUploaded(spends);
    await _gamification.markStarGrantEventsUploaded(grants);
    if (_gamification.pendingStarSyncEvents().isEmpty) await _ensureStarSeed();
    // 모두 보냈으면 서버가 아는 색은 서버 잔액에 맞춘다.
    // 지급 응답이 없으면 마지막 사용 응답의 색별 잔액으로 맞춘다.
    final res =
        lastGrant ??
        (spendBalances.isEmpty
            ? null
            : <String, Object?>{
                for (final e in spendBalances.entries) ...{
                  e.key: e.value,
                  e.key.replaceAll('Stars', 'Known'): true,
                },
              });
    if (res != null && _gamification.pendingStarSyncEvents().isEmpty) {
      int pick(String key, bool known, int local) {
        final v = res[key];
        return known && v is num ? v.toInt() : local;
      }

      await _gamification.applyServerBalances(
        red: pick('redStars', res['redKnown'] == true, _gamification.redStars),
        blue: pick(
          'blueStars',
          res['blueKnown'] == true,
          _gamification.blueStars,
        ),
        yellow: pick(
          'yellowStars',
          res['yellowKnown'] == true,
          _gamification.yellowStars,
        ),
      );
    }
    return spends.isNotEmpty || grants.isNotEmpty;
  }

  /// 기존 학생 별 보존: 서버에 색 잔액이 없으면 기기 잔액을 한 번만 올린다.
  ///
  /// 순서: 대기 중인 사용·지급을 먼저 다 보낸다(서버 잔액이 없을 땐 기록만 된다).
  /// 대기열이 비었을 때만 시드한다. 기기 잔액에는 그 사용이 이미 빠져 있으므로
  /// 시드 뒤에 같은 사용이 다시 빠지는 일이 없다.
  Future<void> _ensureStarSeed() async {
    final uid = _user?.uid;
    if (uid == null) return;
    final key = '$starSeedDonePrefix$uid';
    if (_prefs.getBool(key) == true) return;
    if (_gamification.pendingStarSyncEvents().isNotEmpty) return;
    try {
      final res = await PurchaseRecorder(_prefs).seedStarBalance(
        redStars: _gamification.redStars,
        blueStars: _gamification.blueStars,
        yellowStars: _gamification.yellowStars,
      );
      int pick(String k, String known, int local) {
        final v = res[k];
        return res[known] == true && v is num ? v.toInt() : local;
      }

      await _gamification.applyServerBalances(
        red: pick('redStars', 'redKnown', _gamification.redStars),
        blue: pick('blueStars', 'blueKnown', _gamification.blueStars),
        yellow: pick('yellowStars', 'yellowKnown', _gamification.yellowStars),
      );
      if (res['redKnown'] == true &&
          res['blueKnown'] == true &&
          res['yellowKnown'] == true) {
        await _prefs.setBool(key, true);
      }
      debugPrint(
        'CloudSyncService._ensureStarSeed: ${res['status']} ${res['seeded']}',
      );
    } catch (e, st) {
      debugPrint('CloudSyncService._ensureStarSeed: $e\n$st');
    }
  }

  static const starSeedDonePrefix = 'star_seed_done_v1_';

  Future<bool> _recordStarBalanceSnapshot(String reason, String eventId) async {
    try {
      await PurchaseRecorder(_prefs).recordStarBalanceSnapshot(
        eventId: eventId,
        reason: reason,
        redStars: _gamification.redStars,
        blueStars: _gamification.blueStars,
        yellowStars: _gamification.yellowStars,
      );
      return true;
    } catch (e, st) {
      debugPrint('CloudSyncService._recordStarBalanceSnapshot: $e\n$st');
      return false;
    }
  }

  void dispose() {
    _pushDebounce?.cancel();
    _pushDebounce = null;
  }

  Future<CloudUserProfile?> fetchUser(String uid) async {
    final db = _db;
    if (db == null) return null;
    final snap = await db.collection('users').doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return CloudUserProfile.fromMap(uid, snap.data()!);
  }

  Future<CloudUserProfile?> fetchByInviteCode(String code) async {
    final db = _db;
    if (db == null) return null;
    final key = code.trim().toUpperCase();
    if (key.isEmpty) return null;
    final idx = await db.collection('inviteIndex').doc(key).get();
    final uid = idx.data()?['uid']?.toString();
    if (uid == null || uid.isEmpty) return null;
    // 연결 전에는 상대의 비공개 users 문서를 읽을 수 없다.
    return CloudUserProfile.fromMap(uid, {'inviteCode': key});
  }

  /// 이메일로 사용자 찾기. 이메일 노출을 막기 위해 더 이상 찾지 않고 null을 돌려준다.
  /// 친구·선생님·보호자 연결은 아이디코드로 한다.
  Future<CloudUserProfile?> fetchByEmail(String email) async {
    return null;
  }

  /// 아이디코드 또는 이메일을 자동 판별해 찾기.
  Future<CloudUserProfile?> fetchByInviteCodeOrEmail(String raw) async {
    final input = raw.trim();
    if (input.isEmpty) return null;
    if (normalizeEmail(input) != null) {
      return fetchByEmail(input);
    }
    return fetchByInviteCode(input);
  }

  /// 광고 보상 성공 시에만 호출. 마지막 업로드로부터 7일 이상이면
  /// pending 카테고리 합계만 Firestore에 병합(경량). 네트워크/로그인 없으면 조용히 스킵.
  Future<bool> maybeFlushStarSpendWeekly() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return false;
    if (!_gamification.shouldFlushStarSpendWeekly()) return false;

    final payload = _gamification.buildStarSpendFlushPayload();
    if (payload.pending.isEmpty) return false;

    try {
      final updates = <String, dynamic>{
        'starSpendUpdatedAt': DateTime.now().toIso8601String(),
      };
      for (final e in payload.pending.entries) {
        updates['starSpend.${e.key}'] = FieldValue.increment(e.value);
      }
      // 작은 최근 샘플(선택) — 덮어쓰기
      updates['starSpendRecentSample'] = payload.recentSample;
      await db
          .collection('users')
          .doc(user.uid)
          .set(updates, SetOptions(merge: true));

      // 누적 합계 스냅샷도 로컬 캐시(관리자 표시용)
      final snap = await db.collection('users').doc(user.uid).get();
      final raw = snap.data()?['starSpend'];
      if (raw is Map) {
        final cached = <String, int>{};
        for (final e in raw.entries) {
          final n = e.value is num
              ? (e.value as num).toInt()
              : int.tryParse('${e.value}') ?? 0;
          if (n > 0) cached['${e.key}'] = n;
        }
        await _gamification.saveCloudStarSpendCache(cached);
      }

      await _gamification.markStarSpendUploaded();
      debugPrint(
        'CloudSyncService.maybeFlushStarSpendWeekly: flushed ${payload.pending}',
      );
      return true;
    } catch (e, st) {
      debugPrint('CloudSyncService.maybeFlushStarSpendWeekly: $e\n$st');
      return false;
    }
  }

  /// 관리자: 본인 users 문서의 starSpend 를 읽어 캐시. 제한 없음(데이터는 주간 업로드).
  Future<Map<String, int>?> fetchMyStarSpendForAdmin() async {
    final user = _user;
    final db = _db;
    if (user == null || db == null) return null;
    try {
      final snap = await db.collection('users').doc(user.uid).get();
      final raw = snap.data()?['starSpend'];
      if (raw is! Map) {
        await _gamification.saveCloudStarSpendCache({});
        return {};
      }
      final out = <String, int>{};
      for (final e in raw.entries) {
        final n = e.value is num
            ? (e.value as num).toInt()
            : int.tryParse('${e.value}') ?? 0;
        if (n > 0) out['${e.key}'] = n;
      }
      await _gamification.saveCloudStarSpendCache(out);
      return out;
    } catch (e, st) {
      debugPrint('CloudSyncService.fetchMyStarSpendForAdmin: $e\n$st');
      return null;
    }
  }

  /// 계정 삭제 전용 DB. 일반 업로드 게이트와 분리하고, 삭제만 허용한다.
  FirebaseFirestore? get _deletionDb {
    final override = _firestoreOverride;
    if (override != null) return override;
    if (!FirebaseBootstrap.isInitialized) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  void _ensureDeletionUid(String uid) {
    final current = _authUser?.uid;
    if (current == null || current != uid) {
      throw StateError('계정이 바뀌어 계정 삭제를 보류했습니다. 다시 시도해 주세요.');
    }
  }

  /// 계정 삭제: inviteIndex + users/{uid} 제거.
  /// 동의 게이트가 닫혀 있어도 현재 로그인한 같은 UID만 지운다.
  /// DB나 로그인 사용자를 확인할 수 없으면 성공으로 넘기지 않고 실패한다.
  Future<void> deleteMyCloudData({String? expectedUid}) async {
    final user = _authUser;
    final db = _deletionDb;
    if (user == null || db == null) {
      throw StateError('Account or database unavailable');
    }
    final uid = expectedUid ?? user.uid;
    _ensureDeletionUid(uid);

    // Query by owner instead of a cached invite code or guessed email key.
    // Empty queries are idempotent, while any failure stops auth deletion.
    Future<void> wipeQuery(Query<Map<String, dynamic>> query) async {
      while (true) {
        _ensureDeletionUid(uid);
        final snap = await query
            .limit(200)
            .get(const GetOptions(source: Source.server));
        _ensureDeletionUid(uid);
        if (snap.docs.isEmpty) return;
        for (final doc in snap.docs) {
          _ensureDeletionUid(uid);
          await doc.reference.delete();
          _ensureDeletionUid(uid);
        }
        if (snap.docs.length < 200) return;
      }
    }

    for (final collection in ['inviteIndex', 'emailIndex']) {
      await wipeQuery(db.collection(collection).where('uid', isEqualTo: uid));
    }
    final profile = db.collection('users').doc(uid);
    for (final collection in [
      'private',
      'privateProgress',
      'sharedWrongNotes',
      'wrongCheckViewers',
      'wrongCheckViewerRequests',
      'fcmTokens',
    ]) {
      await wipeQuery(profile.collection(collection));
    }
    _ensureDeletionUid(uid);
    await profile.delete();
    _ensureDeletionUid(uid);
  }

  static String _generateInviteCode(String uid) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random(uid.hashCode ^ DateTime.now().millisecondsSinceEpoch);
    final buf = StringBuffer();
    for (var i = 0; i < 6; i++) {
      buf.write(alphabet[rnd.nextInt(alphabet.length)]);
    }
    return buf.toString();
  }
}
