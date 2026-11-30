import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'elementary_upper_kit.dart';

ElemLessonPlan _plan(String treeId, String answer, {List<String> choices = const []}) => ElemLessonPlan(
      unitId: 'u',
      treeId: treeId,
      title: '소수 입력',
      steps: [
        ElemConceptStep(
          title: '입력',
          beats: [
            ElemStepBeat(
              speech: '답을 써 볼까?',
              prompt: ElemStepPrompt(question: '{9/20}을 소수로 나타내면?', answer: answer, choices: choices, hint: '다시.'),
            ),
          ],
        ),
      ],
    );

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pump();
}

Finder _shown(String text) =>
    find.descendant(of: find.byKey(const ValueKey('elem-step-input')), matching: find.text(text));

void main() {
  test('소수점 입력 규칙: 한 번만, 맨 앞이면 0.', () {
    expect(elemTypeKey('', '.'), '0.');
    expect(elemTypeKey('-', '.'), '-0.');
    expect(elemTypeKey('0.4', '.'), '0.4');
    expect(elemTypeKey('12', '.'), '12.');
    expect(elemTypeKey('0.4', '5'), '0.45');
    expect(elemTypeKey('', '-'), '-');
  });

  test('개념 물음은 값이 같은 소수를 맞게 본다', () {
    const p = ElemStepPrompt(question: 'q', answer: '0.45');
    expect(p.accepts('0.45'), isTrue);
    expect(p.accepts('0.450'), isTrue);
    expect(p.accepts('0.4'), isFalse);
    expect(p.accepts('0.'), isFalse);
    expect(const ElemStepPrompt(question: 'q', answer: '3').accepts('3.'), isTrue);
    expect(const ElemStepPrompt(question: 'q', answer: '-1.5').accepts('−1.5'), isTrue);
  });

  test('연습 문항 채점도 소수점 입력과 맞는다', () {
    const p = ElemProblem(prompt: 'q', answer: '0.45', explanation: '');
    expect(p.extraKeys, contains('.'));
    var input = '';
    for (final k in ['.', '4', '.', '5']) {
      input = elemTypeKey(input, k);
    }
    expect(input, '0.45');
    expect(p.isCorrect(input), isTrue);
  });

  test('소수점 키는 소수 입력 물음이 있는 트리에서만 켠다', () {
    expect(_plan('중2-순환-01', '0.45').usesDecimalKey, isTrue);
    expect(_plan('초5-약배-01', '5').usesDecimalKey, isFalse);
    expect(_plan('초5-약배-01', '3/4').usesDecimalKey, isFalse);
    expect(_plan('중2-순환-02', '2.1\\dot{45}', choices: ['2.1\\dot{45}', '2.\\dot{145}']).usesDecimalKey, isFalse);
  });

  testWidgets('중2 개념 입력판: 소수점으로 0.45를 입력해 맞힌다(작은 가로 화면)', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '소수', plan: _plan('중2-순환-01', '0.45'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-key-dot')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-key--')), findsOneWidget);
    await _tap(tester, 'elem-key-dot');
    expect(_shown('0.'), findsOneWidget);
    await _tap(tester, 'elem-key-4');
    await _tap(tester, 'elem-key-dot');
    await _tap(tester, 'elem-key-5');
    expect(_shown('0.45'), findsOneWidget);
    await _tap(tester, 'elem-key-ok');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('초등 소수 단원 입력판에도 소수점 키가 있고, 정수 단원 배치는 그대로', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '소수', plan: _plan('초4-소수-01', '2.5'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-key-dot')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-key--')), findsNothing);
    await _tap(tester, 'elem-key-2');
    await _tap(tester, 'elem-key-dot');
    await _tap(tester, 'elem-key-5');
    await _tap(tester, 'elem-key-ok');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '덧셈', plan: _plan('초5-약배-01', '5'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-key-dot')), findsNothing);
  });
}
