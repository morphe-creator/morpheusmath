import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/presentation/english_horongi_find.dart';

Finder k(String id) => find.byKey(ValueKey(id));
void main() {
  test('normalized target rejects empty, out of range and nonfinite', () {
    expect(validHorongiTarget(Rect.zero), isFalse);
    expect(validHorongiTarget(const Rect.fromLTWH(.9, .8, .2, .1)), isFalse);
    expect(validHorongiTarget(const Rect.fromLTWH(.9, .8, .1, .1)), isTrue);
    expect(
      validHorongiTarget(const Rect.fromLTWH(double.nan, .3, .1, .1)),
      isFalse,
    );
  });
  for (final size in [const Size(800, 250), const Size(320, 640)]) {
    testWidgets('square art correct target with letterboxing $size', (t) async {
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      int successes = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HorongiFindPanel(
              asset: 'fixture',
              target: const Rect.fromLTWH(.93, .74, .07, .07),
              sceneLabel: 'hidden owl',
              sceneImage: const ColoredBox(color: Colors.lightBlue),
              sceneAspectRatio: 1,
              correctSound: () async {
                successes++;
              },
            ),
          ),
        ),
      );
      Rect frame() {
        final r = t.getRect(k('english-reading-scene'));
        return Alignment.center.inscribe(
          applyBoxFit(BoxFit.contain, const Size(1, 1), r.size).destination,
          r,
        );
      }

      final start = frame();
      await t.tapAt(start.center);
      await t.pumpAndSettle();
      expect(successes, 0);
      expect(k('english-reading-horongi-correct'), findsNothing);
      await t.tap(k('english-reading-horongi-hint'));
      await t.pumpAndSettle();
      expect(successes, 0);
      expect(k('english-reading-horongi-correct'), findsNothing);
      final hinted = frame();
      await t.tapAt(
        hinted.topLeft + Offset(hinted.width * .965, hinted.height * .775),
      );
      await t.pumpAndSettle();
      expect(k('english-reading-horongi-correct'), findsOneWidget);
      expect(successes, 1);
      final finalFrame = frame();
      await t.tapAt(
        finalFrame.topLeft +
            Offset(finalFrame.width * .965, finalFrame.height * .775),
      );
      await t.pumpAndSettle();
      expect(successes, 1);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('invalid asset cannot count as correct', (t) async {
    var correct = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HorongiFindPanel(
            asset: 'assets/english_reading/does_not_exist.webp',
            target: const Rect.fromLTWH(.4, .4, .2, .2),
            sceneLabel: 'none',
            correctSound: () async {
              correct++;
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tapAt(t.getCenter(k('english-reading-scene')));
    await t.pumpAndSettle();
    expect(correct, 0);
    expect(k('english-reading-horongi-correct'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
