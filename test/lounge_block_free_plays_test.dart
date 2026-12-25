import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/lounge/presentation/lounge_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_free_plays.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';

String _wallet(int balance) => jsonEncode({'balance': balance});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, SharedPreferences)> make({
    int orbs = 0,
    int? freeUsed,
    bool admin = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: _wallet(orbs),
      StorageKeys.loungeBlockFreePlaysUsed: ?freeUsed,
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        horongOrbAdminBypassProvider.overrideWithValue(admin),
      ],
    );
    addTearDown(c.dispose);
    return (c, prefs);
  }

  Future<LoungeBlockPlayCharge> chargeOf(ProviderContainer c) {
    return chargeLoungeBlockPlay(
      adminFree: c.read(horongOrbAdminBypassProvider),
      freeRemaining: c.read(loungeBlockFreePlaysRemainingProvider),
      freePlays: c.read(loungeBlockFreePlaysRemainingProvider.notifier),
      orbs: c.read(horongOrbControllerProvider.notifier),
    );
  }

  test('기본은 무료 3회가 남아 있다', () async {
    final (c, _) = await make();
    expect(c.read(loungeBlockFreePlaysRemainingProvider), 3);
    expect(
      loungeBlockFreePlaysLabel(c.read(loungeBlockFreePlaysRemainingProvider)),
      '초기 무료 3회 남음',
    );
  });

  test('1·2·3번째 판은 구슬 0개로 입장하고 남은 횟수가 3→2→1→0으로 줄어든다', () async {
    final (c, prefs) = await make(orbs: 0);
    expect(
      await chargeOf(c),
      LoungeBlockPlayCharge.initialFree,
    );
    expect(c.read(loungeBlockFreePlaysRemainingProvider), 2);
    expect(loungeBlockFreePlaysLabel(2), '무료 2회 남음');
    expect(
      await chargeOf(c),
      LoungeBlockPlayCharge.initialFree,
    );
    expect(c.read(loungeBlockFreePlaysRemainingProvider), 1);
    expect(loungeBlockFreePlaysLabel(1), '무료 1회 남음');
    expect(
      await chargeOf(c),
      LoungeBlockPlayCharge.initialFree,
    );
    expect(c.read(loungeBlockFreePlaysRemainingProvider), 0);
    expect(c.read(horongOrbControllerProvider).balance, 0);
    expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    expect(c.read(horongOrbControllerProvider).history, isEmpty);
    expect(prefs.getInt(StorageKeys.loungeBlockFreePlaysUsed), 3);
  });

  test('4번째 판은 구슬이 없으면 실패하고, 구슬 1개가 있으면 성공한다', () async {
    final (cEmpty, _) = await make(orbs: 0, freeUsed: 3);
    expect(cEmpty.read(loungeBlockFreePlaysRemainingProvider), 0);
    expect(
      await chargeOf(cEmpty),
      LoungeBlockPlayCharge.insufficient,
    );
    expect(cEmpty.read(horongOrbControllerProvider).balance, 0);
    expect(cEmpty.read(horongOrbControllerProvider).totalSpent, 0);

    final (cPaid, _) = await make(orbs: 1, freeUsed: 3);
    expect(await chargeOf(cPaid), LoungeBlockPlayCharge.orb);
    expect(cPaid.read(horongOrbControllerProvider).balance, 0);
    expect(cPaid.read(horongOrbControllerProvider).totalSpent, 1);
    expect(
      cPaid.read(horongOrbControllerProvider).history.first.reason,
      'lounge_block_play',
    );
    expect(cPaid.read(loungeBlockFreePlaysRemainingProvider), 0);
  });

  test('개발자 무료 입장은 무료 횟수와 구슬을 쓰지 않는다', () async {
    final (c, prefs) = await make(orbs: 5, admin: true);
    expect(
      await chargeOf(c),
      LoungeBlockPlayCharge.adminFree,
    );
    expect(
      await chargeOf(c),
      LoungeBlockPlayCharge.adminFree,
    );
    expect(c.read(loungeBlockFreePlaysRemainingProvider), 3);
    expect(prefs.getInt(StorageKeys.loungeBlockFreePlaysUsed), isNull);
    expect(c.read(horongOrbControllerProvider).balance, 5);
    expect(c.read(horongOrbControllerProvider).totalSpent, 0);
  });

  testWidgets('휴게실 시작 버튼에 초기 무료 횟수가 보인다', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: _wallet(0),
      StorageKeys.customDisplayName: '모페학생',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          horongOrbAdminBypassProvider.overrideWithValue(false),
          loungeBlockRemoteRankingProvider.overrideWithValue(null),
          loungeBlockSignedInUidProvider.overrideWithValue(null),
        ],
        child: const MaterialApp(home: LoungeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // 시작 설정창이 페이지로 나뉘어, 시작 버튼은 「혼자하기」 페이지에 있다.
    await tester.tap(find.byKey(const ValueKey('lounge-block-solo-open')));
    await tester.pumpAndSettle();
    expect(find.byType(LoungeBlockSoloScreen), findsOneWidget);
    expect(find.text('초기 무료 3회 남음'), findsWidgets);
    expect(find.text('무료 횟수 먼저'), findsWidgets);
    expect(find.byKey(const ValueKey('lounge-block-start')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('lounge-block-free-plays-pill')),
      findsOneWidget,
    );
  });
}
