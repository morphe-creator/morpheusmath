import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:shared_preferences/shared_preferences.dart';

final functionDefinitionProgressProvider =
    Provider<FunctionDefinitionProgressStore>(
      (ref) =>
          FunctionDefinitionProgressStore(ref.watch(sharedPreferencesProvider)),
    );

class FunctionDefinitionProgressStore {
  FunctionDefinitionProgressStore(this._prefs);

  final SharedPreferences _prefs;

  Map<String, dynamic> _readAll() {
    final raw = _prefs.getString(StorageKeys.mathTypeRounds);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {}
    return {};
  }

  Map<String, FunctionTypeScore> read(String levelId) {
    final level = _readAll()[levelId];
    if (level is! Map) return {};
    final out = <String, FunctionTypeScore>{};
    for (final entry in level.entries) {
      final score = FunctionTypeScore.fromJson(entry.value);
      if (score != null) out[entry.key.toString()] = score;
    }
    return out;
  }

  /// 이번 회의 유형별 맞은 개수를 기존 통과 기록과 합친다. 통과는 지우지 않는다.
  Map<String, FunctionTypeScore> merge(
    String levelId,
    Map<String, ({int correct, int total})> rounds,
  ) {
    final next = Map<String, FunctionTypeScore>.from(read(levelId));
    for (final entry in rounds.entries) {
      final previous = next[entry.key];
      next[entry.key] =
          (previous ??
                  const FunctionTypeScore(correct: 0, total: 0, passed: false))
              .mergeRound(entry.value.correct, entry.value.total);
    }
    return next;
  }

  Future<void> save(
    String levelId,
    Map<String, FunctionTypeScore> scores,
  ) async {
    final all = _readAll();
    all[levelId] = {
      for (final entry in scores.entries) entry.key: entry.value.toJson(),
    };
    await _prefs.setString(StorageKeys.mathTypeRounds, jsonEncode(all));
  }
}
