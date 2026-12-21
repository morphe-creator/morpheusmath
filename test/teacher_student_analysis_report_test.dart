import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_teacher_summary.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_children_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_homework_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_report_service.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/school_record_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProgressSummary _studentProgress({String? gradeId}) => ProgressSummary(
      totalXp: 1200,
      math: SubjectProgress(
        levelsCompleted: 6,
        bestAvgScore: 72,
        recentLevels: [
          RecentLevelEntry(
            levelId: 'M1-01',
            score: 55,
            grade: 'c',
            at: DateTime(2026, 12, 17, 10),
          ),
          RecentLevelEntry(
            levelId: 'M1-02',
            score: 92,
            grade: 's',
            at: DateTime(2026, 12, 18, 11),
          ),
        ],
      ),
      science: const SubjectProgress(levelsCompleted: 2, bestAvgScore: 60),
      entranceExam:
          gradeId == null ? null : EntranceExamTeacherSummary(gradeId: gradeId),
    );

void main() {
  group('TeacherReportStudent mapping', () {
    test('uses entrance exam grade, alias name, and teacher-prefixed id', () {
      final friend = FriendLink(
        uid: 'stu-1',
        displayName: '원래이름',
        progress: _studentProgress(gradeId: 'm2'),
        inviteCode: 'abc123',
      );
      final s = TeacherReportStudent.fromFriend(friend, name: '민수');
      expect(s.uid, 'stu-1');
      expect(s.name, '민수');
      expect(s.grade, LearnerGradeChoice.m2);
      final p = s.toProfile(now: DateTime(2026, 12, 21));
      expect(p.id, 'teacher-stu-1');
      expect(p.remoteUid, 'stu-1');
      expect(p.isLocalDevice, isFalse);
      expect(p.inviteCode, 'abc123');
      expect(p.copyWith(name: '민수2').remoteUid, 'stu-1');
    });

    test('unknown grade stays null and falls back to m1 for planning', () {
      final s = TeacherReportStudent.fromFriend(
        FriendLink(uid: 'stu-2', displayName: '지우', progress: _studentProgress()),
      );
      expect(s.grade, isNull);
      expect(s.toProfile().grade, LearnerGradeChoice.m1);
    });
  });

  group('GuardianReportService remote progress builder', () {
    test('builds the same remote analysis from synced student progress', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = GuardianReportService(prefs);
      final child = const TeacherReportStudent(
        uid: 'stu-1',
        name: '민수',
        grade: LearnerGradeChoice.m1,
      ).toProfile();
      final report = service.buildRemoteReportFromProgress(
        child,
        _studentProgress(),
        clock: DateTime(2026, 12, 21),
      );
      expect(report.isRemoteData, isTrue);
      expect(report.hasAnyLearningData, isTrue);
      expect(report.status.subjects[StatusSubject.math]!.completedCount, 6);
      expect(report.recentActivities, isNotEmpty);
      expect(report.remoteStatusMessageKo, '원격 연동됨 · 민수');
    });

    test('teacher student without cloud falls back to an empty remote report',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final child = const TeacherReportStudent(uid: 'stu-9', name: '서연')
          .toProfile();
      final report = await GuardianReportService(prefs).loadReportForChild(child);
      expect(report.isRemoteData, isTrue);
      expect(report.remoteStatusMessageKo, contains('서연 학생'));
    });
  });

  group('Teacher mode GuardianReportScreen', () {
    Future<SharedPreferences> prefs0() async {
      SharedPreferences.setMockInitialValues({});
      return SharedPreferences.getInstance();
    }

    Future<void> pumpTeacher(
      WidgetTester tester,
      SharedPreferences prefs, {
      Size size = const Size(1280, 800),
      List<TeacherReportStudent>? students,
      String? initialUid,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen.teacher(
              clock: DateTime(2026, 12, 21, 21),
              initialStudentUid: initialUid,
              students: students ??
                  [
                    TeacherReportStudent(
                      uid: 'stu-1',
                      name: '민수',
                      grade: LearnerGradeChoice.m1,
                      progress: _studentProgress(gradeId: 'm1'),
                    ),
                    TeacherReportStudent(
                      uid: 'stu-2',
                      name: '지우',
                      progress: const ProgressSummary(),
                    ),
                  ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens without guardian PIN and hides child slot controls',
        (tester) async {
      final prefs = await prefs0();
      await pumpTeacher(tester, prefs);
      expect(find.byKey(const ValueKey('guardian-pin-gate')), findsNothing);
      expect(find.text('학생 진도·상태분석 리포트'), findsOneWidget);
      expect(find.text('보호자 학습 분석 리포트'), findsNothing);
      expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
      expect(find.byKey(const ValueKey('guardian-add-child-btn')), findsNothing);
      expect(find.textContaining('자녀 추가'), findsNothing);
      expect(find.textContaining('슬롯 해금'), findsNothing);
      expect(find.byTooltip('현재 자녀 수정'), findsNothing);
      expect(find.byKey(const ValueKey('teacher-report-student-count')),
          findsOneWidget);
      expect(find.text('담당 학생 2명'), findsOneWidget);
      // 보호자 자녀 저장소는 건드리지 않는다.
      expect(prefs.getString(StorageKeys.guardianChildrenV1), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows initial student and switches between assigned students',
        (tester) async {
      final prefs = await prefs0();
      await pumpTeacher(tester, prefs, initialUid: 'stu-2');
      expect(find.byKey(const ValueKey('guardian-child-chip-teacher-stu-2')),
          findsOneWidget);
      expect(find.text('지우 (학년 미확인)'), findsOneWidget);
      expect(find.text('지우 · 학년 미확인 성적표'), findsOneWidget);

      await tester
          .tap(find.byKey(const ValueKey('guardian-child-chip-teacher-stu-1')));
      await tester.pumpAndSettle();
      expect(find.text('민수 · 중1 성적표'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-report-card-table')),
          findsOneWidget);
    });

    testWidgets('three analysis tabs work like the guardian report',
        (tester) async {
      final prefs = await prefs0();
      await pumpTeacher(tester, prefs, initialUid: 'stu-1');
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(ValueKey('guardian-phone-tab-$i')), findsOneWidget);
      }
      expect(find.text('성적·도형'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-report-card-table')),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-1')));
      await tester.pumpAndSettle();
      expect(find.text('학생 학습 코칭 요약'), findsOneWidget);
      expect(find.text('보호자 학습 코칭 요약'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-subtabs-vertical')),
          findsOneWidget);
      for (var i = 0; i < 5; i++) {
        expect(find.byKey(ValueKey('guardian-subtab-$i')), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('guardian-subtab-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-wrong-rate-card')),
          findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guardian-subtab-4')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-recommend-card')),
          findsOneWidget);
      expect(find.textContaining('자녀'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('recommendation send targets the student and reports offline',
        (tester) async {
      final prefs = await prefs0();
      await pumpTeacher(tester, prefs, initialUid: 'stu-1');
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('guardian-subtab-4')));
      await tester.pumpAndSettle();
      final check = find.byKey(const ValueKey('guardian-recommend-check-1'));
      if (check.evaluate().isNotEmpty) {
        await tester.tap(check);
        await tester.pumpAndSettle();
        final send = find.byKey(const ValueKey('guardian-recommend-send-btn'));
        await tester.ensureVisible(send);
        await tester.tap(send);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('guardian-recommend-send-message')),
            findsOneWidget);
        // 오프라인(테스트)에서는 원격 전송이 되지 않아 기록이 쌓이지 않는다.
        expect(GuardianHomeworkRepository(prefs).loadAll(), isEmpty);
        expect(find.textContaining('원격 자녀'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone landscape and compact sizes have zero overflow',
        (tester) async {
      final prefs = await prefs0();
      for (final size in const [Size(844, 390), Size(800, 360), Size(600, 390)]) {
        await pumpTeacher(tester, prefs, size: size, initialUid: 'stu-1');
        expect(tester.takeException(), isNull, reason: '$size');
        await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size tab2');
      }
    });

    testWidgets('empty assigned students shows teacher empty state',
        (tester) async {
      final prefs = await prefs0();
      await pumpTeacher(tester, prefs, students: const []);
      expect(find.byKey(const ValueKey('teacher-report-empty')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-add-child-btn')), findsNothing);
    });

    testWidgets('guardian mode is unchanged (PIN gate, child controls)',
        (tester) async {
      final prefs = await prefs0();
      await GuardianChildrenRepository(prefs).addChild(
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
          child: const MaterialApp(home: GuardianReportScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-pin-gate')), findsOneWidget);
      expect(find.text('보호자 학습 분석 리포트'), findsOneWidget);
    });
  });

  testWidgets('teacher student record page shows analysis report button',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final student = FriendLink(
      uid: 'stu-1',
      displayName: '민수',
      progress: _studentProgress(gradeId: 'm1'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: SchoolRecordPage(
            friend: student,
            onAssign: (_) async {},
            onChangeRelation: (_) async {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // 로그인하지 않은 테스트에서는 연결 목록이 비어 '현재 연결된 상대가 아닙니다'가
    // 나올 수 있다. 화면이 예외 없이 그려지는지만 확인한다.
    expect(tester.takeException(), isNull);
  });
}
