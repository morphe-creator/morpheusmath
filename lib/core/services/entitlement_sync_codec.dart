import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';

/// 이용권 동기화에 쓰는 순수 변환·병합 로직.
///
/// 서버와 로컬 모두에서 이용권은 추가만 하며, 한글 유료 단계는 활동별 최댓값을
/// 유지한다. Firebase 없이 단위 테스트할 수 있도록 저장소 접근은 포함하지 않는다.
abstract final class EntitlementSyncCodec {
  static const int maxDirectUnlocks = 5000;

  /// SharedPreferences bool 키 → users/{uid}.treePasses 필드.
  static const Map<String, String> boolFieldByStorageKey = <String, String>{
    StorageKeys.socialInt1TreeOwned: 'socialInt1',
    StorageKeys.socialInt2TreeOwned: 'socialInt2',
    StorageKeys.historyWorldTreeOwned: 'historyWorld',
    StorageKeys.historyFoundationTreeOwned: 'historyFoundation',
    StorageKeys.historyStandardTreeOwned: 'historyStandard',
    StorageKeys.nonfictionTreeOwned: 'nonfiction',
    StorageKeys.englishGrammarCoreTreeOwned: 'englishGrammarCore',
    StorageKeys.englishGrammarModifiersTreeOwned: 'englishGrammarModifiers',
    StorageKeys.englishGrammarApplicationsTreeOwned:
        'englishGrammarApplications',
    StorageKeys.koreanVocabTreeElementaryOwned: 'koreanVocabElementary',
    StorageKeys.koreanVocabTreeMiddle1Owned: 'koreanVocabMiddle1',
    StorageKeys.koreanVocabTreeMiddle2Owned: 'koreanVocabMiddle2',
    StorageKeys.koreanVocabTreeMiddle3Owned: 'koreanVocabMiddle3',
    StorageKeys.koreanVocabTreeHigh1Owned: 'koreanVocabHigh1',
    StorageKeys.koreanVocabTreeHigh2Owned: 'koreanVocabHigh2',
    StorageKeys.koreanVocabTreeHigh3Owned: 'koreanVocabHigh3',
    StorageKeys.koreanGrammarMiddleTreeOwned: 'koreanGrammarMiddle',
  };

  static const List<String> hangulActivities = <String>[
    KoreanHangulActivity.concept,
    KoreanHangulActivity.pronounce,
    // 예전 받아쓰기(1~5단계) 유료 열기 기록. 작은 단계로 나눈 뒤에도 지우지 않는다.
    KoreanHangulActivity.legacyDictation,
    KoreanHangulActivity.dictationSubLevelStorage,
    KoreanHangulActivity.word,
    KoreanHangulActivity.speech,
    KoreanHangulActivity.annexVocab,
    KoreanHangulActivity.sentenceDictation,
  ];

  static Set<String> pendingBoolFields({
    required Map<String, bool> localOwnedByStorageKey,
    required Set<String> syncedFields,
  }) => <String>{
    for (final entry in boolFieldByStorageKey.entries)
      if ((localOwnedByStorageKey[entry.key] ?? false) &&
          !syncedFields.contains(entry.value))
        entry.value,
  };

  static Map<String, int> decodeHangulPaid(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <String, int>{};
    try {
      return normalizeHangulPaid(jsonDecode(raw));
    } catch (_) {
      return <String, int>{};
    }
  }

  /// 알 수 없는 활동과 0 이하 값은 버리고, 단계 수를 넘는 값은 마지막 단계로 제한한다.
  static Map<String, int> normalizeHangulPaid(Object? raw) {
    if (raw is! Map) return <String, int>{};
    final result = <String, int>{};
    for (final activity in hangulActivities) {
      final value = raw[activity];
      if (value is! int || value <= 0) continue;
      final max = KoreanHangulActivity.levelCount(activity);
      if (max <= 0) continue;
      result[activity] = value.clamp(1, max);
    }
    return result;
  }

  static Map<String, int> mergeHangulPaid(
    Map<String, int> first,
    Map<String, int> second,
  ) {
    final a = normalizeHangulPaid(first);
    final b = normalizeHangulPaid(second);
    return <String, int>{
      for (final activity in hangulActivities)
        if (a.containsKey(activity) || b.containsKey(activity))
          activity: (a[activity] ?? 0) >= (b[activity] ?? 0)
              ? a[activity]!
              : b[activity]!,
    };
  }

  static Map<String, int> pendingHangulPaid({
    required Map<String, int> local,
    required Map<String, int> synced,
  }) {
    final safeLocal = normalizeHangulPaid(local);
    final safeSynced = normalizeHangulPaid(synced);
    return <String, int>{
      for (final entry in safeLocal.entries)
        if (entry.value > (safeSynced[entry.key] ?? 0)) entry.key: entry.value,
    };
  }

  static Set<String> normalizeDirectUnlocks(Iterable<Object?>? values) =>
      <String>{
        for (final value in values ?? const <Object?>[])
          if (value is String && value.trim().isNotEmpty) value.trim(),
      };

