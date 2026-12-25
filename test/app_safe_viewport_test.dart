
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';

Future<Color Function(int, int)> _sampler(WidgetTester tester, GlobalKey frame) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(frame));
  final image = await boundary.toImage(pixelRatio: 1);
  final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final w = image.width;
  return (int x, int y) {
    final i = (y * w + x) * 4;
    return Color.fromARGB(bytes.getUint8(i + 3), bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
  };
}

Widget _stripes() => SizedBox.expand(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: const [
      Expanded(child: ColoredBox(color: Color(0xFFFF0000))),
      Expanded(child: ColoredBox(color: Color(0xFF00FF00))),
      Expanded(child: ColoredBox(color: Color(0xFF0000FF))),
    ],
  ),
);

void main() {
  testWidgets('landscape left camera padding: RepaintBoundary page fills the whole screen', (tester) async {
    tester.view.physicalSize = const Size(2316, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final frame = GlobalKey();
    const key = ValueKey('page');
    const cutout = EdgeInsets.only(left: 94);
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: Size(2316, 1080), padding: cutout, viewPadding: cutout),
        child: RepaintBoundary(
          key: frame,
          child: AppSafeViewport(
            child: RepaintBoundary(child: SizedBox.expand(key: key, child: _stripes())),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(key)), const Rect.fromLTWH(0, 0, 2316, 1080));
    final px = (await tester.runAsync(() => _sampler(tester, frame)))!;
    // 카메라 자리(왼쪽 띠)도 화면 자신의 내용으로 채워진다.
    expect(px(0, 540), const Color(0xFFFF0000));
    expect(px(40, 540), const Color(0xFFFF0000));
    expect(px(94, 540), const Color(0xFFFF0000));
    // 나머지 화면이 남색(0xFF0F1A33)으로 덮이지 않는다.
    expect(px(600, 540), const Color(0xFFFF0000));
    expect(px(1158, 540), const Color(0xFF00FF00));
    expect(px(1800, 540), const Color(0xFF0000FF));
    expect(px(2315, 540), const Color(0xFF0000FF));
    expect(px(1158, 540), isNot(const Color(0xFF0F1A33)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('nested SafeArea does not leave camera or navigation margins', (tester) async {
    tester.view.physicalSize = const Size(900, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    MediaQueryData? actual;
    const insets = EdgeInsets.fromLTRB(34, 28, 12, 24);
    const key = ValueKey('controls');
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(900, 420), padding: insets, viewPadding: insets),
        child: AppSafeViewport(
          child: Builder(builder: (context) {
            actual = MediaQuery.of(context);
            return const SafeArea(child: SizedBox.expand(key: key));
          }),
        ),
      ),
    ));
    expect(tester.getRect(find.byKey(key)), const Rect.fromLTWH(0, 0, 900, 420));
    expect(actual!.size, const Size(900, 420));
    expect(actual!.padding, EdgeInsets.zero);
    expect(actual!.viewPadding, EdgeInsets.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard inset is preserved for Scaffold', (tester) async {
    tester.view.physicalSize = const Size(900, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    MediaQueryData? actual;
    const key = ValueKey('content');
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(
          size: Size(900, 420),
          padding: EdgeInsets.only(left: 34),
          viewPadding: EdgeInsets.only(left: 34, bottom: 20),
          viewInsets: EdgeInsets.only(bottom: 180),
        ),
        child: AppSafeViewport(
          child: Builder(builder: (context) {
            actual = MediaQuery.of(context);
            return const SizedBox.expand(key: key);
          }),
        ),
      ),
    ));
    expect(tester.getRect(find.byKey(key)), const Rect.fromLTWH(0, 0, 900, 420));
    expect(actual!.viewInsets.bottom, 180);
    expect(actual!.padding, EdgeInsets.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pushed RepaintBoundary route stays visible and edge is filled', (tester) async {
    tester.view.physicalSize = const Size(900, 420);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(left: 34);
    tester.view.viewPadding = const FakeViewPadding(left: 34);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    final observer = ViewportNavigationObserver();
    final navKey = GlobalKey<NavigatorState>();
    final frame = GlobalKey();
    await tester.pumpWidget(MaterialApp(
      home: Navigator(
        key: navKey,
        observers: [observer],
        pages: const [MaterialPage<void>(child: ColoredBox(color: Color(0xFFCA9D44)))],
        onDidRemovePage: (_) {},
      ),
      builder: (context, child) => RepaintBoundary(
        key: frame,
        child: AppSafeViewport(child: child!),
      ),
    ));
    await tester.pumpAndSettle();
    navKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => RepaintBoundary(child: _stripes()),
    ));
    await tester.pumpAndSettle();
    final px = (await tester.runAsync(() => _sampler(tester, frame)))!;
    expect(px(0, 210), const Color(0xFFFF0000));
    expect(px(34, 210), const Color(0xFFFF0000));
    expect(px(450, 210), const Color(0xFF00FF00));
    expect(px(899, 210), const Color(0xFF0000FF));
    navKey.currentState!.pop();
    await tester.pumpAndSettle();
    final px2 = (await tester.runAsync(() => _sampler(tester, frame)))!;
    expect(px2(0, 210), const Color(0xFFCA9D44));
    expect(px2(450, 210), const Color(0xFFCA9D44));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    observer.dispose();
  });

  testWidgets('tablet without intrusions retains full viewport', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const key = ValueKey('tablet');
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: Size(1280, 800)),
        child: AppSafeViewport(child: SizedBox.expand(key: key)),
      ),
    ));
    expect(tester.getRect(find.byKey(key)), const Rect.fromLTWH(0, 0, 1280, 800));
    expect(tester.takeException(), isNull);
  });
}
