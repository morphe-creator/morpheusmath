import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_store.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/private_progress_uploader.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/data/revised_classroom_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 기기 로컬 진도의 소유 계정(uid) 확인 결과.
enum ProgressOwnerStatus {
  /// 소유자가 없던 기존 기기라 이 uid가 소유자로 지정됐다(1회 마이그레이션).
  claimed,

  /// 이미 이 uid의 진도다.
  match,

  /// 다른 계정의 진도가 기기에 있다. 자동 병합·업로드를 하면 안 된다.
  conflict,
}

/// 로컬 진도(전역 키)가 어느 계정의 것인지 기록하고 계정 전환을 격리한다.
///
/// 전역 키는 그대로 두고 소유 uid만 기록한다. 계정이 바뀌어 선택이 일어나면
/// 이전 소유자의 데이터를 `키__uid_<uid>` 로 백업해 잃지 않게 한다.
/// 기존(키 없는) 데이터는 어떤 경우에도 지우지 않고 복사만 한다.
class ProgressOwnership {
  ProgressOwnership(this._prefs);

  final SharedPreferences _prefs;

  /// 계정 단위로 격리하는 로컬 진도 키.
  static const List<String> progressKeys = <String>[
    StorageKeys.mathBestScores,
    StorageKeys.wordBestScores,
    StorageKeys.grammarBestScores,
    StorageKeys.scienceBestScores,
    StorageKeys.lessonBestStarsV1,
    StorageKeys.koreanVocabStars,
    StorageKeys.koreanVocabLearned,
    StorageKeys.koreanVocabWrong,
    StorageKeys.historyWrongPool,
    StorageKeys.studyPlan,
    StorageKeys.studyPlansBySubject,
    StorageKeys.mathDiagnostic,
    StorageKeys.studyPlanUnitDiagnosticFreeUsed,
    StorageKeys.learnerSchoolGrade,
    StorageKeys.koreanVocabFavorites,
    StorageKeys.koreanVocabWrongUpdatedAt,
    StorageKeys.koreanVocabFavoritesUpdatedAt,
    StorageKeys.grammarLastLevelId,
    'grammar_theory_done_ids',
    SchoolRecordRepository.storageKey,
    ComboWritingStore.storageKey,
    ComboWritingStore.candidatesKey,
    StorageKeys.progressLocalSnapshot,
    StorageKeys.progressLocalSnapshotAt,
  ];

  /// 계정·게스트 전환 때 진도와 함께 격리하는 별·경험치 키.
  static const List<String> starSessionKeys = <String>[
    StorageKeys.redStars,
    StorageKeys.blueStars,
    StorageKeys.yellowStars,
    StorageKeys.starLedgerV1,
    StorageKeys.starSpendTotalsV1,
    StorageKeys.starSpendPendingV1,
    StorageKeys.starSpendEventsV1,
    StorageKeys.lastStarSpendUploadAt,
    StorageKeys.starSpendCloudCacheV1,
    StorageKeys.starSpendCloudCacheAt,
    StorageKeys.totalXP,
    StorageKeys.currentStreak,
    StorageKeys.maxStreak,
    StorageKeys.lastCompletionDate,
    GamificationRepository.starGrantEventsKey,
    GamificationRepository.starSpendRecentKey,
  ];

  static List<String> get allSessionKeys =>
      <String>[...progressKeys, ...starSessionKeys];

  Iterable<String> _sessionKeysFor(String slot) sync* {
    yield* allSessionKeys;
    final suffix = '__uid_$slot';
    final keys = <String>{};
    for (final key in _prefs.getKeys()) {
      if (RevisedClassroomProgress.isSessionKey(key)) keys.add(key);
      if (key.endsWith(suffix)) {
        final base = key.substring(0, key.length - suffix.length);
        if (RevisedClassroomProgress.isSessionKey(base)) keys.add(base);
      }
    }
    yield* keys;
  }

  /// 로그아웃 상태(기기) 진도 보관 슬롯.
  static const String guestSlot = '__guest__';

  static String backupKey(String key, String uid) => '${key}__uid_$uid';

  String? get ownerUid {
    final v = _prefs.getString(StorageKeys.progressOwnerUid)?.trim();
    if (v == null || v.isEmpty) return null;
    return v;
  }

  bool get migrated =>
      _prefs.getBool(StorageKeys.progressOwnerMigrated) ?? false;

  /// 소유자가 있고 [uid]와 다르면 true.
  bool hasConflict(String? uid) {
    final owner = ownerUid;
    return owner != null && uid != null && owner != uid;
  }

  /// 로그인 직후 호출. 소유자가 없으면 [uid]로 지정(기존 기기 마이그레이션)하고,
  /// 같으면 그대로, 다르면 [ProgressOwnerStatus.conflict] 를 돌려준다.
  /// 여러 번 호출해도 결과가 같다(멱등).
  Future<ProgressOwnerStatus> claimOrCheck(String uid) async {
    final owner = ownerUid;
    if (owner == uid) {
      if (!migrated) {
        await _prefs.setBool(StorageKeys.progressOwnerMigrated, true);
      }
      return ProgressOwnerStatus.match;
    }
    if (owner != null) return ProgressOwnerStatus.conflict;

    // 기존 기기: 전역 키를 지우지 않고, 이 uid 몫의 백업 사본만 만든다.
    for (final key in _sessionKeysFor(uid)) {
      await _copy(key, backupKey(key, uid), overwrite: false);
    }
    await _prefs.setString(StorageKeys.progressOwnerUid, uid);
    await _prefs.setBool(StorageKeys.progressOwnerMigrated, true);
    return ProgressOwnerStatus.claimed;
  }

