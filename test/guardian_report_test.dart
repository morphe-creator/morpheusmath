import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_sequential_homework.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_homework_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_children_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_pin_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_report_service.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';
import 'package:morpheusmath/features/learning_status/data/study_telemetry_store.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_diagnostic/presentation/learner_grade_prompt.dart';
import 'package:morpheusmath/features/profile/data/user_profile_role_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GuardianPinRepository (salt + SHA-256)', () {
    test('sets, verifies, rejects wrong PIN, changes, and resets PIN without storing plaintext', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = GuardianPinRepository(prefs);

      expect(repo.hasPin, isFalse);
      await repo.setPin('2468');
      expect(repo.hasPin, isTrue);

      final rawStored = prefs.getString(StorageKeys.guardianPinHashV1)!;
      expect(rawStored.contains('2468'), isFalse);
      expect(rawStored.contains(':'), isTrue);

      expect(repo.verifyPin('2468'), isTrue);
      expect(repo.verifyPin('1111'), isFalse);
      expect(repo.verifyPin('123'), isFalse);

      expect(await repo.changePin(currentPin: '0000', newPin: '9876'), isFalse);
      expect(await repo.changePin(currentPin: '2468', newPin: '9876'), isTrue);
      expect(repo.verifyPin('2468'), isFalse);
      expect(repo.verifyPin('9876'), isTrue);

      await repo.resetPin();
      expect(repo.hasPin, isFalse);
      expect(repo.verifyPin('9876'), isFalse);
    });
  });

  group('GuardianChildrenRepository (max 3 children)', () {
    test('supports add/update/remove and blocks 4th child at domain level', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = GuardianChildrenRepository(prefs);

      final c1 = await repo.addChild(name: '민수', grade: LearnerGradeChoice.m2, isLocalDevice: true);
      await prefs.setInt(StorageKeys.guardianUnlockedSlotsV1, 3);
      final c2 = await repo.addChild(name: '지우', grade: LearnerGradeChoice.e5, inviteCode: 'jiwoo01');
      final c3 = await repo.addChild(name: '서연', grade: LearnerGradeChoice.h1, inviteCode: 'sy02');

      expect(repo.loadAll().length, 3);
      expect(repo.canAddMore, isFalse);

      await expectLater(
        () => repo.addChild(name: '넷째', grade: LearnerGradeChoice.e3),
        throwsA(isA<GuardianChildLimitException>()),
      );

      await repo.updateChild(c2.copyWith(name: '지우(수정)', grade: LearnerGradeChoice.e6));
      expect(repo.loadAll().firstWhere((c) => c.id == c2.id).name, '지우(수정)');
      expect(repo.loadAll().firstWhere((c) => c.id == c2.id).grade, LearnerGradeChoice.e6);

      await repo.removeChild(c3.id);
      expect(repo.loadAll().length, 2);
      expect(repo.canAddMore, isTrue);
      expect(repo.loadAll().any((c) => c.id == c1.id), isTrue);
    });
  });

  group('SolveQuadrant & GuardianReportService analytics', () {
    test('classifies all 4 time x accuracy quadrants accurately', () {
      expect(
        SolveQuadrant.classify(avgSeconds: 25, accuracyPercent: 85),
        SolveQuadrant.fastAccurate,
      );
      expect(
        SolveQuadrant.classify(avgSeconds: 70, accuracyPercent: 80),
        SolveQuadrant.carefulAccurate,
      );
      expect(
        SolveQuadrant.classify(avgSeconds: 18, accuracyPercent: 45),
        SolveQuadrant.hastyGuess,
      );
      expect(
        SolveQuadrant.classify(avgSeconds: 85, accuracyPercent: 40),
        SolveQuadrant.needsConceptReview,
      );
    });

    test('computes subject preference and avoidance tags from telemetry', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final telemetry = StudyTelemetryStore(prefs);
      final now = DateTime(2026, 12, 18, 12, 0);

      for (var i = 0; i < 4; i++) {
        await telemetry.recordQuestionAttempt(
          subject: StatusSubject.math,
          gradeId: 'm2',
          unitId: 'M2-1',
          unitTitle: '일차부등식',
          axisId: 'concept',
          correct: true,
          elapsedSeconds: 30,
          at: now,
        );
      }
      await telemetry.recordQuestionAttempt(
        subject: StatusSubject.english,
        gradeId: 'm2',
        unitId: 'EN-1',
        unitTitle: '어휘',
        axisId: 'vocab',
        correct: false,
        elapsedSeconds: 15,
        at: now,
      );

      final child = GuardianChildProfile(
        id: 'local-1',
        name: '민수',
        grade: LearnerGradeChoice.m2,
        isLocalDevice: true,
        createdAt: now,
      );
      final report = await GuardianReportService(prefs)
          .loadReportForChild(child, now: now);

      expect(report.hasAnyLearningData, isTrue);
      expect(report.quadrantPoints.length, 2);
      expect(
        report.preferences.firstWhere((p) => p.subject == StatusSubject.math).tagKo,
        '선호 과목',
      );
      expect(
        report.preferences.any((p) => p.tagKo == '회피 주의'),
        isTrue,
      );
      expect(report.coachingMessages, isNotEmpty);
    });
  });

  group('UserProfileRoleRepository (role, 7-day cooldown, diagnostic sync)', () {
    test('enforces 7-day cooldown after change (blocks day 6, allows day 7) and syncs diagnostics', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.mathDiagnostic: '{"old":"m1"}',
        StorageKeys.entranceExamRetakeUsedV1: '["math"]',
        'school_subject_records_v1': '{"math":{"M1-01":{"score":95}}}',
      });
      final prefs = await SharedPreferences.getInstance();
      final roleRepo = UserProfileRoleRepository(prefs);
      final gradeRepo = LearnerGradeRepository(prefs);

      final day0 = DateTime(2026, 12, 1, 10, 0);
      // Initial setup (no prior role or grade) -> no cooldown triggered
      final initRes = await roleRepo.applySelection(
        role: UserProfileRole.student,
        studentGrade: LearnerGradeChoice.m1,
        now: day0,
      );
      expect(initRes.applied, isTrue);
      expect(roleRepo.canChange(now: day0), isTrue);
      expect(roleRepo.displayBadgeKo(), '중1');

      // Change grade m1 -> m2 -> starts 7-day cooldown & resets grade-bound diagnostic keys ONLY
      final changeRes = await roleRepo.applySelection(
        role: UserProfileRole.student,
        studentGrade: LearnerGradeChoice.m2,
        now: day0.add(const Duration(hours: 1)),
      );
      expect(changeRes.applied, isTrue);
      expect(changeRes.syncedDiagnostics, isTrue);
      expect(gradeRepo.load(), LearnerGradeChoice.m2);
      expect(prefs.getString(StorageKeys.mathDiagnostic), isNull);
      expect(prefs.getString(StorageKeys.entranceExamRetakeUsedV1), isNull);
      // Subject learning scores MUST NOT be deleted
      expect(prefs.getString('school_subject_records_v1'), isNotNull);

      // Day 6 -> blocked by cooldown
      final day6 = day0.add(const Duration(days: 6));
      expect(roleRepo.canChange(now: day6), isFalse);
      final blockedRes = await roleRepo.applySelection(
        role: UserProfileRole.guardian,
        now: day6,
      );
      expect(blockedRes.applied, isFalse);
      expect(blockedRes.blockedByCooldown, isTrue);
      expect(roleRepo.loadRole(), UserProfileRole.student);

      // Day 7 (+ 2 hours) -> allowed!
      final day7 = day0.add(const Duration(days: 7, hours: 2));
      expect(roleRepo.canChange(now: day7), isTrue);
      final allowedRes = await roleRepo.applySelection(
        role: UserProfileRole.guardian,
        now: day7,
      );
      expect(allowedRes.applied, isTrue);
      expect(roleRepo.loadRole(), UserProfileRole.guardian);
      expect(roleRepo.displayBadgeKo(), '부모');
    });
  });

  group('GuardianReportScreen & LearnerGradeSettingsScreen widget tests', () {
    Future<void> pumpGuardian(
      WidgetTester tester, {
      required Size size,
      required SharedPreferences prefs,
      bool bypassPin = true,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen(
              clock: DateTime(2026, 12, 18),
              bypassPinForTest: bypassPin,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('PIN setup flow (enter twice) unlocks guardian report', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await pumpGuardian(
        tester,
        size: const Size(800, 450),
        prefs: prefs,
        bypassPin: false,
      );

      expect(find.byKey(const ValueKey('guardian-pin-gate')), findsOneWidget);
      for (final d in ['1', '2', '3', '4']) {
        await tester.tap(find.byKey(ValueKey('pin-key-$d')));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      for (final d in ['1', '2', '3', '4']) {
        await tester.tap(find.byKey(ValueKey('pin-key-$d')));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('guardian-report-card-table')), findsOneWidget);
      expect(GuardianPinRepository(prefs).verifyPin('1234'), isTrue);
    });

    testWidgets('switches children and disables add button at 3/3 on 800x450 and 800x360 with zero overflow', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final childRepo = GuardianChildrenRepository(prefs);
      final c1 = await childRepo.addChild(name: '민수', grade: LearnerGradeChoice.m2, isLocalDevice: true);
      await prefs.setInt(StorageKeys.guardianUnlockedSlotsV1, 3);
      final c2 = await childRepo.addChild(name: '지우', grade: LearnerGradeChoice.e5, inviteCode: 'jiwoo01');
      await childRepo.addChild(name: '서연', grade: LearnerGradeChoice.h1, inviteCode: 'sy02');

      await pumpGuardian(tester, size: const Size(800, 450), prefs: prefs);
      expect(tester.takeException(), isNull);
      expect(find.text('민수 · 중2 성적표'), findsOneWidget);
      expect(find.text('3/3'), findsOneWidget);

      final addBtn = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('guardian-add-child-btn')),
      );
      expect(addBtn.onPressed, isNull);

      // Switch to 2nd child
      await tester.tap(find.byKey(ValueKey('guardian-child-chip-${c2.id}')));
      await tester.pumpAndSettle();
      expect(find.text('지우 · 초5 성적표'), findsOneWidget);
      expect(c1.id, isNot(c2.id));

      // Compact 800x360 landscape
      await pumpGuardian(tester, size: const Size(800, 360), prefs: prefs);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('guardian-report-card-table')), findsOneWidget);
    });

    testWidgets('LearnerGradeSettingsScreen shows 7-day cooldown banner and disables save button', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final roleRepo = UserProfileRoleRepository(prefs);
      final t0 = DateTime(2026, 12, 10, 9, 0);
      await roleRepo.applySelection(
        role: UserProfileRole.student,
        studentGrade: LearnerGradeChoice.m1,
        now: t0,
      );
      await roleRepo.applySelection(
        role: UserProfileRole.student,
        studentGrade: LearnerGradeChoice.m2,
        now: t0.add(const Duration(minutes: 5)),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: LearnerGradeSettingsScreen(
              clock: t0.add(const Duration(days: 2)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('profile-role-cooldown-banner')), findsOneWidget);
      final saveBtn = tester.widget<FilledButton>(
        find.byKey(const ValueKey('profile-role-save-btn')),
      );
      expect(saveBtn.onPressed, isNull);
    });
  });

  group('Guardian child slot unlock (universal stars) and invite code', () {

    Future<void> pumpGuardian(
      WidgetTester tester, {
      required Size size,
      required SharedPreferences prefs,
      bool bypassPin = true,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen(
              clock: DateTime(2026, 12, 18),
              bypassPinForTest: bypassPin,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }
    test('defaults to 1 free slot; 2nd slot costs 500 and 3rd slot costs 300', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = GuardianChildrenRepository(prefs);

      expect(repo.unlockedSlots, 1);
      expect(GuardianChildrenRepository.freeSlots, 1);
      expect(GuardianChildrenRepository.unlockCostForSlot(2), 500);
      expect(GuardianChildrenRepository.unlockCostForSlot(3), 300);
      expect(repo.nextLockedSlotIndex, 2);
      expect(repo.nextUnlockCost, 500);

      await repo.addChild(name: '민수', grade: LearnerGradeChoice.m2, isLocalDevice: true);
      expect(repo.hasFreeUnlockedSlot, isFalse);

      await expectLater(
        () => repo.addChild(name: '지우', grade: LearnerGradeChoice.e5, inviteCode: 'jiwoo01'),
        throwsA(
          isA<GuardianSlotLockedException>()
              .having((e) => e.nextSlotIndex, 'nextSlotIndex', 2)
              .having((e) => e.requiredUniversalStars, 'requiredUniversalStars', 500),
        ),
      );
      expect(repo.loadAll().length, 1);
    });

    test('insufficient universal stars fails unlock and leaves balance unchanged', () async {
      SharedPreferences.setMockInitialValues({StorageKeys.redStars: 499});
      final prefs = await SharedPreferences.getInstance();
      final repo = GuardianChildrenRepository(prefs);
      final wallet = GamificationRepository(prefs);
      await repo.addChild(name: '민수', grade: LearnerGradeChoice.m2, isLocalDevice: true);

      final result = await repo.unlockNextSlot(wallet);
      expect(result, GuardianSlotUnlockResult.insufficientStars);
      expect(wallet.starsOf(StarKind.red), 499);
      expect(repo.unlockedSlots, 1);
    });

    test('spends universal stars, unlocks permanently, and does not charge after delete and re-add', () async {
      SharedPreferences.setMockInitialValues({StorageKeys.redStars: 1000});
      final prefs = await SharedPreferences.getInstance();
      final repo = GuardianChildrenRepository(prefs);
      final wallet = GamificationRepository(prefs);
      await repo.addChild(name: '민수', grade: LearnerGradeChoice.m2, isLocalDevice: true);

      expect(await repo.unlockNextSlot(wallet), GuardianSlotUnlockResult.unlocked);
      expect(wallet.starsOf(StarKind.red), 500);
      expect(repo.unlockedSlots, 2);
      expect(prefs.getInt(StorageKeys.guardianUnlockedSlotsV1), 2);
      expect(repo.nextUnlockCost, 300);

      final c2 = await repo.addChild(
        name: '지우',
        grade: LearnerGradeChoice.e5,
        inviteCode: 'jiwoo01',
      );
      expect(repo.loadAll().length, 2);

      await expectLater(
        () => repo.addChild(name: '서연', grade: LearnerGradeChoice.h1, inviteCode: 'sy02'),
        throwsA(
          isA<GuardianSlotLockedException>()
              .having((e) => e.nextSlotIndex, 'nextSlotIndex', 3)
              .having((e) => e.requiredUniversalStars, 'requiredUniversalStars', 300),
        ),
      );

      expect(await repo.unlockNextSlot(wallet), GuardianSlotUnlockResult.unlocked);
      expect(wallet.starsOf(StarKind.red), 200);
      expect(repo.unlockedSlots, 3);
      await repo.addChild(name: '서연', grade: LearnerGradeChoice.h1, inviteCode: 'sy02');
      expect(repo.loadAll().length, 3);
      expect(await repo.unlockNextSlot(wallet), GuardianSlotUnlockResult.maxReached);
      expect(wallet.starsOf(StarKind.red), 200);

      await repo.removeChild(c2.id);
      expect(repo.loadAll().length, 2);
      expect(repo.unlockedSlots, 3);
      final reloaded = GuardianChildrenRepository(prefs);
      expect(reloaded.unlockedSlots, 3);
      expect(reloaded.hasFreeUnlockedSlot, isTrue);

      await reloaded.addChild(name: '하준', grade: LearnerGradeChoice.e4, inviteCode: 'hajun03');
      expect(reloaded.loadAll().length, 3);
      expect(wallet.starsOf(StarKind.red), 200);
    });

    test('added children require invite code and duplicate codes are blocked', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.redStars: 1000,
        StorageKeys.guardianUnlockedSlotsV1: 3,
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = GuardianChildrenRepository(prefs);
      await repo.addChild(name: '민수', grade: LearnerGradeChoice.m2, isLocalDevice: true);

      await expectLater(
        () => repo.addChild(name: '지우', grade: LearnerGradeChoice.e5),
        throwsA(isA<GuardianInviteCodeException>().having((e) => e.duplicate, 'duplicate', isFalse)),
      );
      await expectLater(
        () => repo.addChild(name: '지우', grade: LearnerGradeChoice.e5, inviteCode: '   '),
        throwsA(isA<GuardianInviteCodeException>()),
      );
      expect(repo.loadAll().length, 1);

      await repo.addChild(name: '지우', grade: LearnerGradeChoice.e5, inviteCode: 'Jiwoo01');
      await expectLater(
        () => repo.addChild(name: '서연', grade: LearnerGradeChoice.h1, inviteCode: ' jiwoo01 '),
        throwsA(isA<GuardianInviteCodeException>().having((e) => e.duplicate, 'duplicate', isTrue)),
      );
      expect(repo.loadAll().length, 2);
      expect(repo.isInviteCodeRegistered('JIWOO01'), isTrue);
    });

    testWidgets('locked slot button, unlock dialog, and insufficient-star guidance have zero overflow', (tester) async {
      SharedPreferences.setMockInitialValues({StorageKeys.redStars: 120});
      final prefs = await SharedPreferences.getInstance();

      await pumpGuardian(tester, size: const Size(800, 450), prefs: prefs);
      expect(tester.takeException(), isNull);
      expect(find.text('슬롯 해금 (만능별 500개)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('guardian-add-child-btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-unlock-slot-dialog')), findsOneWidget);
      expect(find.text('2번째 자녀 슬롯을 만능별 500개로 영구 해금할까요?'), findsOneWidget);
      expect(find.text('현재 보유 만능별: 120개'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('guardian-unlock-slot-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-insufficient-stars-dialog')), findsOneWidget);
      expect(find.textContaining('현재 보유 만능별 120개 / 필요 만능별 500개'), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-go-shop-btn')), findsOneWidget);
      expect(prefs.getInt(StorageKeys.redStars), 120);
      expect(GuardianChildrenRepository(prefs).unlockedSlots, 1);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();

      await pumpGuardian(tester, size: const Size(800, 360), prefs: prefs);
      expect(tester.takeException(), isNull);
      expect(find.text('슬롯 해금 (만능별 500개)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guardian-add-child-btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-unlock-slot-dialog')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('unlocking a slot spends stars and opens required invite-code dialog', (tester) async {
      SharedPreferences.setMockInitialValues({StorageKeys.redStars: 800});
      final prefs = await SharedPreferences.getInstance();

      await pumpGuardian(tester, size: const Size(800, 450), prefs: prefs);
      await tester.tap(find.byKey(const ValueKey('guardian-add-child-btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('guardian-unlock-slot-confirm')));
      await tester.pumpAndSettle();

      expect(prefs.getInt(StorageKeys.redStars), 300);
      expect(GuardianChildrenRepository(prefs).unlockedSlots, 2);
      expect(find.text('자녀 추가'), findsOneWidget);
      expect(find.byKey(const ValueKey('child-code-input')), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('child-name-input')), '지우');
      await tester.tap(find.byKey(const ValueKey('child-save-btn')));
      await tester.pumpAndSettle();
      expect(find.text('자녀의 모페스쿨 아이디코드를 입력해 주세요.'), findsOneWidget);
      expect(GuardianChildrenRepository(prefs).loadAll().length, 1);

      await tester.enterText(find.byKey(const ValueKey('child-code-input')), 'jiwoo01');
      await tester.tap(find.byKey(const ValueKey('child-save-btn')));
      await tester.pumpAndSettle();
      final saved = GuardianChildrenRepository(prefs).loadAll();
      expect(saved.length, 2);
      expect(saved.last.inviteCode, 'jiwoo01');
      expect(find.text('슬롯 해금 (만능별 300개)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });


  group('Guardian recent activities and sequential homework', () {
    test('local recent activities are aggregated newest first and empty when no records', () async {
      SharedPreferences.setMockInitialValues({});
      var prefs = await SharedPreferences.getInstance();
      final service = GuardianReportService(prefs);
      final child = GuardianChildProfile(
        id: 'local-primary',
        name: '민수',
        grade: LearnerGradeChoice.m2,
        isLocalDevice: true,
        createdAt: DateTime(2026, 12, 1),
      );
      final empty = await service.loadReportForChild(child, now: DateTime(2026, 12, 18, 14));
      expect(empty.recentActivities, isEmpty);

      final telemetry = StudyTelemetryStore(prefs);
      await telemetry.recordQuestionAttempt(
        subject: StatusSubject.math,
        gradeId: 'm2',
        unitId: 'M2-INEQ',
        unitTitle: '일차부등식',
        axisId: 'concept',
        correct: true,
        elapsedSeconds: 30,
        at: DateTime(2026, 12, 18, 13, 5),
      );
      await telemetry.recordQuestionAttempt(
        subject: StatusSubject.math,
        gradeId: 'm2',
        unitId: 'M2-INEQ',
        unitTitle: '일차부등식',
        axisId: 'concept',
        correct: false,
        elapsedSeconds: 20,
        at: DateTime(2026, 12, 18, 13, 8),
      );
      await SchoolRecordRepository(prefs).save(
        subject: 'korean',
        stageId: 'K-01',
        score: 80,
      );
      prefs = await SharedPreferences.getInstance();
      final report = await GuardianReportService(prefs)
          .loadReportForChild(child, now: DateTime(2026, 12, 18, 14));
      expect(report.recentActivities, isNotEmpty);
      final math = report.recentActivities
          .firstWhere((a) => a.unitId == 'M2-INEQ');
      expect(math.titleKo, '일차부등식');
      expect(math.resultKo, contains('정답률 50%'));
      expect(math.at, DateTime(2026, 12, 18, 13, 8));
      for (var i = 1; i < report.recentActivities.length; i++) {
        final prev = report.recentActivities[i - 1].at;
        final cur = report.recentActivities[i].at;
        if (prev != null && cur != null) {
          expect(prev.isBefore(cur), isFalse);
        }
      }
    });

    test('recent activities are grouped by date with undated records last', () {
      final now = DateTime(2026, 12, 18, 15);
      final items = [
        const GuardianRecentActivity(
          at: null,
          subject: StatusSubject.science,
          unitId: 'S-OLD',
          titleKo: '옛 기록',
          resultKo: '70점',
        ),
        GuardianRecentActivity(
          at: DateTime(2026, 12, 16, 9),
          subject: StatusSubject.social,
          unitId: 'SOC',
          titleKo: '사회 단원',
          resultKo: '88점',
        ),
        GuardianRecentActivity(
          at: DateTime(2026, 12, 17, 20),
          subject: StatusSubject.korean,
          unitId: 'K',
          titleKo: '국어 단원',
          resultKo: '90점',
        ),
        GuardianRecentActivity(
          at: DateTime(2026, 12, 18, 13, 5),
          subject: StatusSubject.math,
          unitId: 'M',
          titleKo: '일차부등식',
          resultKo: '정답률 80%',
        ),
        GuardianRecentActivity(
          at: DateTime(2026, 12, 18, 10),
          subject: StatusSubject.math,
          unitId: 'M2',
          titleKo: '연립방정식',
          resultKo: 'A등급',
        ),
      ];
      final groups = GuardianRecentActivityCollector.groupByDay(items, now: now);
      expect(groups.length, 4);
      expect(groups[0].headerKo, '오늘 (12/18 금) · 2건');
      expect(groups[0].items.first.titleKo, '일차부등식');
      expect(groups[1].headerKo, '어제 (12/17 목) · 1건');
      expect(groups[2].headerKo, '12/16 (수) · 1건');
      expect(groups[3].headerKo, '날짜 미기록 · 1건');
      expect(groups[3].undated, isTrue);
    });

    test('sequential recommendation skips completed and in-progress units and keeps curriculum order', () async {
      const units = [
        GuardianRecommendedUnit(
          unitId: 'u1',
          titleKo: '1단원',
          stages: [(stageId: 'a1', titleKo: 'a1')],
        ),
        GuardianRecommendedUnit(
          unitId: 'u2',
          titleKo: '2단원',
          stages: [(stageId: 'b1', titleKo: 'b1')],
        ),
        GuardianRecommendedUnit(
          unitId: 'u3',
          titleKo: '3단원',
          stages: [(stageId: 'c1', titleKo: 'c1')],
        ),
        GuardianRecommendedUnit(
          unitId: 'u4',
          titleKo: '4단원',
          stages: [(stageId: 'd1', titleKo: 'd1')],
        ),
        GuardianRecommendedUnit(
          unitId: 'u5',
          titleKo: '5단원',
          stages: [(stageId: 'e1', titleKo: 'e1')],
        ),
      ];
      final rec = GuardianSequentialHomeworkPlanner.recommend(
        subject: GuardianHomeworkSubjectChoice.math,
        ordered: units,
        completedStageIds: {'a1'},
        openHomeworkStageIds: {'b1'},
        count: 2,
      );
      expect(rec.units.map((u) => u.titleKo).toList(), ['3단원', '4단원']);

      final done = GuardianSequentialHomeworkPlanner.recommend(
        subject: GuardianHomeworkSubjectChoice.math,
        ordered: units,
        completedStageIds: {'a1', 'b1', 'c1', 'd1', 'e1'},
        openHomeworkStageIds: const {},
        count: 3,
      );
      expect(done.allCompleted, isTrue);
      expect(done.messageKo, '이 학년 과목 진도를 모두 마쳤어요');

      final english = GuardianSequentialHomeworkPlanner.recommend(
        subject: GuardianHomeworkSubjectChoice.english,
        ordered: const [],
        completedStageIds: const {},
        openHomeworkStageIds: const {},
        count: 1,
      );
      expect(english.contentPreparing, isTrue);

      final mathUnits = await GuardianSequentialHomeworkPlanner.orderedUnits(
        subject: GuardianHomeworkSubjectChoice.math,
        grade: LearnerGradeChoice.m2,
      );
      expect(mathUnits, isNotEmpty);
      expect(mathUnits.first.unitId, startsWith('mathl:8:'));
      expect(mathUnits.first.stages.first.stageId, startsWith('elem:중2-'));
      final high = await GuardianSequentialHomeworkPlanner.orderedUnits(
        subject: GuardianHomeworkSubjectChoice.math,
        grade: LearnerGradeChoice.h3,
      );
      expect(high.map((unit) => unit.unitId), contains('mathl:12:h3-prob'));
      expect(high.every((u) => u.stages.every((s) => s.stageId.startsWith('elem:고3-'))), isTrue);
    });

    test('guardian homework is stored per child and local homework appears for the device student', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final children = GuardianChildrenRepository(prefs);
      final local = await children.ensureDefaultLocalChild(now: DateTime(2026, 12, 18));
      final repo = GuardianHomeworkRepository(prefs);
      await repo.addAll([
        GuardianHomeworkRecord(
          id: 'ghw-1',
          childId: local.first.id,
          subject: HomeworkSubject.math,
          stageId: 'stage-next',
          titleKo: '다음 학습',
          unitTitleKo: '다음 단원',
          status: HomeworkStatus.assigned,
          assignedAt: DateTime(2026, 12, 18, 13),
          deliveredRemotely: false,
        ),
      ]);
      final mine = repo.forChild(local.first.id);
      expect(mine.length, 1);
      expect(mine.first.status, HomeworkStatus.assigned);
      final device = repo.localDeviceRecords(children.loadAll());
      expect(device.single.toAssignment().titleKo, '[보호자] 다음 학습');

      final changed = await repo.markStageComplete(
        subjectWire: 'math',
        stageId: 'stage-next',
        score: 95,
        now: DateTime(2026, 12, 18, 15),
      );
      expect(changed, 1);
      expect(repo.forChild(local.first.id).single.status, HomeworkStatus.completed);
      expect(repo.forChild('other-child'), isEmpty);
    });
  });

  group('Guardian recent activity and homework widgets', () {
    Future<void> pumpGuardian(
      WidgetTester tester, {
      required Size size,
      required SharedPreferences prefs,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen(
              clock: DateTime(2026, 12, 18, 15),
              bypassPinForTest: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('recent activity date headers, homework card, and sequential send fit 800x450 and 800x360', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final telemetry = StudyTelemetryStore(prefs);
      await telemetry.recordQuestionAttempt(
        subject: StatusSubject.math,
        gradeId: 'm1',
        unitId: 'M1-A',
        unitTitle: '소인수분해',
        axisId: 'concept',
        correct: true,
        elapsedSeconds: 25,
        at: DateTime(2026, 12, 18, 13, 5),
      );
      await telemetry.recordQuestionAttempt(
        subject: StatusSubject.korean,
        gradeId: 'm1',
        unitId: 'K-A',
        unitTitle: '품사',
        axisId: 'concept',
        correct: true,
        elapsedSeconds: 20,
        at: DateTime(2026, 12, 17, 19, 0),
      );

      await pumpGuardian(tester, size: const Size(800, 450), prefs: prefs);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      expect(find.text('최근 학습한 내용'), findsOneWidget);
      expect(find.textContaining('오늘 (12/18'), findsOneWidget);
      expect(find.textContaining('어제 (12/17'), findsOneWidget);
      // v4: 숙제 보내기는 「맞춤 추천 숙제」 서브 탭의 「과목별 순차 추천」 안에 있다.
      await tester.tap(find.byKey(const ValueKey('guardian-subtab-4')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('guardian-rec-mode-sequential')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 12 && find.byKey(const ValueKey('guardian-send-homework-btn')).evaluate().isEmpty; i++) { await tester.drag(find.byKey(const ValueKey('guardian-subtab-body-4')), const Offset(0, -220)); await tester.pumpAndSettle(); }
      expect(find.byKey(const ValueKey('guardian-send-homework-btn')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('guardian-send-homework-btn')));
      await tester.tap(find.byKey(const ValueKey('guardian-send-homework-btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-homework-dialog')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-hw-subject-math')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('guardian-hw-count-2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-hw-preview-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-hw-preview-1')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guardian-hw-send-btn')));
      await tester.pumpAndSettle();
      final saved = GuardianHomeworkRepository(prefs).loadAll();
      expect(saved, isNotEmpty);
      expect(find.textContaining('진행 중'), findsWidgets);
      expect(tester.takeException(), isNull);

      await pumpGuardian(tester, size: const Size(800, 360), prefs: prefs);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('guardian-subtab-4')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('guardian-rec-mode-sequential')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 12 && find.byKey(const ValueKey('guardian-homework-card')).evaluate().isEmpty; i++) { await tester.drag(find.byKey(const ValueKey('guardian-subtab-body-4')), const Offset(0, -220)); await tester.pumpAndSettle(); }
      expect(find.byKey(const ValueKey('guardian-homework-card')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty recent activity shows honest empty state', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await pumpGuardian(tester, size: const Size(800, 450), prefs: prefs);
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 12 && find.text('최근 학습 기록이 아직 없어요').evaluate().isEmpty; i++) { await tester.drag(find.byType(ListView).first, const Offset(0, -220)); await tester.pumpAndSettle(); }
      expect(find.text('최근 학습 기록이 아직 없어요'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });


  group('Guardian v4 최근학습·숙제 서브 탭', () {
    Future<SharedPreferences> seedV4({bool telemetry = true}) async {
      SharedPreferences.setMockInitialValues({
        'math_best_scores': jsonEncode({
          'M1-01': {
            'score': 100,
            'grade': 's',
            'avgMs': 10000,
            'playedAt': '2026-12-15T10:00:00.000',
          },
          'M1-02': {
            'score': 55,
            'grade': 'c',
            'avgMs': 30000,
            'playedAt': '2026-12-16T10:00:00.000',
          },
          'M1-03': {
            'score': 70,
            'grade': 'b',
            'avgMs': 20000,
            'playedAt': '2026-12-17T10:00:00.000',
          },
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
      if (telemetry) {
        final t = StudyTelemetryStore(prefs);
        for (final day in [14, 15, 17]) {
          await t.recordQuestionAttempt(
            subject: StatusSubject.math,
            gradeId: 'm1',
            unitId: 'M1-R',
            unitTitle: '반복 단원',
            axisId: 'concept',
            correct: day != 15,
            elapsedSeconds: 30,
            at: DateTime(2026, 12, day, 18),
          );
        }
        await t.recordQuestionAttempt(
          subject: StatusSubject.korean,
          gradeId: 'm1',
          unitId: 'K-A',
          unitTitle: '품사',
          axisId: 'concept',
          correct: true,
          elapsedSeconds: 20,
          at: DateTime(2026, 12, 18, 19),
        );
      }
      return prefs;
    }

    Future<void> pumpV4(
      WidgetTester tester,
      SharedPreferences prefs,
      Size size,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: GuardianReportScreen(
              clock: DateTime(2026, 12, 18, 21),
              bypassPinForTest: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
    }

    Future<void> sub(WidgetTester tester, int i) async {
      await tester.tap(find.byKey(ValueKey('guardian-subtab-$i')));
      await tester.pumpAndSettle();
    }

    testWidgets('tablet uses left vertical sub tabs, summary badges, and switches',
        (tester) async {
      final prefs = await seedV4();
      await pumpV4(tester, prefs, const Size(1280, 800));
      expect(find.byKey(const ValueKey('guardian-subtabs-vertical')), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        expect(find.byKey(ValueKey('guardian-subtab-$i')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('guardian-activity-summary')), findsOneWidget);
      expect(find.text('최근 학습한 내용'), findsOneWidget);
      await sub(tester, 1);
      expect(find.byKey(const ValueKey('guardian-wrong-rate-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-activity-summary')), findsNothing);
      await sub(tester, 2);
      expect(find.byKey(const ValueKey('guardian-preference-rank-card')), findsOneWidget);
      await sub(tester, 3);
      expect(find.byKey(const ValueKey('guardian-repeat-card')), findsOneWidget);
      await sub(tester, 4);
      expect(find.byKey(const ValueKey('guardian-recommend-card')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone landscape 844x390 uses left vertical sub tabs, narrow <640 uses top row',
        (tester) async {
      final prefs = await seedV4();
      await pumpV4(tester, prefs, const Size(844, 390));
      expect(find.byKey(const ValueKey('guardian-subtabs-vertical')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-subtabs-horizontal')), findsNothing);
      await sub(tester, 1);
      expect(find.byKey(const ValueKey('guardian-wrong-rate-card')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpV4(tester, prefs, const Size(600, 390));
      expect(find.byKey(const ValueKey('guardian-subtabs-horizontal')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-subtabs-vertical')), findsNothing);
      await sub(tester, 1);
      expect(find.byKey(const ValueKey('guardian-wrong-rate-card')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wrong-rate row jumps to weighted recommendation with subject filter',
        (tester) async {
      final prefs = await seedV4();
      await pumpV4(tester, prefs, const Size(1280, 800));
      await sub(tester, 1);
      expect(find.byKey(const ValueKey('guardian-wrong-rate-row-math')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guardian-wrong-rate-homework-math')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guardian-recommend-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-rec-filter-chip')), findsOneWidget);
      expect(find.text('수학 필터'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('preference lives only in recent/homework sub tab',
        (tester) async {
      final prefs = await seedV4();
      await pumpV4(tester, prefs, const Size(1280, 800));
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-1')));
      await tester.pumpAndSettle();
      expect(find.text('과목 선호도 · 회피 주의'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('guardian-phone-tab-2')));
      await tester.pumpAndSettle();
      await sub(tester, 2);
      expect(find.byKey(const ValueKey('guardian-preference-rank-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-preference-row-math')), findsOneWidget);
    });

    testWidgets('repeat ranking shows repeated unit, honest message without data',
        (tester) async {
      final prefs = await seedV4();
      await pumpV4(tester, prefs, const Size(1280, 800));
      await sub(tester, 3);
      expect(find.byKey(const ValueKey('guardian-repeat-row-0')), findsOneWidget);
      expect(find.textContaining('3회'), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      final empty = await seedV4(telemetry: false);
      await pumpV4(tester, empty, const Size(1280, 800));
      await sub(tester, 3);
      expect(find.byKey(const ValueKey('guardian-repeat-unavailable')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-repeat-row-0')), findsNothing);
    });

    testWidgets('selecting recommended units sends supplementary homework',
        (tester) async {
      final prefs = await seedV4();
      await pumpV4(tester, prefs, const Size(1280, 800));
      await sub(tester, 4);
      expect(find.byKey(const ValueKey('guardian-hw-done-badge')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-hw-left-badge')), findsOneWidget);
      expect(find.byKey(const ValueKey('guardian-recommend-row-1')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guardian-recommend-check-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('guardian-recommend-send-btn')));
      await tester.tap(find.byKey(const ValueKey('guardian-recommend-send-btn')));
      await tester.pumpAndSettle();
      final saved = GuardianHomeworkRepository(prefs).loadAll();
      expect(saved.length, 1);
      expect(find.byKey(const ValueKey('guardian-recommend-send-message')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

}
