import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';

void main() {
  testWidgets('짧은 점검은 입력 없이 정답을 공개하고 다시 보기를 한 번만 알린다', (tester) async {
    const check = ScienceShortCheck(
      id: 'IS2-TEST-SC-1-1',
      question: '테스트 질문',
      answer: '테스트 정답',
      explanation: '테스트 해설',
    );
    var reviewCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScienceConceptBook(
            pages: const [
              ScienceDualPage(
                title: '개념',
                points: '요점',
                story: '이야기',
                shortChecks: [check],
              ),
            ],
            pageIndex: 0,
            onPageChanged: (_) {},
            onFinished: () {},
            onShortCheckReviewed: (item, review) {
              expect(item.id, check.id);
              if (review) reviewCalls++;
            },
          ),
        ),
      ),
    );

    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('짧은 점검'));
    await tester.pump();
    expect(find.text('테스트 정답'), findsNothing);

    expect(find.text('테스트 해설'), findsNothing);

    await tester.tap(find.text('정답 보기'));
    await tester.pump();
    expect(find.text('테스트 정답'), findsOneWidget);
    expect(find.text('테스트 해설'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('short-check-review')));
    await tester.pump();
    expect(reviewCalls, 1);
    // 한 번 고르면 버튼이 사라져 같은 문항을 두 번 알릴 수 없다.
    expect(find.byKey(const ValueKey('short-check-review')), findsNothing);
    expect(reviewCalls, 1);
  });
}
