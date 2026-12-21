import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_children_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_report_service.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/learning_status/data/learning_status_service.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_radar_chart.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _mathRecords(Map<String, int> scores) => jsonEncode({
      for (final e in scores.entries)
        e.key: {'score': e.value, 'grade': e.value >= 90 ? 's' : 'a'},
    });

class _FakeCloud extends Fake implements CloudSyncService {
  _FakeCloud(this.profile);
  final CloudUserProfile profile;

  @override
  bool get isCloudAvailable => true;

  @override
  Future<CloudUserProfile?> fetchByInviteCodeOrEmail(String raw) async =>
      profile;
}

void main() {
  v4PolicyTests();
  group('GuardianScorePolicy', () {
    test('S-grade repeat factors: 1x 90%, 2x 95%, 3x+ 100%, unknown = 1x', () {
      expect(GuardianScorePolicy.sRepeatFactor(null), 0.90);
      expect(GuardianScorePolicy.sRepeatFactor(1), 0.90);
      expect(GuardianScorePolicy.sRepeatFactor(2), 0.95);
      expect(GuardianScorePolicy.sRepeatFactor(3), 1.00);
      expect(GuardianScorePolicy.sRepeatFactor(7), 1.00);
    });

    test('only S-grade (>=90) unit scores are discounted', () {
      expect(GuardianScorePolicy.adjustUnitScore(100), closeTo(90, 1e-9));
      expect(GuardianScorePolicy.adjustUnitScore(100, repeatCount: 2),
          closeTo(95, 1e-9));
      expect(GuardianScorePolicy.adjustUnitScore(100, repeatCount: 3),
          closeTo(100, 1e-9));
      expect(GuardianScorePolicy.adjustUnitScore(90), closeTo(81, 1e-9));
      expect(GuardianScorePolicy.adjustUnitScore(89), 89);
      expect(GuardianScorePolicy.adjustUnitScore(60, repeatCount: 5), 60);
    });

    test('accuracy label shows 측정 중 (N/5단원) under 5 units', () {
      expect(GuardianScorePolicy.accuracyLabelKo(0, 0), '측정 전');
      expect(GuardianScorePolicy.accuracyLabelKo(2, 90), '측정 중 (2/5단원)');
      expect(GuardianScorePolicy.accuracyLabelKo(4, 90), '측정 중 (4/5단원)');
      expect(GuardianScorePolicy.accuracyLabelKo(5, 84.4), '84%');
    });

    test('completion = progress x adjusted accuracy / 100', () {
      expect(GuardianScorePolicy.completionPercent(50, 90), closeTo(45, 1e-9));
      expect(GuardianScorePolicy.completionPercent(100, 100), 100);
      expect(GuardianScorePolicy.completionPercent(0, 90), 0);
    });
  });

  group('LearningStatusService guardian score fields', () {
    test('two 100-point math units no longer read as 100%', () async {
      SharedPreferences.setMockInitialValues({
        'math_best_scores': _mathRecords({'M1-01': 100, 'M1-02': 100}),
      });
      final prefs = await SharedPreferences.getInstance();
      final status = LearningStatusService(prefs)
          .computeForGrade(LearnerGradeChoice.m1, now: DateTime(2026, 12, 21));
      final math = status.subjects[StatusSubject.math]!;
      expect(math.completedCount, 2);
      expect(math.masteryPercent, 100); // 기존 숙련도는 그대로 유지
      expect(math.reportAccuracyPercent, closeTo(90, 1e-9));
      expect(math.accuracyConfirmed, isFalse);
      expect(math.accuracyLabelKo, '측정 중 (2/5단원)');
      expect(math.progressPercent, closeTo(2 / 24 * 100, 1e-9));
      expect(math.completionPercent,
          closeTo(math.progressPercent * 0.9, 1e-9));
      expect(math.repeatCountKnown, isFalse);
    });

    test('five or more units confirm adjusted average accuracy', () async {
      SharedPreferences.setMockInitialValues({
        'math_best_scores': _mathRecords({
          'M1-01': 100,
          'M1-02': 100,
          'M1-03': 80,
          'M1-04': 80,
          'M1-05': 70,
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final status = LearningStatusService(prefs)
          .computeForGrade(LearnerGradeChoice.m1, now: DateTime(2026, 12, 21));
      final math = status.subjects[StatusSubject.math]!;
      expect(math.completedCount, 5);
      expect(math.accuracyConfirmed, isTrue);
      // (90 + 90 + 80 + 80 + 70) / 5 = 82
      expect(math.reportAccuracyPercent, closeTo(82, 1e-9));
      expect(math.accuracyLabelKo, '82%');
      final expectedCompletion = (5 / 24 * 100) * 82 / 100;
      expect(math.completionPercent, closeTo(expectedCompletion, 1e-9));
    });

    test('overall accuracy is weighted by studied units across subjects',
        () async {
      SharedPreferences.setMockInitialValues({
        'math_best_scores': _mathRecords({'M1-01': 100, 'M1-02': 100}),
        'word_best_scores': jsonEncode({
          'themeA': {'score': 60},
          'themeB': {'score': 70},
          'themeC': {'score': 80},
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final status = LearningStatusService(prefs)
          .computeForGrade(LearnerGradeChoice.m1, now: DateTime(2026, 12, 21));
      expect(status.subjects[StatusSubject.english]!.completedCount, 3);
      expect(status.totalStudiedUnits, 5);
      expect(status.overallAccuracyConfirmed, isTrue);
      // (90*2 + 60 + 70 + 80) / 5 = 78
      expect(status.overallReportAccuracyPercent, closeTo(78, 1e-9));
      expect(
        status.overallCompletionPercent,
        closeTo(status.overallProgressPercent * 78 / 100, 1e-9),
      );
    });

    test('no records: accuracy 측정 전 and completion 0', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final status = LearningStatusService(prefs)
          .computeForGrade(LearnerGradeChoice.m1, now: DateTime(2026, 12, 21));
      expect(status.totalStudiedUnits, 0);
      expect(status.overallAccuracyLabelKo, '측정 전');
      expect(status.overallCompletionPercent, 0);
    });
  });

  group('Guardian report gauges widget', () {
    testWidgets('shows three separate gauges and 측정 중 for few units',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'math_best_scores': _mathRecords({'M1-01': 100, 'M1-02': 95}),
      });
      final prefs = await SharedPreferences.getInstance();
      final childRepo = GuardianChildrenRepository(prefs);
      await childRepo.addChild(
        name: '민수',
        grade: LearnerGradeChoice.m1,
        isLocalDevice: true,
      );
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen(
              clock: DateTime(2026, 12, 21),
              bypassPinForTest: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('guardian-score-gauges')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-gauge-progress')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-gauge-accuracy')), findsOneWidget);
      expect(
          find.byKey(const ValueKey('guardian-gauge-completion')), findsOneWidget);
      expect(find.text('진도율'), findsWidgets);
      expect(find.text('평균 정답률'), findsWidgets);
      expect(find.text('종합 완성도'), findsWidgets);
      expect(find.text('측정 중'), findsWidgets);
      expect(find.text('(2/5단원)'), findsOneWidget);
    });
  });

  test('guardian report service exposes status with new fields', () async {
    SharedPreferences.setMockInitialValues({
      'math_best_scores': _mathRecords({'M2-01': 100}),
    });
    final prefs = await SharedPreferences.getInstance();
    final child = (await GuardianChildrenRepository(prefs).addChild(
      name: '민수',
      grade: LearnerGradeChoice.m2,
      isLocalDevice: true,
    ));
    final report = await GuardianReportService(prefs)
        .loadReportForChild(child, now: DateTime(2026, 12, 21));
    final math = report.status.subjects[StatusSubject.math]!;
    expect(math.accuracyLabelKo, '측정 중 (1/5단원)');
    expect(math.reportAccuracyPercent, closeTo(90, 1e-9));
  });

  group('Remote (invite code) child uses the same score rules', () {
    test('per-unit remote scores are S-adjusted at 1x and <5 units is 측정 중',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final child = await GuardianChildrenRepository(prefs).addChild(
        name: '지우',
        grade: LearnerGradeChoice.m1,
        inviteCode: 'jiwoo01',
      );
      final cloud = _FakeCloud(const CloudUserProfile(
        uid: 'u1',
        email: '',
        displayName: '지우',
        inviteCode: 'jiwoo01',
        progress: ProgressSummary(
          math: SubjectProgress(
            levelsCompleted: 2,
            bestAvgScore: 100,
            recentLevels: [
              RecentLevelEntry(levelId: 'M1-01', score: 100),
              RecentLevelEntry(levelId: 'M1-02', score: 100),
            ],
          ),
        ),
      ));
      final report = await GuardianReportService(prefs).loadReportForChild(
        child,
        now: DateTime(2026, 12, 21),
        cloudSync: cloud,
      );
      expect(report.isRemoteData, isTrue);
      final math = report.status.subjects[StatusSubject.math]!;
      expect(math.completedCount, 2);
      expect(math.reportAccuracyPercent, closeTo(90, 1e-9));
      expect(math.accuracyLabelKo, '측정 중 (2/5단원)');
      expect(math.repeatCountKnown, isFalse);
    });

    test('average-only remote summary is conservatively adjusted when S-level',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final child = await GuardianChildrenRepository(prefs).addChild(
        name: '서연',
        grade: LearnerGradeChoice.h1,
        inviteCode: 'sy02',
      );
      final cloud = _FakeCloud(const CloudUserProfile(
        uid: 'u2',
        email: '',
        displayName: '서연',
        inviteCode: 'sy02',
        progress: ProgressSummary(
          science: SubjectProgress(levelsCompleted: 6, bestAvgScore: 96),
          korean: SubjectProgress(levelsCompleted: 5, bestAvgScore: 80),
        ),
      ));
      final report = await GuardianReportService(prefs).loadReportForChild(
        child,
        now: DateTime(2026, 12, 21),
        cloudSync: cloud,
      );
      final sci = report.status.subjects[StatusSubject.science]!;
      expect(sci.accuracyConfirmed, isTrue);
      expect(sci.reportAccuracyPercent, closeTo(96 * 0.9, 1e-9));
      final kor = report.status.subjects[StatusSubject.korean]!;
      expect(kor.reportAccuracyPercent, closeTo(80, 1e-9));
      expect(report.status.totalStudiedUnits, 11);
    });
  });

  group('Guardian report radar and phone tabs', () {
    Future<SharedPreferences> seed() async {
      SharedPreferences.setMockInitialValues({
        'math_best_scores': _mathRecords({
          'M1-01': 100,
          'M1-02': 100,
          'M1-03': 80,
          'M1-04': 80,
          'M1-05': 70,
          'M1-06': 90,
        }),
        'word_best_scores': jsonEncode({
          'themeA': {'score': 95},
          'themeB': {'score': 70},
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      await GuardianChildrenRepository(prefs).addChild(
        name: '민수',
        grade: LearnerGradeChoice.m1,
        isLocalDevice: true,
      );
      return prefs;
    }

    Future<void> pump(WidgetTester tester, SharedPreferences prefs, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen(
              clock: DateTime(2026, 12, 21),
              bypassPinForTest: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('tablet 1280x800 keeps two columns and shows hex radar with legend',
        (tester) async {
      final prefs = await seed();
      await pump(tester, prefs, const Size(1280, 800));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('guardian-phone-tabs')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-radar-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('learning-status-radar-paint')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-report-card-table')),
          findsOneWidget);
      expect(find.text('진도율'), findsWidgets);
      expect(find.text('평균 정답률'), findsWidgets);
      expect(find.text('종합 완성도'), findsWidgets);
      expect(find.textContaining('권장 기준'), findsOneWidget);
    });

    testWidgets('phone 390x844 uses three tabs and renders hex radar without errors',
        (tester) async {
      final prefs = await seed();
      await pump(tester, prefs, const Size(390, 844));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('guardian-phone-tabs')), findsOneWidget);
      // 탭 1: 성적·도형
      expect(find.byKey(const ValueKey('guardian-radar-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('learning-status-radar-paint')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-report-card-table')),
          findsOneWidget);
      expect(find.text('풀이시간 × 정답률 4분면 진단'), findsNothing);
      expect(find.text('최근 학습한 내용'), findsNothing);

      // 탭 2: 진단·습관
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-1')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('풀이시간 × 정답률 4분면 진단'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-radar-card')), findsNothing);

      // 탭 3: 최근학습·숙제
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('최근 학습한 내용'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-subtabs-layout')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-subtabs-horizontal')), findsOneWidget);

      // 다시 탭 1
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-0')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('guardian-radar-card')), findsOneWidget);
    });


    testWidgets(
        'landscape 800x360, 844x390, 800x450, 1280x800 show tabs and switch sections without errors',
        (tester) async {
      final prefs = await seed();
      for (final size in const [
        Size(800, 360),
        Size(844, 390),
        Size(800, 450),
        Size(1280, 800),
      ]) {
        await pump(tester, prefs, size);
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.byKey(const ValueKey('guardian-phone-tabs')), findsOneWidget,
            reason: '$size');
        // 탭 1: 성적·도형 (2단: 성적표 + 육각형 레이더)
        expect(find.byKey(const ValueKey('guardian-report-card-table')),
            findsOneWidget,
            reason: '$size');
        expect(find.byKey(const ValueKey('guardian-radar-card')), findsOneWidget,
            reason: '$size');
        expect(find.text('최근 학습한 내용'), findsNothing, reason: '$size');

        await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-1')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.text('풀이시간 × 정답률 4분면 진단'), findsOneWidget,
            reason: '$size');
        expect(find.byKey(const ValueKey('guardian-radar-card')), findsNothing,
            reason: '$size');

        await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.text('최근 학습한 내용'), findsOneWidget, reason: '$size');
        expect(find.byKey(const ValueKey('guardian-subtabs-layout')),
            findsOneWidget,
            reason: '$size');
        expect(
            find.byKey(ValueKey(size.width >= 640
                ? 'guardian-subtabs-vertical'
                : 'guardian-subtabs-horizontal')),
            findsOneWidget,
            reason: '$size');

        await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-0')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
      }
    });

    testWidgets('student record radar keeps default (non-guardian) rendering',
        (tester) async {
      final prefs = await seed();
      final status = LearningStatusService(prefs)
          .computeForGrade(LearnerGradeChoice.m1, now: DateTime(2026, 12, 21));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              height: 260,
              child: LearningStatusRadarChart(
                status: status,
                selectedSubject: StatusSubject.math,
                onSelectSubject: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final math = status.subjects[StatusSubject.math]!;
      expect(find.text('수학 ${math.masteryPercent.round()}%'), findsOneWidget);
    });
  });
}

