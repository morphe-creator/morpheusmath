import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';

void main() {
  testWidgets('개념 퀴즈를 확인하면 학습완료가 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: ScienceConceptBook(
              pages: const [
                ScienceDualPage(title: '토기', points: '요점', story: '이야기'),
              ],
              pageIndex: 2,
              onPageChanged: (_) {},
              onFinished: () {},
              memory: const ScienceMemoryPack(
                formulas: ['정의'],
                examples: ['예'],
                mustRemember: ['말'],
                quizzes: [
                  SciencePredictItem(
                    id: 'q1',
                    question: '무엇을 고르면 맞나?',
                    choices: ['맞음', '틀림'],
                    correctIndex: 0,
                    why: '이유',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('학습완료'), findsNothing);
    expect(find.text('확인'), findsOneWidget);

    // 보기는 화면에서 섞이므로 번호와 상관없이 「맞음」 보기를 고른다.
    await tester.tap(find.textContaining('. 맞음'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();

    expect(find.text('학습완료'), findsOneWidget);
  });

  testWidgets('학습 끝에 다음 단원 버튼이 보인다', (tester) async {
    var nextTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: ScienceConceptBook(
              pages: const [
                ScienceDualPage(title: '토기', points: '요점', story: '이야기'),
              ],
              pageIndex: 0,
              onPageChanged: (_) {},
              onFinished: () {},
              onNextUnit: () => nextTapped = true,
              hasNextUnit: true,
              nextUnitLabel: '연습하기',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('연습하기'), findsOneWidget);
    expect(find.text('학습완료'), findsOneWidget);
    await tester.tap(find.text('연습하기'));
    await tester.pump();
    expect(nextTapped, isTrue);
  });

  const quiz = SciencePredictItem(
    id: 'q-shuffle',
    question: '무엇을 고르면 맞나?',
    choices: ['맞음', '틀림1', '틀림2'],
    correctIndex: 0,
    why: '이유',
  );

  Widget quizBook({
    required List<bool> results,
    Random? random,
    Key? key,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 800,
          height: 600,
          child: ScienceConceptBook(
            key: key,
            pages: const [
              ScienceDualPage(title: '토기', points: '요점', story: '이야기'),
            ],
            pageIndex: 2,
            onPageChanged: (_) {},
            onFinished: () {},
            onQuizResult: results.add,
            random: random,
            memory: const ScienceMemoryPack(
              formulas: ['정의'],
              examples: ['예'],
              mustRemember: ['말'],
              quizzes: [quiz],
            ),
          ),
        ),
      ),
    );
  }

  List<String> choiceLabels(WidgetTester tester) {
    return [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (RegExp(r'^\d\. ').hasMatch(text.data ?? '')) text.data!,
    ];
  }

  testWidgets('퀴즈 보기는 섞이고 라벨 형식·순서가 유지되며 정답 비교가 섞인 기준이다', (tester) async {
    final results = <bool>[];
    final expected = quiz.shuffledChoices(Random(7));
    await tester.pumpWidget(quizBook(results: results, random: Random(7)));
    await tester.pumpAndSettle();

    final labels = choiceLabels(tester);
    expect(labels, [
      for (var i = 0; i < expected.choices.length; i++)
        '${i + 1}. ${expected.choices[i]}',
    ]);

    // 다시 그려도(같은 위젯 재빌드) 순서가 바뀌지 않는다.
    await tester.pumpWidget(quizBook(results: results, random: Random(99)));
    await tester.pumpAndSettle();
    expect(choiceLabels(tester), labels);

    await tester.tap(find.textContaining('. 맞음'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(results, [true]);
  });

  testWidgets('섞인 보기에서 오답을 고르면 오답으로 기록된다', (tester) async {
    final results = <bool>[];
    await tester.pumpWidget(quizBook(results: results, random: Random(3)));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('. 틀림1'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(results, [false]);
  });

  testWidgets('보기를 고르기 전에는 확인이 눌리지 않고 기록되지 않는다', (tester) async {
    final results = <bool>[];
    await tester.pumpWidget(quizBook(results: results, random: Random(1)));
    await tester.pumpAndSettle();

    final button = find.widgetWithText(TextButton, '확인');
    expect(button, findsOneWidget);
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();
    expect(results, isEmpty);
    expect(find.text('학습완료'), findsNothing);

    await tester.tap(find.textContaining('. 맞음'));
    await tester.pump();
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await tester.pump();
    expect(results, hasLength(1));
    expect(find.text('학습완료'), findsOneWidget);
  });
}
