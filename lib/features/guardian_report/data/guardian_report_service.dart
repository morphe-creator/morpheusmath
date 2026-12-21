import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_study_insights.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/learning_status/data/learning_status_service.dart';
import 'guardian_unit_titles.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final guardianReportServiceProvider = Provider<GuardianReportService>(
  (ref) => GuardianReportService(ref.watch(sharedPreferencesProvider)),
);

/// 보호자 학습 분석 리포트 집계 서비스(로컬 기기 + 아이디코드 원격 연동).
class GuardianReportService {
  GuardianReportService(SharedPreferences prefs)
      : _statusService = LearningStatusService(prefs),
        _telemetry = StudyTelemetryStore(prefs),
        _prefs = prefs;

  final LearningStatusService _statusService;
  final StudyTelemetryStore _telemetry;
  final SharedPreferences _prefs;

  static const _weekdays = <String>['월', '화', '수', '목', '금', '토', '일'];

  Future<GuardianChildReport> loadReportForChild(
    GuardianChildProfile child, {
    DateTime? now,
    CloudSyncService? cloudSync,
  }) async {
    final clock = now ?? DateTime.now();

    final remoteUid = child.remoteUid?.trim() ?? '';
    if (!child.isLocalDevice && remoteUid.isNotEmpty) {
      return _loadRemoteChildReport(
        child,
        clock: clock,
        cloudSync: cloudSync,
        remoteUid: remoteUid,
      );
    }

    if (!child.isLocalDevice &&
        child.inviteCode != null &&
        child.inviteCode!.isNotEmpty) {
      return _loadRemoteChildReport(child, clock: clock, cloudSync: cloudSync);
    }

    if (!child.isLocalDevice) {
      return _buildEmptyReport(
        child,
        clock: clock,
        isRemoteData: false,
        remoteMessage: '현재 기기 연동 또는 모페스쿨 아이디코드를 연결하면 학습 기록을 불러와요.',
      );
    }

    final status = _statusService.computeForGrade(child.grade, now: clock);
    final prevReport = _statusService.loadPreviousYearReport(
      currentGrade: child.grade,
      currentStatus: status,
      now: clock,
    );

    final daily7d = _buildDailyFocus7d(clock);
    final totalMin7d = daily7d.fold<int>(0, (sum, d) => sum + d.focusedMinutes);
    final avgDailyMin = totalMin7d / 7.0;

    final quadrantPoints = _buildQuadrantPoints(child.grade, status);
    final preferences = _buildPreferences(clock);
    final hasAny = status.subjects.values.any((s) => s.hasAnyStudy) ||
        quadrantPoints.isNotEmpty ||
        totalMin7d > 0;

    final coaching = _buildCoachingMessages(
      status: status,
      quadrantPoints: quadrantPoints,
      preferences: preferences,
      hasAnyData: hasAny,
    );

    return GuardianChildReport(
      child: child,
      status: status,
      previousYearReport: prevReport,
      isRemoteData: false,
      remoteStatusMessageKo: null,
      hasAnyLearningData: hasAny,
      benchmarkDeltaPercent:
          status.overallMasteryPercent - status.benchmarkPercent,
      dailyFocus7d: daily7d,
      avgDailyFocusedMinutes7d: avgDailyMin,
      avgSolveSeconds: status.avgSolveSeconds,
      quadrantPoints: quadrantPoints,
      preferences: preferences,
      coachingMessages: coaching,
      recentActivities: GuardianRecentActivityCollector(_prefs).collectLocal(),
      insights: GuardianStudyInsightsCollector(_prefs).collectLocal(
        status,
        now: clock,
        activities: GuardianRecentActivityCollector(_prefs).collectLocal(),
      ),
    );
  }

