import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';

/// 국어·역사 등 완료한 학습 단원의 최고 점수와 실제 기록 시각.
class SchoolRecordRepository {
  SchoolRecordRepository(this.prefs);
  final SharedPreferences prefs;
  static const storageKey = 'school_subject_records_v1';

  Map<String, dynamic> _read() {
    try {
      final raw = jsonDecode(prefs.getString(storageKey) ?? '{}');
      return raw is Map ? Map<String, dynamic>.from(raw) : {};
    } catch (_) {
      return {};
    }
  }

  /// 과목별 전체 기록 백업용 데이터.
  Map<String, dynamic> exportAll() => _read();

  /// 다른 기기에서 복원한 과목별 기록을 로컬 기록과 병합한다.
  Future<void> mergeStoredRecords(Map<String, dynamic> stored) async {
    final all = _read();
    var changed = false;
    for (final subjectEntry in stored.entries) {
      final remoteRecords = subjectEntry.value;
      if (remoteRecords is! Map) continue;
      final localRecords = Map<String, dynamic>.from(
        all[subjectEntry.key] as Map? ?? {},
      );
      for (final recordEntry in remoteRecords.entries) {
        final remote = recordEntry.value;
        if (remote is! Map || remote['score'] is! num) continue;
        final local = localRecords[recordEntry.key];
        final remoteScore = (remote['score'] as num).toInt();
        final localScore = local is Map && local['score'] is num
            ? (local['score'] as num).toInt()
            : -1;
        if (remoteScore <= localScore) continue;
        localRecords[recordEntry.key.toString()] =
            Map<String, dynamic>.from(remote);
        changed = true;
      }
      if (localRecords.isNotEmpty) all[subjectEntry.key] = localRecords;
    }
    if (changed) await prefs.setString(storageKey, jsonEncode(all));
  }

  Future<void> save({
    required String subject,
    required String stageId,
    required int score,
  }) async {
    final data = _read();
    final records = Map<String, dynamic>.from(data[subject] as Map? ?? {});
    final previous = records[stageId] as Map?;
    if (previous != null && (previous['score'] as num? ?? 0) > score) return;
    records[stageId] = {'score': score, 'at': DateTime.now().toIso8601String()};
    data[subject] = records;
    await prefs.setString(storageKey, jsonEncode(data));
  }

  SubjectProgress summary(String subject) {
    final records = _read()[subject];
    if (records is! Map) return const SubjectProgress();
    final entries = <RecentLevelEntry>[
      for (final entry in records.entries)
        if (entry.value is Map && entry.value['score'] is num)
          RecentLevelEntry(
            levelId: entry.key.toString(),
            score: (entry.value['score'] as num).toInt(),
            at: DateTime.tryParse(entry.value['at']?.toString() ?? ''),
          ),
    ]..sort((a, b) => (b.score ?? 0).compareTo(a.score ?? 0));
    return SubjectProgress(
      levelsCompleted: entries.length,
      bestAvgScore: entries.isEmpty
          ? 0
          : (entries.fold<int>(0, (n, e) => n + e.score!) / entries.length)
                .round(),
      recentLevels: entries.take(50).toList(),
    );
  }
}
