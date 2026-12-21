import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_referral_dialog.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_right_dock.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget widget) =>
      tester.pumpWidget(ProviderScope(child: widget));
  testWidgets('referral is in the left-opening social flyout', (tester) async {
    await pump(
      tester,
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            height: 320,
            child: LobbyRightDock(
              onOpenSocialTab: (_) {},
              onOpenDuel: () {},
              onOpenSettings: () {},
            ),
          ),
        ),
      ),
    );
    final social = find.byKey(const ValueKey('lobby-dock-social'));
    final referral = find.byKey(const ValueKey('lobby-dock-referral'));
    expect(referral, findsNothing);
    await tester.tap(social);
    await tester.pumpAndSettle();
    expect(referral, findsOneWidget);
    expect(
      tester.getCenter(referral).dx,
      lessThan(tester.getCenter(social).dx),
    );
    await tester.tap(referral);
    await tester.pumpAndSettle();
    expect(find.byType(LobbyReferralDialog), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('referral notice is readable on a narrow dark-themed phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pump(
      tester,
      MaterialApp(
        theme: ThemeData.dark(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
        home: const Scaffold(body: LobbyReferralDialog()),
      ),
    );
    await tester.pumpAndSettle();
    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.scrollable, isTrue);

    final dialogContext = tester.element(find.byType(AlertDialog));
    final style = Theme.of(dialogContext).filledButtonTheme.style!;
    double ratio(Color a, Color b) {
      final first = a.computeLuminance();
      final second = b.computeLuminance();
      return first > second
          ? (first + .05) / (second + .05)
          : (second + .05) / (first + .05);
    }

    for (final states in [
      <WidgetState>{},
      {WidgetState.disabled},
    ]) {
      expect(
        ratio(
          style.foregroundColor!.resolve(states)!,
          style.backgroundColor!.resolve(states)!,
        ),
        greaterThanOrEqualTo(4.5),
      );
    }

    final notice = tester.widget<Text>(
      find.text('친구가 내 아이디 코드를 등록하면 여기서 보상을 받을 수 있어요.'),
    );
    expect(notice.style!.color!.computeLuminance(), lessThan(0.1));
    expect(dialog.backgroundColor!.computeLuminance(), greaterThan(0.85));
    expect(find.text('로그인한 뒤 추천인 코드를 확인할 수 있어요.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  test(
    'referral wallet receipt persists across reopen and normal reward history',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const receipt = 'reward_test_receipt';
      ProviderContainer open() => ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      final first = open();
      await first
          .read(horongOrbControllerProvider.notifier)
          .creditReferral(10, receipt);
      await first
          .read(starlightShardControllerProvider.notifier)
          .creditReferral(3, receipt);
      first.dispose();

      final reopened = open();
      addTearDown(reopened.dispose);
      final orbs = reopened.read(horongOrbControllerProvider.notifier);
      final shards = reopened.read(starlightShardControllerProvider.notifier);
      await orbs.creditReferral(10, receipt);
      await shards.creditReferral(3, receipt);
      expect(orbs.balance, 10);
      expect(shards.balance, 3);

      var orbWallet = reopened.read(horongOrbControllerProvider);
      var shardWallet = reopened.read(starlightShardControllerProvider);
      for (var i = 0; i < 2300; i++) {
        orbWallet = orbWallet.earn(1, reason: 'test', dedupeKey: 'normal-$i');
        shardWallet = shardWallet.earn(
          1,
          reason: 'test',
          dedupeKey: 'normal-$i',
        );
      }
      expect(orbWallet.hasClaimed('referral-v1:$receipt'), isTrue);
      expect(shardWallet.hasClaimed('referral-v1:$receipt'), isTrue);
    },
  );
}
