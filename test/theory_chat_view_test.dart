import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_chat_view.dart';

void main() {
  final page = TheoryChatPage(
    title: '개념 1. 시험',
    turns: [
      TheoryChatTurn.student('√(x−1)이 실수가 되려면 어떤 조건이 필요해요?'),
      TheoryChatTurn.teacher(
        '근호 안이 **0 이상**이어야 합니다. 그래서 x−1≥0, 곧 x≥1입니다. 예를 들어 √(x+2)는 x≥−2일 때만 뜻이 있습니다.',
      ),
      TheoryChatTurn.key(['√A 에서 A≥0', '|x|=3 이면 x=3 또는 x=−3']),
      TheoryChatTurn.why('왜 그럴까? (눌러서 보기)', ['제곱해서 음수가 되는 실수는 없다.', 'x²≥0 이므로 √(−4)는 실수가 아니다.']),
    ],
  );

  Future<void> pumpAt(WidgetTester tester, double w) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(w, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF2F4F3E),
          body: TheoryChatView(page: page),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('학생은 왼쪽, 선생님은 오른쪽에 놓이고 오버플로가 없다', (tester) async {
    for (final w in [340.0, 420.0, 800.0]) {
      await pumpAt(tester, w);
      expect(tester.takeException(), isNull, reason: 'w=$w');
      final s = tester.getTopLeft(find.text('학생'));
      final t = tester.getTopLeft(find.text('선생님'));
      expect(s.dx, lessThan(t.dx), reason: 'w=$w');
      expect(find.text('기억할 것'), findsOneWidget);
    }
  });

  testWidgets('왜 그럴까? 카드는 눌러야 펼쳐진다', (tester) async {
    await pumpAt(tester, 420);
    expect(find.textContaining('제곱해서 음수'), findsNothing);
    await tester.tap(find.textContaining('왜 그럴까?'));
    await tester.pump();
    expect(find.textContaining('제곱해서 음수'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
