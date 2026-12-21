import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'guardian_unit_titles.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 단원 하나의 학습 기록 요약(실제 저장된 값만).
class GuardianUnitStat {
  const GuardianUnitStat({
    required this.subject,
    required this.unitId,
    required this.titleKo,
    required this.scorePercent,
    this.repeatCount,
    this.avgSeconds,
    this.lastAt,
  });

  final StatusSubject subject;
  final String unitId;
  final String titleKo;
  final double scorePercent;

  /// 같은 단원을 서로 다른 날 학습한 횟수. 날짜별 기록이 없으면 null.
  final int? repeatCount;

  /// 평균 풀이 시간(초). 기록이 없으면 null.
  final double? avgSeconds;
  final DateTime? lastAt;

  double get wrongRatePercent => (100.0 - scorePercent).clamp(0.0, 100.0);

  GuardianRecommendInput toRecommendInput() => GuardianRecommendInput(
        subjectId: subject.id,
        unitId: unitId,
        titleKo: titleKo,
        scorePercent: scorePercent,
        repeatCount: repeatCount,
        avgSeconds: avgSeconds,
      );
}

/// 과목별 학습 비중 한 줄.
class GuardianSubjectShare {
  const GuardianSubjectShare({
    required this.subject,
    required this.amount,
    required this.share,
  });

  final StatusSubject subject;

  /// 집중 시간(초) 또는 학습 단원 수.
  final double amount;

  /// 0~1 비중.
  final double share;
}

/// 「최근학습·숙제」 탭에서 쓰는 집계.
class GuardianStudyInsights {
  const GuardianStudyInsights({
    this.units = const [],
    this.shares = const [],
    this.shareBasisKo = '',
    this.repeatDataAvailable = false,
    this.lastStudyAt,
    this.weekCompletedUnits = 0,
    this.streakDays = 0,
    this.hasDatedRecords = false,
    this.baselineSeconds,
  });

  final List<GuardianUnitStat> units;
  final List<GuardianSubjectShare> shares;

  /// 비중 계산 기준 설명.
  final String shareBasisKo;

  /// 날짜별 풀이 기록이 있어 반복 횟수를 셀 수 있는지.
  final bool repeatDataAvailable;
  final DateTime? lastStudyAt;
  final int weekCompletedUnits;
  final int streakDays;
  final bool hasDatedRecords;

  /// 속도 비교 기준(풀이 시간이 있는 단원들의 평균).
  final double? baselineSeconds;

  /// 2회 이상 반복한 단원(반복 많은 순, 동률이면 오답률 높은 순).
  List<GuardianUnitStat> get repeatedUnits {
    final list = [
      for (final u in units)
        if ((u.repeatCount ?? 0) >= 2) u,
    ]..sort((a, b) {
        final c = (b.repeatCount ?? 0).compareTo(a.repeatCount ?? 0);
        if (c != 0) return c;
        return b.wrongRatePercent.compareTo(a.wrongRatePercent);
      });
    return list;
  }
}

/// 저장된 단원 기록·문항 풀이 기록에서 「최근학습·숙제」 집계를 만든다.
class GuardianStudyInsightsCollector {
  GuardianStudyInsightsCollector(this._prefs);

  final SharedPreferences _prefs;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// 이번 주 시작(월요일).
  static DateTime weekStart(DateTime now) {
    final d = _day(now);
    return DateTime(d.year, d.month, d.day - (d.weekday - 1));
  }

  static ({DateTime? last, int weekUnits, int streak, bool dated}) summarizeDates(
    Iterable<DateTime?> dates,
    DateTime now,
  ) {
    final days = <DateTime>{};
    DateTime? last;
    for (final d in dates) {
      if (d == null) continue;
      days.add(_day(d));
      if (last == null || d.isAfter(last)) last = d;
    }
    final start = weekStart(now);
    final weekUnits = dates
        .where((d) => d != null && !_day(d).isBefore(start))
        .length;
    var streak = 0;
    if (days.isNotEmpty) {
      final today = _day(now);
      var cursor = days.contains(today)
          ? today
          : DateTime(today.year, today.month, today.day - 1);
      while (days.contains(cursor)) {
        streak++;
        cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
      }
    }
    return (last: last, weekUnits: weekUnits, streak: streak, dated: days.isNotEmpty);
  }

