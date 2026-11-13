import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/layout/app_portrait_lock.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final requests = <List<dynamic>>[];
  const portrait = ['DeviceOrientation.portraitUp'];
  const landscape = [
    'DeviceOrientation.landscapeLeft',
    'DeviceOrientation.landscapeRight',
  ];

  setUp(() {
    requests.clear();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          requests.add(List<dynamic>.from(call.arguments as List));
        }
        return null;
      },
    );
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  Widget screen(String name) =>
      AppPortraitLock(key: ValueKey(name), child: const SizedBox.expand());

  testWidgets('portrait replacement never requests landscape', (tester) async {
    await tester.pumpWidget(screen('desk'));
    expect(requests, [portrait]);
    await tester.pumpWidget(screen('counselor'));
    await tester.pumpWidget(screen('desk'));
    expect(requests, [portrait]);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(requests, [portrait, landscape]);
  });

  testWidgets('overlapping routes restore only after the last owner exits', (
    tester,
  ) async {
    await tester.pumpWidget(
      Stack(alignment: Alignment.topLeft, children: [screen('desk')]),
    );
    await tester.pumpWidget(
      Stack(
        alignment: Alignment.topLeft,
        children: [screen('desk'), screen('room')],
      ),
    );
    await tester.pumpWidget(
      Stack(alignment: Alignment.topLeft, children: [screen('room')]),
    );
    expect(requests, [portrait]);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(requests, [portrait, landscape]);
    await tester.pumpWidget(screen('return'));
    expect(requests, [portrait, landscape, portrait]);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(requests, [portrait, landscape, portrait, landscape]);
  });

  testWidgets('landscape viewport and insets are not artificially rotated', (
    tester,
  ) async {
    const data = MediaQueryData(
      size: Size(800, 400),
      padding: EdgeInsets.only(left: 24),
      viewPadding: EdgeInsets.only(left: 24),
      viewInsets: EdgeInsets.only(bottom: 150),
    );
    MediaQueryData? actual;
    await tester.pumpWidget(
      MediaQuery(
        data: data,
        child: AppPortraitLock(
          child: Builder(
            builder: (context) {
              actual = MediaQuery.of(context);
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    expect(find.byType(RotatedBox), findsNothing);
    expect(actual!.size, data.size);
    expect(actual!.padding, data.padding);
    expect(actual!.viewPadding, data.viewPadding);
    expect(actual!.viewInsets, data.viewInsets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
