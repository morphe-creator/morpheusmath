import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  VoidCallback? onWatchAd,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.blueStars: 0,
    StorageKeys.soundEffectsEnabled: false,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: Scaffold(body: BlueStarDepletedPanel(onWatchAd: onWatchAd)),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('기본 값에서는 광고보기가 없고 지금까지의 문구·쪽지 그대로다', (tester) async {
    await _pump(tester, const Size(780, 360));
    expect(find.text('광고보기'), findsNothing);
    expect(find.text('하늘 별이 모두 소진되었어요'), findsOneWidget);
    expect(find.text('만능별교환'), findsOneWidget);
    expect(find.text('매점으로'), findsOneWidget);
    expect(find.text('수업실로'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onWatchAd를 주면 광고보기 쪽지가 생기고 누르면 호출된다', (tester) async {
    var taps = 0;
    await _pump(tester, const Size(780, 360), onWatchAd: () => taps++);
    expect(find.text('광고보기'), findsOneWidget);
    await tester.tap(find.text('광고보기'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(412, 800), Size(640, 360), Size(780, 360)]) {
    testWidgets('쪽지 4개가 $size 에서 넘치지 않는다', (tester) async {
      await _pump(tester, size, onWatchAd: () {});
      expect(find.text('광고보기'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