  Future<GuardianChildReport> _loadRemoteChildReport(
    GuardianChildProfile child, {
    required DateTime clock,
    CloudSyncService? cloudSync,
    String? remoteUid,
  }) async {
    final byUid = remoteUid != null && remoteUid.isNotEmpty;
    if (cloudSync == null || !cloudSync.isCloudAvailable) {
      return _buildEmptyReport(
        child,
        clock: clock,
        isRemoteData: true,
        remoteMessage: byUid
            ? '로그인·온라인 연결 후 ${child.name} 학생의 기록을 조회할 수 있어요.'
            : '로그인·온라인 연결 후 아이디코드(${child.inviteCode}) 기록을 조회할 수 있어요.',
      );
    }
    try {
      final profile = byUid
          ? await cloudSync.fetchUser(remoteUid)
          : await cloudSync.fetchByInviteCodeOrEmail(child.inviteCode!);
      if (profile == null) {
        return _buildEmptyReport(
          child,
          clock: clock,
          isRemoteData: true,
          remoteMessage: byUid
              ? '${child.name} 학생 계정의 기록을 찾지 못했어요.'
              : '아이디코드(${child.inviteCode})에 해당하는 학생 계정을 찾지 못했어요.',
        );
      }
      return buildRemoteReportFromProfile(child, profile, clock: clock);
    } catch (_) {
      return _buildEmptyReport(
        child,
        clock: clock,
        isRemoteData: true,
        remoteMessage: '원격 학습 기록을 불러오지 못했어요. 잠시 후 다시 시도해 주세요.',
      );
    }
  }

  /// 원격(아이디코드·선생님 담당 학생) 프로필의 진도 요약으로 리포트를 만든다.
  /// 보호자 원격 자녀와 선생님 학생관리가 같은 집계를 쓰도록 공용으로 둔다.
  GuardianChildReport buildRemoteReportFromProfile(
    GuardianChildProfile child,
    CloudUserProfile profile, {
    DateTime? clock,
  }) {
    final now = clock ?? DateTime.now();
    final status = _statusFromCloudProgress(
      child.grade,
      profile.progress,
      now,
    );
    final hasAny = status.subjects.values.any((s) => s.hasAnyStudy);
    final coaching = _buildCoachingMessages(
      status: status,
      quadrantPoints: const [],
      preferences: const [],
      hasAnyData: hasAny,
    );
    return GuardianChildReport(
      child: child,
      status: status,
      previousYearReport: null,
      isRemoteData: true,
      remoteStatusMessageKo: profile.inviteCode.isEmpty
          ? '원격 연동됨 · ${profile.displayName}'
          : '원격 연동됨 · ${profile.displayName} (${profile.inviteCode})',
      hasAnyLearningData: hasAny,
      benchmarkDeltaPercent:
          status.overallMasteryPercent - status.benchmarkPercent,
      dailyFocus7d: _emptyDaily7d(now),
      avgDailyFocusedMinutes7d: 0,
      avgSolveSeconds: null,
      quadrantPoints: const [],
      preferences: const [],
      coachingMessages: coaching,
      recentActivities:
          GuardianRecentActivityCollector.collectRemote(profile.progress),
      insights: GuardianStudyInsightsCollector.collectRemote(
        profile.progress,
        status,
        now: now,
        activities:
            GuardianRecentActivityCollector.collectRemote(profile.progress),
      ),
    );
  }

  /// 클라우드 조회 없이, 이미 받아 둔 학생 진도 요약(학생관리 목록)으로 원격 리포트를 만든다.
  GuardianChildReport buildRemoteReportFromProgress(
    GuardianChildProfile child,
    ProgressSummary progress, {
    DateTime? clock,
    String? displayName,
  }) {
    return buildRemoteReportFromProfile(
      child,
      CloudUserProfile(
        uid: child.remoteUid ?? '',
        email: '',
        displayName: displayName ?? child.name,
        inviteCode: child.inviteCode ?? '',
        progress: progress,
      ),
      clock: clock,
    );
  }

