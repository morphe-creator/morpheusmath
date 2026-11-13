import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 국어 어휘훈련소의 로컬 기록을 계정 전용 문서로 변환하고 병합한다.
///
/// 별·학습한 낱말은 손실을 막기 위해 합치고, 삭제가 가능한 오답·즐겨찾기는
/// 양쪽에 변경 시각이 있을 때 더 최근 상태를 사용한다.
abstract final class KoreanVocabularyCloudProgress {
  static const int maxEntries = 5000;

  /// 데이터 계층이 클라우드 서비스에 직접 의존하지 않도록 사용하는 변경 알림.
  static VoidCallback? onChanged;

  static void notifyChanged() => onChanged?.call();

  static Map<String, dynamic> export(SharedPreferences prefs) {
    final stars = _readStars(prefs);
    final learned = _readStringList(prefs, StorageKeys.koreanVocabLearned);
    final favorites = _readStringList(prefs, StorageKeys.koreanVocabFavorites);
    final wrong = _readWrong(prefs);
    final wrongUpdatedAt = prefs.getString(
      StorageKeys.koreanVocabWrongUpdatedAt,
    );
    final favoritesUpdatedAt = prefs.getString(
      StorageKeys.koreanVocabFavoritesUpdatedAt,
    );
    return <String, dynamic>{
      'stars': Map<String, int>.fromEntries(stars.entries.take(maxEntries)),
      'learnedIds': learned.take(maxEntries).toList(),
      'wrongItems': wrong.take(maxEntries).toList(),
      'favoriteIds': favorites.take(maxEntries).toList(),
      if (wrongUpdatedAt != null && wrongUpdatedAt.isNotEmpty)
        'wrongUpdatedAt': wrongUpdatedAt,
      if (favoritesUpdatedAt != null && favoritesUpdatedAt.isNotEmpty)
        'favoritesUpdatedAt': favoritesUpdatedAt,
    };
  }

  static Future<void> mergeRemote(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) async {
    final localStars = _readStars(prefs);
    final remoteStars = _starsFrom(remote['stars']);
    for (final entry in remoteStars.entries) {
      final old = localStars[entry.key];
      if (old == null || entry.value > old) localStars[entry.key] = entry.value;
    }
    await prefs.setString(
      StorageKeys.koreanVocabStars,
      jsonEncode(
        Map<String, int>.fromEntries(localStars.entries.take(maxEntries)),
      ),
    );

    final learned = <String>{
      ..._readStringList(prefs, StorageKeys.koreanVocabLearned),
      ..._stringsFrom(remote['learnedIds']),
    }.take(maxEntries).toList();
    await prefs.setString(StorageKeys.koreanVocabLearned, jsonEncode(learned));

    await _mergeWrong(prefs, remote);
    await _mergeFavorites(prefs, remote);
  }

  /// 전용 문서가 없던 구버전 계정의 공개 요약을 최소한의 별 기록으로 복구한다.
  static Future<void> mergePublicFallback(
    SharedPreferences prefs,
    List<RecentLevelEntry> entries,
  ) async {
    final stars = _readStars(prefs);
    for (final entry in entries) {
      final score = entry.score;
      if (entry.levelId.isEmpty || score == null) continue;
      final restored = (score.clamp(0, 100) * 3 / 100).round().clamp(0, 3);
      final old = stars[entry.levelId];
      if (old == null || restored > old) stars[entry.levelId] = restored;
    }
    await prefs.setString(
      StorageKeys.koreanVocabStars,
      jsonEncode(Map<String, int>.fromEntries(stars.entries.take(maxEntries))),
    );
  }

  static SubjectProgress summary(SharedPreferences prefs) {
    final stars = _readStars(prefs);
    final rows = stars.entries.toList()
      ..sort((a, b) {
        final byStars = b.value.compareTo(a.value);
        return byStars != 0 ? byStars : a.key.compareTo(b.key);
      });
    int scoreOf(int value) => (value.clamp(0, 3) * 100 / 3).round();
    return SubjectProgress(
      levelsCompleted: rows.length,
      bestAvgScore: rows.isEmpty
          ? 0
          : (rows.fold<int>(0, (sum, row) => sum + scoreOf(row.value)) /
                    rows.length)
                .round(),
      recentLevels: [
        for (final row in rows.take(50))
          RecentLevelEntry(levelId: row.key, score: scoreOf(row.value)),
      ],
    );
  }

  static bool hasLocalData(SharedPreferences prefs) {
    final data = export(prefs);
    return (data['stars'] as Map).isNotEmpty ||
        (data['learnedIds'] as List).isNotEmpty ||
        (data['wrongItems'] as List).isNotEmpty ||
        (data['favoriteIds'] as List).isNotEmpty;
  }

  /// 병합 뒤 로컬 전체 기록이 서버 문서와 같은지 확인한다.
  static bool remoteMatchesLocal(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) {
    final local = export(prefs);
    final localStars = Map<String, int>.from(local['stars'] as Map);
    final localLearned = Set<String>.from(local['learnedIds'] as List);
    final localFavorites = Set<String>.from(local['favoriteIds'] as List);
    final localWrong = <String, int>{
      for (final row in local['wrongItems'] as List)
        if (row is Map)
          row['id'].toString(): (row['streak'] as num?)?.toInt() ?? 0,
    };
    final remoteWrong = <String, int>{
      for (final row in _wrongFrom(remote['wrongItems']))
        row['id'].toString(): (row['streak'] as num?)?.toInt() ?? 0,
    };
    return mapEquals(localStars, _starsFrom(remote['stars'])) &&
        setEquals(
          localLearned,
          Set<String>.from(_stringsFrom(remote['learnedIds'])),
        ) &&
        mapEquals(localWrong, remoteWrong) &&
        setEquals(
          localFavorites,
          Set<String>.from(_stringsFrom(remote['favoriteIds'])),
        ) &&
        local['wrongUpdatedAt'] == remote['wrongUpdatedAt'] &&
        local['favoritesUpdatedAt'] == remote['favoritesUpdatedAt'];
  }