void v4PolicyTests() {
  group('GuardianRecommendPolicy v4 (50/30/20)', () {
    test('weights are 0.50 / 0.30 / 0.20', () {
      expect(GuardianRecommendPolicy.wrongRateWeight, 0.50);
      expect(GuardianRecommendPolicy.repeatWeight, 0.30);
      expect(GuardianRecommendPolicy.speedWeight, 0.20);
    });

    test('all metrics measured: weighted sum', () {
      // 오답률 40, 반복 4회 → 100, 풀이 평균의 2배 → 100
      const input = GuardianRecommendInput(
        subjectId: 'math',
        unitId: 'M1-01',
        titleKo: '소인수분해',
        scorePercent: 60,
        repeatCount: 4,
        avgSeconds: 40,
      );
      final s = GuardianRecommendPolicy.recommendScore(input, baselineSeconds: 20);
      expect(s, closeTo(40 * 0.5 + 100 * 0.3 + 100 * 0.2, 0.001));
    });

    test('unmeasured repeat and speed are dropped and weights renormalized', () {
      const input = GuardianRecommendInput(
        subjectId: 'math',
        unitId: 'M1-02',
        titleKo: '정수',
        scorePercent: 30,
      );
      expect(
        GuardianRecommendPolicy.recommendScore(input, baselineSeconds: 20),
        closeTo(70, 0.001),
      );
      // 반복만 측정: (70*0.5 + 100*0.3) / 0.8
      const withRepeat = GuardianRecommendInput(
        subjectId: 'math',
        unitId: 'M1-03',
        titleKo: '유리수',
        scorePercent: 30,
        repeatCount: 4,
      );
      expect(
        GuardianRecommendPolicy.recommendScore(withRepeat),
        closeTo((70 * 0.5 + 100 * 0.3) / 0.8, 0.001),
      );
    });

    test('rank orders by score and adds reason tags', () {
      final ranked = GuardianRecommendPolicy.rank(
        const [
          GuardianRecommendInput(
              subjectId: 'math', unitId: 'a', titleKo: 'A', scorePercent: 95),
          GuardianRecommendInput(
              subjectId: 'math',
              unitId: 'b',
              titleKo: 'B',
              scorePercent: 50,
              repeatCount: 3,
              avgSeconds: 50),
          GuardianRecommendInput(
              subjectId: 'math', unitId: 'c', titleKo: 'C', scorePercent: 80),
        ],
        baselineSeconds: 20,
      );
      expect(ranked.first.input.unitId, 'b');
      expect(ranked.first.rank, 1);
      expect(ranked.first.tagsKo, containsAll(['오답률 높음', '3회 반복', '풀이 느림']));
      expect(ranked[1].input.unitId, 'c');
      expect(ranked[2].input.unitId, 'a');
    });
  });
}
