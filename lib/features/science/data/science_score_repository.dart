import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/domain/science_accuracy_grading.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final scienceScoreRepositoryProvider = Provider<ScienceScoreRepository>(
  (ref) => ScienceScoreRepository(ref.watch(sharedPreferencesProvider)),
);

class ScienceBestRecord {
  const ScienceBestRecord({
    required this.correct,
    required this.total,
    required this.percent,
  });

  final int correct;
  final int total;
  final int percent;

  Map<String, dynamic> toJson() => {
    'correct': correct,
    'total': total,
    'percent': percent,
  };

  static ScienceBestRecord? fromStored(dynamic value) {
    if (value is! Map) return null;
    final correct = (value['correct'] as num?)?.toInt();
    if (correct == null) return null;
    final total = (value['total'] as num?)?.toInt() ?? 0;
    final percent =
        (value['percent'] as num?)?.toInt() ??
        (total > 0 ? ((correct / total) * 100).round() : 0);
    return ScienceBestRecord(correct: correct, total: total, percent: percent);
  }
}

class ScienceScoreRepository {
  ScienceScoreRepository(this._prefs);

  final SharedPreferences _prefs;

  Map<String, ScienceBestRecord> _readAll() {
    final raw = _prefs.getString(StorageKeys.scienceBestScores);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, ScienceBestRecord>{};
      for (final entry in decoded.entries) {
        final record = ScienceBestRecord.fromStored(entry.value);
        if (record != null) {
          out[entry.key.toString()] = record;
        }
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeAll(Map<String, ScienceBestRecord> scores) async {
    final encoded = scores.map((key, value) => MapEntry(key, value.toJson()));
    await _prefs.setString(StorageKeys.scienceBestScores, jsonEncode(encoded));
  }

  Map<String, ScienceBestRecord> getAllBestRecords() => _readAll();

  /// 클라우드에서 복원한 기록을 로컬 최고 기록과 병합한다.
  Future<void> mergeStoredRecords(Map<String, dynamic> stored) async {
    final all = _readAll();
    var changed = false;
    for (final entry in stored.entries) {
      final remote = ScienceBestRecord.fromStored(entry.value);
      final local = all[entry.key];
      if (remote == null ||
          (local != null &&
              (local.percent > remote.percent ||
                  (local.percent == remote.percent &&
                      local.correct >= remote.correct)))) {
        continue;
      }
      all[entry.key] = remote;
      changed = true;
    }
    if (changed) await _writeAll(all);
  }

  ScienceBestRecord? bestFor(String levelId) => _readAll()[levelId];

  /// 개념: 암기 퀴즈 맞춘 개수 최고 기록만 올린다.
  Future<void> saveTheoryBest({
    required String levelId,
    required int correct,
    required int total,
  }) async {
    if (total <= 0) return;
    final all = _readAll();
    final prev = all[levelId];
    if (prev != null && prev.correct >= correct) return;
    all[levelId] = ScienceBestRecord(
      correct: correct,
      total: total,
      percent: ((correct / total) * 100).round(),
    );
    await _writeAll(all);
  }

  /// 연습·심화: 정답률 최고 기록만 올린다.
  Future<void> savePracticeBest({
    required String levelId,
    required int correct,
    required int total,
  }) async {
    if (total <= 0) return;
    final percent = ((correct / total) * 100).round();
    final all = _readAll();
    final prev = all[levelId];
    if (prev != null && prev.percent >= percent) return;
    all[levelId] = ScienceBestRecord(
      correct: correct,
      total: total,
      percent: percent,
    );
    await _writeAll(all);
  }

  int starsForLevel(ScienceLevel level) {
    final record = _readAll()[level.id];
    if (record == null) return 0;
    if (level.isTheory) {
      return ScienceAccuracyGrading.starsFromQuizCorrect(record.correct);
    }
    if (level.isPractice || level.isExam || level.isAdvanced) {
      return ScienceAccuracyGrading.starsFromPercent(record.percent);
    }
    return 0;
  }

  /// 연습·심화만 글자 등급. 기록이 없으면 null.
  String? letterGradeForLevel(ScienceLevel level) {
    if (!level.isPractice && !level.isExam && !level.isAdvanced) return null;
    final record = _readAll()[level.id];
    if (record == null || record.total <= 0) return null;
    return ScienceAccuracyGrading.gradeFromPercent(record.percent);
  }

  int totalStars() {
    var sum = 0;
    for (final level in PhysicsForest.allLevels) {
      sum += starsForLevel(level);
    }
    return sum;
  }
}
