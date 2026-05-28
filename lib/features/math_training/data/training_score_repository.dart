import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:shared_preferences/shared_preferences.dart';

final trainingScoreRepositoryProvider = Provider<TrainingScoreRepository>(
  (ref) => TrainingScoreRepository(ref.watch(sharedPreferencesProvider)),
);

/// 퀴즈 완료 후 스킬트리 등급 테두리 갱신용
final skillTreeRefreshProvider =
    NotifierProvider<SkillTreeRefreshNotifier, int>(
  SkillTreeRefreshNotifier.new,
);

class SkillTreeRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

class LevelBestRecord {
  const LevelBestRecord({
    required this.score,
    this.grade,
  });

  final int score;
  final MathGrade? grade;

  Map<String, dynamic> toJson() => {
        'score': score,
        if (grade != null) 'grade': grade!.name,
      };

  static LevelBestRecord? fromStored(dynamic value) {
    if (value is num) {
      return LevelBestRecord(score: value.toInt());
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
      return LevelBestRecord(score: score, grade: grade);
    }
    return null;
  }
}

class TrainingScoreRepository {
  TrainingScoreRepository(this._prefs);

  final SharedPreferences _prefs;

  Map<String, LevelBestRecord> _readAll() {
    final raw = _prefs.getString(StorageKeys.mathBestScores);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, LevelBestRecord>{};
      for (final entry in decoded.entries) {
        final record = LevelBestRecord.fromStored(entry.value);
        if (record != null) {
          out[entry.key.toString()] = record;
        }
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeAll(Map<String, LevelBestRecord> scores) async {
    final encoded = scores.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(StorageKeys.mathBestScores, jsonEncode(encoded));
  }

  LevelBestRecord? getBestRecord(String levelId) => _readAll()[levelId];

  int? getBestScore(String levelId) => getBestRecord(levelId)?.score;

  MathGrade? getBestGrade(String levelId) => getBestRecord(levelId)?.grade;

  Map<String, LevelBestRecord?> recordsForLevels(Iterable<String> levelIds) {
    final all = _readAll();
    return {for (final id in levelIds) id: all[id]};
  }

  Map<String, int?> scoresForLevels(Iterable<String> levelIds) {
    final all = _readAll();
    return {for (final id in levelIds) id: all[id]?.score};
  }

  Map<String, MathGrade?> gradesForLevels(Iterable<String> levelIds) {
    final all = _readAll();
    return {for (final id in levelIds) id: all[id]?.grade};
  }

  Future<bool> recordIfBest(
    String levelId,
    int score, {
    MathGrade? grade,
  }) async {
    final all = _readAll();
    final previous = all[levelId];
    if (!_isImprovement(previous, score, grade)) return false;
    all[levelId] = LevelBestRecord(score: score, grade: grade);
    await _writeAll(all);
    return true;
  }

  bool _isImprovement(LevelBestRecord? previous, int score, MathGrade? grade) {
    if (previous == null) return true;
    final prevGrade = previous.grade;
    if (grade == null || prevGrade == null) {
      return score > previous.score;
    }
    if (grade.index < prevGrade.index) return true;
    if (grade.index > prevGrade.index) return false;
    return score > previous.score;
  }
}