  GradeLearningStatus _statusFromCloudProgress(
    LearnerGradeChoice grade,
    ProgressSummary progress,
    DateTime clock,
  ) {
    final benchmark = RecommendedGradeBenchmark.forDate(clock);

    SubjectStatusSnapshot mapSubject(
      StatusSubject subject,
      int completed,
      int total,
      int avgScore, {
      List<RecentLevelEntry> recentLevels = const [],
    }) {
      final progressPct = total <= 0
          ? 0.0
          : ((completed / total) * 100.0).clamp(0.0, 100.0);
      final masteryPct =
          completed > 0 ? avgScore.clamp(0, 100).toDouble() : 0.0;
      // 원격 요약에는 반복 횟수가 없다. 단원별 점수가 모두 올라왔으면
      // 단원마다 S등급 1회 기준으로 보정하고, 평균만 있으면 평균을 보수적으로 보정한다.
      final unitScores = <double>[
        for (final e in recentLevels)
          if (e.score != null) e.score!.clamp(0, 100).toDouble(),
      ];
      final double adjustedPct;
      if (completed <= 0) {
        adjustedPct = 0.0;
      } else if (unitScores.length >= completed) {
        adjustedPct = GuardianScorePolicy.adjustedAverage(unitScores);
      } else {
        adjustedPct = GuardianScorePolicy.adjustAverageOnly(masteryPct);
      }
      final axes = [
        for (var i = 0; i < subject.axisSpecs.length; i++)
          DiagnosticAxisScore(
            spec: subject.axisSpecs[i],
            score: (i == 0 && completed > 0) ? masteryPct : null,
            sampleCount: (i == 0 && completed > 0) ? completed : 0,
          ),
      ];
      final weak = <WeakUnitSummary>[
        if (completed > 0 && masteryPct < 70)
          WeakUnitSummary(
            subject: subject,
            unitId: subject.id,
            unitTitle: '${subject.labelKo} 주요 단원',
            scorePercent: masteryPct,
            reasonKo: '평균 ${masteryPct.round()}점 · 복습 추천',
          ),
      ];
      return SubjectStatusSnapshot(
        subject: subject,
        progressPercent: progressPct,
        masteryPercent: masteryPct,
        completedCount: completed,
        totalCount: total,
        sGradeCount: 0,
        avgSolveSeconds: null,
        axes: axes,
        weakUnits: weak,
        adjustedAccuracyPercent: adjustedPct,
        repeatCountKnown: false,
      );
    }

    final engCompleted =
        progress.word.levelsCompleted + progress.grammar.levelsCompleted;
    final engAvg = engCompleted == 0
        ? 0
        : ((progress.word.bestAvgScore * progress.word.levelsCompleted +
                    progress.grammar.bestAvgScore *
                        progress.grammar.levelsCompleted) /
                engCompleted)
            .round();

    final socCompleted =
        progress.social.levelsCompleted + progress.history.levelsCompleted;
    final socAvg = socCompleted == 0
        ? 0
        : ((progress.social.bestAvgScore * progress.social.levelsCompleted +
                    progress.history.bestAvgScore *
                        progress.history.levelsCompleted) /
                socCompleted)
            .round();

    final korCompleted =
        progress.korean.levelsCompleted + progress.koreanVocab.levelsCompleted;
    final korAvg = korCompleted == 0
        ? 0
        : ((progress.korean.bestAvgScore * progress.korean.levelsCompleted +
                    progress.koreanVocab.bestAvgScore *
                        progress.koreanVocab.levelsCompleted) /
                korCompleted)
            .round();

    final subjects = <StatusSubject, SubjectStatusSnapshot>{
      StatusSubject.math: mapSubject(
        StatusSubject.math,
        progress.math.levelsCompleted,
        24,
        progress.math.bestAvgScore,
        recentLevels: progress.math.recentLevels,
      ),
      StatusSubject.science: mapSubject(
        StatusSubject.science,
        progress.science.levelsCompleted,
        16,
        progress.science.bestAvgScore,
        recentLevels: progress.science.recentLevels,
      ),
      StatusSubject.social: mapSubject(
        StatusSubject.social,
        socCompleted,
        16,
        socAvg,
        recentLevels: [
          ...progress.social.recentLevels,
          ...progress.history.recentLevels,
        ],
      ),
      StatusSubject.english: mapSubject(
        StatusSubject.english,
        engCompleted,
        20,
        engAvg,
        recentLevels: [
          ...progress.word.recentLevels,
          ...progress.grammar.recentLevels,
        ],
      ),
      StatusSubject.korean: mapSubject(
        StatusSubject.korean,
        korCompleted,
        16,
        korAvg,
        recentLevels: [
          ...progress.korean.recentLevels,
          ...progress.koreanVocab.recentLevels,
        ],
      ),
      StatusSubject.informatics: mapSubject(
        StatusSubject.informatics,
        0,
        12,
        0,
      ),
    };

    final pAvg = subjects.values.fold<double>(
          0,
          (sum, s) => sum + s.progressPercent,
        ) /
        subjects.length;
    final mAvg = subjects.values.fold<double>(
          0,
          (sum, s) => sum + s.masteryPercent,
        ) /
        subjects.length;

    return GradeLearningStatus(
      grade: grade,
      academicYear: KoreanAcademicYear.fromDate(clock),
      benchmarkPercent: benchmark.percent,
      benchmarkLabelKo: benchmark.labelKo,
      subjects: subjects,
      overallProgressPercent: pAvg,
      overallMasteryPercent: mAvg,
      weakUnits: [for (final s in subjects.values) ...s.weakUnits],
      focusedMinutes7d: 0,
      avgSolveSeconds: null,
    );
  }

