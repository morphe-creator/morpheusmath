/// 저장소: SharedPreferences에 `social_sim_sail_v1:` 접두사로만 저장해요.
/// 다른 학습 진도 키는 읽지도 쓰지도 않아요.
library;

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

  SailState? load() {
    final raw = prefs.getString(stateKey);
    if (raw == null) return null;
    try {
      return SailState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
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
    final raw = prefs.getStringList(historyKey) ?? const [];
    return [
      for (final s in raw) SailBestRecord.fromJson(jsonDecode(s) as Map<String, dynamic>),
    ];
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
