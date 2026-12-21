import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'guardian_unit_titles.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 보호자 리포트 「최근 학습한 내용」 집계(로컬 실제 기록 + 원격 클라우드 기록).
class GuardianRecentActivityCollector {
  GuardianRecentActivityCollector(this._prefs);

  final SharedPreferences _prefs;

  static const int maxItems = 20;

  static const _weekdays = <String>['월', '화', '수', '목', '금', '토', '일'];

  static StatusSubject? subjectFromSchoolKey(String key) => switch (key) {
        'math' => StatusSubject.math,
        'science' => StatusSubject.science,
        'social' || 'history' => StatusSubject.social,
        'korean' || 'koreanVocab' => StatusSubject.korean,
        'word' || 'grammar' => StatusSubject.english,
        'informatics' => StatusSubject.informatics,
        _ => null,
      };

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// 예: 12/18 13:05
  static String timeLabel(DateTime at) =>
      '${at.month}/${at.day} ${_two(at.hour)}:${_two(at.minute)}';

  static String clockLabel(DateTime at) => '${_two(at.hour)}:${_two(at.minute)}';

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 최신순 정렬(시각 없는 기록은 맨 뒤) 후 [limit]건까지.
  static List<GuardianRecentActivity> sortAndLimit(
    Iterable<GuardianRecentActivity> items, {
    int limit = maxItems,
  }) {
    final list = items.toList();
    list.sort((a, b) {
      final at = a.at;
      final bt = b.at;
      if (at == null && bt == null) return 0;
      if (at == null) return 1;
      if (bt == null) return -1;
      return bt.compareTo(at);
    });
    return list.length > limit ? list.sublist(0, limit) : list;
  }

  /// 날짜별 그룹. 오늘/어제/그 이전 날짜 헤더, 시각 없는 기록은 맨 아래 '날짜 미기록'.
  static List<GuardianRecentActivityDayGroup> groupByDay(
    List<GuardianRecentActivity> items, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final today = _dayOf(clock);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final sorted = sortAndLimit(items, limit: items.length);
    final groups = <String, List<GuardianRecentActivity>>{};
    final order = <String>[];
    final undated = <GuardianRecentActivity>[];
    for (final item in sorted) {
      final at = item.at;
      if (at == null) {
        undated.add(item);
        continue;
      }
      final day = _dayOf(at);
      final key = '${day.year}-${_two(day.month)}-${_two(day.day)}';
      if (!groups.containsKey(key)) {
        groups[key] = <GuardianRecentActivity>[];
        order.add(key);
      }
      groups[key]!.add(item);
    }
    final out = <GuardianRecentActivityDayGroup>[];
    for (final key in order) {
      final list = groups[key]!;
      final day = _dayOf(list.first.at!);
      final wd = _weekdays[day.weekday - 1];
      final String header;
      if (day == today) {
        header = '오늘 (${day.month}/${day.day} $wd) · ${list.length}건';
      } else if (day == yesterday) {
        header = '어제 (${day.month}/${day.day} $wd) · ${list.length}건';
      } else {
        header = '${day.month}/${day.day} ($wd) · ${list.length}건';
      }
      out.add(GuardianRecentActivityDayGroup(
        dateKey: key,
        headerKo: header,
        items: list,
      ));
    }
    if (undated.isNotEmpty) {
      out.add(GuardianRecentActivityDayGroup(
        dateKey: '',
        headerKo: '날짜 미기록 · ${undated.length}건',
        items: undated,
        undated: true,
      ));
    }
    return out;
  }

  static String _mathResult(int? score, String? grade) {
    final parts = <String>[];
    if (grade != null && grade.trim().isNotEmpty) {
      parts.add('${grade.trim().toUpperCase()}등급');
    }
    if (score != null) parts.add('$score점');
    return parts.join(' · ');
  }

