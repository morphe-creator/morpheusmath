import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/features/exam/curriculum_exam_session_screen.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

void main() {
  test('출제는 난이도별로 정한 수 그대로이며 중복이나 난이도 대체를 하지 않는다', () {
    final bank = {
      MockBand.low: ['L1', 'L1', 'L2', 'ambiguous'],
      MockBand.middle: ['M1', 'ambiguous'],
      MockBand.high: ['H1', 'H2'],
    };
    final exam = pickStrictRangeMock(
      pools: bank,
      quota: const MockQuota(low: 2, middle: 1, high: 1),
      keyOf: (String s) => s,
      random: Random(3),
    )!;
    expect(exam.toSet(), hasLength(4));
    expect(exam.where((s) => s.startsWith('L')), hasLength(2));
    expect(exam.where((s) => s.startsWith('M')), hasLength(1));
    expect(exam.where((s) => s.startsWith('H')), hasLength(1));
    expect(exam, isNot(contains('ambiguous')));
    expect(
      pickStrictRangeMock(
        pools: bank,
        quota: const MockQuota(low: 1, middle: 2, high: 1),
        keyOf: (String s) => s,
      ),
      isNull,
    );
  });

  testWidgets('단원 미선택 및 특정 난이도 문제 부족 시 시험 시작을 막는다', (tester) async {
    MockSelection? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                selected = await showRangeMockSetup(
                  context,
                  title: '범위 모의시험',
                  units: const [MockUnit(id: 'U1', label: '첫 단원')],
                  capacity: (_) => const MockQuota(low: 2, middle: 4, high: 3),
                );
              },
              child: const Text('시험 열기'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('시험 열기'));
    await tester.pumpAndSettle();
    final start = find.byKey(const ValueKey('range-mock-start'));
    expect(tester.widget<FilledButton>(start).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('range-mock-unit-U1')));
    await tester.pumpAndSettle();
    expect(find.text('1문항이 부족해요.'), findsOneWidget);
    expect(tester.widget<FilledButton>(start).onPressed, isNull);
    final low = find.byKey(const ValueKey('range-mock-count-low'));
    await tester.enterText(low, '2');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('총 9문항 · 시험 시작'), findsOneWidget);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(selected?.unitIds, {'U1'});
    expect(selected?.quota.forBand(MockBand.high), 3);
    expect(selected?.quota.total, 9);
  });

  testWidgets('시간 제한이 있는 모의시험만 만료 시 답안을 제출한다', (tester) async {
    List<int?>? submitted;
    await tester.pumpWidget(
      MaterialApp(
        home: CurriculumExamSessionScreen(
          args: CurriculumExamSessionArgs(
            titleKo: '통합사회 모의시험',
            theme: CurriculumExamTheme.paper,
            accent: Colors.brown,
            mapRoute: '/',
            revealAnswersDuringExam: false,
            timeLimit: const Duration(seconds: 2),
            items: const [
              SciencePredictItem(
                id: 'test',
                question: '질문',
                choices: ['가', '나'],
                correctIndex: 0,
                why: '연습용 해설',
              ),
            ],
            onFinished: (_, answers) => submitted = answers,
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('range-mock-clock')), findsOneWidget);
    expect(submitted, isNull);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(submitted, [null]);
    expect(find.text('통합사회 모의시험 결과'), findsOneWidget);
    expect(find.byKey(const ValueKey('range-mock-clock')), findsNothing);
  });
}
