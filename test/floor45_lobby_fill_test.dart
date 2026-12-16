// 4층·5층 로비 배경이 1~3층처럼 화면을 꽉 채우고(BoxFit.cover),
// 입구·문 누르는 자리가 cover 좌표로 그림에 맞춰지는지 확인한다.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor4/presentation/floor4_hub_screen.dart';
import 'package:morpheusmath/features/floor5/presentation/floor5_hub_screen.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart'
    show coverDestinationRect;

const _imageSize = Size(1280, 720);

const _sizes = [
  Size(800, 360), // 가로로 긴 폰
  Size(915, 412),
  Size(1280, 800), // 태블릿 16:10
  Size(1024, 768), // 태블릿 4:3
  Size(1280, 720), // 16:9
];

Rect _cover(Size viewport) =>
    coverDestinationRect(viewport: viewport, imageSize: _imageSize);

Rect _expect(Rect painted, Rect n) => Rect.fromLTRB(
  painted.left + painted.width * n.left,
  painted.top + painted.height * n.top,
  painted.left + painted.width * n.right,
  painted.top + painted.height * n.bottom,
);

void _closeRect(Rect actual, Rect expected, String reason) {
  expect(actual.left, closeTo(expected.left, 0.5), reason: reason);
  expect(actual.top, closeTo(expected.top, 0.5), reason: reason);
  expect(actual.right, closeTo(expected.right, 0.5), reason: reason);
  expect(actual.bottom, closeTo(expected.bottom, 0.5), reason: reason);
}

void main() {
  Future<Widget> app(Widget home) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.horongOrbWallet: jsonEncode({'balance': 5}),
      StorageKeys.customDisplayName: '모페학생',
    });
    final prefs = await SharedPreferences.getInstance();
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        loungeBlockRemoteRankingProvider.overrideWithValue(null),
        loungeBlockSignedInUidProvider.overrideWithValue(null),
      ],
      child: MaterialApp(home: home),
    );
  }

  void setView(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Image background(WidgetTester tester, String asset) => tester
      .widgetList<Image>(find.byType(Image))
      .firstWhere(
        (w) =>
            w.image is AssetImage && (w.image as AssetImage).assetName == asset,
      );

  for (final size in _sizes) {
    final tag = '${size.width.toInt()}×${size.height.toInt()}';

    testWidgets('4층 로비 배경이 화면을 꽉 채우고 입구가 그림에 맞는다 $tag', (tester) async {
      setView(tester, size);
      await tester.pumpWidget(await app(const Floor4HubScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      final bg = background(tester, Floor4HubScreen.backgroundAsset);
      expect(bg.fit, BoxFit.cover);
      _closeRect(
        tester.getRect(find.byWidget(bg)),
        Offset.zero & size,
        '배경이 화면 전체를 덮는다',
      );

      final painted = _cover(size);
      const spots = {
        'floor4-lounge-open': Rect.fromLTRB(0.0, 0.36, 0.30, 0.90),
        'floor4-iq-open': Rect.fromLTRB(0.32, 0.55, 0.565, 0.90),
        'floor4-archive-open': Rect.fromLTRB(0.595, 0.36, 0.765, 0.76),
        'floor4-simroom-open': Rect.fromLTRB(0.775, 0.29, 0.995, 0.80),
      };
      spots.forEach((key, n) {
        _closeRect(
          tester.getRect(find.byKey(ValueKey(key))),
          _expect(painted, n),
          key,
        );
      });
    });

    testWidgets('5층 로비 배경이 화면을 꽉 채우고 문이 그림에 맞는다 $tag', (tester) async {
      setView(tester, size);
      await tester.pumpWidget(await app(const Floor5HubScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      final bg = background(tester, Floor5HubScreen.backgroundAsset);
      expect(bg.fit, BoxFit.cover);
      _closeRect(
        tester.getRect(find.byWidget(bg)),
        Offset.zero & size,
        '배경이 화면 전체를 덮는다',
      );

      final painted = _cover(size);
      _closeRect(
        tester.getRect(find.byKey(const ValueKey('floor5-informatics-open'))),
        _expect(painted, const Rect.fromLTRB(0.419, 0.1875, 0.581, 0.752)),
        'floor5-informatics-open',
      );
    });
  }
}
