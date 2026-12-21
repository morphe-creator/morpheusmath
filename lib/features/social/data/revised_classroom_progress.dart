import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exact classroom progress, not public summaries, wallet or purchase data.
/// Lives inside the already owner-only school.records document. The score
/// field also lets older clients carry a record through their legacy merge.
abstract final class RevisedClassroomProgress {
  static const section = '__revised_classroom_v1';
  static const elementaryScience = 'elem_science_progress_v1';

  static final _scalar = RegExp(
    r'^(?:(?:elem_social_v1|mid_social_v1):[^:]{1,80}:(?:concept|set[1-4]|act|bonus|math\d{1,2}|node:[^:]{1,80})|(?:high_soc_v2|high_sci_v2):[^:]{1,80}:done|mid_sci_v2_u\d{2}:done|high_is_c[12]_u\d{2}:(?:concept|set[12]|game)|classroom_result_v1:(?:social|science|tech_home|second_language):[A-Za-z0-9_-]{1,80}:[A-Za-z0-9_]{1,40})$',
  );
  static final _mastery = RegExp(
    r'^(?:socialInt1|socialInt2)\|INT[12]-[A-Za-z0-9_-]{1,60}\|[A-Za-z0-9_]{1,30}$',
  );
  static final _science = RegExp(
    r'^[A-Za-z0-9_-]{1,80}:(?:concept|game|check|tree:[A-Za-z0-9_:-]{1,80})$',
  );
  static final _info = RegExp(
    r'^[A-Za-z0-9_-]{1,80}/(?:concept|ox|evidence|practicalOne|practicalTwo|practicalTwo-orb)$',
  );
  static bool isSessionKey(String key) =>
      !key.contains('__uid_') &&
      (_scalar.hasMatch(key) ||
          key == elementaryScience ||
          key == 'mid_social_v1:midsoc_progress_v2');

  static String? _infoPrefix(SharedPreferences prefs) {
    final uid = prefs.getString(StorageKeys.progressOwnerUid)?.trim();
    return uid == null || uid.isEmpty
        ? null
        : 'informatics_progress_v1/${Uri.encodeComponent(uid)}/';
  }

  static String _key(String subject, String unit, String part) =>
      'classroom_result_v1:$subject:$unit:$part';

  static Future<void> record(
    SharedPreferences prefs, {
    required String subject,
    required String unit,
    required String part,
    required int correct,
    required int total,
  }) async {
    final key = _key(subject, unit, part);
    if (!_scalar.hasMatch(key) ||
        total <= 0 ||
        correct < 0 ||
        correct > total) {
      return;
    }
    // 0% is a valid completion. Keep the higher score on re-attempt.
    final score = (correct * 100 / total).round();
    final old = prefs.getInt(key);
    if (old == null || score > old) await prefs.setInt(key, score);
  }

