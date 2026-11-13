import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/star_reward_popup.dart';

void main() {
  testWidgets('별 보상 팝업이 한 번 커지고 받은 개수를 보여 준다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => StarRewardPopup.show(
              context,
              kind: StarKind.blue,
              amount: 3,
              subtitle: '오늘의 로그인 보상입니다',
            ),
            child: const Text('열기'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    expect(find.text('하늘 별 3개를 받았습니다'), findsOneWidget);
    expect(find.text('오늘의 로그인 보상입니다'), findsOneWidget);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('하늘 별 3개를 받았습니다'), findsNothing);
  });
}
