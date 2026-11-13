import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 오답 풀 변경 시 테마 화면 갱신
final wordWrongRefreshProvider =
    NotifierProvider<WordWrongRefreshNotifier, int>(
  WordWrongRefreshNotifier.new,
);

class WordWrongRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

final wordWrongRepositoryProvider = Provider<WordWrongRepository>(
  (ref) => WordWrongRepository(ref.watch(sharedPreferencesProvider)),
);

class WordWrongRepository {
  WordWrongRepository(this._prefs);

  static const streakToRemove = 3;

  final SharedPreferences _prefs;

  List<WordWrongRecord> loadAll() {
    final raw = _prefs.getString(StorageKeys.wordWrongPool);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      final records = list
          .map((e) => WordWrongRecord.fromJson(e as Map<String, dynamic>))
          .whereType<WordWrongRecord>()
          .toList();
      return _collapseSameProblems(records);
    } catch (_) {
      return [];
    }
  }

  /// 영어·뜻이 같은 기록은 하나. 연속 정답은 더 적은 쪽을 남겨 방금 틀린 기록이 사라지지 않게 한다.
  List<WordWrongRecord> _collapseSameProblems(List<WordWrongRecord> items) {
    final out = <WordWrongRecord>[];
    final indexByProblem = <String, int>{};
    for (final record in items) {
      final at = indexByProblem[record.problemKey];
      if (at == null) {
        indexByProblem[record.problemKey] = out.length;
        out.add(record);
        continue;
      }
      out[at] = _preferRecord(out[at], record);
    }
    return out;
  }

  WordWrongRecord _preferRecord(WordWrongRecord a, WordWrongRecord b) {
    final preferB = a.themeId == 'practice_test' && b.themeId != 'practice_test';
    final primary = preferB ? b : a;
    final streak = a.correctStreak < b.correctStreak
        ? a.correctStreak
        : b.correctStreak;
    return primary.copyWith(correctStreak: streak);
  }

  int _indexForWord(
    List<WordWrongRecord> items, {
    required String themeId,
    required String en,
  }) {
    final sameTheme = items.indexWhere(
      (r) => r.isSameWord(themeId: themeId, en: en),
    );
    if (sameTheme >= 0) return sameTheme;
    final norm = WordWrongRecord.normalizeToken(en);
    final hits = <int>[
      for (var i = 0; i < items.length; i++)
        if (WordWrongRecord.normalizeToken(items[i].en) == norm) i,
    ];
    if (hits.length == 1) return hits.single;
    return -1;
  }

  Future<void> _save(List<WordWrongRecord> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.wordWrongPool, encoded);
  }

  /// 테마 퀴즈에서 오답 — 같은 단어·뜻이면 추가하지 않고 연속 정답만 되돌린다.
  Future<void> addWrong({
    required String themeId,
    required String en,
    required String ko,
  }) async {
    final items = loadAll();
    final incoming = WordWrongRecord(themeId: themeId, en: en, ko: ko);
    final idx = items.indexWhere((r) => r.isSameProblem(incoming));
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(correctStreak: 0);
    } else {
      items.add(incoming);
    }
    await _save(items);
  }

  /// 오답 풀 퀴즈에서 정답 — streak+1, 3회면 제거
  Future<bool> recordCorrectInWrongPool({
    required String themeId,
    required String en,
  }) async {
    final items = loadAll();
    final idx = _indexForWord(items, themeId: themeId, en: en);
    if (idx < 0) return false;

    final next = items[idx].correctStreak + 1;
    if (next >= streakToRemove) {
      items.removeAt(idx);
    } else {
      items[idx] = items[idx].copyWith(correctStreak: next);
    }
    await _save(items);
    return next >= streakToRemove;
  }

  /// 오답 풀 퀴즈에서 오답 — streak 초기화
  Future<void> recordWrongInWrongPool({
    required String themeId,
    required String en,
  }) async {
    final items = loadAll();
    final idx = _indexForWord(items, themeId: themeId, en: en);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(correctStreak: 0);
    await _save(items);
  }

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.wordWrongPool);
  }

  /// 나의 단어장 전체 삭제 시 — 해당 테마 오답 기록 제거
  Future<int> removeByThemeId(String themeId) async {
    final items = loadAll();
    final before = items.length;
    items.removeWhere((r) => r.themeId == themeId);
    if (items.length == before) return 0;
    await _save(items);
    return before - items.length;
  }

  /// 나의 단어장에서 개별 단어 삭제 시 — en 기준(테마 한정) 오답 제거
  Future<int> removeByThemeAndEnglishWords({
    required String themeId,
    required Iterable<String> englishWords,
  }) async {
    final keys = englishWords
        .map((e) => e.toLowerCase().trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    if (keys.isEmpty) return 0;
    final items = loadAll();
    final before = items.length;
    items.removeWhere(
      (r) =>
          r.themeId == themeId &&
          keys.contains(r.en.toLowerCase().trim()),
    );
    if (items.length == before) return 0;
    await _save(items);
    return before - items.length;
  }

  /// 저장 후 남은 단어 집합과 불일치하는 오답(같은 themeId) 정리
  Future<int> pruneThemeToRemainingWords({
    required String themeId,
    required Iterable<String> remainingEnglishWords,
  }) async {
    final keep = remainingEnglishWords
        .map((e) => e.toLowerCase().trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    final items = loadAll();
    final before = items.length;
    items.removeWhere(
      (r) =>
          r.themeId == themeId &&
          !keep.contains(r.en.toLowerCase().trim()),
    );
    if (items.length == before) return 0;
    await _save(items);
    return before - items.length;
  }
}
