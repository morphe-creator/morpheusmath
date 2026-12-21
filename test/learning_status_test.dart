import 'package:morpheusmath/features/guardian_report/data/guardian_study_insights.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/learning_status/data/learning_status_service.dart';
import 'package:morpheusmath/features/learning_status/data/report_card_archive_repository.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_screen.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/presentation/progress_friends_tabs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('KoreanAcademicYear & automatic March 1 grade promotion', () {
    test('computes Korean academic year with March 1 boundary', () {
      expect(KoreanAcademicYear.fromDate(DateTime(2026, 3, 1)), 2026);
      expect(KoreanAcademicYear.fromDate(DateTime(2026, 12, 18)), 2026);
      expect(KoreanAcademicYear.fromDate(DateTime(2027, 2, 28)), 2026);
      expect(KoreanAcademicYear.fromDate(DateTime(2027, 3, 1)), 2027);
    });

    test('stays same grade on Feb 28 and promotes on March 1 with report card archive', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = LearnerGradeRepository(prefs);

      await repo.save(LearnerGradeChoice.m1, now: DateTime(2026, 5, 10));

      // Still 2026 academic year on 2027-02-28 -> no promotion
      final feb28 = await repo.resolveCurrentGrade(now: DateTime(2027, 2, 28));
      expect(feb28.promoted, isFalse);
      expect(feb28.grade, LearnerGradeChoice.m1);

      // March 1, 2027 -> promotes m1 -> m2 and archives 2026 report card
      final mar1 = await repo.resolveCurrentGrade(now: DateTime(2027, 3, 1));
      expect(mar1.promoted, isTrue);
      expect(mar1.previousGrade, LearnerGradeChoice.m1);
      expect(mar1.grade, LearnerGradeChoice.m2);
      expect(mar1.archivedSnapshot, isNotNull);
      expect(mar1.archivedSnapshot!.academicYear, 2026);
      expect(mar1.archivedSnapshot!.gradeId, LearnerGradeChoice.m1.id);
      expect(mar1.pendingNotice, isNotNull);
      expect(repo.load(), LearnerGradeChoice.m2);

      final archived = ReportCardArchiveRepository(prefs).findByYear(2026);
      expect(archived, isNotNull);
      expect(archived!.gradeLabelKo, '중1');
    });

    test('promotes across school transitions e6->m1, m3->h1, h3->none', () async {
      expect(KoreanAcademicYear.advanceGrade(LearnerGradeChoice.e6, 1), LearnerGradeChoice.m1);
      expect(KoreanAcademicYear.advanceGrade(LearnerGradeChoice.m3, 1), LearnerGradeChoice.h1);
      expect(KoreanAcademicYear.advanceGrade(LearnerGradeChoice.h3, 1), LearnerGradeChoice.none);
    });
  });

  group('StudyTelemetryStore & unmeasured diagnostic axes', () {
    test('caps single question idle time at 180s and computes averages accurately', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = StudyTelemetryStore(prefs);

      final r1 = await store.recordQuestionAttempt(
        subject: StatusSubject.math,
        gradeId: 'm2',
        unitId: 'M2-01',
        unitTitle: '일차부등식',
        axisId: 'concept',
        correct: true,
        elapsedSeconds: 950, // left tablet open -> must cap to 180
        at: DateTime(2026, 12, 18, 10, 0),
      );
      expect(r1.cappedSeconds, 180);

      final r2 = await store.recordQuestionAttempt(
        subject: StatusSubject.math,
        gradeId: 'm2',
        unitId: 'M2-01',
        unitTitle: '일차부등식',
        axisId: 'concept',
        correct: false,
        elapsedSeconds: 40,
        at: DateTime(2026, 12, 18, 10, 2),
      );
      expect(r2.cappedSeconds, 40);

      final avg = store.averageSolveSeconds(
        subject: StatusSubject.math,
        gradeId: 'm2',
      );
      expect(avg, closeTo(110.0, 0.01));
    });

    test('unstudied diagnostic axes return null (측정 전) instead of 0%', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = LearningStatusService(prefs);

      final status = service.computeForGrade(
        LearnerGradeChoice.m2,
        now: DateTime(2026, 12, 18),
      );

      for (final subj in StatusSubject.values) {
        final snap = status.subjects[subj]!;
        for (final axis in snap.axes) {
          expect(axis.score, isNull);
          expect(axis.isMeasured, isFalse);
        }
      }
    });
  });

  group('ProgressFriendsTabs teacher/developer separation', () {
    test('hides 학생관리 tab for students and exposes it for teacher/developer', () {
      final studentTabs = ProgressFriendsTabs.visibleTabs(canManageStudents: false);
      expect(studentTabs.first, ProgressFriendsTabs.status);
      expect(studentTabs.contains(ProgressFriendsTabs.students), isFalse);
      expect(
        ProgressFriendsTabs.indexOf(
          ProgressFriendsTabs.students,
          canManageStudents: false,
        ),
        isNull,
      );

      final teacherTabs = ProgressFriendsTabs.visibleTabs(canManageStudents: true);
      expect(teacherTabs.first, ProgressFriendsTabs.status);
      expect(teacherTabs.contains(ProgressFriendsTabs.students), isTrue);
      expect(
        ProgressFriendsTabs.indexOf(
          ProgressFriendsTabs.students,
          canManageStudents: true,
        ),
        isNotNull,
      );
    });
  });

  group('LearningStatusScreen landscape widget tests', () {
    Future<void> pumpStatusScreen(
      WidgetTester tester, {
      required Size size,
      required SharedPreferences prefs,
      DateTime? clock,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: LearningStatusScreen(clock: clock ?? DateTime(2026, 12, 18)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('renders radar chart, axes, grade pills, and previous-year report on 800x450 without overflow', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final gradeRepo = LearnerGradeRepository(prefs);
      await gradeRepo.save(LearnerGradeChoice.m1, now: DateTime(2026, 5, 1));

      await pumpStatusScreen(
        tester,
        size: const Size(800, 450),
        prefs: prefs,
        clock: DateTime(2027, 3, 1), // triggers auto-promotion m1 -> m2
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('grade-promotion-banner')), findsOneWidget);
      expect(find.byKey(const ValueKey('learning-status-radar-paint')), findsOneWidget);
      expect(find.textContaining('권장 평균'), findsOneWidget);
      expect(find.text('수학 세부 진단 척도'), findsOneWidget);
      expect(find.text('측정 전'), findsWidgets);

      // Switch selected subject to 과학
      await tester.tap(find.byKey(const ValueKey('radar-subject-science')));
      await tester.pumpAndSettle();
      expect(find.text('과학 세부 진단 척도'), findsOneWidget);

      // Open 전년도 통지표
      await tester.tap(find.byKey(const ValueKey('toggle-previous-year-report')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('previous-year-report-view')), findsOneWidget);
      expect(find.text('전년도 통지표'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders cleanly on compact 800x360 landscape with zero overflow', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await LearnerGradeRepository(prefs).save(
        LearnerGradeChoice.h1,
        now: DateTime(2026, 12, 18),
      );

      await pumpStatusScreen(
        tester,
        size: const Size(800, 360),
        prefs: prefs,
        clock: DateTime(2026, 12, 18),
      );

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('learning-status-radar-paint')), findsOneWidget);
      expect(find.byKey(const ValueKey('diagnostic-axes-card')), findsOneWidget);
    });
  });

  group('GuardianStudyInsights v4 집계', () {
    test('repeat count = distinct days of same unit; repeated units ranked',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final t = StudyTelemetryStore(prefs);
      for (final at in [
        DateTime(2026, 12, 10, 9),
        DateTime(2026, 12, 10, 10),
        DateTime(2026, 12, 12, 9),
        DateTime(2026, 12, 15, 9),
      ]) {
        await t.recordQuestionAttempt(
          subject: StatusSubject.math,
          gradeId: 'm1',
          unitId: 'M1-R',
          unitTitle: '반복 단원',
          correct: false,
          elapsedSeconds: 30,
          at: at,
        );
      }
      for (final at in [DateTime(2026, 12, 11, 9), DateTime(2026, 12, 13, 9)]) {
        await t.recordQuestionAttempt(
          subject: StatusSubject.science,
          gradeId: 'm1',
          unitId: 'S-R',
          unitTitle: '과학 반복',
          correct: true,
          elapsedSeconds: 10,
          at: at,
        );
      }
      await t.recordQuestionAttempt(
        subject: StatusSubject.korean,
        gradeId: 'm1',
        unitId: 'K-1',
        unitTitle: '한 번',
        correct: true,
        elapsedSeconds: 10,
        at: DateTime(2026, 12, 14, 9),
      );
      final status = LearningStatusService(prefs)
          .computeForGrade(
        LearnerGradeChoice.m1,
        now: DateTime(2026, 12, 15),
      );
      final ins = GuardianStudyInsightsCollector(prefs).collectLocal(
        status,
        now: DateTime(2026, 12, 15, 20),
        activities: const [],
      );
      expect(ins.repeatDataAvailable, isTrue);
      final rep = ins.repeatedUnits;
      expect(rep.map((u) => u.unitId).toList(), ['M1-R', 'S-R']);
      expect(rep.first.repeatCount, 3);
      expect(rep.first.wrongRatePercent, 100);
      expect(rep.first.avgSeconds, 30);
      expect(ins.baselineSeconds, isNotNull);
      expect(ins.lastStudyAt, DateTime(2026, 12, 15, 9));
      expect(ins.hasDatedRecords, isTrue);
    });

    test('without telemetry, repeat data is unavailable (no fake counts)',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final status = LearningStatusService(prefs)
          .computeForGrade(
        LearnerGradeChoice.m1,
        now: DateTime(2026, 12, 15),
      );
      final ins = GuardianStudyInsightsCollector(prefs).collectLocal(
        status,
        now: DateTime(2026, 12, 15),
        activities: const [],
      );
      expect(ins.repeatDataAvailable, isFalse);
      expect(ins.repeatedUnits, isEmpty);
    });
  });

}
