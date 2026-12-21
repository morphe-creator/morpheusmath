import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/teacher_student_insight.dart';
import 'package:morpheusmath/features/social/presentation/teacher_student_insight_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('teacher insight summarizes cloud achievement, recent dates, and weak math units first', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final progress = ProgressSummary(
      math: SubjectProgress(
        levelsCompleted: 3,
        bestAvgScore: 72,
        recentLevels: [
          RecentLevelEntry(
            levelId: 'M-LOW',
            score: 55,
            grade: 'c',
            at: DateTime(2026, 12, 18, 13, 5),
          ),
          RecentLevelEntry(
            levelId: 'M-OK',
            score: 92,
            grade: 's',
            at: DateTime(2026, 12, 17, 10),
          ),
        ],
      ),
      science: SubjectProgress(
        levelsCompleted: 1,
        bestAvgScore: 60,
        recentLevels: [
          RecentLevelEntry(levelId: 'SCI-LOW', score: 60, at: DateTime(2026, 12, 16, 9)),
        ],
      ),
    );
    final insight = await TeacherStudentInsightService(prefs).build(
      progress: progress,
      includeLocalRecords: false,
    );
    expect(insight.achievements.any((a) => a.levelsCompleted == 3), isTrue);
    expect(insight.recentActivities.first.unitId, 'M-LOW');
    expect(insight.weaknesses.first.subject, StatusSubject.math);
    expect(insight.weaknesses.map((w) => w.stageId), containsAll(['M-LOW', 'SCI-LOW']));
    expect(insight.weaknesses.any((w) => w.stageId == 'M-OK'), isFalse);
    expect(insight.recommendations.first.stageId, 'M-LOW');
    expect(insight.usedLocalWrongNotes, isFalse);

    final groups = GuardianRecentActivityCollector.groupByDay(
      insight.recentActivities,
      now: DateTime(2026, 12, 18, 15),
    );
    expect(groups.first.headerKo, startsWith('오늘 (12/18'));
    expect(groups.any((g) => g.headerKo.startsWith('어제 (12/17')), isTrue);
  });

  test('empty cloud progress yields honest empty recent and weakness lists', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final insight = await TeacherStudentInsightService(prefs).build(
      progress: const ProgressSummary(),
      includeLocalRecords: false,
    );
    expect(insight.recentActivities, isEmpty);
    expect(insight.weaknesses, isEmpty);
    expect(insight.recommendations, isEmpty);
  });

  testWidgets('teacher insight panel shows date headers and fits landscape sizes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final insight = TeacherStudentInsight(
      achievements: const [
        TeacherSubjectAchievement(labelKo: '수학', levelsCompleted: 2, bestAvgScore: 70),
      ],
      recentActivities: [
        GuardianRecentActivity(
          at: DateTime(2026, 12, 18, 13, 5),
          subject: StatusSubject.math,
          unitId: 'M-LOW',
          titleKo: '일차방정식',
          resultKo: 'C등급 · 55점',
        ),
        GuardianRecentActivity(
          at: DateTime(2026, 12, 17, 9),
          subject: StatusSubject.science,
          unitId: 'SCI',
          titleKo: '과학 단원',
          resultKo: '60점',
        ),
      ],
      weaknesses: const [
        TeacherWeaknessItem(
          subject: StatusSubject.math,
          homeworkSubject: HomeworkSubject.math,
          stageId: 'M-LOW',
          titleKo: '일차방정식',
          wrongCount: 3,
          reasonKo: '오답노트 3문항',
          conceptKo: '이항할 때 부호',
        ),
      ],
      recommendations: const [
        TeacherWeaknessItem(
          subject: StatusSubject.math,
          homeworkSubject: HomeworkSubject.math,
          stageId: 'M-LOW',
          titleKo: '일차방정식',
          wrongCount: 3,
          reasonKo: '오답노트 3문항',
        ),
      ],
      usedLocalWrongNotes: true,
      recommendationSourceKo: '약점 단원 우선 추천',
    );

    for (final size in const [Size(800, 450), Size(800, 360)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  TeacherStudentInsightPanel(
                    studentUid: 'student-1',
                    progress: const ProgressSummary(),
                    canAssign: true,
                    now: DateTime(2026, 12, 18, 15),
                    insightOverride: insight,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('과목별 성취도 요약'), findsOneWidget);
      expect(find.textContaining('오늘 (12/18'), findsOneWidget);
      expect(find.textContaining('어제 (12/17'), findsOneWidget);
      expect(find.textContaining('부족 개념: 이항할 때 부호'), findsOneWidget);
      expect(find.byKey(const ValueKey('teacher-recommend-send-btn')), findsOneWidget);
    }
  });
}
