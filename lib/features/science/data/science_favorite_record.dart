import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final scienceFavoriteRecordProvider = Provider<ScienceFavoriteRecord>(
  (ref) => ScienceFavoriteRecord(ref.watch(sharedPreferencesProvider)),
);

/// 다시 보기(즐겨찾기)에 담기는 항목의 종류.
enum ScienceFavoriteType {
  shortCheck('짧은 점검'),
  statement('O/X 지문'),
  practice('연습 문항'),
  exam('실전 문항'),
  advanced('심화 문항'),
  figure('그림'),
  other('기타');

  const ScienceFavoriteType(this.labelKo);

  final String labelKo;
}

final _practiceIdPattern = RegExp(r'-PM\d+$');
final _examIdPattern = RegExp(r'-X\d+$');
final _advancedIdPattern = RegExp(r'-A\d+$');

/// 저장된 종류가 없는 예전 즐겨찾기는 id 모양으로 종류를 짐작한다.
ScienceFavoriteType scienceFavoriteTypeOfId(String id) {
  if (id.contains('-SC-')) return ScienceFavoriteType.shortCheck;
  if (id.startsWith('ST-')) return ScienceFavoriteType.statement;
  if (id.startsWith('FG-')) return ScienceFavoriteType.figure;
  if (_practiceIdPattern.hasMatch(id)) return ScienceFavoriteType.practice;
  if (_examIdPattern.hasMatch(id)) return ScienceFavoriteType.exam;
  if (_advancedIdPattern.hasMatch(id)) return ScienceFavoriteType.advanced;
  return ScienceFavoriteType.other;
}

/// O/X, 실전 문항, 짧은 점검이 함께 쓰는 기기 내 다시 보기 목록.
///
/// id 목록(`science_favorites_v1`)은 예전 그대로 두고, 종류는 따로
/// (`science_favorite_types_v1`, id → 종류 이름) 저장한다. 종류가 없거나 알 수 없는
/// 값이면 [scienceFavoriteTypeOfId]로 짐작하므로 예전 기록도 그대로 쓰인다.
class ScienceFavoriteRecord {
  ScienceFavoriteRecord(this._prefs);

  static const typesKey = 'science_favorite_types_v1';

  final SharedPreferences _prefs;

  Set<String> all() =>
      _prefs.getStringList(StorageKeys.scienceFavorites)?.toSet() ?? <String>{};

  bool isFavorite(String id) => all().contains(id);

  Map<String, String> _storedTypes() {
    final raw = _prefs.getString(typesKey);
    if (raw == null || raw.isEmpty) return <String, String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, String>{};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
      };
    } catch (_) {
      return <String, String>{};
    }
  }

  /// 저장된 종류, 없으면 id로 짐작한 종류.
  ScienceFavoriteType typeOf(String id) {
    final stored = _storedTypes()[id];
    if (stored != null) {
      for (final type in ScienceFavoriteType.values) {
        if (type.name == stored) return type;
      }
    }
    return scienceFavoriteTypeOfId(id);
  }

  /// 종류별로 묶은 즐겨찾기 id(종류 순서, 종류 안은 id 순).
  Map<ScienceFavoriteType, List<String>> byType() {
    final ids = all().toList()..sort();
    final out = <ScienceFavoriteType, List<String>>{};
    for (final id in ids) {
      out.putIfAbsent(typeOf(id), () => <String>[]).add(id);
    }
    return {
      for (final type in ScienceFavoriteType.values)
        if (out.containsKey(type)) type: out[type]!,
    };
  }

  Future<bool> add(String id, {ScienceFavoriteType? type}) async {
    final ids = all();
    final changed = ids.add(id);
    if (changed) await _write(ids);
    await _rememberType(id, type);
    return changed;
  }

  Future<bool> toggle(String id, {ScienceFavoriteType? type}) async {
    final ids = all();
    final selected = ids.contains(id);
    if (selected) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    await _write(ids);
    if (selected) {
      await _forgetType(id);
    } else {
      await _rememberType(id, type);
    }
    return !selected;
  }

  Future<void> _write(Set<String> ids) async {
    final sorted = ids.toList()..sort();
    await _prefs.setStringList(StorageKeys.scienceFavorites, sorted);
  }

  Future<void> _rememberType(String id, ScienceFavoriteType? type) async {
    final types = _storedTypes();
    final value = (type ?? scienceFavoriteTypeOfId(id)).name;
    if (types[id] == value) return;
    types[id] = value;
    await _prefs.setString(typesKey, jsonEncode(types));
  }

  Future<void> _forgetType(String id) async {
    final types = _storedTypes();
    if (types.remove(id) == null) return;
    await _prefs.setString(typesKey, jsonEncode(types));
  }
}
