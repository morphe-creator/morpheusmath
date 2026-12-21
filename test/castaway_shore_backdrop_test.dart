import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/sim_room/castaway/castaway_shore_backdrop.dart';

void main() {
  for (final size in [const Size(320, 580), const Size(800, 340)]) {
    testWidgets(
      'shore base and motion follow viewport and reduced motion: $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final reduced = ValueNotifier(false);
        addTearDown(reduced.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: ValueListenableBuilder<bool>(
              valueListenable: reduced,
              builder: (_, value, __) => MediaQuery(
                data: MediaQueryData(size: size, disableAnimations: value),
                child: const Scaffold(body: CastawayShoreBackdrop()),
              ),
            ),
          ),
        );
        final foam = find.byKey(CastawayShoreBackdrop.foamKey);
        expect(foam, findsOneWidget);
        expect(tester.getSize(foam), size);
        expect(find.byType(Image), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 410));
        expect(tester.takeException(), isNull);
        reduced.value = true;
        await tester.pumpAndSettle();
        expect(foam, findsNothing);
        expect(find.byType(Image), findsOneWidget);
      },
    );
  }
}
