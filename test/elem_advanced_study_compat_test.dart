import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_movement.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced_study.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('h1MovementLadder Lv2~Lv5 all provide non-empty Horong guideScreens', () {
    for (final level in const [2, 3, 4, 5]) {
      final step = h1MovementLadder.step(level)!;
      expect(step.guideScreens, isNotEmpty, reason: 'Lv$level guide should not be empty');
      expect(step.guideScreens.first.title, isNotEmpty);
    }
  });

  testWidgets('ElemConceptScreen handles empty screens safely without RangeError', (tester) async {
    bool? popped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              popped = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const ElemConceptScreen(
                    title: '빈 가이드 테스트',
                    screens: [],
                    finishLabel: '이 유형 문제 풀기',
                  ),
                ),
              );
            },
            child: const Text('열기'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('elem-concept-finish')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('elem-concept-finish')));
    await tester.pumpAndSettle();
    expect(popped, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ElemAdvancedStudyScreen assessment mirrors /advN grade & pass and wires onAssessmentReward', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ElemProgressStore(prefs);
    final base = unitH1Movement.trees.last;
    final step = h1MovementLadder.step(3)!;
    final levelId = ElemAdvanced.stageId(base.id, 3);
    final evalId = ElemAdvancedStudy.assessmentId(base, step);

    // Pre-existing /adv3 grade should be visible on ElemAdvancedStudyScreen
    await store.saveRun(levelId, passed: true, correct: 10, averageSeconds: 8.0, grade: ElemGrade.s);

    final plans = [
      ElemAdvancedTypePlan(const [0], step.guideScreens),
    ];

    var rewardCalled = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ElemAdvancedStudyScreen(
            base: base,
            step: step,
            plans: plans,
            store: store,
            enableSound: false,
            practiceCount: 5,
            levelLabel: 'Lv 3',
            contentGrade: 10,
            onAssessmentReward: (passed) async {
              rewardCalled = true;
              return passed ? '별빛 결정 +1 획득!' : null;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Existing /adv3 best grade S is shown even before /adv3/type-final is run.
    expect(find.textContaining('최고 등급 S'), findsOneWidget);

    // Opening guide for h1Movement works without RangeError.
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-guide-0')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemConceptScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    // Type practice does NOT set mirrorStageId or onRunReward.
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-direct-0')));
    await tester.pumpAndSettle();
    final typePractice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(typePractice.tree.id, '${base.id}/adv3/type-1');
    expect(typePractice.mirrorStageId, isNull);
    expect(typePractice.onRunReward, isNull);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    // Assessment sets mirrorStageId == /adv3 and wires onRunReward.
    await tester.tap(find.byKey(const ValueKey('elem-advanced-study-assessment')));
    await tester.pumpAndSettle();
    final assessmentPractice = tester.widget<ElemPracticeScreen>(find.byType(ElemPracticeScreen));
    expect(assessmentPractice.tree.id, evalId);
    expect(assessmentPractice.mirrorStageId, levelId);
    expect(assessmentPractice.onRunReward, isNotNull);
    expect(await assessmentPractice.onRunReward!(true), '별빛 결정 +1 획득!');
    expect(rewardCalled, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ElemPracticeScreen with mirrorStageId persists pass and bestGrade to both evalId and /advN', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ElemProgressStore(prefs);
    const evalId = '고1-이동-05/adv3/type-final';
    const levelId = '고1-이동-05/adv3';

    final tree = ElemTree(
      id: evalId,
      title: '도형의 이동',
      cycle: ElemCycle.applied,
      achievementCodes: const [],
      summary: '',
      screens: const [],
      stages: [
        ElemStage(
          id: evalId,
          kind: ElemStageKind.finalAssessment,
          title: '종합 평가',
          seconds: 60,
          typeId: evalId,
          questionCount: 1,
          gen: (_, _) => const ElemProblem(
            prompt: '1 + 1은?',
            answer: '2',
            choices: ['1', '2', '3', '4', '5'],
            explanation: '2예요.',
          ),
        ),
      ],
    );

    var rewardPassed = false;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: tree,
            stageIndex: 0,
            store: store,
            enableSound: false,
            skipTypeGuidance: true,
            questionCount: 1,
            autoAdvance: const Duration(milliseconds: 50),
            mirrorStageId: levelId,
            onRunReward: (passed) async {
              rewardPassed = passed;
              return passed ? '별빛 결정 +1 획득!' : null;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('2'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(store.passed(evalId), isTrue);
    expect(store.passed(levelId), isTrue);
    expect(store.bestGrade(evalId), isNotNull);
    expect(store.bestGrade(levelId), store.bestGrade(evalId));
    expect(rewardPassed, isTrue);
    expect(find.text('별빛 결정 +1 획득!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
