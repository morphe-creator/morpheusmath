import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final studyTelemetryStoreProvider = Provider<StudyTelemetryStore>(
  (ref) => StudyTelemetryStore(ref.watch(sharedPreferencesProvider)),
);

/// 단일 문항 풀이 기록(유휴시간 컷 반영).
class StudyTelemetryRecord {
  const StudyTelemetryRecord({
    required this.subject,
    required this.gradeId,
    required this.unitId,
    required this.unitTitle,
    required this.axisId,
    required this.correct,
    required this.rawSeconds,
    required this.cappedSeconds,
    required this.timestamp,
  });

  final StatusSubject subject;
  final String gradeId;
  final String unitId;
  final String unitTitle;
  final String? axisId;
  final bool correct;
  final int rawSeconds;
  final int cappedSeconds;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        's': subject.id,
        'g': gradeId,
        'u': unitId,
        't': unitTitle,
        if (axisId != null) 'a': axisId,
        'c': correct,
        'r': rawSeconds,
        'cs': cappedSeconds,
        'at': timestamp.toIso8601String(),
      };

  static StudyTelemetryRecord? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final subject = StatusSubject.tryParse(raw['s']?.toString());
    final at = DateTime.tryParse(raw['at']?.toString() ?? '');
    if (subject == null || at == null) return null;
    return StudyTelemetryRecord(
      subject: subject,
      gradeId: raw['g']?.toString() ?? '',
      unitId: raw['u']?.toString() ?? '',
      unitTitle: raw['t']?.toString() ?? '',
      axisId: raw['a']?.toString(),
      correct: raw['c'] == true,
      rawSeconds: (raw['r'] as num?)?.toInt() ?? 0,
      cappedSeconds: (raw['cs'] as num?)?.toInt() ?? 0,
      timestamp: at,
    );
  }
}

/// 일별 집중 학습 시간 및 과목 선호도 집계(2단계 보호자 리포트 공용).
class DailyStudyAggregate {
  const DailyStudyAggregate({
    required this.dateKey,
    required this.focusedSeconds,
    required this.questionCount,
    required this.correctCount,
    required this.subjectSeconds,
  });

  final String dateKey;
  final int focusedSeconds;
  final int questionCount;
  final int correctCount;
  final Map<String, int> subjectSeconds;

  Map<String, dynamic> toJson() => {
        'd': dateKey,
        'fs': focusedSeconds,
        'q': questionCount,
        'c': correctCount,
        'ss': subjectSeconds,
      };

  static DailyStudyAggregate? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final d = raw['d']?.toString() ?? '';
    if (d.isEmpty) return null;
    final ss = <String, int>{};
    if (raw['ss'] is Map) {
      for (final e in (raw['ss'] as Map).entries) {
        final v = (e.value as num?)?.toInt();
        if (v != null && v > 0) ss[e.key.toString()] = v;
      }
    }
    return DailyStudyAggregate(
      dateKey: d,
      focusedSeconds: (raw['fs'] as num?)?.toInt() ?? 0,
      questionCount: (raw['q'] as num?)?.toInt() ?? 0,
      correctCount: (raw['c'] as num?)?.toInt() ?? 0,
      subjectSeconds: ss,
    );
  }
}

/// 문항 풀이시간(유휴시간 180초 컷)·정답률·일별 집중 학습시간 경량 저장소.
class StudyTelemetryStore {
  StudyTelemetryStore(this._prefs);

  final SharedPreferences _prefs;

  static const int maxSingleQuestionSeconds = 180;
  static const int maxRecentRecords = 240;
  static const int maxDailyBuckets = 90;

  static int capQuestionSeconds(int elapsedSeconds) {
    if (elapsedSeconds <= 0) return 1;
    if (elapsedSeconds > maxSingleQuestionSeconds) {
      return maxSingleQuestionSeconds;
    }
    return elapsedSeconds;
  }