  static double? _baseline(List<GuardianUnitStat> units) {
    final secs = [
      for (final u in units)
        if (u.avgSeconds != null && u.avgSeconds! > 0) u.avgSeconds!,
    ];
    if (secs.length < 2) return null;
    return secs.reduce((a, b) => a + b) / secs.length;
  }

  static List<GuardianSubjectShare> _sharesFromAmounts(
    Map<StatusSubject, double> amounts,
  ) {
    final total = amounts.values.fold<double>(0, (s, v) => s + v);
    if (total <= 0) return const [];
    final list = [
      for (final s in StatusSubject.values)
        GuardianSubjectShare(
          subject: s,
          amount: amounts[s] ?? 0,
          share: (amounts[s] ?? 0) / total,
        ),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  /// 현재 기기 자녀.
  GuardianStudyInsights collectLocal(
    GradeLearningStatus status, {
    required DateTime now,
    required List<GuardianRecentActivity> activities,
  }) {
    final telemetry = StudyTelemetryStore(_prefs).recentRecords();
    final units = <String, GuardianUnitStat>{};

    // 1) 문항 풀이 기록: 같은 단원을 서로 다른 날 푼 횟수 = 반복 횟수.
    final byUnit = <String, List<StudyTelemetryRecord>>{};
    for (final r in telemetry) {
      byUnit.putIfAbsent('${r.subject.id}|${r.unitId}', () => []).add(r);
    }
    byUnit.forEach((key, list) {
      final days = <String>{
        for (final r in list) '${r.timestamp.year}-${r.timestamp.month}-${r.timestamp.day}',
      };
      final correct = list.where((r) => r.correct).length;
      final secs = list.fold<int>(0, (s, r) => s + r.cappedSeconds) / list.length;
      final last = list.map((r) => r.timestamp).reduce((a, b) => a.isAfter(b) ? a : b);
      final first = list.first;
      units[key] = GuardianUnitStat(
        subject: first.subject,
        unitId: first.unitId,
        titleKo: GuardianUnitTitles.resolve(first.subject, first.unitId,
            savedTitle: first.unitTitle),
        scorePercent: correct * 100.0 / list.length,
        repeatCount: days.length,
        avgSeconds: secs,
        lastAt: last,
      );
    });

    void put(GuardianUnitStat u) {
      final key = '${u.subject.id}|${u.unitId}';
      if (!units.containsKey(key)) units[key] = u;
    }

    for (final e in TrainingScoreRepository(_prefs).getAllBestRecords().entries) {
      final avgMs = e.value.avgMsPerQuestion;
      put(GuardianUnitStat(
        subject: StatusSubject.math,
        unitId: e.key,
        titleKo: GuardianUnitTitles.resolve(StatusSubject.math, e.key),
        scorePercent: e.value.score.clamp(0, 100).toDouble(),
        avgSeconds: avgMs != null && avgMs > 0 ? avgMs / 1000.0 : null,
        lastAt: e.value.playedAt,
      ));
    }
    for (final e in WordScoreRepository(_prefs).getAllBestRecords().entries) {
      put(GuardianUnitStat(
        subject: StatusSubject.english,
        unitId: e.key,
        titleKo: GuardianUnitTitles.resolve(StatusSubject.english, e.key),
        scorePercent: e.value.score.clamp(0, 100).toDouble(),
        lastAt: e.value.playedAt,
      ));
    }
    final school = SchoolRecordRepository(_prefs).exportAll();
    for (final entry in school.entries) {
      final subject =
          GuardianRecentActivityCollector.subjectFromSchoolKey(entry.key.toString());
      final records = entry.value;
      if (subject == null || records is! Map) continue;
      for (final rec in records.entries) {
        final v = rec.value;
        if (v is! Map || v['score'] is! num) continue;
        final id = rec.key.toString();
        put(GuardianUnitStat(
          subject: subject,
          unitId: id,
          titleKo: GuardianUnitTitles.resolve(subject, id,
            savedTitle: (v['unitTitle'] ?? v['titleKo'])?.toString()),
          scorePercent: (v['score'] as num).toDouble().clamp(0.0, 100.0),
          lastAt: DateTime.tryParse(v['at']?.toString() ?? ''),
        ));
      }
    }
    for (final e in LessonMasteryStore(_prefs).snapshot().entries) {
      final k = e.key;
      StatusSubject? subject;
      if (k.startsWith('socialInt') || k.startsWith('history')) {
        subject = StatusSubject.social;
      } else if (k.startsWith('koreanGrammar|') ||
          k.startsWith('nonfiction|') ||
          k.startsWith('stagedReading|')) {
        subject = StatusSubject.korean;
      }
      if (subject == null) continue;
      put(GuardianUnitStat(
        subject: subject,
        unitId: k,
        titleKo: GuardianUnitTitles.resolve(subject, k),
        scorePercent: (e.value / 3.0 * 100.0).clamp(0.0, 100.0),
      ));
    }

    final list = units.values.toList();

    // 선호 비중: 최근 30일 집중 시간 우선, 없으면 학습한 단원 수.
    final seconds = <StatusSubject, double>{};
    for (final day
        in StudyTelemetryStore(_prefs).dailyAggregates(lastDays: 30, now: now)) {
      for (final e in day.subjectSeconds.entries) {
        final s = StatusSubject.tryParse(e.key);
        if (s != null) seconds[s] = (seconds[s] ?? 0) + e.value;
      }
    }
    var shares = _sharesFromAmounts(seconds);
    var basis = '최근 30일 과목별 집중 학습 시간 기준';
    if (shares.isEmpty) {
      shares = _sharesFromAmounts({
        for (final s in StatusSubject.values)
          s: (status.subjects[s]?.completedCount ?? 0).toDouble(),
      });
      basis = '과목별 학습한 단원 수 기준(집중 시간 기록 없음)';
    }

    final dates = <DateTime?>[
      for (final a in activities) a.at,
      for (final u in list) u.lastAt,
    ];
    final sum = summarizeDates(dates, now);
    return GuardianStudyInsights(
      units: list,
      shares: shares,
      shareBasisKo: shares.isEmpty ? '' : basis,
      repeatDataAvailable: telemetry.isNotEmpty,
      lastStudyAt: sum.last,
      weekCompletedUnits: sum.weekUnits,
      streakDays: sum.streak,
      hasDatedRecords: sum.dated,
      baselineSeconds: _baseline(list),
    );
  }

  /// 원격(아이디코드) 자녀: 클라우드 최근 단원 기록으로 집계한다.
  static GuardianStudyInsights collectRemote(
    ProgressSummary progress,
    GradeLearningStatus status, {
    required DateTime now,
    required List<GuardianRecentActivity> activities,
  }) {
    final units = <String, GuardianUnitStat>{};
    final occurrences = <String, Set<String>>{};
    void addAll(StatusSubject subject, List<RecentLevelEntry> entries) {
      for (final e in entries) {
        final id = e.levelId.trim();
        if (id.isEmpty || e.score == null) continue;
        final key = '${subject.id}|$id';
        if (e.at != null) {
          occurrences
              .putIfAbsent(key, () => <String>{})
              .add('${e.at!.year}-${e.at!.month}-${e.at!.day}');
        }
        units.putIfAbsent(
          key,
          () => GuardianUnitStat(
            subject: subject,
            unitId: id,
            titleKo: GuardianUnitTitles.resolve(subject, id),
            scorePercent: e.score!.clamp(0, 100).toDouble(),
            lastAt: e.at,
          ),
        );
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

    // 클라우드 최근 기록은 단원별 최고 기록이라 같은 단원이 여러 번 올라온 경우에만 반복으로 센다.
    var repeatAvailable = false;
    final list = <GuardianUnitStat>[];
    units.forEach((key, u) {
      final n = occurrences[key]?.length ?? 0;
      if (n >= 2) repeatAvailable = true;
      list.add(GuardianUnitStat(
        subject: u.subject,
        unitId: u.unitId,
        titleKo: u.titleKo,
        scorePercent: u.scorePercent,
        repeatCount: n >= 2 ? n : null,
        lastAt: u.lastAt,
      ));
    });

    final shares = _sharesFromAmounts({
      for (final s in StatusSubject.values)
        s: (status.subjects[s]?.completedCount ?? 0).toDouble(),
    });
    final sum = summarizeDates([for (final a in activities) a.at], now);
    return GuardianStudyInsights(
      units: list,
      shares: shares,
      shareBasisKo: shares.isEmpty ? '' : '과목별 완료 단원 수 기준(원격 기록)',
      repeatDataAvailable: repeatAvailable,
      lastStudyAt: sum.last,
      weekCompletedUnits: sum.weekUnits,
      streakDays: sum.streak,
      hasDatedRecords: sum.dated,
      baselineSeconds: null,
    );
  }
}

