import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_hollong_blink.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wall_plaque_button.dart';

const aspectSizes = <String, Size>{
  '20:9': Size(800, 360),
  '16:9': Size(800, 450),
  '16:10': Size(800, 500),
  '4:3': Size(800, 600),
};

Future<void> pumpBlink(
  WidgetTester tester, {
  required Size size,
  bool disableAnimations = false,
  bool tickersEnabled = true,
  Duration? debugWait,
}) async {
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.binding.setSurfaceSize(size);
  final painted = coverDestinationRect(
    viewport: size,
    imageSize: MainHubScreen.imageSize,
  );
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: disableAnimations),
      child: TickerMode(
        enabled: tickersEnabled,
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: size.width,
              height: size.height,
              child: Stack(
                children: [
                  LobbyHollongBlinkLayer(
                    painted: painted,
                    debugWait: debugWait,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('깜박임 칸이 호롱 몸통 핫스팟 안에 들어간다', () {
    expect(
      LobbyFloor1WallHits.horong.contains(
        LobbyHollongBlinkLayer.overlayNorm.topLeft,
      ),
      isTrue,
    );
    expect(
      LobbyFloor1WallHits.horong.contains(
        LobbyHollongBlinkLayer.overlayNorm.bottomRight -
            const Offset(0.0001, 0.0001),
      ),
      isTrue,
    );
  });

  testWidgets('20:9·16:9·16:10·4:3에서 눈 자리가 반올림 없이 호롱 안에 있다', (tester) async {
    for (final entry in aspectSizes.entries) {
      await pumpBlink(tester, size: entry.value, disableAnimations: true);
      final painted = coverDestinationRect(
        viewport: entry.value,
        imageSize: MainHubScreen.imageSize,
      );
      final expected = LobbyHollongBlinkLayer.overlayOn(painted);
      final horong = mapLobbyCoverRect(painted, LobbyFloor1WallHits.horong);
      final actual = tester.getRect(
        find.byKey(const ValueKey('lobby-hollong-blink')),
      );
      expect(actual.left, closeTo(expected.left, 0.001), reason: entry.key);
      expect(actual.top, closeTo(expected.top, 0.001), reason: entry.key);
      expect(actual.right, closeTo(expected.right, 0.001), reason: entry.key);
      expect(actual.bottom, closeTo(expected.bottom, 0.001), reason: entry.key);
      expect(
        horong.inflate(0.01).contains(actual.topLeft),
        isTrue,
        reason: entry.key,
      );
      expect(
        horong.inflate(0.01).contains(actual.bottomRight),
        isTrue,
        reason: entry.key,
      );
    }
  });

  testWidgets('애니메이션 줄이기가 켜져 있으면 감은 눈이 안 보인다', (tester) async {
    await pumpBlink(
      tester,
      size: aspectSizes['16:9']!,
      disableAnimations: true,
      debugWait: const Duration(milliseconds: 20),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey('lobby-hollong-blink-open')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('lobby-hollong-blink-half')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('lobby-hollong-blink-closed')),
      findsNothing,
    );
  });

  testWidgets('화면이 꺼진 틱에서는 눈을 뜨고 타이머를 멈춘다', (tester) async {
    await pumpBlink(
      tester,
      size: aspectSizes['16:9']!,
      tickersEnabled: false,
      debugWait: const Duration(milliseconds: 20),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey('lobby-hollong-blink-half')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('lobby-hollong-blink-closed')),
      findsNothing,
    );
  });

  testWidgets('위젯을 버리면 깜박임 타이머가 멈춘다', (tester) async {
    await pumpBlink(
      tester,
      size: aspectSizes['16:9']!,
      debugWait: const Duration(milliseconds: 20),
    );
    expect(find.byKey(const ValueKey('lobby-hollong-blink')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
    expect(find.byKey(const ValueKey('lobby-hollong-blink')), findsNothing);
    expect(
      find.byKey(const ValueKey('lobby-hollong-blink-half')),
      findsNothing,
    );
  });
}
