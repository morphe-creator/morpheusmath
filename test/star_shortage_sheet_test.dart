import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/star_shortage_plan.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/star_shortage_sheet.dart';

void main() {
  testWidgets('교환 가능한 부족은 필요·보유·부족과 바로 쓰기 버튼을 한 행에 보여 준다', (tester) async {
    final plan = planStarShortage(
      kind: StarKind.blue,
      needed: 9,
      owned: 2,
      redOwned: 3,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CosmicDialogShell(
            title: '하늘 별이 부족해요',
            accentColor: StarKind.blue.color,
            actions: starShortageActions(
              plan: plan,
              signedIn: true,
              busy: false,
              onCancel: () {},
              onShop: () {},
              onExchange: () {},
            ),
            child: StarShortageBody(plan: plan, signedIn: true),
          ),
        ),
      ),
    );

    expect(find.text('하늘 별 9개가 필요해요.'), findsOneWidget);
    expect(find.text('필요'), findsOneWidget);
    expect(find.text('9개'), findsWidgets);
    expect(find.text('보유'), findsOneWidget);
    expect(find.text('2개'), findsOneWidget);
    expect(find.text('부족'), findsOneWidget);
    expect(find.text('7개'), findsOneWidget);
    expect(find.text('만능 별 보유'), findsOneWidget);
    expect(find.text('3개'), findsWidgets);
    expect(find.textContaining('만능 3개를 하늘 9개로 바꿔서'), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-exchange')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-cancel')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-shop')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-buy')), findsNothing);
    expect(find.byKey(const ValueKey('star-shortage-login')), findsNothing);

    final exchange = tester.getCenter(
      find.byKey(const ValueKey('star-shortage-exchange')),
    );
    final cancel = tester.getCenter(
      find.byKey(const ValueKey('star-shortage-cancel')),
    );
    expect((exchange.dy - cancel.dy).abs(), lessThan(8));
  });

  testWidgets('만능이 모자라면 추천 팩 구매와 광고 버튼이 나오고, 로그인 전에는 로그인하기만 나온다', (tester) async {
    final plan = planStarShortage(
      kind: StarKind.yellow,
      needed: 10,
      owned: 2,
      redOwned: 3,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CosmicDialogShell(
            title: '노랑 별이 부족해요',
            accentColor: StarKind.yellow.color,
            actions: starShortageActions(
              plan: plan,
              signedIn: false,
              busy: false,
              onCancel: () {},
              onShop: () {},
              onLogin: () {},
            ),
            child: StarShortageBody(plan: plan, signedIn: false),
          ),
        ),
      ),
    );
    expect(find.textContaining('먼저 구글 로그인이 필요해요'), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-login')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-buy')), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CosmicDialogShell(
            title: '노랑 별이 부족해요',
            accentColor: StarKind.yellow.color,
            actions: starShortageActions(
              plan: plan,
              signedIn: true,
              busy: false,
              onCancel: () {},
              onShop: () {},
              onAd: () {},
              onBuy: () {},
            ),
            child: StarShortageBody(plan: plan, signedIn: true),
          ),
        ),
      ),
    );
    expect(find.textContaining('만능 별이 5개 더 필요해요'), findsOneWidget);
    expect(find.text('만능 75개 구매'), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-ad')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-buy')), findsOneWidget);
    expect(find.byKey(const ValueKey('star-shortage-login')), findsNothing);
  });
}
