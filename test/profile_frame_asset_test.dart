import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ui.Image> decode(String asset) async {
    final data = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  test('블루 미드와 네이비 실버는 직사각 액자 이미지가 서로 다르다', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final navy = ProfileCatalog.frameById('draft_23')!;
    final blue = ProfileCatalog.frameById('blue_mid')!;
    expect(ProfileCatalog.defaultFrameId, navy.id);
    expect(blue.assetPath, isNot(navy.assetPath));
    expect(manifest.listAssets(), containsAll([navy.assetPath, blue.assetPath]));

    final blueImage = await decode(blue.assetPath);
    final navyImage = await decode(navy.assetPath);
    addTearDown(blueImage.dispose);
    addTearDown(navyImage.dispose);
    expect(blueImage.width, 600);
    expect(blueImage.height, 900);
    final blueBytes = (await blueImage.toByteData())!.buffer.asUint8List();
    final navyBytes = (await navyImage.toByteData())!.buffer.asUint8List();
    List<int> pixel(List<int> bytes, int width, int x, int y) {
      final i = (y * width + x) * 4;
      return bytes.sublist(i, i + 4);
    }

    expect(pixel(blueBytes, 600, 300, 450).last, 0);
    expect(pixel(blueBytes, 600, 4, 4).last, 255);
    expect(pixel(blueBytes, 600, 48, 200).last, 255);
    expect(pixel(blueBytes, 600, 51, 200).last, 0);
    expect(
      pixel(blueBytes, 600, 20, 350),
      isNot(pixel(navyBytes, navyImage.width, 20, 350)),
    );
  });

  testWidgets('기존 저장 ID로 각각 올바른 액자 합성', (tester) async {
    Future<void> show(String frameId) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 150,
            child: ProfileComposer.fromIds(
              backgroundId: ProfileCatalog.defaultBackgroundId,
              frameId: frameId,
            ),
          ),
        ),
      ),
    );

    for (final id in ['draft_23', 'blue_mid']) {
      await show(id);
      final path = ProfileCatalog.frameById(id)!.assetPath;
      expect(
        find.byKey(ValueKey('profile-frame-$path')),
        findsOneWidget,
      );
      expect(tester.getSize(find.byType(ProfileComposer)), const Size(150, 225));
      expect(tester.takeException(), isNull);
    }
  });
}