  GuardianChildReport _buildEmptyReport(
    GuardianChildProfile child, {
    required DateTime clock,
    required bool isRemoteData,
    required String remoteMessage,
  }) {
    final benchmark = RecommendedGradeBenchmark.forDate(clock);
    final subjects = <StatusSubject, SubjectStatusSnapshot>{
      for (final s in StatusSubject.values)
        s: SubjectStatusSnapshot(
          subject: s,
          progressPercent: 0,
          masteryPercent: 0,
          completedCount: 0,
          totalCount: 16,
          sGradeCount: 0,
          avgSolveSeconds: null,
          axes: [
            for (final ax in s.axisSpecs)
              DiagnosticAxisScore(spec: ax, score: null, sampleCount: 0),
          ],
          weakUnits: const [],
        ),
    };
    final status = GradeLearningStatus(
      grade: child.grade,
      academicYear: KoreanAcademicYear.fromDate(clock),
      benchmarkPercent: benchmark.percent,
      benchmarkLabelKo: benchmark.labelKo,
      subjects: subjects,
      overallProgressPercent: 0,
      overallMasteryPercent: 0,
      weakUnits: const [],
      focusedMinutes7d: 0,
      avgSolveSeconds: null,
    );
    return GuardianChildReport(
      child: child,
      status: status,
      previousYearReport: null,
      isRemoteData: isRemoteData,
      remoteStatusMessageKo: remoteMessage,
      hasAnyLearningData: false,
      benchmarkDeltaPercent: -benchmark.percent,
      dailyFocus7d: _emptyDaily7d(clock),
      avgDailyFocusedMinutes7d: 0,
      avgSolveSeconds: null,
      quadrantPoints: const [],
      preferences: const [],
      coachingMessages: const [
        '아직 집계된 학습 기록이 없어요. 아이가 문제를 풀기 시작하면 집중 학습시간과 약점 분석이 자동으로 채워져요.',
      ],
    );
  }

  List<DailyFocusBar> _emptyDaily7d(DateTime clock) {
    final today = DateTime(clock.year, clock.month, clock.day);
    return [
      for (var i = 6; i >= 0; i--)
        (() {
          final d = today.subtract(Duration(days: i));
          return DailyFocusBar(
            dateKey: StudyTelemetryStore.formatDateKey(d),
            weekdayKo: _weekdays[d.weekday - 1],
            focusedMinutes: 0,
            questionCount: 0,
          );
        })(),
    ];
  }

  List<DailyFocusBar> _buildDailyFocus7d(DateTime clock) {
    final today = DateTime(clock.year, clock.month, clock.day);
    final raw = {
      for (final d in _telemetry.dailyAggregates(lastDays: 7, now: clock))
        d.dateKey: d,
    };
    return [
      for (var i = 6; i >= 0; i--)
        (() {
          final d = today.subtract(Duration(days: i));
          final key = StudyTelemetryStore.formatDateKey(d);
          final agg = raw[key];
          final sec = agg?.focusedSeconds ?? 0;
          final mins = sec <= 0 ? 0 : (sec / 60.0).round().clamp(1, 9999);
          return DailyFocusBar(
            dateKey: key,
            weekdayKo: _weekdays[d.weekday - 1],
            focusedMinutes: mins,
            questionCount: agg?.questionCount ?? 0,
          );
        })(),
    ];
  }

  List<QuadrantPoint> _buildQuadrantPoints(
    LearnerGradeChoice grade,
    GradeLearningStatus status,
  ) {
    final points = <QuadrantPoint>[];
    for (final subj in StatusSubject.values) {
      final recs = _telemetry.recentRecords(subject: subj);
      final matched = recs
          .where((r) => r.gradeId.isEmpty || r.gradeId == grade.id)
          .toList();
      if (matched.isNotEmpty) {
        final avgSec = matched.fold<int>(0, (s, r) => s + r.cappedSeconds) /
            matched.length;
        final acc = (matched.where((r) => r.correct).length / matched.length) *
            100.0;
        points.add(
          QuadrantPoint(
            subject: subj,
            labelKo: subj.labelKo,
            avgSeconds: avgSec,
            accuracyPercent: acc,
            quadrant: SolveQuadrant.classify(
              avgSeconds: avgSec,
              accuracyPercent: acc,
            ),
          ),
        );
      } else {
        final snap = status.subjects[subj];
        if (snap != null &&
            snap.avgSolveSeconds != null &&
            snap.completedCount > 0) {
          points.add(
            QuadrantPoint(
              subject: subj,
              labelKo: subj.labelKo,
              avgSeconds: snap.avgSolveSeconds!,
              accuracyPercent: snap.masteryPercent,
              quadrant: SolveQuadrant.classify(
                avgSeconds: snap.avgSolveSeconds!,
                accuracyPercent: snap.masteryPercent,
              ),
            ),
          );
        }
      }
    }
    return points;
  }

