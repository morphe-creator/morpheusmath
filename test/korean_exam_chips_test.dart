import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/korean_quiz_question_chips.dart';

void main() {
  testWidgets('실전 모드에서는 채점 전에 맞음·틀림 색을 보여 주지 않는다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KoreanQuizQuestionChips(
            total: 4,
            currentIndex: 1,
            answered: const [true, true, false, false],
            correct: const [true, false, false, false],
            revealCorrectness: false,
            marked: const [true, true, false, false],
            onSelect: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    final first = tester.widget<Text>(find.text('1'));
    // 채점 전에는 초록·빨강이 아니다.
    expect(first.style?.color, isNot(Colors.greenAccent));
    expect(first.style?.color, isNot(Colors.redAccent));
  });

  testWidgets('채점 뒤에는 맞은 문항이 초록으로 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KoreanQuizQuestionChips(
            total: 2,
            currentIndex: 0,
            answered: const [true, true],
            correct: const [true, false],
            onSelect: (_) {},
          ),
        ),
      ),
    );
    final first = tester.widget<Text>(find.text('1'));
    expect(first.style?.color, Colors.greenAccent);
  });
}