  /// "이 기기 진도 유지": 현재 전역 진도를 새 계정 것으로 쓴다.
  /// 이전 소유자의 진도는 uid 접미사 키로 백업한다.
  Future<void> keepForNewAccount(String newUid) async {
    final previous = ownerUid;
    if (previous != null && previous != newUid) {
      await _backupCurrentFor(previous);
    }
    await _prefs.setString(StorageKeys.progressOwnerUid, newUid);
    await _prefs.setBool(StorageKeys.progressOwnerMigrated, true);
  }

  /// [isReachable]이 true일 때만 [useServerForAccount]를 실행한다.
  /// 오프라인이면 전역 진도·소유자 키를 전혀 바꾸지 않고 [ProgressOfflineException]을 던진다.
  Future<void> useServerIfReachable(
    String newUid,
    Future<bool> Function() isReachable,
  ) async {
    if (!await isReachable()) throw ProgressOfflineException();
    await useServerForAccount(newUid);
  }

  /// "서버 진도 불러오기": 이전 소유자 진도를 백업한 뒤 전역 진도를 비운다.
  /// 새 계정의 이전 백업이 있으면 되살린다. 서버 병합은 호출한 쪽에서 한다.
  Future<void> useServerForAccount(String newUid) async {
    final previous = ownerUid;
    if (previous != null && previous != newUid) {
      await _backupCurrentFor(previous);
    }
    for (final key in _sessionKeysFor(newUid)) {
      final saved = backupKey(key, newUid);
      if (_prefs.containsKey(saved)) {
        await _copy(saved, key, overwrite: true);
      } else {
        await _prefs.remove(key);
      }
    }
    await _prefs.setString(StorageKeys.progressOwnerUid, newUid);
    await _prefs.setBool(StorageKeys.progressOwnerMigrated, true);
    await _fillMissingStarDefaults();
  }

  /// 로그인·계정 전환: 지금 보이는 진도(게스트 또는 이전 계정)를 보관하고
  /// [newUid]의 진도·별을 불러온다. 서버에 닿지 않으면 아무것도 바꾸지 않는다.
  Future<void> adoptAccount(
    String newUid, {
    required Future<bool> Function() isReachable,
  }) async {
    if (newUid.isEmpty) return;
    if (ownerUid == newUid) return;
    if (!await isReachable()) throw ProgressOfflineException();
    if (ownerUid == null) {
      await _backupCurrentFor(guestSlot);
    }
    await useServerForAccount(newUid);
  }

  /// 로그아웃: 현재 계정 진도·별을 보관하고 게스트 보관분을 되살린다.
  /// 게스트 보관분이 없으면 별은 초기값, 진도 키는 비운다.
  Future<void> releaseToGuest() async {
    final previous = ownerUid;
    if (previous != null) {
      await _backupCurrentFor(previous);
    } else {
      await _backupCurrentFor(guestSlot);
      return;
    }
    for (final key in _sessionKeysFor(guestSlot)) {
      final saved = backupKey(key, guestSlot);
      if (_prefs.containsKey(saved)) {
        await _copy(saved, key, overwrite: true);
      } else {
        await _prefs.remove(key);
      }
    }
    await _fillMissingStarDefaults();
    await _prefs.remove(StorageKeys.progressOwnerUid);
  }

  int redStarsInSlot(String slot) {
    final key = backupKey(StorageKeys.redStars, slot);
    if (_prefs.containsKey(key)) return _prefs.getInt(key) ?? 0;
    return StarEconomy.initialRedStars;
  }

  Future<void> subtractRedStarsFromSlot(String slot, int amount) async {
    if (amount <= 0) return;
    final key = backupKey(StorageKeys.redStars, slot);
    final current = _prefs.containsKey(key)
        ? (_prefs.getInt(key) ?? 0)
        : StarEconomy.initialRedStars;
    await _prefs.setInt(key, (current - amount).clamp(0, 999999));
  }

  Future<void> _fillMissingStarDefaults() async {
    if (!_prefs.containsKey(StorageKeys.redStars)) {
      await _prefs.setInt(StorageKeys.redStars, StarEconomy.initialRedStars);
    }
    if (!_prefs.containsKey(StorageKeys.blueStars)) {
      await _prefs.setInt(StorageKeys.blueStars, StarEconomy.initialBlueStars);
    }
    if (!_prefs.containsKey(StorageKeys.yellowStars)) {
      await _prefs.setInt(
        StorageKeys.yellowStars,
        StarEconomy.initialYellowStars,
      );
    }
  }

  Future<void> _backupCurrentFor(String uid) async {
    for (final key in _sessionKeysFor(uid)) {
      if (_prefs.containsKey(key)) {
        await _copy(key, backupKey(key, uid), overwrite: true);
      }
    }
  }

  Future<void> _copy(String from, String to, {required bool overwrite}) async {
    if (!_prefs.containsKey(from)) return;
    if (!overwrite && _prefs.containsKey(to)) return;
    final v = _prefs.get(from);
    if (v is String) {
      await _prefs.setString(to, v);
    } else if (v is List<String>) {
      await _prefs.setStringList(to, List<String>.of(v));
    } else if (v is bool) {
      await _prefs.setBool(to, v);
    } else if (v is int) {
      await _prefs.setInt(to, v);
    } else if (v is double) {
      await _prefs.setDouble(to, v);
    }
  }
}
