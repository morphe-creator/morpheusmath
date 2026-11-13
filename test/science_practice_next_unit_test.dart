import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';

void main() {
  testWidgets('마지막 문제를 확인하면 다음 단원 버튼이 보인다', (tester) async {
    var nextTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: SciencePracticeBook(
              title: '연습 · 선사',
              items: const [
                SciencePredictItem(
                  id: 'q1',
                  question: '무엇을 고르면 맞나?',
                  choices: ['맞음', '틀림'],
                  correctIndex: 0,
                  why: '이유',
                ),
              ],
              itemIndex: 0,
              selected: 0,
              answered: true,
              onSelect: (_) {},
              onNext: () {},
              onPrev: () {},
              onBackToList: () {},
              onNextUnit: () => nextTapped = true,
              hasNextUnit: true,
              nextUnitLabel: '다음 개념',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('다음 개념'), findsOneWidget);
    expect(find.text('목록으로'), findsOneWidget);
    await tester.tap(find.text('다음 개념'));
    await tester.pump();
    expect(nextTapped, isTrue);
  });
}
