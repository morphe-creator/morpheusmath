import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 기기에 저장된 유료 이용권(트리 이용권·교사 구독 등)이 어느 계정(uid)의 것인지 기록하고
/// 계정이 바뀌면 이전 계정의 이용권이 다음 사용자에게 남지 않도록 격리한다.
///
/// 이용권 플래그는 전역 SharedPreferences 키라서, 서버에서 복원한 A 계정의 이용권이
/// 로그아웃 뒤에도 기기에 남으면 같은 기기의 다른 사용자가 공짜로 쓸 수 있다.
/// - 로그아웃/계정 전환: 현재 소유자의 이용권(과 아직 서버에 못 올린 표시)을 `uid` 몫으로
///   따로 보관한 뒤 전역 키를 비운다. 같은 계정으로 다시 로그인하면 되살려
///   오프라인 구매 업로드가 구매자 계정으로 이어진다.
/// - 소유자 기록이 없는 기존 기기(마이그레이션): 처음 로그인한 계정이 가져간다.
class AccountEntitlementGuard {
  const AccountEntitlementGuard._();

  /// 기기의 이용권 플래그가 어느 uid 것인지 기록하는 키.
  static const String ownerKey = 'entitlement_owner_uid_v1';

  /// uid별 보관 키 접두사. 실제 키는 `entitlement_stash_v1__uid_<uid>__<원래 키>`.
  static const String stashPrefix = 'entitlement_stash_v1__uid_';

  /// 계정별로 격리하는 이용권 키(원래 키 그대로 둔다).
  static const List<String> keys = <String>[
    StorageKeys.socialInt1TreeOwned,
    StorageKeys.socialInt2TreeOwned,
    StorageKeys.historyWorldTreeOwned,
    StorageKeys.historyFoundationTreeOwned,
    StorageKeys.historyStandardTreeOwned,
    StorageKeys.nonfictionTreeOwned,
    StorageKeys.englishGrammarCoreTreeOwned,
    StorageKeys.englishGrammarModifiersTreeOwned,
    StorageKeys.englishGrammarApplicationsTreeOwned,
    StorageKeys.koreanVocabTreeElementaryOwned,
    StorageKeys.koreanVocabTreeMiddle1Owned,
    StorageKeys.koreanVocabTreeMiddle2Owned,
    StorageKeys.koreanVocabTreeMiddle3Owned,
    StorageKeys.koreanVocabTreeHigh1Owned,
    StorageKeys.koreanVocabTreeHigh2Owned,
    StorageKeys.koreanVocabTreeHigh3Owned,
    StorageKeys.koreanGrammarMiddleTreeOwned,
    StorageKeys.elemLabTreeOwnedIds,
    StorageKeys.hangulPaidLevelUnlock,
    StorageKeys.directContentUnlocksV1,
    StorageKeys.cloudEntitlementSetsSyncedV1,
    StorageKeys.teacherSubActive,
    StorageKeys.teacherSubProductId,
    StorageKeys.teacherSubUpdatedAt,
    StorageKeys.teacherSeatPacks,
    // 서버에 이미 올린 이용권 표시. 계정마다 다르므로 함께 격리한다.
    'cloud_tree_passes_synced_v1',
  ];

  static String stashKey(String uid, String key) =>
      '$stashPrefix$uid'
      '__$key';

  static String? ownerUid(SharedPreferences prefs) {
    final v = prefs.getString(ownerKey)?.trim();
    if (v == null || v.isEmpty) return null;
    return v;
  }

  /// 로그인한 [uid]가 이 기기 이용권의 주인이 되도록 맞춘다(여러 번 불러도 같은 결과).
  ///
  /// - 소유자 없음: [uid]가 소유자로 지정되고 [uid] 몫으로 보관된 이용권이 되살아난다(기존 값은 그대로).
  /// - 같은 uid: 아무것도 하지 않는다.
  /// - 다른 uid: 이전 소유자 몫을 보관하고 전역 키를 비운 뒤, [uid]의 보관분을 되살린다.
  static Future<void> bindTo(SharedPreferences prefs, String uid) async {
    if (uid.isEmpty) return;
    final owner = ownerUid(prefs);
    if (owner == uid) return;
    if (owner == null) {
      // 로그아웃 뒤라 소유자 기록은 없지만 이 uid 몫으로 보관해 둔 이용권이 있을 수 있다.
      // 기기에 남은 값(기존 기기·로그아웃 상태 구매)은 지우지 않고 이 계정이 가져간다.
      await _restoreStash(prefs, uid);
      await prefs.setString(ownerKey, uid);
      return;
    }
    await _stashAndClear(prefs, owner);
    await _restoreStash(prefs, uid);
    await prefs.setString(ownerKey, uid);
  }

  /// 로그아웃 직전에 부른다. [uid]의 이용권을 보관하고 전역 키를 비운다.
  /// [discard]가 true면(계정 삭제) 보관하지 않고 버린다.
  static Future<void> releaseOnSignOut(
    SharedPreferences prefs,
    String? uid, {
    bool discard = false,
  }) async {
    final owner = ownerUid(prefs);
    // 소유자가 다른 계정이면 그 계정 몫으로 보관한다(이 계정의 것이 아니다).
    final target = owner ?? ((uid == null || uid.isEmpty) ? null : uid);
    if (target == null) return;
    if (discard) {
      for (final key in keys) {
        await prefs.remove(key);
        await prefs.remove(stashKey(target, key));
      }
    } else {
      await _stashAndClear(prefs, target);
    }
    await prefs.remove(ownerKey);
  }

  static Future<void> _stashAndClear(
    SharedPreferences prefs,
    String uid,
  ) async {
    for (final key in keys) {
      final sk = stashKey(uid, key);
      if (prefs.containsKey(key)) {
        await _copy(prefs, key, sk);
      } else {
        await prefs.remove(sk);
      }
      await prefs.remove(key);
    }
  }

  static Future<void> _restoreStash(SharedPreferences prefs, String uid) async {
    for (final key in keys) {
      final sk = stashKey(uid, key);
      if (prefs.containsKey(sk)) {
        await _copy(prefs, sk, key);
      }
    }
  }

  static Future<void> _copy(
    SharedPreferences prefs,
    String from,
    String to,
  ) async {
    final v = prefs.get(from);
    if (v is String) {
      await prefs.setString(to, v);
    } else if (v is List<String>) {
      await prefs.setStringList(to, List<String>.of(v));
    } else if (v is bool) {
      await prefs.setBool(to, v);
    } else if (v is int) {
      await prefs.setInt(to, v);
    } else if (v is double) {
      await prefs.setDouble(to, v);
    }
  }
}
