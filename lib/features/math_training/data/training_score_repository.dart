import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_completion_bus.dart';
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
    this.avgMsPerQuestion,
    this.playedAt,
  });

  final int score;
  final MathGrade? grade;
  final double? avgMsPerQuestion;
  final DateTime? playedAt;

  Map<String, dynamic> toJson() => {
        'score': score,
        if (grade != null) 'grade': grade!.name,
        if (avgMsPerQuestion != null) 'avgMs': avgMsPerQuestion,
        if (playedAt != null) 'playedAt': playedAt!.toIso8601String(),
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
      final avgMs = (value['avgMs'] as num?)?.toDouble();
      final playedAtRaw = value['playedAt'] as String?;
      final playedAt = playedAtRaw == null ? null : DateTime.tryParse(playedAtRaw);
      return LevelBestRecord(
        score: score,
        grade: grade,
        avgMsPerQuestion: avgMs,
        playedAt: playedAt,
      );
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

  /// 클라우드 진도 요약용 — 전체 최고 기록 맵.
  Map<String, LevelBestRecord> getAllBestRecords() => _readAll();

  /// 클라우드에서 복원한 기록을 로컬 최고 기록과 병합한다.
  /// 기존 로컬 기록이 더 좋으면 그대로 유지한다.
  Future<void> mergeStoredRecords(Map<String, dynamic> stored) async {
    final all = _readAll();
    var changed = false;
    for (final entry in stored.entries) {
      final remote = LevelBestRecord.fromStored(entry.value);
      if (remote == null ||
          !_isImprovement(all[entry.key], remote.score, remote.grade)) {
        continue;
      }
      all[entry.key] = remote;
      changed = true;
    }
    if (changed) await _writeAll(all);
  }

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

  Map<String, double?> avgTimesForLevels(Iterable<String> levelIds) {
    final all = _readAll();
    return {for (final id in levelIds) id: all[id]?.avgMsPerQuestion};
  }

  Future<bool> recordIfBest(
    String levelId,
    int score, {
    MathGrade? grade,
    double? avgMsPerQuestion,
  }) async {
    final all = _readAll();
    final previous = all[levelId];
    final improved = _isImprovement(previous, score, grade);
    all[levelId] = improved
        ? LevelBestRecord(
            score: score,
            grade: grade,
            avgMsPerQuestion: avgMsPerQuestion,
            playedAt: DateTime.now(),
          )
        : LevelBestRecord(
            score: previous!.score,
            grade: previous.grade,
            avgMsPerQuestion: previous.avgMsPerQuestion,
            playedAt: DateTime.now(),
          );
    await _writeAll(all);
    LessonCompletionBus.emit(levelId);
    return improved;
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

  Future<void> clearAll() async {
    await _prefs.remove(StorageKeys.mathBestScores);
  }

  /// 퀴즈를 한 번이라도 기록하면 클리어(순차 해금 선행 조건).
  bool isLevelCleared(String levelId) => getBestRecord(levelId) != null;
}
