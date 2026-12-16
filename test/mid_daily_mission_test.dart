import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/horong_mission/data/mid_mission_store.dart';
import 'package:morpheusmath/features/horong_mission/domain/mid_daily_mission.dart';
import 'package:morpheusmath/features/horong_mission/presentation/mid_daily_mission_panel.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';

EntranceSubjectResult _mathResult(LearnerGradeChoice grade, int semester, DateTime at) {
  final verdict = judgeEntranceVerdict(onLevelCorrect: 70, onLevelTotal: 100);
  return EntranceSubjectResult(
    score: 70,
    verdict: verdict,
    areas: [
      EntranceAreaResult(area: EntranceArea.mathCore, correct: 70, total: 100, verdict: verdict),
    ],
    startStep: EntranceStartStep(grade: grade, semester: semester),
    completedAt: at,
  );
}

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  final day = DateTime(2026, 12, 1, 15);

  group('호롱의 구슬 지갑', () {
    test('받기·중복 방지·쓰기·모자람', () {
      var w = const HorongOrbWallet();
      w = w.earn(2, reason: 'mid_daily_study', dedupeKey: 'mid-study:2026-12-01');
      expect(w.balance, 2);
      final again = w.earn(2, reason: 'mid_daily_study', dedupeKey: 'mid-study:2026-12-01');
      expect(identical(again, w), isTrue, reason: '같은 날 같은 보상은 두 번 주지 않는다');
      final spent = w.spend(HorongOrbCosts.storyScene, reason: 'story_scene', contentId: 'ep1:s2');
      expect(spent!.balance, 1);
      expect(spent.totalSpent, 1);
      expect(spent.spend(5, reason: 'lounge_play'), isNull);
    });

    test('예전 기억의 구슬은 늘어난 만큼만 한 번 옮긴다', () {
      var w = const HorongOrbWallet().syncLegacy(3);
      expect(w.balance, 3);
      w = w.syncLegacy(3);
      expect(w.balance, 3);
      w = w.syncLegacy(4);
      expect(w.balance, 4);
      expect(w.legacyImported, 4);
    });

    test('컨트롤러가 기기에 저장하고 다시 읽는다', () async {
      final prefs = await _prefs();
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      final orbs = c.read(horongOrbControllerProvider.notifier);
      expect(await orbs.earn(3, reason: 'test', dedupeKey: 'k1'), isTrue);
      expect(await orbs.earn(3, reason: 'test', dedupeKey: 'k1'), isFalse);
      expect(await orbs.spend(HorongOrbCosts.loungePlay, reason: 'lounge_play'), isTrue);
      expect(await orbs.spend(10, reason: 'lounge_upgrade'), isFalse);
      final reloaded = HorongOrbRepository(prefs).load();
      expect(reloaded.balance, 2);
      expect(reloaded.hasClaimed('k1'), isTrue);
    });

    test('개발자 계정의 컨트롤러는 구슬 0개여도 쓰고, 잔액은 그대로다', () async {
      final prefs = await _prefs({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      final orbs = c.read(horongOrbControllerProvider.notifier);
      expect(c.read(horongOrbAdminBypassProvider), isTrue);
      expect(orbs.canSpend(HorongOrbCosts.loungePlay), isTrue);
      expect(await orbs.spend(HorongOrbCosts.loungePlay, reason: 'lounge_play'), isTrue);
      expect(await orbs.spend(5, reason: 'lounge_upgrade'), isTrue);
      expect(c.read(horongOrbControllerProvider).balance, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
      expect(c.read(horongOrbControllerProvider).history, isEmpty);
      expect(HorongOrbRepository(prefs).load().balance, 0);
    });

    test('일반 학생 컨트롤러는 구슬이 모자라면 막는다', () async {
      final prefs = await _prefs({StorageKeys.googleUserEmail: 'student@example.com'});
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      final orbs = c.read(horongOrbControllerProvider.notifier);
      expect(c.read(horongOrbAdminBypassProvider), isFalse);
      expect(orbs.canSpend(1), isFalse);
      expect(await orbs.spend(1, reason: 'lounge_play'), isFalse);
      expect(c.read(horongOrbControllerProvider).balance, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    });

    test('바이패스 Provider만 켜도 이메일 없이 무료다', () async {
      final prefs = await _prefs();
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          horongOrbAdminBypassProvider.overrideWithValue(true),
        ],
      );
      addTearDown(c.dispose);
      final orbs = c.read(horongOrbControllerProvider.notifier);
      expect(await orbs.spend(3, reason: 'lounge_block_play'), isTrue);
      expect(c.read(horongOrbControllerProvider).balance, 0);
    });
  });

  group('매일학습하기 진도 잇기', () {
    test('내 학년 처음부터: 중2 첫 소단원 첫 단계', () {
      final p = midGradeStartPlacement(LearnerGradeChoice.m2, now: day);
      expect(p.grade, 8);
      final next = findMidNextStudy(placement: p, passed: (_) => false)!;
      final first = middle2Course.units.first;
      expect(next.grade, 8);
      expect(next.unit.id, first.id);
      expect(next.tree.id, first.trees.first.id);
      expect(next.stageIndex, 0);
      expect(next.labelKo, isNot(contains(first.trees.first.id)), reason: '내부 ID는 보이지 않는다');
    });

    test('이전 진도 다음 단계로 이어간다', () {
      final p = midGradeStartPlacement(LearnerGradeChoice.m2, now: day);
      final firstTree = middle2Course.units.first.trees.first;
      final done = {firstTree.stages.first.id};
      final next = findMidNextStudy(placement: p, passed: done.contains)!;
      if (firstTree.stages.length > 1) {
        expect(next.tree.id, firstTree.id);
        expect(next.stageIndex, 1);
      }
      final allFirst = {for (final s in firstTree.stages) s.id};
      final after = findMidNextStudy(placement: p, passed: allFirst.contains)!;
      expect(after.tree.id, isNot(firstTree.id));
    });

    test('진단 결과 중2 2학기면 2학기 첫 단원부터', () {
      final r = _mathResult(LearnerGradeChoice.m2, 2, day);
      final state = const EntranceExamState().withCompleted(EntranceSubject.math, r);
      final p = midPlacementAfterDiagnostic(entrance: state, subject: MidStudySubject.math)!;
      expect(p.source, MidPlacementSource.diagnostic);
      final next = findMidNextStudy(placement: p, passed: (_) => false)!;
      expect(next.unit.term, 2);
      expect(next.grade, 8);
    });

    test('학년 처음부터를 고른 뒤 본 진단만 위치를 바꾼다', () {
      final chosen = midGradeStartPlacement(LearnerGradeChoice.m1, now: day);
      final older = const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _mathResult(LearnerGradeChoice.m2, 1, day.subtract(const Duration(days: 1))),
      );
      expect(midPlacementAfterDiagnostic(entrance: older, subject: MidStudySubject.math, current: chosen), isNull);
      final newer = const EntranceExamState().withCompleted(
        EntranceSubject.math,
        _mathResult(LearnerGradeChoice.m2, 1, day.add(const Duration(hours: 1))),
      );
      expect(midPlacementAfterDiagnostic(entrance: newer, subject: MidStudySubject.math, current: chosen)!.grade, 8);
    });

    test('중1~중3만 새 중등 미션함', () {
      expect(isMidMissionLearner(LearnerGradeChoice.m2), isTrue);
      expect(isMidMissionLearner(LearnerGradeChoice.e6), isFalse);
      expect(isMidMissionLearner(LearnerGradeChoice.h1), isFalse);
    });
  });

  group('오늘 기록 · 오답', () {
    test('연습 3회면 매일학습 완료, 날이 바뀌면 다시 0', () async {
      final store = MidMissionStore(await _prefs());
      for (var i = 0; i < 3; i++) {
        await store.recordPracticeFinished(treeId: 't', stageId: 's$i', passed: true, wrongPrompts: const [], now: day);
      }
      expect(store.studyCountOn(day), 3);
      expect(store.studyCountOn(day.add(const Duration(days: 1))), 0);
    });

    test('오답이 3개 이상 쌓여야 오답복습이 보이고, 복습 통과면 지운다', () async {
      final store = MidMissionStore(await _prefs());
      await store.recordPracticeFinished(treeId: 't', stageId: 'a', passed: false, wrongPrompts: const ['p1', 'p2'], now: day);
      MidDailyMissionState st(MidMissionStore s) => MidDailyMissionState(
            dateKey: '2026-12-01',
            studyCount: s.studyCountOn(day),
            wrongTotal: s.wrongTotal,
            reviewDone: s.reviewDoneOn(day),
            studyRewarded: false,
            reviewRewarded: false,
          );
      expect(st(store).showWrongReview, isFalse);
      await store.recordPracticeFinished(treeId: 't', stageId: 'a', passed: false, wrongPrompts: const ['p3'], now: day);
      expect(store.wrongTotal, 3);
      expect(st(store).showWrongReview, isTrue);
      await store.recordPracticeFinished(treeId: 't', stageId: 'a', passed: true, wrongPrompts: const ['p4'], review: true, now: day);
      expect(store.wrongTotal, 0);
      expect(store.studyCountOn(day), 2, reason: '복습 회는 매일학습 횟수에 넣지 않는다');
    });

    test('미션함에서 연 복습 회가 끝나면 오답복습 완료', () async {
      final prefs = await _prefs();
      MidMissionRecorder.activeReviewStageId = 'a';
      await MidMissionRecorder.recordPracticeFinished(
        prefs: prefs, treeId: 't', stageId: 'a', passed: true, wrongPrompts: const [], now: day);
      expect(MidMissionStore(prefs).reviewDoneOn(day), isTrue);
      expect(MidMissionRecorder.activeReviewStageId, isNull);
    });
  });

  group('미션함 화면', () {
    Future<(SharedPreferences, List<MidPlacement>)> pumpPanel(
      WidgetTester tester, {
      Map<String, Object> values = const {},
      Future<void> Function()? onDiagnostic,
    }) async {
      final prefs = await _prefs(values);
      await LearnerGradeRepository(prefs).save(LearnerGradeChoice.m2);
      final opened = <MidPlacement>[];
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(actions: [MidDiagnosticButton(onPressed: () {})]),
              body: MidDailyMissionPanel(
                clock: () => day,
                onOpenDiagnostic: onDiagnostic ?? () async {},
                openStudy: (context, subject, placement, next) async => opened.add(placement),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return (prefs, opened);
    }

    testWidgets('오답이 없으면 오답복습 칸이 없고, 진단평가 단추는 있다', (tester) async {
      await pumpPanel(tester);
      expect(find.byKey(const ValueKey('mid-mission-study')), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-mission-review')), findsNothing);
      expect(find.byKey(const ValueKey('mid-mission-diagnostic')), findsOneWidget);
      expect(find.text('호롱의 구슬 0개'), findsOneWidget);
    });

    testWidgets('오답이 쌓이면 오답복습 칸이 보인다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final seed = MidMissionStore(await SharedPreferences.getInstance());
      await seed.recordPracticeFinished(treeId: 't', stageId: 'a', passed: false, wrongPrompts: const ['1', '2', '3'], now: day.subtract(const Duration(days: 1)));
      final values = <String, Object>{
        for (final k in (await SharedPreferences.getInstance()).getKeys())
          k: (await SharedPreferences.getInstance()).get(k)!,
      };
      await pumpPanel(tester, values: values);
      expect(find.byKey(const ValueKey('mid-mission-review')), findsOneWidget);
      expect(find.text('쌓인 오답 3문제'), findsOneWidget);
    });

    testWidgets('처음 시작: 과목 고르기 → 내 학년 처음부터 → 중2 1학기에서 시작', (tester) async {
      final (prefs, opened) = await pumpPanel(tester);
      await tester.tap(find.byKey(const ValueKey('mid-mission-study')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-subject-picker')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mid-subject-math')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-first-start-dialog')), findsOneWidget);
      expect(find.byKey(const ValueKey('mid-first-diagnostic')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mid-first-grade')));
      await tester.pumpAndSettle();
      expect(opened, hasLength(1));
      expect(opened.single.grade, 8);
      expect(opened.single.source, MidPlacementSource.gradeStart);
      expect(MidMissionStore(prefs).placement(MidStudySubject.math)?.grade, 8);

      // 두 번째부터는 묻지 않고 바로 이어서 연다.
      await tester.tap(find.byKey(const ValueKey('mid-mission-study')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mid-subject-math')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-first-start-dialog')), findsNothing);
      expect(opened, hasLength(2));
    });

    testWidgets('처음 시작: 진단평가 보기를 고르면 진단을 연다', (tester) async {
      var diagnosticOpened = 0;
      await pumpPanel(tester, onDiagnostic: () async => diagnosticOpened++);
      await tester.tap(find.byKey(const ValueKey('mid-mission-study')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mid-subject-math')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mid-first-diagnostic')));
      await tester.pumpAndSettle();
      expect(diagnosticOpened, 1);
    });

    testWidgets('이미 새 과정 진도가 있으면 묻지 않고 이어간다', (tester) async {
      final stageId = middle2Course.units.first.trees.first.stages.first.id;
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await ElemProgressStore(p).saveRun(stageId, passed: true, correct: 10, averageSeconds: 5);
      final values = <String, Object>{for (final k in p.getKeys()) k: p.get(k)!};
      final (_, opened) = await pumpPanel(tester, values: values);
      await tester.tap(find.byKey(const ValueKey('mid-mission-study')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mid-subject-math')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mid-first-start-dialog')), findsNothing);
      expect(opened.single.source, MidPlacementSource.existingProgress);
    });

    testWidgets('매일학습 3회를 끝내면 구슬 2개 + 4층 안내, 다시 열어도 한 번만', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      final s = MidMissionStore(p);
      for (var i = 0; i < 3; i++) {
        await s.recordPracticeFinished(treeId: 't', stageId: 's$i', passed: true, wrongPrompts: const [], now: day);
      }
      final values = <String, Object>{for (final k in p.getKeys()) k: p.get(k)!};
      final (prefs, _) = await pumpPanel(tester, values: values);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('horong-orb-reward-dialog')), findsOneWidget);
      expect(find.byKey(const ValueKey('horong-orb-reward-floor4')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('horong-orb-reward-stay')));
      await tester.pumpAndSettle();
      expect(HorongOrbRepository(prefs).load().balance, HorongOrbRewards.dailyStudyComplete);
      expect(find.text('호롱의 구슬 ${HorongOrbRewards.dailyStudyComplete}개'), findsOneWidget);

      MidMissionEvents.bump();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('horong-orb-reward-dialog')), findsNothing);
      expect(HorongOrbRepository(prefs).load().balance, HorongOrbRewards.dailyStudyComplete);
    });
  });
}
