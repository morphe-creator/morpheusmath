import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 비문학 훈련소의 최고 별·오답노트를 privateProgress/nonfiction 문서로 주고받는다.
///
/// 별은 같은 기기의 통합사회·역사 기록과 한 맵에 들어 있으므로
/// `nonfiction|`와 `stagedReading|` 키만 내보내고, 받을 때도 그 키만 더 높은 별로 합친다.
/// 오답은 삭제가 있어, 양쪽 변경 시각이 있으면 더 최근 상태를 쓴다.
abstract final class NonfictionCloudProgress {
  static const int maxEntries = 5000;

  static const String keyPrefix = 'nonfiction|';

  /// 단계별 훈련 별 기록. 같은 비문학 훈련소 문서에 실어 보낸다.
  static const String stagedReadingKeyPrefix = 'stagedReading|';

  /// 데이터 계층이 클라우드 서비스에 직접 의존하지 않도록 사용하는 변경 알림.
  static VoidCallback? onChanged;

  static void notifyChanged() => onChanged?.call();

  static Map<String, dynamic> export(SharedPreferences prefs) {
    final stars = _nonfictionStars(_readAllStars(prefs));
    final wrong = _readWrong(prefs);
    final wrongUpdatedAt = prefs.getString(
      StorageKeys.nonfictionWrongUpdatedAt,
    );
    return <String, dynamic>{
      'stars': Map<String, int>.fromEntries(stars.entries.take(maxEntries)),
      'wrongItems': wrong.take(maxEntries).toList(),
      if (wrongUpdatedAt != null && wrongUpdatedAt.isNotEmpty)
        'wrongUpdatedAt': wrongUpdatedAt,
    };
  }

  static Future<void> mergeRemote(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) async {
    final all = _readAllStars(prefs);
    final incoming = _nonfictionStars(_starsFrom(remote['stars']));
    for (final entry in incoming.entries) {
      final old = all[entry.key];
      if (old == null || entry.value > old) all[entry.key] = entry.value;
    }
    await prefs.setString(StorageKeys.lessonBestStarsV1, jsonEncode(all));
    await _mergeWrong(prefs, remote);
  }

  static bool hasLocalData(SharedPreferences prefs) {
    final data = export(prefs);
    return (data['stars'] as Map).isNotEmpty ||
        (data['wrongItems'] as List).isNotEmpty;
  }

  static bool remoteMatchesLocal(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) {
    final local = export(prefs);
    final localStars = Map<String, int>.from(local['stars'] as Map);
    final localWrong = _wrongKeys(local['wrongItems'] as List);
    final remoteWrong = _wrongKeys(_wrongFrom(remote['wrongItems']));
    return mapEquals(localStars, _nonfictionStars(_starsFrom(remote['stars']))) &&
        setEquals(localWrong, remoteWrong) &&
        local['wrongUpdatedAt'] == remote['wrongUpdatedAt'];
  }

  static Future<void> _mergeWrong(
    SharedPreferences prefs,
    Map<String, dynamic> remote,
  ) async {
    final local = _readWrong(prefs);
    final incoming = _wrongFrom(remote['wrongItems']);
    final localStamp = prefs.getString(StorageKeys.nonfictionWrongUpdatedAt);
    final remoteStamp = remote['wrongUpdatedAt']?.toString();
    final useRemote = _preferRemote(remoteStamp, localStamp);
    final keepLocal = _preferRemote(localStamp, remoteStamp);
    final merged = useRemote
        ? incoming
        : keepLocal
            ? local
            : _mergeWrongLists(local, incoming);
    await prefs.setString(
      StorageKeys.nonfictionWrongPool,
      jsonEncode(merged.take(maxEntries).toList()),
    );
    final stamp = useRemote ? remoteStamp : _newerStamp(localStamp, remoteStamp);
    if (stamp != null && stamp.isNotEmpty) {
      await prefs.setString(StorageKeys.nonfictionWrongUpdatedAt, stamp);
    }
  }

  /// 한쪽만 시각이 있으면 그쪽을 더 최근으로 본다(첫 배포·삭제 복원 방지).
  static bool _preferRemote(String? candidate, String? current) {
    if (candidate == null || candidate.isEmpty) return false;
    if (current == null || current.isEmpty) return true;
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
    final byKey = <String, Map<String, dynamic>>{};
    for (final row in [...a, ...b]) {
      final key = _wrongKey(row);
      if (key.isEmpty) continue;
      final old = byKey[key];
      final oldMs = (old?['savedAtMs'] as num?)?.toInt() ?? 0;
      final newMs = (row['savedAtMs'] as num?)?.toInt() ?? 0;
      if (old == null || newMs >= oldMs) byKey[key] = row;
    }
    return [for (final row in byKey.values.take(maxEntries)) row];
  }

  static String _wrongKey(Map<String, dynamic> row) {
    final explicit = row['key']?.toString() ?? '';
    if (explicit.isNotEmpty) return explicit;
    final unitId = row['unitId']?.toString() ?? '';
    final layer = row['layer']?.toString() ?? '';
    final no = (row['questionNo'] as num?)?.toInt() ?? 0;
    if (unitId.isEmpty) return '';
    return '$unitId|$layer|$no';
  }

  static Set<String> _wrongKeys(List<dynamic> rows) => {
        for (final row in rows)
          if (row is Map) _wrongKey(row.cast<String, dynamic>()),
      }..removeWhere((key) => key.isEmpty);

  static Map<String, int> _readAllStars(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.lessonBestStarsV1);
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      return _starsFrom(jsonDecode(raw));
    } catch (_) {
      return <String, int>{};
    }
  }

  static bool _isNonfictionStarKey(String key) =>
      key.startsWith(keyPrefix) || key.startsWith(stagedReadingKeyPrefix);

  static Map<String, int> _nonfictionStars(Map<String, int> all) => {
        for (final entry in all.entries)
          if (_isNonfictionStarKey(entry.key))
            entry.key: entry.value.clamp(0, 3),
      };

  static List<Map<String, dynamic>> _readWrong(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.nonfictionWrongPool);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      return _wrongFrom(jsonDecode(raw));
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  static List<Map<String, dynamic>> _wrongFrom(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  static Map<String, int> _starsFrom(Object? raw) {
    if (raw is! Map) return <String, int>{};
    final out = <String, int>{};
    for (final entry in raw.entries) {
      final stars = (entry.value as num?)?.toInt();
      if (stars == null) continue;
      out[entry.key.toString()] = stars.clamp(0, 3);
    }
    return out;
  }
}
