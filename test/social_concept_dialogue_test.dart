import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/social/presentation/social_dialogue_classroom_screen.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

void main() {
  testWidgets('인권 4컷은 대사에 맞춰 열리고 4번째에 첫 선택이 붙는다', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final plan = socialConceptPlan('INT2-01')!;
    final opening = ElemLessonPlan(
      unitId: plan.unitId,
      treeId: plan.treeId,
      title: plan.title,
      steps: [plan.steps[1]],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SocialConceptDialogueScreen(
          title: opening.title,
          plan: opening,
          onFinish: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var count = 1; count <= 4; count++) {
      final panel = find.byKey(ValueKey('comic-panel-${count - 1}-$count'));
      expect(panel, findsOneWidget, reason: '공개 장면 $count');
      if (count < 4) {
        expect(find.byKey(ValueKey('comic-covered-$count')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
        await tester.pumpAndSettle();
      }
    }
    expect(find.byKey(const ValueKey('elem-step-choice-0')), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('새 교실 수업에서 나가면 구 정리노트가 아니라 새 교실이 열린다', (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: AppRoutes.socialIntegratedNew,
      routes: [
        GoRoute(
          path: AppRoutes.socialIntegratedNew,
          builder: (_, _) => const SocialDialogueClassroomScreen(),
          routes: [
            GoRoute(
              path: 'lesson',
              builder: (_, state) => SocialIntegratedNotesScreen(
                unitId: state.uri.queryParameters['unit'] ?? '',
                openDialogue: true,
                openOx: state.uri.queryParameters['mode'] == 'ox',
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.socialIntegrated,
          builder: (_, _) => const Scaffold(body: Text('구 사회교실 경로')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final unit = find.byKey(const ValueKey('social-dialogue-unit-INT2-01'));
    Future<void> reveal(Finder target) async {
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          180,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await Scrollable.ensureVisible(tester.element(target), alignment: 0.4);
      await tester.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
    }

    await reveal(unit);
    await tester.tap(unit);
    await tester.pumpAndSettle();
    expect(find.byType(SocialConceptDialogueScreen), findsOneWidget);
    expect(find.text('호롱이와 대화로 개념 익히기'), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    expect(unit, findsOneWidget);
    expect(find.text('구 사회교실 경로'), findsNothing);

    await reveal(unit);
    await tester.tap(unit);
    await tester.pumpAndSettle();
    tester
        .widget<SocialConceptDialogueScreen>(
          find.byType(SocialConceptDialogueScreen),
        )
        .onFinish();
    await tester.pumpAndSettle();
    expect(unit, findsOneWidget);
    expect(find.text('구 사회교실 경로'), findsNothing);
    final ox = find.byKey(const ValueKey('social-dialogue-ox-INT2-01'));
    await reveal(ox);
    await tester.tap(ox);
    await tester.pumpAndSettle();
    expect(find.text('몇 문항 풀어볼까요?'), findsOneWidget);
    expect(find.byKey(const ValueKey('social-ox-size-50')), findsOneWidget);
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    expect(find.text('새 사회교실'), findsOneWidget);
    expect(find.text('몇 문항 풀어볼까요?'), findsNothing);
    expect(find.text('구 사회교실 경로'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  test('통합사회 1·2 개념 대화 29개 단원이 모두 해석된다', () {
    final ids = [
      for (var n = 1; n <= 12; n++) 'INT1-${n.toString().padLeft(2, '0')}',
      for (var n = 1; n <= 16; n++) 'INT2-${n.toString().padLeft(2, '0')}',
      'INT2-07B',
    ];
    for (final unit in ids) {
      expect(socialConceptPlan(unit)?.steps, isNotEmpty, reason: unit);
    }
  });

  testWidgets('대화가 쌓이고 단계가 바뀌어도 답변과 반응이 남는다', (tester) async {
    tester.view.physicalSize = const Size(1400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const plan = ElemLessonPlan(
      unitId: 'INT2-TEST',
      treeId: 'social-test',
      title: '대화 검증',
      steps: [
        ElemConceptStep(
          title: '첫 단계',
          beats: [
            ElemStepBeat(speech: '첫 인사'),
            ElemStepBeat(
              speech: '두 번째 설명',
              prompt: ElemStepPrompt(
                question: '어느 쪽일까요?',
                answer: '맞는 답',
                choices: ['다른 답', '맞는 답'],
                reactions: {'다른 답': '다시 한번 생각해 보자.', '맞는 답': '잘 생각했어.'},
              ),
            ),
          ],
        ),
        ElemConceptStep(
          title: '두 번째 단계',
          beats: [
            ElemStepBeat(speech: '다음 단계의 대사'),
            ElemStepBeat(speech: '아직 보지 않은 대사'),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SocialConceptDialogueScreen(
          title: plan.title,
          plan: plan,
          onFinish: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('elem-concept-next'));
    expect(find.byKey(const ValueKey('elem-talk-past-m-0-0')), findsNothing);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-talk-past-m-0-0')), findsOneWidget);
    expect(find.text('아직 보지 않은 대사'), findsNothing);
    final wrong = find.byKey(const ValueKey('elem-step-choice-0'));
    await tester.ensureVisible(wrong);
    await tester.tap(wrong);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('elem-talk-answer-m-0-1-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('elem-talk-reply-m-0-1-0')),
      findsOneWidget,
    );
    final correct = find.byKey(const ValueKey('elem-step-choice-1'));
    await tester.ensureVisible(correct);
    await tester.tap(correct);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('elem-talk-answer-m-0-1-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('elem-talk-reply-m-0-1-1')),
      findsOneWidget,
    );
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-talk-past-m-0-1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('elem-talk-reply-m-0-1-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('elem-talk-reply-m-0-1-1')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('elem-step-speech')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-step-choice-0')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('elem-concept-prev')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('elem-talk-reply-m-0-1-1')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('INT2-01 대화형 원고가 호롱 대화 화면으로 열린다', (tester) async {
    tester.view.physicalSize = const Size(2000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final plan = socialConceptPlan('INT2-01');
    expect(plan, isNotNull);
    expect(plan!.steps.length, greaterThan(1));
    expect(socialConceptPlan('INT2-99'), isNull);
    await tester.pumpWidget(
      MaterialApp(
        home: SocialConceptDialogueScreen(
          title: '인권의 의미와 특징',
          plan: plan,
          onFinish: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ElemStepConceptView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
