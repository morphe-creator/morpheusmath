import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_cloud_progress.dart';

/// 국어 어휘훈련소에서 본 낱말과 틀린 낱말.
///
/// 한글 오답노트, 수학 오답노트, 영단어 오답과 키를 나누어 둔다.
/// 오답노트에서 같은 낱말을 연속 3번 맞히면 목록에서 뺀다.
class KoreanVocabularyStudyRecord {
  KoreanVocabularyStudyRecord(this._prefs);

  static const streakToClear = 3;

  final SharedPreferences _prefs;

  static Future<KoreanVocabularyStudyRecord?> open() async {
    try {
      return KoreanVocabularyStudyRecord(await SharedPreferences.getInstance());
    } catch (error, stackTrace) {
      debugPrint('KoreanVocabularyStudyRecord: $error\n$stackTrace');
      return null;
    }
  }

  static Future<void> markSeen(String id) async {
    final note = await open();
    if (note == null) return;
    await note.addSeen(id);
  }

  static Future<void> markWrong(String id) async {
    final note = await open();
    if (note == null) return;
    await note.addWrong(id);
  }

  static Future<bool> markCorrect(String id) async {
    final note = await open();
    if (note == null) return false;
    return note.addCorrect(id);
  }

  static Future<bool> toggleFavorite(String id) async {
    final note = await open();
    if (note == null) return false;
    return note.toggleFavoriteValue(id);
  }

  List<String> learnedIds() => _readIds(StorageKeys.koreanVocabLearned);

  List<String> favoriteIds() => _readIds(StorageKeys.koreanVocabFavorites);

  bool isFavorite(String id) => favoriteIds().contains(id);

  /// 즐겨찾기 상태를 바꾸고, 변경 후 즐겨찾기 여부를 반환한다.
  Future<bool> toggleFavoriteValue(String id) async {
    if (id.isEmpty) return false;
    final ids = favoriteIds();
    final index = ids.indexOf(id);
    final nowFavorite = index < 0;
    if (nowFavorite) {
      ids.add(id);
    } else {
      ids.removeAt(index);
    }
    await _prefs.setString(StorageKeys.koreanVocabFavorites, jsonEncode(ids));
    await _prefs.setString(
      StorageKeys.koreanVocabFavoritesUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
    KoreanVocabularyCloudProgress.notifyChanged();
    return nowFavorite;
  }

  List<({String id, int streak})> wrongItems() {
    final raw = _prefs.getString(StorageKeys.koreanVocabWrong);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final row in decoded)
        if (row is Map &&
            row['id'] is String &&
            (row['id'] as String).isNotEmpty)
          (
            id: row['id'] as String,
            streak: row['streak'] is int ? row['streak'] as int : 0,
          ),
    ];
  }

  List<String> wrongIds() => [for (final item in wrongItems()) item.id];

  Future<void> addSeen(String id) async {
    if (id.isEmpty) return;
    final ids = learnedIds();
    if (ids.contains(id)) return;
    ids.add(id);
    await _prefs.setString(StorageKeys.koreanVocabLearned, jsonEncode(ids));
    KoreanVocabularyCloudProgress.notifyChanged();
  }

  Future<void> addWrong(String id) async {
    if (id.isEmpty) return;
    final items = [...wrongItems()];
    final index = items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      items[index] = (id: id, streak: 0);
    } else {
      items.add((id: id, streak: 0));
    }
    await _saveWrong(items);
    await addSeen(id);
  }

  /// 맞힌 뒤. 오답노트에 있으면 연속 횟수를 올리고, 3번이면 빼면서 true.
  Future<bool> addCorrect(String id) async {
    await addSeen(id);
    if (id.isEmpty) return false;
    final items = [...wrongItems()];
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) return false;
    final next = items[index].streak + 1;
    if (next >= streakToClear) {
      items.removeAt(index);
      await _saveWrong(items);
      return true;
    }
    items[index] = (id: id, streak: next);
    await _saveWrong(items);
    return false;
  }

  List<String> _readIds(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return [
      for (final row in decoded)
        if (row is String && row.isNotEmpty) row,
    ];
  }

  Future<void> _saveWrong(List<({String id, int streak})> items) async {
    await _prefs.setString(
      StorageKeys.koreanVocabWrong,
      jsonEncode([
        for (final item in items) {'id': item.id, 'streak': item.streak},
      ]),
    );
    await _prefs.setString(
      StorageKeys.koreanVocabWrongUpdatedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
    KoreanVocabularyCloudProgress.notifyChanged();
  }
}