  /// 서버 문서 크기 보호를 위해 업로드 후보를 결정적인 순서로 최대 5000개로 제한한다.
  static Set<String> directUnlocksForUpload(Iterable<Object?>? values) {
    final sorted = normalizeDirectUnlocks(values).toList()..sort();
    return sorted.take(maxDirectUnlocks).toSet();
  }

  static Set<String> pendingDirectUnlocks({
    required Iterable<Object?> local,
    required Iterable<Object?> synced,
  }) =>
      directUnlocksForUpload(local).difference(normalizeDirectUnlocks(synced));

  static Set<String> mergeDirectUnlocks(
    Iterable<Object?> local,
    Iterable<Object?> server,
  ) => <String>{
    ...normalizeDirectUnlocks(local),
    ...normalizeDirectUnlocks(server),
  };

  /// 수학학습소 소단원 트리 이용권 id. 직접 해금과 같은 합집합·정규화.
  static Set<String> normalizeElemLabTrees(Iterable<Object?>? values) =>
      normalizeDirectUnlocks(values);

  static Set<String> mergeElemLabTrees(
    Iterable<Object?> local,
    Iterable<Object?> server,
  ) => mergeDirectUnlocks(local, server);

  static Set<String> pendingElemLabTrees({
    required Iterable<Object?> local,
    required Iterable<Object?> synced,
  }) =>
      normalizeElemLabTrees(local).difference(normalizeElemLabTrees(synced));


  static EntitlementSetSyncState decodeSyncState(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const EntitlementSetSyncState();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const EntitlementSetSyncState();
      return EntitlementSetSyncState(
        hangulPaid: normalizeHangulPaid(decoded['hangulPaid']),
        directUnlocks: normalizeDirectUnlocks(
          decoded['directUnlocks'] is Iterable
              ? decoded['directUnlocks'] as Iterable<Object?>
              : null,
        ),
        elemLabTrees: normalizeElemLabTrees(
          decoded['elemLabTrees'] is Iterable
              ? decoded['elemLabTrees'] as Iterable<Object?>
              : null,
        ),
      );
    } catch (_) {
      return const EntitlementSetSyncState();
    }
  }

  static String encodeSyncState(EntitlementSetSyncState state) {
    final direct = state.directUnlocks.toList()..sort();
    final trees = state.elemLabTrees.toList()..sort();
    return jsonEncode(<String, Object>{
      'hangulPaid': normalizeHangulPaid(state.hangulPaid),
      'directUnlocks': direct,
      'elemLabTrees': trees,
    });
  }

  static EntitlementRestorePlan restorePlan({
    required Map<String, bool> localOwnedByStorageKey,
    required Map<String, int> localHangulPaid,
    required Set<String> localDirectUnlocks,
    required Map<String, dynamic> serverData,
    Set<String> localElemLabTrees = const <String>{},
  }) {
    final rawTreePasses = serverData['treePasses'];
    final treePasses = rawTreePasses is Map
        ? Map<String, dynamic>.from(rawTreePasses)
        : <String, dynamic>{};
    final owned = Map<String, bool>.of(localOwnedByStorageKey);
    final restoredFields = <String>{};
    for (final entry in boolFieldByStorageKey.entries) {
      if (treePasses[entry.value] == true) {
        owned[entry.key] = true;
        restoredFields.add(entry.value);
      }
    }
    final mergedHangul = mergeHangulPaid(
      localHangulPaid,
      normalizeHangulPaid(treePasses['hangulPaid']),
    );
    final serverDirectRaw = serverData['directUnlocks'];
    final mergedDirect = mergeDirectUnlocks(
      localDirectUnlocks,
      serverDirectRaw is Iterable
          ? serverDirectRaw.cast<Object?>()
          : const <Object?>[],
    );
    final mergedElemLab = mergeElemLabTrees(
      localElemLabTrees,
      treePasses['elemLabTrees'] is Iterable
          ? treePasses['elemLabTrees'] as Iterable<Object?>
          : const <Object?>[],
    );
    return EntitlementRestorePlan(
      ownedByStorageKey: owned,
      restoredBoolFields: restoredFields,
      hangulPaid: mergedHangul,
      directUnlocks: mergedDirect,
      elemLabTrees: mergedElemLab,
    );
  }
}

class EntitlementSetSyncState {
  const EntitlementSetSyncState({
    this.hangulPaid = const <String, int>{},
    this.directUnlocks = const <String>{},
    this.elemLabTrees = const <String>{},
  });

  final Map<String, int> hangulPaid;
  final Set<String> directUnlocks;
  final Set<String> elemLabTrees;
}

class EntitlementRestorePlan {
  const EntitlementRestorePlan({
    required this.ownedByStorageKey,
    required this.restoredBoolFields,
    required this.hangulPaid,
    required this.directUnlocks,
    this.elemLabTrees = const <String>{},
  });

  final Map<String, bool> ownedByStorageKey;
  final Set<String> restoredBoolFields;
  final Map<String, int> hangulPaid;
  final Set<String> directUnlocks;
  final Set<String> elemLabTrees;
}
