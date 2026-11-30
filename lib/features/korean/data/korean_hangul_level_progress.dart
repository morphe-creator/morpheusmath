import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_sub_levels.dart';

/// 한글학습소에서 단계가 있는 활동의 식별자와 단계 수.
class KoreanHangulActivity {
  KoreanHangulActivity._();

  static const concept = 'concept';
  static const pronounce = 'pronounce';

  /// 받아쓰기. 목록은 1, 2-1, 2-2 … 5-4처럼 작은 단계로 나뉜다.
  /// 진도는 [dictationSubLevelStorage] 칸에 목록 번호로 저장하고,
  /// 예전 'dictation' 칸(통과한 단계 1~5)은 [legacyDictation]으로만 읽는다.
  static const dictation = 'dictation';

  /// 작은 단계로 나눈 뒤의 받아쓰기 저장 칸(목록 번호 1~[KoreanDictationSubLevels.stageCount]).
  static const dictationSubLevelStorage = 'dictation_sub';

  /// 작은 단계로 나누기 전의 받아쓰기 저장 칸(1~5단계). 새로 쓰지 않는다.
  static const legacyDictation = 'dictation';
  static const legacyDictationLevelCount = 5;
  static const word = 'word';
  static const speech = 'speech';

  /// 별관 「1·2학년 어휘」. 표시 단계는 14개(0·1~12·14단계, 13단계는 출제에서 뺌).
  static const annexVocab = 'annex_vocab';

  /// 별관 한글 길의 문장 받아쓰기. 은행은 20단계까지 있으나, 이 길에서는 12단계까지 연다.
  static const sentenceDictation = 'sentence_dictation';

  /// 별관 한글 길에 올리는 문장 받아쓰기 단계 수.
  static const annexSentenceDictationLevelCount = 12;

  static int levelCount(String activity) => switch (activity) {
    concept => 6,
    pronounce => 6,
    dictation => KoreanDictationSubLevels.stageCount,
    dictationSubLevelStorage => KoreanDictationSubLevels.stageCount,
    word => 4,
    speech => 3,
    annexVocab => 14,
    sentenceDictation => annexSentenceDictationLevelCount,
    _ => 0,
  };

  /// 처음부터 열려 있는 마지막 표시 단계. 다른 활동은 1단계, 1·2학년 어휘는 2단계(기초·학교).
  static int initiallyOpenThrough(String activity) => switch (activity) {
    annexVocab => 2,
    _ => levelCount(activity) == 0 ? 0 : 1,
  };

  /// 저장할 때 쓰는 칸 이름. 받아쓰기만 새 칸을 쓴다.
  static String storageId(String activity) =>
      activity == dictation ? dictationSubLevelStorage : activity;
}

/// 활동별로 통과한 가장 높은 단계를 저장한다.
///
/// 보통 1단계는 늘 열려 있고, 한 단계를 [passRatio] 이상 맞히면 다음 단계가 열린다.
/// 「1·2학년 어휘」는 1·2단계가 처음부터 열린다. 통과한 단계는 다시 풀 수 있다.
class KoreanHangulLevelProgress {
  KoreanHangulLevelProgress(this._prefs);

  final SharedPreferences _prefs;

  static const passRatio = 0.8;

  static Future<KoreanHangulLevelProgress> load() async =>
      KoreanHangulLevelProgress(await SharedPreferences.getInstance());

  /// 문항이 없는 단계는 끝까지 보면 통과로 본다.
  static bool passes(int correct, int total) {
    if (total <= 0) return true;
    return correct * 5 >= total * 4;
  }

