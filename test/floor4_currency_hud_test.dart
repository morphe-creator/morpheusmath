import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('4층의 세 재화 WebP가 앱 에셋에 포함된다', (tester) async {
    for (final name in ['horong_orb', 'starlight_shard', 'starlight_crystal']) {
      final data = await tester.runAsync(
        () => rootBundle.load('assets/image/intro/currency_$name.webp'),
      );
      final bytes = data!.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: name);
    }
  });
  for (final (size, scale) in const [
    (Size(1280, 720), 1.0),
    (Size(620, 290), 1.35),
    (Size(320, 635), 1.35),
  ]) {
    testWidgets('4층 재화 표시가 입구 및 문패와 겹치지 않는다: $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
        StorageKeys.starlightShardWalletV1: jsonEncode({'balance': 907}),
        StorageKeys.starlightCrystalWalletV1: jsonEncode({'balance': 0}),
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: const Floor4HubScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final hud = find.byKey(const ValueKey('floor4-currency-hud'));
      final hudRect = tester.getRect(hud);
      expect(hudRect.center.dx, greaterThan(size.width / 2));
      expect(hudRect.right, lessThanOrEqualTo(size.width));
      expect(hudRect.top, greaterThanOrEqualTo(0));
      final title = tester.getRect(find.text('4층').first);
      expect(hudRect.overlaps(title), isFalse);
      for (final name in ['lounge', 'iq', 'archive', 'simroom']) {
        final hotspot = tester.getRect(
          find.byKey(ValueKey('floor4-$name-open')),
        );
        expect(hudRect.overlaps(hotspot), isFalse, reason: name);
      }

      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        expect(find.bySemanticsLabel('호롱의 구슬 5개'), findsOneWidget);
        expect(find.bySemanticsLabel('별빛 파편 907개'), findsOneWidget);
        expect(find.bySemanticsLabel('별빛 결정 0개'), findsOneWidget);

        final ref = ProviderScope.containerOf(tester.element(hud));
        await ref
            .read(starlightShardControllerProvider.notifier)
            .earn(3, reason: 'hud_test');
        await tester.pump();
        expect(find.bySemanticsLabel('별빛 파편 910개'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });
  }
}
