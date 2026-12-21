import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_status/data/report_card_archive_repository.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final learningStatusServiceProvider = Provider<LearningStatusService>(
  (ref) => LearningStatusService(ref.watch(sharedPreferencesProvider)),
);

/// 앱에 실제 저장된 과목별 진도·등급·별·텔레메트리로부터 학년별 학습 스테이터스를 집계한다.
class LearningStatusService {
  LearningStatusService(this._prefs)
      : _telemetry = StudyTelemetryStore(_prefs),
        _archive = ReportCardArchiveRepository(_prefs);

  final SharedPreferences _prefs;
  final StudyTelemetryStore _telemetry;
  final ReportCardArchiveRepository _archive;

  GradeLearningStatus computeForGrade(
    LearnerGradeChoice grade, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final academicYear = KoreanAcademicYear.fromDate(clock);
    final benchmark = RecommendedGradeBenchmark.forDate(clock);
    final effectiveGrade =
        grade == LearnerGradeChoice.none ? LearnerGradeChoice.m1 : grade;

    final schoolAll = SchoolRecordRepository(_prefs).exportAll();
    final masteryMap = LessonMasteryStore(_prefs).snapshot();

    final subjects = <StatusSubject, SubjectStatusSnapshot>{
      StatusSubject.math: _computeMath(effectiveGrade, schoolAll),
      StatusSubject.science:
          _computeScience(effectiveGrade, schoolAll, masteryMap),
      StatusSubject.social:
          _computeSocial(effectiveGrade, schoolAll, masteryMap),
      StatusSubject.english:
          _computeEnglish(effectiveGrade, schoolAll, masteryMap),
      StatusSubject.korean:
          _computeKorean(effectiveGrade, schoolAll, masteryMap),
      StatusSubject.informatics: _computeInformatics(effectiveGrade, schoolAll),
    };

    final progressAvg = subjects.values.fold<double>(
          0,
          (sum, s) => sum + s.progressPercent,
        ) /
        subjects.length;
    final masteryAvg = subjects.values.fold<double>(
          0,
          (sum, s) => sum + s.masteryPercent,
        ) /
        subjects.length;

    final allWeak = <WeakUnitSummary>[
      for (final s in subjects.values) ...s.weakUnits,
    ]..sort((a, b) => a.scorePercent.compareTo(b.scorePercent));

    return GradeLearningStatus(
      grade: effectiveGrade,
      academicYear: academicYear,
      benchmarkPercent: benchmark.percent,
      benchmarkLabelKo: benchmark.labelKo,
      subjects: subjects,
      overallProgressPercent: progressAvg.clamp(0.0, 100.0),
      overallMasteryPercent: masteryAvg.clamp(0.0, 100.0),
      weakUnits: allWeak.take(5).toList(),
      focusedMinutes7d: _telemetry.focusedMinutesInLastDays(7, now: clock),
      avgSolveSeconds: _telemetry.averageSolveSeconds(
        gradeId: effectiveGrade.id,
      ) ?? _telemetry.averageSolveSeconds(),
    );
  }

  /// 3월 1일 진급 직전 전년도 통지표 스냅샷을 생성한다.
  YearlyReportCardSnapshot buildArchiveSnapshot({
    required LearnerGradeChoice previousGrade,
    required int previousAcademicYear,
    DateTime? archivedAt,
  }) {
    final status = computeForGrade(previousGrade, now: archivedAt);
    final subjectProgress = <String, double>{};
    final subjectMastery = <String, double>{};
    final axisScores = <String, Map<String, double?>>{};
    for (final entry in status.subjects.entries) {
      subjectProgress[entry.key.id] = entry.value.progressPercent;
      subjectMastery[entry.key.id] = entry.value.masteryPercent;
      axisScores[entry.key.id] = {
        for (final ax in entry.value.axes) ax.spec.id: ax.score,
      };
    }
    return YearlyReportCardSnapshot(
      academicYear: previousAcademicYear,
      gradeId: previousGrade.id,
      gradeLabelKo: previousGrade.labelKo,
      archivedAt: archivedAt ?? DateTime.now(),
      overallProgressPercent: status.overallProgressPercent,
      overallMasteryPercent: status.overallMasteryPercent,
      subjectProgress: subjectProgress,
      subjectMastery: subjectMastery,
      axisScores: axisScores,
      weakUnits: status.weakUnits,
      focusedMinutesTotal: _telemetry.focusedMinutesInLastDays(
        90,
        now: archivedAt,
      ),
    );
  }

