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
      return list
          .map((e) => WordWrongRecord.fromJson(e as Map<String, dynamic>))
          .whereType<WordWrongRecord>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<WordWrongRecord> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.wordWrongPool, encoded);
  }

  /// 테마 퀴즈에서 오답 — 풀에 추가(또는 연속 정답 streak 초기화)
  Future<void> addWrong({
    required String themeId,
    required String en,
    required String ko,
  }) async {
    final items = loadAll();
    final key = '$themeId::$en';
    final idx = items.indexWhere((r) => r.key == key);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(correctStreak: 0);
    } else {
      items.add(WordWrongRecord(themeId: themeId, en: en, ko: ko));
    }
    await _save(items);
  }

  /// 오답 풀 퀴즈에서 정답 — streak+1, 3회면 제거
  Future<bool> recordCorrectInWrongPool({
    required String themeId,
    required String en,
  }) async {
    final items = loadAll();
    final key = '$themeId::$en';
    final idx = items.indexWhere((r) => r.key == key);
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
    final key = '$themeId::$en';
    final idx = items.indexWhere((r) => r.key == key);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(correctStreak: 0);
    await _save(items);
  }

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.wordWrongPool);
  }
}
