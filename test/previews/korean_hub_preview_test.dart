// 국어학습실 칠판과 고르는 창 미리보기 PNG. 저장소에는 그림을 남기지 않는다.
// KOREAN_HUB_PREVIEW_DIR 환경 변수가 있을 때만 그 폴더에 쓴다(없으면 건너뜀).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _outDir = Platform.environment['KOREAN_HUB_PREVIEW_DIR'];
final _shot = GlobalKey();

Future<void> _loadFonts() async {
  final l = FontLoader('ElemKoK');
  for (final p in [
    'assets/fonts/worksheet/GothicA1-Regular.ttf',
    'assets/fonts/elem_ko/GothicA1-Medium.ttf',
    'assets/fonts/worksheet/GothicA1-Bold.ttf',
    'assets/fonts/elem_ko/GothicA1-ExtraBold.ttf',
  ]) {
    l.addFont(rootBundle.load(p));
  }
  await l.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> save(WidgetTester tester, String name) async {
    await tester.runAsync(() async {
      final b = _shot.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 1);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$_outDir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(d!.buffer.asUint8List());
    });
  }

  for (final size in const [Size(1280, 800), Size(800, 360)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets('국어학습실 미리보기 $tag', (tester) async {
      await tester.runAsync(_loadFonts);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => null,
      );
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shot,
          child: ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(fontFamily: 'ElemKoK'),
              home: const ClassroomHubScreen.korean(),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final ctx = tester.element(find.byType(ClassroomHubScreen));
        for (final a in [
          'assets/image/intro/classroom_korean_v3.webp',
          'assets/image/intro/plate_korean.webp',
        ]) {
          try {
            await precacheImage(AssetImage(a), ctx);
          } catch (_) {}
        }
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      await save(tester, 'board_$tag');

      for (final door in ['초등 국어학습소', '비문학 훈련소']) {
        await tester.tap(find.text(door));
        await tester.pumpAndSettle();
        await save(
          tester,
          '${door == '초등 국어학습소' ? 'chooser_elementary' : 'chooser_nonfiction'}_$tag',
        );
        await tester.tap(find.byKey(const ValueKey('door-chooser-close')));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    }, skip: _outDir == null);
  }
}