  static Map<String, dynamic> _jsonMap(SharedPreferences prefs, String key) {
    try {
      final decoded = jsonDecode(prefs.getString(key) ?? '{}');
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }

  static int? _rank(Object? value) {
    if (value == true) return 1;
    if (value is int && value >= 0 && value <= 10000) return value;
    if (value is String && value.length <= 12) {
      final parts = value.split('/');
      if (parts.length != 2) return null;
      final n = int.tryParse(parts[0]);
      final d = int.tryParse(parts[1]);
      if (n != null && d != null && d > 0 && d <= 10000 && n >= 0 && n <= d) {
        return (n * 100000000 ~/ d);
      }
    }
    return null;
  }

  static Map<String, dynamic> export(SharedPreferences prefs) {
    final result = <String, dynamic>{};
    void add(String key, Object? value) {
      final score = _rank(value);
      if (score != null) result[key] = {'score': score, 'value': value};
    }

    final info = _infoPrefix(prefs);
    for (final key in prefs.getKeys()) {
      if (isSessionKey(key) &&
          key != elementaryScience &&
          key != 'mid_social_v1:midsoc_progress_v2') {
        add(key, prefs.get(key));
      } else if (info != null && key.startsWith(info)) {
        final suffix = key.substring(info.length);
        if (_info.hasMatch(suffix)) add('info|$suffix', prefs.get(key));
      }
    }
    for (final e in _jsonMap(prefs, StorageKeys.lessonBestStarsV1).entries) {
      if (_mastery.hasMatch(e.key) &&
          e.value is int &&
          e.value >= 0 &&
          e.value <= 3) {
        add('mastery|${e.key}', e.value);
      }
    }
    for (final e in _jsonMap(prefs, elementaryScience).entries) {
      if (_science.hasMatch(e.key) &&
          e.value is int &&
          e.value >= 0 &&
          e.value <= 3) {
        add('elementaryScience|${e.key}', e.value);
      }
    }
    return result;
  }

  static Object? _recordValue(Object? record) =>
      record is Map ? record['value'] : null;

  /// Used inside the Firestore transaction; retries preserve the higher
  /// value even if two devices save at the same time.
  static Map<String, dynamic> mergeRecords(
    Object? remote,
    Map<String, dynamic> local,
  ) {
    final out = {if (remote is Map<String, dynamic>) ...remote};
    for (final e in local.entries) {
      final incoming = _rank(_recordValue(e.value));
      if (incoming != null &&
          incoming > (_rank(_recordValue(out[e.key])) ?? -1)) {
        out[e.key] = e.value;
      }
    }
    return out;
  }

  static Future<void> restore(SharedPreferences prefs, Object? records) async {
    if (records is! Map) return;
    final mastery = _jsonMap(prefs, StorageKeys.lessonBestStarsV1);
    final science = _jsonMap(prefs, elementaryScience);
    var masteryChanged = false;
    var scienceChanged = false;
    final info = _infoPrefix(prefs);
    for (final e in records.entries) {
      final key = e.key;
      if (key is! String || key.contains('__uid_')) continue;
      final value = _recordValue(e.value);
      final rank = _rank(value);
      if (rank == null) continue;
      if (key.startsWith('mastery|')) {
        final suffix = key.substring(8);
        if (_mastery.hasMatch(suffix) &&
            value is int &&
            value <= 3 &&
            rank > (_rank(mastery[suffix]) ?? -1)) {
          mastery[suffix] = value;
          masteryChanged = true;
        }
      } else if (key.startsWith('elementaryScience|')) {
        final suffix = key.substring('elementaryScience|'.length);
        if (_science.hasMatch(suffix) &&
            value is int &&
            value <= 3 &&
            rank > (_rank(science[suffix]) ?? -1)) {
          science[suffix] = value;
          scienceChanged = true;
        }
      } else if (_scalar.hasMatch(key)) {
        final isBool =
            key.endsWith(':concept') &&
                !key.startsWith('classroom_result_v1:') ||
            key.contains(':node:') ||
            RegExp(r':math\d{1,2}$').hasMatch(key);
        if ((isBool ? value == true : value is int) &&
            rank > (_rank(prefs.get(key)) ?? -1)) {
          if (value is bool) {
            await prefs.setBool(key, value);
          } else if (value is int) {
            await prefs.setInt(key, value);
          }
        }
      } else if (info != null && key.startsWith('info|')) {
        final suffix = key.substring(5);
        if (!_info.hasMatch(suffix)) continue;
        final target = '$info$suffix';
        final isBool =
            suffix.endsWith('/concept') || suffix.endsWith('/practicalTwo-orb');
        if ((isBool ? value == true : value is String) &&
            rank > (_rank(prefs.get(target)) ?? -1)) {
          if (value is bool) {
            await prefs.setBool(target, value);
          } else if (value is String) {
            await prefs.setString(target, value);
          }
        }
      }
    }
    if (masteryChanged) {
      await prefs.setString(StorageKeys.lessonBestStarsV1, jsonEncode(mastery));
    }
    if (scienceChanged) {
      await prefs.setString(elementaryScience, jsonEncode(science));
    }
  }
}
