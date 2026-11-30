import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 진단 출발점, 최근 별, 열어 본 단원, 다음에 낼 단원을 기기에 남긴다.
abstract final class StagedReadingPlacementStore {
  static StagedReadingPlacement? loadPlacement(
    SharedPreferences prefs, {
    String field = 'philosophy',
  }) {
    final raw = prefs.getString(StorageKeys.stagedReadingPlacementV1);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      final placement = StagedReadingPlacement.fromJson(decoded);
      if (placement == null || placement.field != field) return null;
      return placement;
    } catch (_) {
      return null;
    }
  }

  static Future<void> savePlacement(
    SharedPreferences prefs,
    StagedReadingPlacement placement,
  ) async {
    await prefs.setString(
      StorageKeys.stagedReadingPlacementV1,
      jsonEncode(placement.toJson()),
    );
    await prefs.setInt(StorageKeys.stagedReadingReviewsSincePlacementV1, 0);
  }

  static int reviewsSincePlacement(SharedPreferences prefs) =>
      prefs.getInt(StorageKeys.stagedReadingReviewsSincePlacementV1) ?? 0;

  static Future<void> _bumpReviewsSincePlacement(SharedPreferences prefs) async {
    final current = reviewsSincePlacement(prefs);
    await prefs.setInt(
      StorageKeys.stagedReadingReviewsSincePlacementV1,
      current + 1,
    );
  }

  static String _dateKey(DateTime value) {
    final mm = value.month.toString().padLeft(2, '0');
    final dd = value.day.toString().padLeft(2, '0');
    return '${value.year}-$mm-$dd';
  }

  static List<String> loadDailyUnitIds(
    SharedPreferences prefs, {
    required String field,
    required DateTime today,
  }) {
    final raw = prefs.getString(StorageKeys.stagedReadingDailyPicksV1);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const [];
      if (decoded['field']?.toString() != field) return const [];
      if (decoded['date']?.toString() != _dateKey(today)) return const [];
      final ids = decoded['unitIds'];
      if (ids is! List) return const [];
      return [
        for (final item in ids)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> saveDailyUnitIds(
    SharedPreferences prefs, {
    required String field,
    required DateTime today,
    required List<String> unitIds,
  }) async {
    await prefs.setString(
      StorageKeys.stagedReadingDailyPicksV1,
      jsonEncode({
        'field': field,
        'date': _dateKey(today),
        'unitIds': unitIds,
      }),
    );
  }

  static Set<String> revealedUnitIds(SharedPreferences prefs) {
    return _stringSet(prefs, StorageKeys.stagedReadingRevealedUnitsV1);
  }

  static Future<void> markRevealed(
    SharedPreferences prefs,
    String unitId,
  ) async {
    final all = revealedUnitIds(prefs)..add(unitId);
    await prefs.setString(
      StorageKeys.stagedReadingRevealedUnitsV1,
      jsonEncode(all.toList()..sort()),
    );
  }

  static bool isRevealed(SharedPreferences prefs, String unitId) =>
      revealedUnitIds(prefs).contains(unitId);

  static List<int> recentStars(
    SharedPreferences prefs, {
    String field = 'philosophy',
    int limit = 6,
  }) {
    final rows = _maps(prefs, StorageKeys.stagedReadingRecentStarsV1);
    final stars = [
      for (final row in rows)
        if (row['field'] == field) (row['stars'] as num?)?.toInt(),
    ].whereType<int>().toList();
    if (stars.length <= limit) return stars;
    return stars.sublist(stars.length - limit);
  }

  static Future<void> recordStars(
    SharedPreferences prefs, {
    required String field,
    required String unitId,
    required int stars,
  }) async {
    final rows = _maps(prefs, StorageKeys.stagedReadingRecentStarsV1);
    rows.add({
      'field': field,
      'unitId': unitId,
      'stars': stars.clamp(0, 3),
    });
    final kept = rows.length > 20 ? rows.sublist(rows.length - 20) : rows;
    await prefs.setString(
      StorageKeys.stagedReadingRecentStarsV1,
      jsonEncode(kept),
    );
    await _bumpReviewsSincePlacement(prefs);
  }

  static String? pendingCueUnitId(SharedPreferences prefs) =>
      prefs.getString(StorageKeys.stagedReadingPendingCueUnitV1);

  static Future<void> savePendingCue(
    SharedPreferences prefs,
    String? unitId,
  ) async {
    if (unitId == null || unitId.isEmpty) {
      await prefs.remove(StorageKeys.stagedReadingPendingCueUnitV1);
      return;
    }
    await prefs.setString(StorageKeys.stagedReadingPendingCueUnitV1, unitId);
  }

  static Set<String> _stringSet(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return {
        for (final item in decoded)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      };
    } catch (_) {
      return <String>{};
    }
  }

  static List<Map<String, dynamic>> _maps(
    SharedPreferences prefs,
    String key,
  ) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return [
        for (final item in decoded)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }
}
