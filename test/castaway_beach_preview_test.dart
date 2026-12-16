import 'dart:ui' as ui;
import 'package:morpheusmath/features/social/sim_room/castaway/elia_beach_sprite.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_beach_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_screen.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_script.dart';
import 'dart:io';

void main() {
  test(
    'Elia keeps a support pose briefly on release and then uses the idle frame',
    () {
      expect(EliaBeachSprite.frameAt(0, true), 0);
      expect(EliaBeachSprite.frameAt(.51, true), 2);
      expect(EliaBeachSprite.frameAt(.51, false, stopping: .045), 1);
      expect(EliaBeachSprite.frameAt(.51, false, stopping: .10), 8);
      expect(EliaBeachSprite.frameAt(1.30, false, stopping: .045), 4);
    },
  );
  testWidgets(
    'Elia profile assets load and run, turn and stop on the live map',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(720, 620));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(home: CastawayBeachPreview(script: {})),
      );
      final chip = find.byKey(const ValueKey('castaway-elia-sprite'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.runAsync(() async {
        for (
          var i = 0;
          i < 100 && !tester.widget<FilterChip>(chip).selected;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 15));
          await tester.pump();
        }
      });
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
      final terrain = find.byKey(const ValueKey('castaway-beach-art'));
      await tester.ensureVisible(terrain);
      await tester.tap(terrain);
      await tester.runAsync(() async {
        for (
          var i = 0;
          i < 100 && !tester.widget<FilterChip>(terrain).selected;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 15));
          await tester.pump();
        }
      });
      expect(tester.widget<FilterChip>(terrain).selected, isTrue);
      final scene = find.byKey(const ValueKey('castaway-beach-scene'));
      final folder = Platform.environment['ELIA_RUN_QA_DIR'];
      var frame = 0;
      Future<void> tick({bool sample = true}) async {
        await tester.pump(const Duration(milliseconds: 50));
        if (!sample || folder == null || folder.isEmpty) return;
        final boundary = tester.renderObject<RenderRepaintBoundary>(scene);
        final png = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          try {
            final bytes = (await image.toByteData(
              format: ui.ImageByteFormat.png,
            ))!;
            return bytes.buffer.asUint8List(
              bytes.offsetInBytes,
              bytes.lengthInBytes,
            );
          } finally {
            image.dispose();
          }
        });
        final index = (frame++).toString().padLeft(3, '0');
        File('$folder/frame_$index.png').writeAsBytesSync(png!);
      }

      Future<void> move(String direction, int frames) async {
        final button = find.byKey(ValueKey('castaway-beach-$direction'));
        await tester.ensureVisible(button);
        final finger = await tester.startGesture(tester.getCenter(button));
        for (var i = 0; i < frames; i++) {
          await tick(sample: folder != null || i < 3);
        }
        await finger.up();
      }

      for (var i = 0; i < 4; i++) {
        await tick();
      }
      await move('e', 19);
      await move('se', 8);
      for (var i = 0; i < 6; i++) {
        await tick();
      }
      await move('w', 22);
      for (var i = 0; i < 7; i++) {
        await tick();
      }
      await tester.tap(chip);
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.widget<FilterChip>(chip).selected, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'backgrounding cancels a held direction instead of replaying it',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(780, 650));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: const CastawayBeachPreview(script: {}),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      );
      final scene = find.byKey(const ValueKey('castaway-beach-scene'));
      Future<List<int>> capture() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(scene);
        final bytes = await tester.runAsync(() async {
          final img = await boundary.toImage(pixelRatio: 1);
          try {
            final data = (await img.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            return data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            );
          } finally {
            img.dispose();
          }
        });
        return bytes!;
      }

      final east = find.byKey(const ValueKey('castaway-beach-e'));
      await tester.ensureVisible(east);
      final finger = await tester.startGesture(
        tester.getCenter(east),
        pointer: 11,
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      final beforePause = await capture();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      final resumed = await capture();
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(await capture(), orderedEquals(resumed));
      await finger.up();
      final fresh = await tester.startGesture(
        tester.getCenter(east),
        pointer: 12,
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await fresh.cancel();
      await tester.pump();
      expect(await capture(), isNot(orderedEquals(beforePause)));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('실제 캔버스에서 파도와 이동한 인물이 프레임마다 달라진다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(820, 650));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: CastawayBeachPreview(script: {})),
    );
    final scene = find.byKey(const ValueKey('castaway-beach-scene'));
    Future<List<int>> capture() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(scene);
      final result = await tester.runAsync(() async {
        final img = await boundary.toImage(pixelRatio: 2);
        try {
          final data = (await img.toByteData(format: ui.ImageByteFormat.png))!;
          return data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } finally {
          img.dispose();
        }
      });
      return result!;
    }

    await tester.pump(const Duration(milliseconds: 20));
    final idle = await capture();
    for (var i = 0; i < 18; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(await capture(), isNot(orderedEquals(idle)));
    final arrow = find.byKey(const ValueKey('castaway-beach-e'));
    await tester.ensureVisible(arrow);
    final gesture = await tester.startGesture(tester.getCenter(arrow));
    for (var i = 0; i < 34; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final run = await capture();
    expect(run, isNot(orderedEquals(idle)));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 20));

    final path = Platform.environment['CASTAWAY_QA_PNG'];
    void savePose(String name, List<int> png) {
      if (path != null && path.isNotEmpty) {
        File(path.replaceFirst('.png', '_$name.png')).writeAsBytesSync(png);
      }
    }

    savePose('01_run', run);
    final diagonal = find.byKey(const ValueKey('castaway-beach-ne'));
    final turn = await tester.startGesture(tester.getCenter(diagonal));
    for (var i = 0; i < 11; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final turning = await capture();
    expect(turning, isNot(orderedEquals(run)));
    savePose('02_turn', turning);
    await turn.up();
    await tester.pump(const Duration(milliseconds: 20));
    final stopped = await capture();
    savePose('03_stop', stopped);
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final settled = await capture();
    expect(settled, isNot(orderedEquals(stopped)));
    savePose('04_settled', settled);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('해변 미리보기에서 이동, 거리 선택, 가방 열기와 복귀', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: const CastawayScreen(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    );
    await tester.runAsync(() async {
      for (
        var i = 0;
        i < 30 &&
            find
                .byKey(const ValueKey('castaway-beach-open'))
                .evaluate()
                .isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    final open = find.byKey(const ValueKey('castaway-beach-open'));
    await tester.tap(open);
    await tester.pumpAndSettle();
    final action = find.byKey(const ValueKey('castaway-beach-interact'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text('지금은 열 수 있는 물건이 없어요.'), findsOneWidget);

    final far = find.byKey(const ValueKey('castaway-zoom-0'));
    await tester.ensureVisible(far);
    await tester.tap(far);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(far).selected, isTrue);
    final east = find.byKey(const ValueKey('castaway-beach-e'));
    await tester.ensureVisible(east);
    final held = await tester.startGesture(tester.getCenter(east));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await held.up();
    await tester.pumpAndSettle();
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    final script = CastawayScript.parse(
      File(CastawayScreen.scriptAsset).readAsStringSync(),
    );
    final bag = script['bag']!;
    expect(find.text(bag.title), findsOneWidget);
    final next = find.byKey(const ValueKey('castaway-beach-dialogue-next'));
    for (final line in bag.lines) {
      expect(find.text('${line.speaker}\n${line.text}'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('가방 확인 완료'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(far).selected, isTrue);
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.text(bag.title), findsNothing);
    final toCreek = await tester.startGesture(tester.getCenter(east));
    for (var i = 0; i < 46; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await toCreek.up();
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
    final creek = script['creek']!;
    expect(find.text(creek.title), findsOneWidget);
    for (final line in creek.lines) {
      expect(find.text('${line.speaker}\n${line.text}'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('첫 쉼터를 정했어요'), findsOneWidget);
    expect(tester.widget<ChoiceChip>(far).selected, isTrue);
    expect(tester.takeException(), isNull);
  });
}