  List<SubjectPreferenceStat> _buildPreferences(DateTime clock) {
    final secondsBySubj = <StatusSubject, int>{
      for (final s in StatusSubject.values) s: 0,
    };
    var totalSec = 0;
    for (final day in _telemetry.dailyAggregates(lastDays: 30, now: clock)) {
      for (final e in day.subjectSeconds.entries) {
        final s = StatusSubject.tryParse(e.key);
        if (s == null) continue;
        secondsBySubj[s] = (secondsBySubj[s] ?? 0) + e.value;
        totalSec += e.value;
      }
    }
    if (totalSec <= 0) return const [];

    final sorted = StatusSubject.values.toList()
      ..sort((a, b) => (secondsBySubj[b] ?? 0).compareTo(secondsBySubj[a] ?? 0));
    final topSubj = sorted.first;
    final lowSubj = sorted.last;

    return [
      for (final s in sorted)
        SubjectPreferenceStat(
          subject: s,
          ratio: (secondsBySubj[s] ?? 0) / totalSec,
          focusedSeconds: secondsBySubj[s] ?? 0,
          tagKo: s == topSubj && (secondsBySubj[s] ?? 0) > 0
              ? '선호 과목'
              : (s == lowSubj && (secondsBySubj[s] ?? 0) == 0
                  ? '회피 주의'
                  : ((secondsBySubj[s] ?? 0) / totalSec < 0.08
                      ? '회피 주의'
                      : null)),
        ),
    ];
  }

  List<String> _buildCoachingMessages({
    required GradeLearningStatus status,
    required List<QuadrantPoint> quadrantPoints,
    required List<SubjectPreferenceStat> preferences,
    required bool hasAnyData,
  }) {
    if (!hasAnyData) {
      return const [
        '아직 집계된 학습 기록이 없어요. 아이가 문제를 풀기 시작하면 집중 학습시간과 약점 분석이 자동으로 채워져요.',
      ];
    }

    final tips = <String>[];
    final hasty = quadrantPoints
        .where((p) => p.quadrant == SolveQuadrant.hastyGuess)
        .toList();
    if (hasty.isNotEmpty) {
      tips.add(
        '${hasty.first.labelKo} 과목은 풀이 속도가 빠른 편이지만 정답률이 낮아요. 문제를 끝까지 읽고 풀도록 격려해 주세요.',
      );
    }

    final review = quadrantPoints
        .where((p) => p.quadrant == SolveQuadrant.needsConceptReview)
        .toList();
    if (review.isNotEmpty) {
      tips.add(
        '${review.first.labelKo} 과목은 풀이 시간이 길고 정답률이 낮아 핵심 개념 정리부터 다시 짚어 주면 좋아요.',
      );
    }

    if (status.weakUnits.isNotEmpty && tips.length < 3) {
      final w = status.weakUnits.first;
      final title = GuardianUnitTitles.resolve(w.subject, w.unitId, savedTitle: w.unitTitle);
      tips.add(
        '[${w.subject.labelKo}] $title(${w.scorePercent.round()}%)부터 짧게 복습하면 완성도가 빠르게 올라가요.',
      );
    }

    final avoided = preferences.where((p) => p.tagKo == '회피 주의').toList();
    if (avoided.isNotEmpty && tips.length < 3) {
      tips.add(
        '최근 ${avoided.first.subject.labelKo} 학습 비중이 낮아요. 이번 주에 10분만 가볍게 시작해 보세요.',
      );
    }

    if (tips.isEmpty) {
      tips.add(
        '전반적으로 안정적인 학습 리듬을 유지하고 있어요. 잘하고 있는 과목을 칭찬해 주며 꾸준히 이어가세요!',
      );
    }
    return tips.take(3).toList();
  }
}
