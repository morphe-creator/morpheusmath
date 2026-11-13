import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:shared_preferences/shared_preferences.dart';

final wordScoreRepositoryProvider = Provider<WordScoreRepository>(
  (ref) => WordScoreRepository(ref.watch(sharedPreferencesProvider)),
);

class WordBestRecord {
  const WordBestRecord({
    required this.score,
    this.grade,
    this.playedAt,
  });

  final int score;
  final MathGrade? grade;
  final DateTime? playedAt;

  Map<String, dynamic> toJson() => {
        'score': score,
        if (grade != null) 'grade': grade!.name,
        if (playedAt != null) 'playedAt': playedAt!.toIso8601String(),
      };

  static WordBestRecord? fromStored(dynamic value) {
    if (value is num) {
      return WordBestRecord(score: value.toInt());
    }
    if (value is Map) {
      final score = (value['score'] as num?)?.toInt();
      if (score == null) return null;
      final gradeRaw = value['grade'] as String?;
      MathGrade? grade;
      if (gradeRaw != null) {
        for (final g in MathGrade.values) {
          if (g.name == gradeRaw.toLowerCase()) {
            grade = g;
            break;
          }
        }
      }
      final playedAtRaw = value['playedAt'] as String?;
      return WordBestRecord(
        score: score,
        grade: grade,
        playedAt: playedAtRaw == null ? null : DateTime.tryParse(playedAtRaw),
      );
    }
    return null;
  }
}

class WordScoreRepository {
  WordScoreRepository(this._prefs);

  final SharedPreferences _prefs;

  Map<String, WordBestRecord> _readAll() {
    final raw = _prefs.getString(StorageKeys.wordBestScores);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, WordBestRecord>{};
      for (final entry in decoded.entries) {
        final record = WordBestRecord.fromStored(entry.value);
        if (record != null) {
          out[entry.key.toString()] = record;
        }
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeAll(Map<String, WordBestRecord> scores) async {
    final encoded = scores.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(StorageKeys.wordBestScores, jsonEncode(encoded));
  }

  WordBestRecord? getBestRecord(String themeId) => _readAll()[themeId];

  /// 클라우드 진도 요약용.
  Map<String, WordBestRecord> getAllBestRecords() => _readAll();

  /// 클라우드에서 복원한 기록을 로컬 최고 기록과 병합한다.
  Future<void> mergeStoredRecords(Map<String, dynamic> stored) async {
    final all = _readAll();
    var changed = false;
    for (final entry in stored.entries) {
      final remote = WordBestRecord.fromStored(entry.value);
      if (remote == null ||
          !_isImprovement(all[entry.key], remote.score, remote.grade)) {
        continue;
      }
      all[entry.key] = remote;
      changed = true;
    }
    if (changed) await _writeAll(all);
  }

  MathGrade? getBestGrade(String themeId) => getBestRecord(themeId)?.grade;

  Map<String, WordBestRecord?> recordsForThemes(Iterable<String> themeIds) {
    final all = _readAll();
    return {for (final id in themeIds) id: all[id]};
  }

  Future<bool> recordIfBest(
    String themeId,
    int score, {
    MathGrade? grade,
  }) async {
    final all = _readAll();
    final previous = all[themeId];
    final improved = _isImprovement(previous, score, grade);
    all[themeId] = improved
        ? WordBestRecord(score: score, grade: grade, playedAt: DateTime.now())
        : WordBestRecord(
            score: previous!.score,
            grade: previous.grade,
            playedAt: DateTime.now(),
          );
    await _writeAll(all);
    return improved;
  }

  bool _isImprovement(WordBestRecord? previous, int score, MathGrade? grade) {
    if (previous == null) return true;
    final prevGrade = previous.grade;
    if (grade == null || prevGrade == null) {
      return score > previous.score;
    }
    if (grade.index < prevGrade.index) return true;
    if (grade.index > prevGrade.index) return false;
    return score > previous.score;
  }

  /// 퀴즈 기록이 있으면 테마 클리어(순차 해금 선행 조건).
  bool isThemeCleared(String themeId) => getBestRecord(themeId) != null;
}
