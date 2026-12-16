import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/math_mock_sampler.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

ElemTree testTree(String id, List<ElemStage> stages) => ElemTree(
  id: id,
  title: '테스트 수학',
  cycle: ElemCycle.foundation,
  achievementCodes: const [],
  summary: '',
  screens: const [],
  stages: stages,
);

const question = ElemProblem(
  prompt: '두 수를 더해 보세요.',
  answer: '3',
  choices: ['3', '4'],
  explanation: '제출 후 공개하는 해설',
);

ElemUnit testUnit(String id) => ElemUnit(
  id: id,
  grade: 10,
  term: 1,
  title: id,
  achievementCodes: const [],
  trees: [
    testTree(id, [
      ElemStage(
        id: id,
        typeId: id,
        kind: ElemStageKind.compute,
        title: '',
        seconds: 10,
        gen: (_, _) => question,
      ),
    ]),
  ],
  applied: testTree('${id}-app', const []),
);

void main() {
  test('sampler respects scope, unique keys and bands even when exhausted', () {
    final empty = MathMockPool.sample(
      units: [testUnit('keep'), testUnit('drop')],
      unitIds: {'missing'},
      random: Random(1),
    );
    expect(empty.capacity.total, 0);
    final pool = MathMockPool.sample(
      units: [testUnit('keep'), testUnit('drop')],
      unitIds: {'keep'},
      random: Random(1),
    );
    expect(pool.capacity.low, 1);
    expect(pool.capacity.middle, 0);
    expect(pool.capacity.high, 0);
    expect(pool.pick({MockBand.low: 1}), [question]);
    expect(pool.pick({MockBand.low: 2}), isNull);
    expect(pool.pick({MockBand.high: 1}), isNull);
  });

  testWidgets('mock hides feedback until completing native math session', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: testTree('고-range-mock-10', [
              MathMockStage(
                id: 'mock/1',
                items: [question],
                secondsPerQuestion: 60,
              ),
            ]),
            stageIndex: 0,
            enableSound: false,
            mockGrade: 10,
            questionCount: 1,
            onRunReward: (passed) async {
              fail('mock must not invoke ordinary rewards');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('elem-choice-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-feedback')), findsNothing);
    expect(find.text(question.explanation), findsNothing);
    await tester.tap(find.text('결과 보기'));
    await tester.pumpAndSettle();
    expect(find.text('정답 0 / 1문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('math-range-mock-review-0')));
    await tester.pumpAndSettle();
    expect(find.text(question.explanation), findsOneWidget);
  });
}
