import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';

/// 「낱말 도감」에 모은 항목 id를 저장한다.
class AnnexGrade12VocabAlbum {
  AnnexGrade12VocabAlbum._();

  static Future<Set<String>> loadIds([SharedPreferences? prefs]) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    return decode(store.getString(StorageKeys.annexVocabAlbum));
  }

  static Set<String> decode(String? raw) {
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return {
        for (final item in decoded)
          if (item is String && item.isNotEmpty) item,
      };
    } catch (_) {
      return <String>{};
    }
  }

  /// 새로 모은 id를 더하고, 저장 후 전체 집합을 돌려준다.
  static Future<Set<String>> add(
    Iterable<String> ids, {
    SharedPreferences? prefs,
  }) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    final all = await loadIds(store);
    final before = all.length;
    all.addAll(ids.where((id) => id.isNotEmpty));
    if (all.length != before) {
      await store.setString(
        StorageKeys.annexVocabAlbum,
        jsonEncode(all.toList()..sort()),
      );
    }
    return all;
  }

  static int collectedInLevel(int levelNumber, Set<String> ids) {
    return AnnexGrade12Vocab.questionEntries(levelNumber)
        .where((entry) => ids.contains(entry.id))
        .length;
  }
}