  Map<String, int> _read() {
    final raw = _prefs.getString(StorageKeys.hangulLevelProgress);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is int) entry.key.toString(): entry.value as int,
      };
    } catch (_) {
      return {};
    }
  }

  Map<String, int> _readPaidUnlocks() {
    final raw = _prefs.getString(StorageKeys.hangulPaidLevelUnlock);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is int) entry.key.toString(): entry.value as int,
      };
    } catch (_) {
      return {};
    }
  }

  /// 통과한 가장 높은 단계. 아직 없으면 0이다.
  int clearedLevel(String activity) {
    final max = KoreanHangulActivity.levelCount(activity);
    final read = _read();
    var stored = read[KoreanHangulActivity.storageId(activity)] ?? 0;
    if (activity == KoreanHangulActivity.dictation) {
      final legacy = _legacyDictationCleared(read);
      if (legacy > stored) stored = legacy;
    }
    return stored.clamp(0, max);
  }

  /// 예전 받아쓰기 X단계 통과 = 작은 단계 X-1 통과.
  int _legacyDictationCleared(Map<String, int> read) {
    final old = (read[KoreanHangulActivity.legacyDictation] ?? 0).clamp(
      0,
      KoreanHangulActivity.legacyDictationLevelCount,
    );
    return KoreanDictationSubLevels.legacyLevelToDisplay(old);
  }

  /// 예전에 열려 있던 받아쓰기 단계(통과로 열린 다음 단계나 별로 연 단계)는
  /// 그 단계의 첫 작은 단계(X-1)까지 계속 열어 둔다.
  int _legacyDictationOpen() {
    const max = KoreanHangulActivity.legacyDictationLevelCount;
    final cleared = (_read()[KoreanHangulActivity.legacyDictation] ?? 0).clamp(
      0,
      max,
    );
    final paid = (_readPaidUnlocks()[KoreanHangulActivity.legacyDictation] ?? 0)
        .clamp(0, max);
    if (cleared == 0 && paid == 0) return 0;
    final open = (cleared + 1).clamp(1, max);
    return KoreanDictationSubLevels.legacyLevelToDisplay(
      open > paid ? open : paid,
    );
  }

  /// 현재 열려 있는 마지막 단계. 처음부터 열린 단계와 통과로 열린 다음 단계는 무료다.
  /// 별로 연 단계는 통과하지 않아도 다시 열어 둔다.
  int openThrough(String activity) {
    final max = KoreanHangulActivity.levelCount(activity);
    if (max == 0) return 0;
    final base = KoreanHangulActivity.initiallyOpenThrough(activity);
    final clearedOpen = (clearedLevel(activity) + 1).clamp(base, max);
    final paidOpen =
        _readPaidUnlocks()[KoreanHangulActivity.storageId(activity)] ?? 0;
    var open = clearedOpen >= paidOpen
        ? clearedOpen
        : paidOpen.clamp(base, max);
    if (activity == KoreanHangulActivity.dictation) {
      final legacyOpen = _legacyDictationOpen().clamp(0, max);
      if (legacyOpen > open) open = legacyOpen;
    }
    return open;
  }

  bool isUnlocked(String activity, int level) =>
      level >= 1 && level <= openThrough(activity);

  /// 다음 단계 하나를 별로 연다. 한 번에 건너뛰어 여러 단계를 열 수는 없다.
  Future<bool> unlockWithStars({
    required String activity,
    required int level,
  }) async {
    final max = KoreanHangulActivity.levelCount(activity);
    if (level < 1 || level > max || isUnlocked(activity, level)) return false;
    if (level > openThrough(activity) + 1) return false;
    final current = _readPaidUnlocks();
    final key = KoreanHangulActivity.storageId(activity);
    if ((current[key] ?? 0) >= level) return false;
    current[key] = level;
    await _prefs.setString(
      StorageKeys.hangulPaidLevelUnlock,
      jsonEncode(current),
    );
    return true;
  }

  /// 결과를 기록하고 이번 판이 통과인지 돌려준다.
  Future<bool> record({
    required String activity,
    required int level,
    required int correct,
    required int total,
  }) async {
    final passed = passes(correct, total);
    if (!passed || !isUnlocked(activity, level)) return passed;
    final current = _read();
    final key = KoreanHangulActivity.storageId(activity);
    if ((current[key] ?? 0) >= level) return true;
    current[key] = level;
    await _prefs.setString(
      StorageKeys.hangulLevelProgress,
      jsonEncode(current),
    );
    return true;
  }
}
