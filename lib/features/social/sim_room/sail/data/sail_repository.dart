/// 저장소: SharedPreferences에 `social_sim_sail_v1:` 접두사로만 저장해요.
/// 다른 학습 진도 키는 읽지도 쓰지도 않아요.
library;

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sail_models.dart';
import '../domain/sail_types.dart';

class SailBestRecord {
  const SailBestRecord({required this.profit, required this.grade, required this.seasonNo, required this.atMs});
  final int profit;
  final String grade;
  final int seasonNo;
  final int atMs;

  Map<String, dynamic> toJson() => {'p': profit, 'g': grade, 's': seasonNo, 'a': atMs};
  factory SailBestRecord.fromJson(Map<String, dynamic> j) => SailBestRecord(
        profit: (j['p'] as num).toInt(),
        grade: j['g'] as String,
        seasonNo: (j['s'] as num).toInt(),
        atMs: (j['a'] as num).toInt(),
      );
}

class SailRepository {
  SailRepository(this.prefs);
  final SharedPreferences prefs;

  static const String stateKey = '${kSailKeyPrefix}state';
  static const String bestKey = '${kSailKeyPrefix}best';
  static const String historyKey = '${kSailKeyPrefix}history';

  /// 해석하지 못한 저장 원본을 보관하는 키(가장 최근 손상본).
  static const String corruptBackupKey = '${kSailKeyPrefix}state_corrupt_backup';

  /// 마지막 [load]에서 저장된 문자열이 있었지만 해석하지 못했으면 true.
  /// 화면은 이 값을 보고 학생에게 안내해요.
  bool lastLoadCorrupt = false;

  SailState? load() {
    lastLoadCorrupt = false;
    final String? raw;
    try {
      raw = prefs.getString(stateKey);
    } catch (_) {
      // 문자열 키에 다른 형식이 들어가 읽기 자체가 실패한 경우.
      lastLoadCorrupt = true;
      return null;
    }
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) throw const FormatException('save is not an object');
      return SailState.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      // 손상된 원본은 새 게임이 덮어쓰기 전에 별도 키에 보존해요.
      lastLoadCorrupt = true;
      unawaited(_preserveCorrupt(raw));
      return null;
    }
  }

  Future<void> _preserveCorrupt(String raw) async {
    try {
      await prefs.setString(corruptBackupKey, raw);
    } catch (_) {
      // 백업 저장이 실패해도 게임 진입은 막지 않아요.
    }
  }

  /// 보존해 둔 손상 저장 원본(없으면 null).
  String? corruptBackup() {
    try {
      return prefs.getString(corruptBackupKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(SailState s) => prefs.setString(stateKey, jsonEncode(s.toJson()));

  /// 현재 진행 중인 항해만 지운다. 최고 기록·시즌 기록·소리 설정은 보존한다.
  Future<void> resetCurrentGame() => prefs.remove(stateKey);

  SailBestRecord? best() {
    final raw = prefs.getString(bestKey);
    if (raw == null) return null;
    try {
      return SailBestRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  /// 더 좋은 기록이면 저장하고 true.
  Future<bool> submitBest(SailBestRecord r) async {
    final b = best();
    if (b != null && b.profit >= r.profit) return false;
    await prefs.setString(bestKey, jsonEncode(r.toJson()));
    return true;
  }

  /// 지난 시즌 성적(최근 10개).
  List<SailBestRecord> history() {
    final List<String> raw;
    try {
      raw = prefs.getStringList(historyKey) ?? const [];
    } catch (_) {
      return const [];
    }
    final out = <SailBestRecord>[];
    for (final s in raw) {
      // 한 줄이 손상돼도 나머지 기록은 그대로 보여 줘요.
      try {
        final decoded = jsonDecode(s);
        if (decoded is! Map) continue;
        out.add(SailBestRecord.fromJson(Map<String, dynamic>.from(decoded)));
      } catch (_) {
        continue;
      }
    }
    return out;
  }

  Future<void> addHistory(SailBestRecord r) async {
    final stored = prefs.getStringList(historyKey) ?? const <String>[];
    final recorded = stored.any((raw) {
      try {
        final prior = SailBestRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        return prior.seasonNo == r.seasonNo && prior.atMs == r.atMs;
      } on FormatException {
        return false;
      } on TypeError {
        return false;
      }
    });
    if (recorded) return;
    final list = [...stored, jsonEncode(r.toJson())];
    while (list.length > 10) {
      list.removeAt(0);
    }
    await prefs.setStringList(historyKey, list);
  }
}
