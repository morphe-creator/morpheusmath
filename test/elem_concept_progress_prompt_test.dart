import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

Finder key(String value) => find.byKey(ValueKey(value));
Future<void> click(WidgetTester t, String value) async {
  final target = key(value);
  await t.ensureVisible(target);
  await t.tap(target);
  await t.pumpAndSettle();
}

const plan = ElemLessonPlan(
  unitId: 'final-gate-review',
  treeId: 'final-gate-review',
  title: '덧셈',
  steps: [
    ElemConceptStep(
      title: '마지막 확인',
      beats: [
        ElemStepBeat(speech: '마지막 문제를 풀어요.'),
        ElemStepBeat(
          prompt: ElemStepPrompt(
            question: '2 + 3은 얼마일까요?',
            answer: '5',
            choices: ['4', '5', '6'],
            hint: '2에서 세 칸을 더 가요.',
          ),
        ),
      ],
    ),
  ],
);

Future<void> mount(
  WidgetTester t,
  VoidCallback done, {
  bool twoTap = false,
}) async {
  t.view.physicalSize = const Size(1060, 720);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: ElemStepConceptView(
        title: '덧셈',
        plan: plan,
        onFinish: done,
        twoTapConfirm: twoTap,
      ),
    ),
  );
  await t.pumpAndSettle();
  await click(t, 'elem-concept-next');
}

void main() {
  testWidgets('미응답과 오답 안내는 마지막 문제 또는 시도 횟수를 바꾸지 않는다', (t) async {
    var finished = 0;
    await mount(t, () => finished++);
    await click(t, 'elem-concept-finish');
    expect(find.text('먼저 답을 찾아볼까요?'), findsOneWidget);
    await click(t, 'elem-concept-progress-return');
    await click(t, 'elem-step-choice-0');
    expect(find.textContaining('2번 남았어'), findsOneWidget);
    await click(t, 'elem-concept-finish');
    expect(find.text('정답을 다시 찾아볼까요?'), findsOneWidget);
    expect(finished, 0);
    await click(t, 'elem-concept-progress-return');
    expect(find.textContaining('2번 남았어'), findsOneWidget);
    expect(key('elem-step-hint'), findsOneWidget);
    await click(t, 'elem-step-choice-1');
    expect(key('elem-concept-progress-blocked'), findsNothing);
    await click(t, 'elem-concept-finish');
    expect(finished, 1);
    expect(key('elem-concept-progress-prompt'), findsNothing);
  });

  testWidgets('두 번 터치 확정이 필요한 수업은 오답 대신 확정 방법을 안내한다', (t) async {
    var finished = 0;
    await mount(t, () => finished++, twoTap: true);
    await click(t, 'elem-step-choice-1');
    await click(t, 'elem-concept-finish');
    expect(find.text('고른 보기를 확정해 볼까요?'), findsOneWidget);
    expect(finished, 0);
    await click(t, 'elem-concept-progress-return');
    await click(t, 'elem-step-choice-1');
    await click(t, 'elem-concept-finish');
    expect(finished, 1);
  });
}
