import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_screen.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_storm_backdrop.dart';

void main() {
  for (final (size, choice, expected) in [
    (const Size(320, 600), '눈을 떠본다', '자각 · 해변'),
    (const Size(760, 360), '인트로 건너뛰기', '젖은 가방'),
  ]) {
    testWidgets('폭풍 원본 3레이어와 선택 ($size)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: const TextScaler.linear(1.25),
            ),
            child: DefaultAssetBundle(bundle: _FixtureAssets(), child: child!),
          ),
          home: const CastawayScreen(),
        ),
      );
      for (final name in ['storm', 'ship', 'wave']) {
        final image = File('${CastawayStormBackdrop.path}$name.webp');
        expect(image.lengthSync(), greaterThan(10000));
      }
      await tester.pumpAndSettle();
      expect(find.byType(CastawayStormBackdrop), findsOneWidget);
      expect(find.text('눈을 떠본다'), findsOneWidget);
      expect(find.text('인트로 건너뛰기'), findsOneWidget);
      await tester.ensureVisible(find.text(choice));
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
      expect(find.byType(CastawayStormBackdrop), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}

class _FixtureAssets extends PlatformAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == CastawayScreen.scriptAsset || key == CastawayScreen.saltAsset) {
      return File(key).readAsStringSync();
    }
    return super.loadString(key, cache: cache);
  }
}