  static Future<void> _mergeWrong(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) async {
    final local = _readWrong(prefs);
    final incoming = _wrongFrom(remote['wrongItems']);
    final localStamp = prefs.getString(StorageKeys.koreanVocabWrongUpdatedAt);
    final remoteStamp = remote['wrongUpdatedAt']?.toString();
    final useRemote = _isStrictlyNewer(remoteStamp, localStamp);
    final keepLocal = _isStrictlyNewer(localStamp, remoteStamp);
    final merged = useRemote
        ? incoming
        : keepLocal
        ? local
        : _mergeWrongLists(local, incoming);
    await prefs.setString(
      StorageKeys.koreanVocabWrong,
      jsonEncode(merged.take(maxEntries).toList()),
    );
    final stamp = useRemote
        ? remoteStamp
        : _newerStamp(localStamp, remoteStamp);
    if (stamp != null && stamp.isNotEmpty) {
      await prefs.setString(StorageKeys.koreanVocabWrongUpdatedAt, stamp);
    }
  }

  static Future<void> _mergeFavorites(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) async {
    final local = _readStringList(prefs, StorageKeys.koreanVocabFavorites);
    final incoming = _stringsFrom(remote['favoriteIds']);
    final localStamp = prefs.getString(
      StorageKeys.koreanVocabFavoritesUpdatedAt,
    );
    final remoteStamp = remote['favoritesUpdatedAt']?.toString();
    final useRemote = _isStrictlyNewer(remoteStamp, localStamp);
    final keepLocal = _isStrictlyNewer(localStamp, remoteStamp);
    final merged = useRemote
        ? incoming
        : keepLocal
        ? local
        : <String>{...local, ...incoming}.take(maxEntries).toList();
    await prefs.setString(
      StorageKeys.koreanVocabFavorites,
      jsonEncode(merged.take(maxEntries).toList()),
    );
    final stamp = useRemote
        ? remoteStamp
        : _newerStamp(localStamp, remoteStamp);
    if (stamp != null && stamp.isNotEmpty) {
      await prefs.setString(StorageKeys.koreanVocabFavoritesUpdatedAt, stamp);
    }
  }

  static bool _isStrictlyNewer(String? candidate, String? current) {
    if (candidate == null || current == null) return false;
    final a = DateTime.tryParse(candidate);
    final b = DateTime.tryParse(current);
    return a != null && b != null && a.isAfter(b);
  }

  static String? _newerStamp(String? a, String? b) {
    if (a == null || a.isEmpty) return b;
    if (b == null || b.isEmpty) return a;
    final da = DateTime.tryParse(a);
    final db = DateTime.tryParse(b);
    if (da == null) return b;
    if (db == null) return a;
    return da.isAfter(db) ? a : b;
  }

  static List<Map<String, dynamic>> _mergeWrongLists(
    List<Map<String, dynamic>> a,
    List<Map<String, dynamic>> b,
  ) {
    final byId = <String, int>{};
    for (final row in [...a, ...b]) {
      final id = row['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final streak = (row['streak'] as num?)?.toInt() ?? 0;
      final old = byId[id];
      if (old == null || streak > old) byId[id] = streak;
    }
    return [
      for (final entry in byId.entries.take(maxEntries))
        {'id': entry.key, 'streak': entry.value},
    ];
  }

  static Map<String, int> _readStars(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.koreanVocabStars);
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      return _starsFrom(jsonDecode(raw));
    } catch (_) {
      return <String, int>{};
    }
  }

  static Map<String, int> _starsFrom(Object? raw) {
    if (raw is! Map) return <String, int>{};
    final out = <String, int>{};
    for (final entry in raw.entries) {
      final id = entry.key.toString();
      final value = entry.value is num
          ? (entry.value as num).toInt()
          : int.tryParse('${entry.value}');
      if (id.isEmpty || value == null) continue;
      out[id] = value.clamp(0, 3);
      if (out.length >= maxEntries) break;
    }
    return out;
  }

  static List<String> _readStringList(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <String>[];
    try {
      return _stringsFrom(jsonDecode(raw));
    } catch (_) {
      return <String>[];
    }
  }

  static List<String> _stringsFrom(Object? raw) {
    if (raw is! List) return <String>[];
    return <String>{
      for (final value in raw)
        if (value is String && value.isNotEmpty) value,
    }.take(maxEntries).toList();
  }

  static List<Map<String, dynamic>> _readWrong(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.koreanVocabWrong);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      return _wrongFrom(jsonDecode(raw));
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  static List<Map<String, dynamic>> _wrongFrom(Object? raw) {
    if (raw is! List) return <Map<String, dynamic>>[];
    final out = <Map<String, dynamic>>[];
    for (final value in raw) {
      if (value is! Map) continue;
      final id = value['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      out.add({
        'id': id,
        'streak': ((value['streak'] as num?)?.toInt() ?? 0).clamp(0, 3),
      });
      if (out.length >= maxEntries) break;
    }
    return out;
  }
}