  /// 현재 학년 기준으로 전년도 통지표(보관본 우선, 없으면 이전 학년 기록)를 돌려준다.
  PreviousYearReportViewData? loadPreviousYearReport({
    required LearnerGradeChoice currentGrade,
    required GradeLearningStatus currentStatus,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final currentYear = KoreanAcademicYear.fromDate(clock);
    final prevYear = currentYear - 1;

    final archived = _archive.findByYear(prevYear) ??
        (_archive.loadAll().isNotEmpty ? _archive.loadAll().first : null);
    if (archived != null) {
      final grade = archived.gradeChoice ??
          KoreanAcademicYear.previousGradeOf(currentGrade) ??
          currentGrade;
      return PreviousYearReportViewData(
        isArchivedReportCard: true,
        badgeLabelKo: '전년도 통지표',
        academicYear: archived.academicYear,
        grade: grade,
        overallProgressPercent: archived.overallProgressPercent,
        overallMasteryPercent: archived.overallMasteryPercent,
        masteryDeltaFromPrevious:
            currentStatus.overallMasteryPercent - archived.overallMasteryPercent,
        subjectProgress: {
          for (final s in StatusSubject.values)
            s: archived.subjectProgress[s.id] ?? 0.0,
        },
        subjectMastery: {
          for (final s in StatusSubject.values)
            s: archived.subjectMastery[s.id] ?? 0.0,
        },
        weakUnits: archived.weakUnits,
      );
    }

    final prevGrade = KoreanAcademicYear.previousGradeOf(currentGrade);
    if (prevGrade == null) return null;
    final prevStatus = computeForGrade(prevGrade, now: clock);
    final hasHistory = prevStatus.subjects.values.any((s) => s.hasAnyStudy);
    return PreviousYearReportViewData(
      isArchivedReportCard: false,
      badgeLabelKo: '이전 학년 기록',
      academicYear: prevYear,
      grade: prevGrade,
      overallProgressPercent: prevStatus.overallProgressPercent,
      overallMasteryPercent: prevStatus.overallMasteryPercent,
      masteryDeltaFromPrevious: hasHistory
          ? currentStatus.overallMasteryPercent -
              prevStatus.overallMasteryPercent
          : null,
      subjectProgress: {
        for (final e in prevStatus.subjects.entries)
          e.key: e.value.progressPercent,
      },
      subjectMastery: {
        for (final e in prevStatus.subjects.entries)
          e.key: e.value.masteryPercent,
      },
      weakUnits: prevStatus.weakUnits,
    );
  }

  List<YearlyReportCardSnapshot> loadAllArchivedReportCards() =>
      _archive.loadAll();

  SubjectStatusSnapshot _computeMath(
    LearnerGradeChoice grade,
    Map<String, dynamic> schoolAll,
  ) {
    final trainingScores =
        TrainingScoreRepository(_prefs).getAllBestRecords();
    final telemetry = _telemetry.recentRecords(subject: StatusSubject.math);

    final scores = <double>[];
    final speedSamplesSec = <double>[];
    final weakUnits = <WeakUnitSummary>[];
    var sCount = 0;

    if (grade.isElementary) {
      final gradeDigit = grade.id.substring(1);
      for (final key in _prefs.getKeys()) {
        if (!key.startsWith('elem_course_v1') &&
            !key.startsWith('elem_ui_v1')) {
          continue;
        }
        if (!key.contains('g$gradeDigit') && !key.contains('grade$gradeDigit')) {
          continue;
        }
        final raw = _prefs.getString(key);
        if (raw == null || raw.isEmpty) continue;
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            final pct = _extractPercentFromMap(decoded);
            if (pct != null) {
              scores.add(pct);
              if (pct >= 90) sCount++;
              if (pct < 70) {
                weakUnits.add(
                  WeakUnitSummary(
                    subject: StatusSubject.math,
                    unitId: key,
                    unitTitle: '${grade.labelKo} 수학 연습',
                    scorePercent: pct,
                    reasonKo: '정답률 ${pct.round()}% · 개념 복습 추천',
                  ),
                );
              }
            }
          }
        } catch (_) {}
      }
    }

