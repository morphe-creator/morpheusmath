import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';

import 'elementary_upper_kit.dart';

ElemLessonPlan _plan(String answer) => ElemLessonPlan(
      unitId: 'u',
      treeId: 't',
      title: '분수 입력',
      steps: [
        ElemConceptStep(
          title: '입력',
          beats: [
            ElemStepBeat(
              speech: '답을 분수로 써 볼까?',
              prompt: ElemStepPrompt(question: '답은?', answer: answer, hint: '다시 해 봐.'),
            ),
          ],
        ),
      ],
    );

Future<void> _tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pump();
}

void main() {
  testWidgets('분수는 슬래시 없이 쌓아서 그린다(대분수는 자연수 + 분수)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              elemMathText('{3/4} L와 1과 1/2 그리고 2026/11/29, 3 : 4, {1 × 3/2 × 3}'),
              elemMathText('분수 없는 글'),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(ElemStackedFraction), findsNWidgets(3));
    expect(find.byKey(const ValueKey('elem-frac-3-4')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-1-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-1 × 3-2 × 3')), findsOneWidget);
    expect(find.text('분수 없는 글'), findsOneWidget);
    expect(elemHasFraction('2026/11/29'), isFalse);
    expect(elemHasFraction('3 : 4'), isFalse);
    expect(elemSpokenMath('{1 1/2}'), '1과 2분의 1');
  });

  testWidgets('분수 답 입력: / 키로 분자→분모, 칸에 색 테두리와 안내 문구', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '분수', plan: _plan('3/4'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-frac-box-num')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-box-den')), findsOneWidget);
    expect(find.text('분자 입력 중  (/ 키나 Enter로 칸 이동)'), findsOneWidget);
    await _tapKey(tester, 'elem-key-3');
    await _tapKey(tester, 'elem-key-slash');
    expect(find.text('분모 입력 중  (/ 키나 Enter로 칸 이동)'), findsOneWidget);
    await _tapKey(tester, 'elem-key-4');
    await _tapKey(tester, 'elem-key-ok');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
  });

  testWidgets('분수 답 입력: 칸을 눌러 고르고, 틀리면 비워서 다시', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '분수', plan: _plan('3/4'))));
    await tester.pumpAndSettle();
    await _tapKey(tester, 'elem-frac-box-den');
    expect(find.text('분모 입력 중  (/ 키나 Enter로 칸 이동)'), findsOneWidget);
    await _tapKey(tester, 'elem-key-4');
    await _tapKey(tester, 'elem-frac-box-num');
    await _tapKey(tester, 'elem-key-2');
    await _tapKey(tester, 'elem-key-ok');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsNothing);
    expect(find.byKey(const ValueKey('elem-step-wrong')), findsOneWidget);
  });

  testWidgets('대분수 답 입력: 자연수 칸 → 분자 → 분모', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '분수', plan: _plan('1 1/2'))));
    await tester.pumpAndSettle();
    await _tapKey(tester, 'elem-key-whole');
    expect(find.byKey(const ValueKey('elem-frac-box-whole')), findsOneWidget);
    expect(find.text('자연수 입력 중  (/ 키나 Enter로 칸 이동)'), findsOneWidget);
    await _tapKey(tester, 'elem-key-1');
    await _tapKey(tester, 'elem-key-slash');
    await _tapKey(tester, 'elem-key-1');
    await _tapKey(tester, 'elem-key-slash');
    await _tapKey(tester, 'elem-key-2');
    await _tapKey(tester, 'elem-key-ok');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
  });

  testWidgets('빈칸 · 기호 · 문자 분수, 식 분모, 전각 슬래시도 슬래시 없이 쌓아서 그린다(초5 심화 문항)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              elemMathText('3/4을 □/6보다 크고 9/△ 이면 ▲/● 과 ㉠/12 그리고 1/(3 × □)이에요. 3／4 와 1⁄2'),
              elemMathText('{1/6} < □/24 < 2/3일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오. 1/□ + 1/△ = 5/6'),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(ElemStackedFraction), findsNWidgets(8 + 6));
    expect(find.byKey(const ValueKey('elem-frac-□-6')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-9-△')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-▲-●')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-㉠-12')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-1-3 × □')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-1-2')), findsOneWidget);
    for (final e in find.byType(RichText).evaluate()) {
      final plain = (e.widget as RichText).text.toPlainText(includePlaceholders: false);
      expect(plain.contains(RegExp(r'[/／⁄]')), isFalse, reason: plain);
    }
    // 진짜 슬래시가 필요한 곳은 그대로 둔다.
    expect(elemHasFraction('(O/X) 속도 5 m/s, 80 km/h'), isFalse);
    expect(elemHasFraction('2026/11/29'), isFalse);
    expect(elemSpokenMath('1/(3 × □)'), '3 × □분의 1');
    expect(elemSpokenMath('3／4'), '4분의 3');
  });
}