  static String formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  ({List<StudyTelemetryRecord> records, Map<String, DailyStudyAggregate> daily})
      _readState() {
    final raw = _prefs.getString(StorageKeys.studyTelemetryV1);
    if (raw == null || raw.isEmpty) {
      return (records: <StudyTelemetryRecord>[], daily: {});
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return (records: <StudyTelemetryRecord>[], daily: {});
      }
      final records = <StudyTelemetryRecord>[];
      if (decoded['records'] is List) {
        for (final item in decoded['records'] as List) {
          final parsed = StudyTelemetryRecord.fromJson(item);
          if (parsed != null) records.add(parsed);
        }
      }
      final daily = <String, DailyStudyAggregate>{};
      if (decoded['daily'] is List) {
        for (final item in decoded['daily'] as List) {
          final parsed = DailyStudyAggregate.fromJson(item);
          if (parsed != null) daily[parsed.dateKey] = parsed;
        }
      }
      return (records: records, daily: daily);
    } catch (_) {
      return (records: <StudyTelemetryRecord>[], daily: {});
    }
  }

  Future<void> _writeState(
    List<StudyTelemetryRecord> records,
    Map<String, DailyStudyAggregate> daily,
  ) async {
    final trimmedRecords = records.length > maxRecentRecords
        ? records.sublist(records.length - maxRecentRecords)
        : records;

    final sortedDailyKeys = daily.keys.toList()..sort();
    final keptDailyKeys = sortedDailyKeys.length > maxDailyBuckets
        ? sortedDailyKeys.sublist(sortedDailyKeys.length - maxDailyBuckets)
        : sortedDailyKeys;

    final payload = {
      'records': [for (final r in trimmedRecords) r.toJson()],
      'daily': [for (final k in keptDailyKeys) daily[k]!.toJson()],
    };
    await _prefs.setString(StorageKeys.studyTelemetryV1, jsonEncode(payload));
  }

  Future<StudyTelemetryRecord> recordQuestionAttempt({
    required StatusSubject subject,
    required String gradeId,
    required String unitId,
    required String unitTitle,
    String? axisId,
    required bool correct,
    required int elapsedSeconds,
    DateTime? at,
  }) async {
    final ts = at ?? DateTime.now();
    final capped = capQuestionSeconds(elapsedSeconds);
    final record = StudyTelemetryRecord(
      subject: subject,
      gradeId: gradeId,
      unitId: unitId,
      unitTitle: unitTitle,
      axisId: axisId,
      correct: correct,
      rawSeconds: elapsedSeconds < 0 ? 0 : elapsedSeconds,
      cappedSeconds: capped,
      timestamp: ts,
    );

    final state = _readState();
    final nextRecords = [...state.records, record];
    final dateKey = formatDateKey(ts);
    final prevDay = state.daily[dateKey];
    final nextSubjectSeconds = Map<String, int>.from(
      prevDay?.subjectSeconds ?? const {},
    );
    nextSubjectSeconds[subject.id] =
        (nextSubjectSeconds[subject.id] ?? 0) + capped;

    final nextDaily = Map<String, DailyStudyAggregate>.from(state.daily);
    nextDaily[dateKey] = DailyStudyAggregate(
      dateKey: dateKey,
      focusedSeconds: (prevDay?.focusedSeconds ?? 0) + capped,
      questionCount: (prevDay?.questionCount ?? 0) + 1,
      correctCount: (prevDay?.correctCount ?? 0) + (correct ? 1 : 0),
      subjectSeconds: nextSubjectSeconds,
    );

    await _writeState(nextRecords, nextDaily);
    return record;
  }

  List<StudyTelemetryRecord> recentRecords({
    StatusSubject? subject,
    String? gradeId,
  }) {
    final all = _readState().records;
    return [
      for (final r in all)
        if ((subject == null || r.subject == subject) &&
            (gradeId == null || gradeId.isEmpty || r.gradeId == gradeId))
          r,
    ];
  }

  List<DailyStudyAggregate> dailyAggregates({int lastDays = 30, DateTime? now}) {
    final refDate = now ?? DateTime.now();
    final cutoff = DateTime(
      refDate.year,
      refDate.month,
      refDate.day,
    ).subtract(Duration(days: lastDays - 1));
    final cutoffKey = formatDateKey(cutoff);
    final state = _readState();
    final entries = state.daily.values
        .where((d) => d.dateKey.compareTo(cutoffKey) >= 0)
        .toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return entries;
  }

  int focusedMinutesInLastDays(int days, {DateTime? now}) {
    final seconds = dailyAggregates(lastDays: days, now: now)
        .fold<int>(0, (sum, d) => sum + d.focusedSeconds);
    if (seconds <= 0) return 0;
    return (seconds / 60.0).round().clamp(1, 999999);
  }

  double? averageSolveSeconds({StatusSubject? subject, String? gradeId}) {
    final list = recentRecords(subject: subject, gradeId: gradeId);
    if (list.isEmpty) return null;
    final total = list.fold<int>(0, (sum, r) => sum + r.cappedSeconds);
    return total / list.length;
  }

  Map<StatusSubject, double> subjectPreferenceRatio({
    int lastDays = 30,
    DateTime? now,
  }) {
    final totals = <StatusSubject, int>{
      for (final s in StatusSubject.values) s: 0,
    };
    var grandTotal = 0;
    for (final day in dailyAggregates(lastDays: lastDays, now: now)) {
      for (final entry in day.subjectSeconds.entries) {
        final subj = StatusSubject.tryParse(entry.key);
        if (subj == null) continue;
        totals[subj] = (totals[subj] ?? 0) + entry.value;
        grandTotal += entry.value;
      }
    }
    if (grandTotal <= 0) {
      return {for (final s in StatusSubject.values) s: 0.0};
    }
    return {
      for (final s in StatusSubject.values) s: (totals[s] ?? 0) / grandTotal,
    };
  }
}