    for (final entry in trainingScores.entries) {
      if (!_matchesMathGrade(entry.key, grade)) continue;
      final rec = entry.value;
      final pct = rec.score.clamp(0, 100).toDouble();
      scores.add(pct);
      if (rec.grade == MathGrade.s) sCount++;
      if (rec.avgMsPerQuestion != null && rec.avgMsPerQuestion! > 0) {
        speedSamplesSec.add(
          (rec.avgMsPerQuestion! / 1000.0)
              .clamp(1.0, StudyTelemetryStore.maxSingleQuestionSeconds.toDouble()),
        );
      }
      if (pct < 70) {
        weakUnits.add(
          WeakUnitSummary(
            subject: StatusSubject.math,
            unitId: entry.key,
            unitTitle: entry.key,
            scorePercent: pct,
            reasonKo: '최고 점수 ${pct.round()}점 · 유형 보강 추천',
          ),
        );
      }
    }

    for (final rec in _extractSchoolSubjectEntries(schoolAll, 'math', grade)) {
      scores.add(rec.score);
      if (rec.score >= 90) sCount++;
      if (rec.score < 70) {
        weakUnits.add(
          WeakUnitSummary(
            subject: StatusSubject.math,
            unitId: rec.id,
            unitTitle: rec.id,
            scorePercent: rec.score,
            reasonKo: '${rec.score.round()}점 · 기초 보강 추천',
          ),
        );
      }
    }

    for (final t in telemetry) {
      if (t.gradeId.isEmpty || t.gradeId == grade.id) {
        speedSamplesSec.add(t.cappedSeconds.toDouble());
      }
    }

    final expectedTotal = grade.isElementary ? 18 : 24;
    final completed = scores.length;
    final progressPct =
        ((completed / expectedTotal) * 100.0).clamp(0.0, 100.0);
    final masteryPct = scores.isEmpty
        ? 0.0
        : (scores.reduce((a, b) => a + b) / scores.length).clamp(0.0, 100.0);
    final avgSec = speedSamplesSec.isEmpty
        ? null
        : speedSamplesSec.reduce((a, b) => a + b) / speedSamplesSec.length;

    final axes = _buildAxes(
      subject: StatusSubject.math,
      telemetry: telemetry,
      gradeId: grade.id,
      fallbackByAxis: {
        'concept': scores.isNotEmpty ? masteryPct : null,
        'calculation': scores.isNotEmpty ? masteryPct : null,
        'speed': avgSec != null ? _speedScoreFromSeconds(avgSec) : null,
        'application': sCount > 0 || scores.length >= 3
            ? (masteryPct * 0.92).clamp(0.0, 100.0)
            : null,
        'condition': null,
      },
    );

