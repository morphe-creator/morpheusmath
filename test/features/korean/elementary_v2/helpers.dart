import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _font(String family, List<String> assets) async {
  final l = FontLoader(family);
  for (final p in assets) {
    l.addFont(rootBundle.load(p));
  }
  await l.load();
}

/// 한글 폰트(ElemKoK = Gothic A1, pubspec 등록)를 테스트 엔진에 올린다. 머티리얼 아이콘은 flutter test가 자동으로 올린다.
Future<void> loadFonts() async {
  await _font('ElemKoK', [
    'assets/fonts/worksheet/GothicA1-Regular.ttf',
    'assets/fonts/elem_ko/GothicA1-Medium.ttf',
    'assets/fonts/worksheet/GothicA1-Bold.ttf',
    'assets/fonts/elem_ko/GothicA1-ExtraBold.ttf',
  ]);
}

/// 폰 가로·세로와 태블릿 대표 해상도. 오버플로 검증에 사용.
const phoneSizes = [Size(844, 390), Size(800, 480), Size(960, 540), Size(390, 844)];
const tabletSizes = [Size(1280, 800), Size(1024, 768), Size(1194, 834), Size(1280, 720)];
const sizes = [...phoneSizes, ...tabletSizes];
const previewPhone = Size(844, 390);
const previewTablet = Size(1280, 800);
const scales = [1.0, 1.3];

final GlobalKey shotKey = GlobalKey();

Widget host(Widget child, {double scale = 1.0}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'ElemKoK', useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFFFF8E7)),
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      // RepaintBoundary는 body만 찍으므로, ChapterFlow가 아닌 단계 위젯도 크림색 배경이 나오게 감싼다.
      home: Scaffold(
        backgroundColor: const Color(0xFFFFF8E7),
        body: RepaintBoundary(key: shotKey, child: ColoredBox(color: const Color(0xFFFFF8E7), child: child)),
      ),
    );

Future<void> pumpAt(WidgetTester tester, Widget child, Size size, {double scale = 1.0}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(host(child, scale: scale));
  await tester.runAsync(() async {
    await precacheImage(const AssetImage('assets/images/elem_social/common/horong_avatar.webp'), tester.element(find.byType(Scaffold)));
  });
  await settle(tester);
}

/// 반복 애니메이션이 없으므로 충분히 흘려보낸다.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

Future<void> savePng(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final b = shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 1);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    final f = File(path)..createSync(recursive: true);
    f.writeAsBytesSync(d!.buffer.asUint8List());
  });
}

/// 테스트용 낭독기 — [finish] 를 부르기 전까지 읽는 중이다.
class FakeSpeaker implements ElemKoSpeaker {
  final List<String> spoken = [];
  int stops = 0;
  Completer<void>? _c;

  @override
  Future<void> speak(String text) {
    spoken.add(text);
    _c = Completer<void>();
    return _c!.future;
  }

  void finish() {
    if (_c != null && !_c!.isCompleted) _c!.complete();
  }

  @override
  Future<void> stop() async {
    stops++;
    finish();
  }
}


/// 그림책·탐정 등에서 「다음」으로 대화 단계를 한 칸 진행한다.
Future<void> tapAdvance(WidgetTester tester, String key, {int times = 1}) async {
  for (var i = 0; i < times; i++) {
    await tapKey(tester, key);
  }
}

/// 핵심 버튼·카드가 뷰포트 밖으로 밀려 잘리는지 검사한다.
void expectFullyVisible(WidgetTester tester, Finder finder, {String? reason, double min = 0.98}) {
  expect(finder, findsWidgets, reason: reason ?? '$finder');
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  final view = Offset.zero & size;
  for (final el in finder.evaluate()) {
    final box = el.renderObject;
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) continue;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final vis = rect.intersect(view);
    final area = rect.width * rect.height;
    if (area <= 0) continue;
    final frac = (vis.width.clamp(0, rect.width) * vis.height.clamp(0, rect.height)) / area;
    expect(
      frac,
      greaterThanOrEqualTo(min),
      reason: '${reason ?? finder} 뷰포트 밖: widget=$rect view=$view 보이는 ${(frac * 100).toStringAsFixed(1)}%',
    );
  }
}

void expectKeyVisible(WidgetTester tester, String key, {String? where, double min = 0.98}) {
  expectFullyVisible(tester, find.byKey(ValueKey(key)), reason: '${where ?? ''} $key', min: min);
}
