import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

void main() {
  const next = ValueKey('elem-concept-next');
  const choice = ValueKey('elem-step-choice-0');
  const fallback = ValueKey('elem-step-correct');

  Future<void> pumpSection(WidgetTester tester, ElemConceptStep step) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final section = ElemLessonPlan(
      unitId: 'INT2-01',
      treeId: 'pilot-test',
      title: '인권의 의미와 특징',
      steps: [step],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SocialConceptDialogueScreen(
          title: section.title,
          plan: section,
          onFinish: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (
      var i = 0;
      i < step.beats.length && find.byKey(choice).evaluate().isEmpty;
      i++
    ) {
      await tester.tap(find.byKey(next));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(choice), findsOneWidget);
  }

  testWidgets('첫 선택은 정답 표시 없이 고른 행동에 반응하고 진행한다', (tester) async {
    final step = socialConceptPlan('INT2-01')!.steps[1];
    await pumpSection(tester, step);
    await tester.ensureVisible(find.byKey(choice));
    await tester.tap(find.byKey(choice));
    await tester.pumpAndSettle();
    expect(find.textContaining('주변 소음 때문에 놓쳤다면'), findsOneWidget);
    expect(find.byKey(fallback), findsNothing);
    expect(tester.widget<OutlinedButton>(find.byKey(choice)).onPressed, isNull);
    await tester.tap(find.byKey(next));
    await tester.pumpAndSettle();
    expect(find.textContaining('하지만 중요한 건'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('실전은 힌트 없이 최초 제출 뒤에 반응을 보여 준다', (tester) async {
    final step = socialConceptPlan('INT2-01')!.steps.last;
    await pumpSection(tester, step);
    expect(find.byKey(const ValueKey('elem-step-hint')), findsNothing);
    expect(find.textContaining('비용과 정보 접근은 다른 조건'), findsNothing);
    await tester.ensureVisible(find.byKey(choice));
    await tester.tap(find.byKey(choice));
    await tester.pumpAndSettle();
    expect(find.textContaining('비용과 정보 접근은 다른 조건'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(find.byKey(choice)).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