    return SubjectStatusSnapshot(
      subject: StatusSubject.math,
      progressPercent: progressPct,
      masteryPercent: masteryPct,
      completedCount: completed,
      totalCount: expectedTotal,
      sGradeCount: sCount,
      avgSolveSeconds: avgSec,
      axes: axes,
      weakUnits: weakUnits.take(3).toList(),
      adjustedAccuracyPercent: GuardianScorePolicy.adjustedAverage(scores),
    );
  }

  SubjectStatusSnapshot _computeScience(
    LearnerGradeChoice grade,
    Map<String, dynamic> schoolAll,
    Map<String, int> masteryMap,
  ) {
    final scores = <double>[];
    final weakUnits = <WeakUnitSummary>[];
    var sCount = 0;

    for (final rec
        in _extractSchoolSubjectEntries(schoolAll, 'science', grade)) {
      scores.add(rec.score);
      if (rec.score >= 90) sCount++;
      if (rec.score < 70) {
        weakUnits.add(
          WeakUnitSummary(
            subject: StatusSubject.science,
            unitId: rec.id,
            unitTitle: rec.id,
            scorePercent: rec.score,
            reasonKo: '${rec.score.round()}점 · 개념·자료 복습 추천',
          ),
        );
      }
    }

    if (grade.isElementary) {
      final raw = _prefs.getString('elem_science_progress_v1');
      if (raw != null && raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            for (final e in decoded.entries) {
              if (e.value is Map) {
                final pct = _extractPercentFromMap(e.value as Map);
                if (pct != null) scores.add(pct);
              }
            }
          }
        } catch (_) {}
      }
    } else if (_isMiddle(grade)) {
      for (final key in _prefs.getKeys()) {
        if (key.contains('mid_sci_v2') && _prefs.get(key) is int) {
          final steps = _prefs.getInt(key) ?? 0;
          if (steps > 0) {
            scores.add(((steps / 4.0) * 100.0).clamp(25.0, 100.0));
          }
        }
      }
    } else {
      for (final key in _prefs.getKeys()) {
        if (key.contains('high_sci_v2') && _prefs.get(key) is int) {
          final steps = _prefs.getInt(key) ?? 0;
          if (steps > 0) {
            scores.add(((steps / 4.0) * 100.0).clamp(25.0, 100.0));
          }
        }
      }
    }

    const expectedTotal = 16;
    final completed = scores.length;
    final progressPct =
        ((completed / expectedTotal) * 100.0).clamp(0.0, 100.0);
    final masteryPct = scores.isEmpty
        ? 0.0
        : (scores.reduce((a, b) => a + b) / scores.length).clamp(0.0, 100.0);

    final telemetry = _telemetry.recentRecords(subject: StatusSubject.science);
    final avgSec = _telemetry.averageSolveSeconds(
      subject: StatusSubject.science,
      gradeId: grade.id,
    );

    final axes = _buildAxes(
      subject: StatusSubject.science,
      telemetry: telemetry,
      gradeId: grade.id,
      fallbackByAxis: {
        'concept': scores.isNotEmpty ? masteryPct : null,
        'data': null,
        'ox': null,
        'principle': scores.length >= 2 ? masteryPct : null,
        'mock': null,
      },
    );

    return SubjectStatusSnapshot(
      subject: StatusSubject.science,
      progressPercent: progressPct,
      masteryPercent: masteryPct,
      completedCount: completed,
      totalCount: expectedTotal,
      sGradeCount: sCount,
      avgSolveSeconds: avgSec,
      axes: axes,
      weakUnits: weakUnits.take(3).toList(),
      adjustedAccuracyPercent: GuardianScorePolicy.adjustedAverage(scores),
    );
  }

  SubjectStatusSnapshot _computeSocial(
    LearnerGradeChoice grade,
    Map<String, dynamic> schoolAll,
    Map<String, int> masteryMap,
  ) {
    final scores = <double>[];
    final weakUnits = <WeakUnitSummary>[];
    var sCount = 0;

    for (final subj in const ['social', 'history']) {
      for (final rec in _extractSchoolSubjectEntries(schoolAll, subj, grade)) {
        scores.add(rec.score);
        if (rec.score >= 90) sCount++;
        if (rec.score < 70) {
          weakUnits.add(
            WeakUnitSummary(
              subject: StatusSubject.social,
              unitId: rec.id,
              unitTitle: rec.id,
              scorePercent: rec.score,
              reasonKo: '${rec.score.round()}점 · 핵심 개념 복습 추천',
            ),
          );
        }
      }
    }

    for (final entry in masteryMap.entries) {
      if (entry.key.startsWith('socialInt') ||
          entry.key.startsWith('history')) {
        final pct = ((entry.value / 3.0) * 100.0).clamp(0.0, 100.0);
        scores.add(pct);
        if (entry.value >= 3) sCount++;
      }
    }

    const expectedTotal = 16;
    final completed = scores.length;
    final progressPct =
        ((completed / expectedTotal) * 100.0).clamp(0.0, 100.0);
    final masteryPct = scores.isEmpty
        ? 0.0
        : (scores.reduce((a, b) => a + b) / scores.length).clamp(0.0, 100.0);

    final telemetry = _telemetry.recentRecords(subject: StatusSubject.social);
    final avgSec = _telemetry.averageSolveSeconds(
      subject: StatusSubject.social,
      gradeId: grade.id,
    );

    final axes = _buildAxes(
      subject: StatusSubject.social,
      telemetry: telemetry,
      gradeId: grade.id,
      fallbackByAxis: {
        'concept': scores.isNotEmpty ? masteryPct : null,
        'chart': null,
        'choice': null,
        'exam': scores.length >= 2 ? masteryPct : null,
      },
    );

    return SubjectStatusSnapshot(
      subject: StatusSubject.social,
      progressPercent: progressPct,
      masteryPercent: masteryPct,
      completedCount: completed,
      totalCount: expectedTotal,
      sGradeCount: sCount,
      avgSolveSeconds: avgSec,
      axes: axes,
      weakUnits: weakUnits.take(3).toList(),
      adjustedAccuracyPercent: GuardianScorePolicy.adjustedAverage(scores),
    );
  }

  SubjectStatusSnapshot _computeEnglish(
    LearnerGradeChoice grade,
    Map<String, dynamic> schoolAll,
    Map<String, int> masteryMap,
  ) {
    final wordScores = WordScoreRepository(_prefs).getAllBestRecords();
    final scores = <double>[];
    final vocabScores = <double>[];
    final grammarScores = <double>[];
    final weakUnits = <WeakUnitSummary>[];
    var sCount = 0;

    for (final entry in wordScores.entries) {
      final pct = entry.value.score.clamp(0, 100).toDouble();
      vocabScores.add(pct);
      scores.add(pct);
      if (entry.value.grade == MathGrade.s) sCount++;
      if (pct < 70) {
        weakUnits.add(
          WeakUnitSummary(
            subject: StatusSubject.english,
            unitId: entry.key,
            unitTitle: '영단어 ${entry.key}',
            scorePercent: pct,
            reasonKo: '${pct.round()}점 · 어휘 복습 추천',
          ),
        );
      }
    }

    for (final subj in const ['english', 'grammar']) {
      for (final rec in _extractSchoolSubjectEntries(schoolAll, subj, grade)) {
        grammarScores.add(rec.score);
        scores.add(rec.score);
        if (rec.score >= 90) sCount++;
      }
    }

    const expectedTotal = 20;
    final completed = scores.length;
    final progressPct =
        ((completed / expectedTotal) * 100.0).clamp(0.0, 100.0);
    final masteryPct = scores.isEmpty
        ? 0.0
        : (scores.reduce((a, b) => a + b) / scores.length).clamp(0.0, 100.0);

    final telemetry = _telemetry.recentRecords(subject: StatusSubject.english);
    final avgSec = _telemetry.averageSolveSeconds(
      subject: StatusSubject.english,
      gradeId: grade.id,
    );

    final vocabAvg = vocabScores.isEmpty
        ? null
        : vocabScores.reduce((a, b) => a + b) / vocabScores.length;
    final grammarAvg = grammarScores.isEmpty
        ? null
        : grammarScores.reduce((a, b) => a + b) / grammarScores.length;

    final axes = _buildAxes(
      subject: StatusSubject.english,
      telemetry: telemetry,
      gradeId: grade.id,
      fallbackByAxis: {
        'vocab': vocabAvg,
        'grammar_concept': grammarAvg,
        'grammar_apply': null,
        'reading': null,
        'speed': avgSec != null ? _speedScoreFromSeconds(avgSec) : null,
      },
    );

    return SubjectStatusSnapshot(
      subject: StatusSubject.english,
      progressPercent: progressPct,
      masteryPercent: masteryPct,
      completedCount: completed,
      totalCount: expectedTotal,
      sGradeCount: sCount,
      avgSolveSeconds: avgSec,
      axes: axes,
      weakUnits: weakUnits.take(3).toList(),
      adjustedAccuracyPercent: GuardianScorePolicy.adjustedAverage(scores),
    );
  }

  SubjectStatusSnapshot _computeKorean(
    LearnerGradeChoice grade,
    Map<String, dynamic> schoolAll,
    Map<String, int> masteryMap,
  ) {
    final scores = <double>[];
    final grammarScores = <double>[];
    final nonfictionScores = <double>[];
    final weakUnits = <WeakUnitSummary>[];
    var sCount = 0;

    for (final rec
        in _extractSchoolSubjectEntries(schoolAll, 'korean', grade)) {
      scores.add(rec.score);
      grammarScores.add(rec.score);
      if (rec.score >= 90) sCount++;
      if (rec.score < 70) {
        weakUnits.add(
          WeakUnitSummary(
            subject: StatusSubject.korean,
            unitId: rec.id,
            unitTitle: rec.id,
            scorePercent: rec.score,
            reasonKo: '${rec.score.round()}점 · 문법·독해 복습 추천',
          ),
        );
      }
    }

    for (final entry in masteryMap.entries) {
      if (entry.key.startsWith('koreanGrammar|')) {
        final pct = ((entry.value / 3.0) * 100.0).clamp(0.0, 100.0);
        grammarScores.add(pct);
        scores.add(pct);
        if (entry.value >= 3) sCount++;
      } else if (entry.key.startsWith('nonfiction|') ||
          entry.key.startsWith('stagedReading|')) {
        final pct = ((entry.value / 3.0) * 100.0).clamp(0.0, 100.0);
        nonfictionScores.add(pct);
        scores.add(pct);
        if (entry.value >= 3) sCount++;
      }
    }

    const expectedTotal = 16;
    final completed = scores.length;
    final progressPct =
        ((completed / expectedTotal) * 100.0).clamp(0.0, 100.0);
    final masteryPct = scores.isEmpty
        ? 0.0
        : (scores.reduce((a, b) => a + b) / scores.length).clamp(0.0, 100.0);

    final telemetry = _telemetry.recentRecords(subject: StatusSubject.korean);
    final avgSec = _telemetry.averageSolveSeconds(
      subject: StatusSubject.korean,
      gradeId: grade.id,
    );

    final axes = _buildAxes(
      subject: StatusSubject.korean,
      telemetry: telemetry,
      gradeId: grade.id,
      fallbackByAxis: {
        'vocab': null,
        'grammar': grammarScores.isEmpty
            ? null
            : grammarScores.reduce((a, b) => a + b) / grammarScores.length,
        'nonfiction': nonfictionScores.isEmpty
            ? null
            : nonfictionScores.reduce((a, b) => a + b) /
                nonfictionScores.length,
        'focus': avgSec != null ? _speedScoreFromSeconds(avgSec) : null,
      },
    );

    return SubjectStatusSnapshot(
      subject: StatusSubject.korean,
      progressPercent: progressPct,
      masteryPercent: masteryPct,
      completedCount: completed,
      totalCount: expectedTotal,
      sGradeCount: sCount,
      avgSolveSeconds: avgSec,
      axes: axes,
      weakUnits: weakUnits.take(3).toList(),
      adjustedAccuracyPercent: GuardianScorePolicy.adjustedAverage(scores),
    );
  }

  SubjectStatusSnapshot _computeInformatics(
    LearnerGradeChoice grade,
    Map<String, dynamic> schoolAll,
  ) {
    final scores = <double>[];
    final weakUnits = <WeakUnitSummary>[];
    var sCount = 0;

    for (final key in _prefs.getKeys()) {
      if (!key.startsWith('informatics_progress_v1/')) continue;
      final val = _prefs.get(key);
      if (val is bool && val) {
        scores.add(85.0);
      } else if (val is String && val.contains('/')) {
        final parts = val.split('/');
        if (parts.length == 2) {
          final c = int.tryParse(parts[0]);
          final t = int.tryParse(parts[1]);
          if (c != null && t != null && t > 0) {
            final pct = ((c / t) * 100.0).clamp(0.0, 100.0);
            scores.add(pct);
            if (pct >= 90) sCount++;
            if (pct < 70) {
              weakUnits.add(
                WeakUnitSummary(
                  subject: StatusSubject.informatics,
                  unitId: key,
                  unitTitle: key.split('/').elementAtOrNull(2) ?? '정보 단원',
                  scorePercent: pct,
                  reasonKo: '${pct.round()}% · 실습 복습 추천',
                ),
              );
            }
          }
        }
      }
    }

    for (final rec
        in _extractSchoolSubjectEntries(schoolAll, 'informatics', grade)) {
      scores.add(rec.score);
      if (rec.score >= 90) sCount++;
    }

    const expectedTotal = 12;
    final completed = scores.length;
    final progressPct =
        ((completed / expectedTotal) * 100.0).clamp(0.0, 100.0);
    final masteryPct = scores.isEmpty
        ? 0.0
        : (scores.reduce((a, b) => a + b) / scores.length).clamp(0.0, 100.0);

    final telemetry =
        _telemetry.recentRecords(subject: StatusSubject.informatics);
    final avgSec = _telemetry.averageSolveSeconds(
      subject: StatusSubject.informatics,
      gradeId: grade.id,
    );

    final axes = _buildAxes(
      subject: StatusSubject.informatics,
      telemetry: telemetry,
      gradeId: grade.id,
      fallbackByAxis: {
        'concept': scores.isNotEmpty ? masteryPct : null,
        'algorithm': null,
        'data': null,
        'problem_solving': scores.length >= 2 ? masteryPct : null,
      },
    );

    return SubjectStatusSnapshot(
      subject: StatusSubject.informatics,
      progressPercent: progressPct,
      masteryPercent: masteryPct,
      completedCount: completed,
      totalCount: expectedTotal,
      sGradeCount: sCount,
      avgSolveSeconds: avgSec,
      axes: axes,
      weakUnits: weakUnits.take(3).toList(),
      adjustedAccuracyPercent: GuardianScorePolicy.adjustedAverage(scores),
    );
  }

  List<DiagnosticAxisScore> _buildAxes({
    required StatusSubject subject,
    required List<StudyTelemetryRecord> telemetry,
    required String gradeId,
    required Map<String, double?> fallbackByAxis,
  }) {
    final result = <DiagnosticAxisScore>[];
    for (final spec in subject.axisSpecs) {
      final matching = telemetry.where((r) {
        final gradeOk = r.gradeId.isEmpty || r.gradeId == gradeId;
        return gradeOk && r.axisId == spec.id;
      }).toList();

      if (matching.isNotEmpty) {
        final correctCount = matching.where((r) => r.correct).length;
        final pct = ((correctCount / matching.length) * 100.0).clamp(0.0, 100.0);
        result.add(
          DiagnosticAxisScore(
            spec: spec,
            score: pct,
            sampleCount: matching.length,
          ),
        );
      } else {
        final fallback = fallbackByAxis[spec.id];
        result.add(
          DiagnosticAxisScore(
            spec: spec,
            score: fallback?.clamp(0.0, 100.0),
            sampleCount: fallback == null ? 0 : 1,
          ),
        );
      }
    }
    return result;
  }

  static double _speedScoreFromSeconds(double avgSeconds) {
    if (avgSeconds <= 25) return 95.0;
    if (avgSeconds >= 180) return 25.0;
    final ratio = (avgSeconds - 25.0) / (180.0 - 25.0);
    return (95.0 - ratio * 70.0).clamp(25.0, 95.0);
  }

  static bool _isMiddle(LearnerGradeChoice g) =>
      g == LearnerGradeChoice.m1 ||
      g == LearnerGradeChoice.m2 ||
      g == LearnerGradeChoice.m3;

  static bool _matchesMathGrade(String levelId, LearnerGradeChoice grade) {
    final upper = levelId.toUpperCase();
    if (grade.isElementary) {
      return upper.startsWith('E') || upper.contains(grade.id.toUpperCase());
    }
    if (grade == LearnerGradeChoice.m1) {
      return upper.startsWith('M1') || upper.contains('MID1');
    }
    if (grade == LearnerGradeChoice.m2) {
      return upper.startsWith('M2') || upper.contains('MID2');
    }
    if (grade == LearnerGradeChoice.m3) {
      return upper.startsWith('M3') || upper.contains('MID3');
    }
    if (grade == LearnerGradeChoice.h1) {
      return upper.startsWith('H1') ||
          upper.startsWith('COMMON') ||
          upper.startsWith('HIGH1');
    }
    if (grade == LearnerGradeChoice.h2) {
      return upper.startsWith('H2') ||
          upper.startsWith('ALG') ||
          upper.startsWith('CALC1');
    }
    if (grade == LearnerGradeChoice.h3) {
      return upper.startsWith('H3') || upper.startsWith('CALC2');
    }
    return true;
  }

  static List<({String id, double score})> _extractSchoolSubjectEntries(
    Map<String, dynamic> schoolAll,
    String subjectKey,
    LearnerGradeChoice grade,
  ) {
    final raw = schoolAll[subjectKey];
    if (raw is! Map) return const [];
    final out = <({String id, double score})>[];
    for (final e in raw.entries) {
      if (e.value is Map && (e.value as Map)['score'] is num) {
        final score = ((e.value as Map)['score'] as num).toDouble();
        out.add((id: e.key.toString(), score: score.clamp(0.0, 100.0)));
      }
    }
    return out;
  }

  static double? _extractPercentFromMap(Map raw) {
    final score = (raw['score'] as num?)?.toDouble();
    if (score != null) return score.clamp(0.0, 100.0);
    final correct = (raw['correct'] as num?)?.toDouble();
    final total = (raw['total'] as num?)?.toDouble();
    if (correct != null && total != null && total > 0) {
      return ((correct / total) * 100.0).clamp(0.0, 100.0);
    }
    final stars = (raw['stars'] as num?)?.toDouble();
    if (stars != null) return ((stars / 3.0) * 100.0).clamp(0.0, 100.0);
    return null;
  }
}