  /// 현재 기기 학생의 실제 저장 기록.
  List<GuardianRecentActivity> collectLocal() {
    final out = <GuardianRecentActivity>[];
    final telemetryUnits = <String>{};

    // 1) 문항 풀이 텔레메트리: 같은 날·같은 단원을 한 항목으로 묶는다.
    final buckets = <String, List<StudyTelemetryRecord>>{};
    for (final r in StudyTelemetryStore(_prefs).recentRecords()) {
      final day =
          '${r.timestamp.year}-${_two(r.timestamp.month)}-${_two(r.timestamp.day)}';
      final key = '${r.subject.id}|${r.unitId}|$day';
      buckets.putIfAbsent(key, () => []).add(r);
    }
    for (final list in buckets.values) {
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      final correct = list.where((r) => r.correct).length;
      final seconds = list.fold<int>(0, (s, r) => s + r.cappedSeconds);
      final pct = (correct * 100 / list.length).round();
      final first = list.first;
      telemetryUnits.add('${first.subject.id}|${first.unitId}');
      out.add(GuardianRecentActivity(
        at: first.timestamp,
        subject: first.subject,
        unitId: first.unitId,
        titleKo: GuardianUnitTitles.resolve(first.subject, first.unitId,
            savedTitle: first.unitTitle),
        resultKo: '정답률 $pct% ($correct/${list.length}) · $seconds초',
      ));
    }

    // 2) 수학 최고 기록(등급·점수·플레이 시각).
    for (final e
        in TrainingScoreRepository(_prefs).getAllBestRecords().entries) {
      if (telemetryUnits.contains('math|${e.key}')) continue;
      final rec = e.value;
      final result = _mathResult(rec.score, rec.grade?.name);
      final avg = rec.avgMsPerQuestion;
      out.add(GuardianRecentActivity(
        at: rec.playedAt,
        subject: StatusSubject.math,
        unitId: e.key,
        titleKo: GuardianUnitTitles.resolve(StatusSubject.math, e.key),
        resultKo: [
          if (result.isNotEmpty) result,
          if (avg != null && avg > 0) '문항당 ${(avg / 1000).round()}초',
        ].join(' · '),
      ));
    }

    // 3) 국어·역사·사회·과학 학교 기록(점수·기록 시각).
    final school = SchoolRecordRepository(_prefs).exportAll();
    for (final subjectEntry in school.entries) {
      final subject = subjectFromSchoolKey(subjectEntry.key.toString());
      final records = subjectEntry.value;
      if (subject == null || records is! Map) continue;
      for (final rec in records.entries) {
        final v = rec.value;
        if (v is! Map || v['score'] is! num) continue;
        final id = rec.key.toString();
        if (telemetryUnits.contains('${subject.id}|$id')) continue;
        out.add(GuardianRecentActivity(
          at: DateTime.tryParse(v['at']?.toString() ?? ''),
          subject: subject,
          unitId: id,
          titleKo: GuardianUnitTitles.resolve(subject, id,
            savedTitle: (v['unitTitle'] ?? v['titleKo'])?.toString()),
          resultKo: '${(v['score'] as num).round()}점',
        ));
      }
    }

    return sortAndLimit(out);
  }

  /// 원격 자녀: 클라우드 프로필 진도 요약의 최근 단원 기록.
  static List<GuardianRecentActivity> collectRemote(ProgressSummary progress) {
    final out = <GuardianRecentActivity>[];
    void addAll(StatusSubject subject, List<RecentLevelEntry> entries) {
      for (final e in entries) {
        final id = e.levelId.trim();
        if (id.isEmpty) continue;
        out.add(GuardianRecentActivity(
          at: e.at,
          subject: subject,
          unitId: id,
          titleKo: GuardianUnitTitles.resolve(subject, id),
          resultKo: _mathResult(e.score, e.grade),
        ));
      }
    }

    addAll(StatusSubject.math, progress.math.recentLevels);
    addAll(StatusSubject.english, progress.word.recentLevels);
    addAll(StatusSubject.english, progress.grammar.recentLevels);
    addAll(StatusSubject.science, progress.science.recentLevels);
    addAll(StatusSubject.korean, progress.korean.recentLevels);
    addAll(StatusSubject.korean, progress.koreanVocab.recentLevels);
    addAll(StatusSubject.social, progress.history.recentLevels);
    addAll(StatusSubject.social, progress.social.recentLevels);
    if (out.isEmpty) {
      addAll(StatusSubject.math, progress.recentLevels);
    }
    final seen = <String>{};
    final deduped = <GuardianRecentActivity>[];
    for (final a in sortAndLimit(out, limit: out.length)) {
      if (seen.add('${a.subject.id}|${a.unitId}')) deduped.add(a);
    }
    return sortAndLimit(deduped);
  }
}
