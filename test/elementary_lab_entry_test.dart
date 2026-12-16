import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';

/// 2400×1080 가로 폰(밀도 약 2.6)의 논리 크기.
const _landscape = Size(920, 414);

/// 시안 목업과 같은 비율의 캡처 크기.
const _capture = Size(1280, 600);

const _captureDir = r'C:\Users\janghwi\m3tmp\grade_select_captures';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> setSize(WidgetTester tester, [Size size = _landscape]) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ElemProgressStore> storeWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return ElemProgressStore(await SharedPreferences.getInstance());
  }

  Widget app(Widget home) => ProviderScope(
        child: MaterialApp(home: RepaintBoundary(child: home)),
      );

  testWidgets('초등 학습소에서 학년을 고르면 그 학년 개념정리·연산 과정이 열린다', (tester) async {
    await setSize(tester);
    final store = await storeWith({});
    await tester.pumpWidget(app(ElemLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    expect(find.text('초등 학습소'), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-lab-welcome')), findsOneWidget);
    expect(find.textContaining('오른쪽 카드를 눌러 시작해 보세요.'), findsWidgets);
    expect(find.byKey(const ValueKey('elem-lab-continue')), findsNothing);
    expect(find.byKey(const ValueKey('elem-scale-left-down')), findsNothing);
    expect(find.byKey(const ValueKey('elem-scale-right-up')), findsNothing);
    for (var g = 1; g <= 6; g++) {
      expect(find.byKey(ValueKey('elem-lab-grade-$g')), findsOneWidget);
      expect(find.text('초$g'), findsOneWidget);
    }
    // 시안 C: 초등 학년 카드는 2×3.
    final g1 = tester.getCenter(find.byKey(const ValueKey('elem-lab-grade-1')));
    final g2 = tester.getCenter(find.byKey(const ValueKey('elem-lab-grade-2')));
    final g3 = tester.getCenter(find.byKey(const ValueKey('elem-lab-grade-3')));
    final g4 = tester.getCenter(find.byKey(const ValueKey('elem-lab-grade-4')));
    expect(g1.dy, closeTo(g2.dy, 8));
    expect(g2.dy, closeTo(g3.dy, 8));
    expect(g1.dx, lessThan(g2.dx));
    expect(g2.dx, lessThan(g3.dx));
    expect(g1.dx, closeTo(g4.dx, 8));
    expect(g1.dy, lessThan(g4.dy));

    await tester.tap(find.byKey(const ValueKey('elem-lab-grade-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCourseScreen), findsOneWidget);
    expect(find.text('9까지의 수'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('최근 학습이 있으면 이어서 하기로 그 학년 과정이 열린다', (tester) async {
    await setSize(tester);
    final store = await storeWith({
      ElemLabRecent.keyFor(middle: false): '2|g2-gugu|초2-구구-01|유형 연습',
    });
    await tester.pumpWidget(app(ElemLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-lab-welcome')), findsNothing);
    expect(find.byKey(const ValueKey('elem-lab-continue')), findsOneWidget);
    expect(find.text('이어서 하기'), findsOneWidget);
    expect(find.textContaining('곱셈구구'), findsWidgets);
    final card = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('elem-lab-grade-2')));
    expect(card.recent, isTrue);
    expect(card.onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('elem-lab-continue')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCourseScreen), findsOneWidget);
    expect(find.textContaining('초등 2학년 수학'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('중고등 학습소 학년 카드는 위 줄 중1~중3, 아래 줄 고1~고3의 2×3이다', (tester) async {
    await setSize(tester);
    final store = await storeWith({});
    await tester.pumpWidget(app(MidLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    expect(find.text('중고등 학습소'), findsOneWidget);
    expect(find.byKey(const ValueKey('mid-lab-welcome')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-scale-left-down')), findsNothing);
    final m1 = tester.getCenter(find.byKey(const ValueKey('mid-lab-grade-1')));
    final m2 = tester.getCenter(find.byKey(const ValueKey('mid-lab-grade-2')));
    final m3 = tester.getCenter(find.byKey(const ValueKey('mid-lab-grade-3')));
    final h1 = tester.getCenter(find.byKey(const ValueKey('high-lab-grade-1')));
    final h2 = tester.getCenter(find.byKey(const ValueKey('high-lab-grade-2')));
    final h3 = tester.getCenter(find.byKey(const ValueKey('high-lab-grade-3')));
    expect(m1.dy, closeTo(m2.dy, 8));
    expect(m2.dy, closeTo(m3.dy, 8));
    expect(h1.dy, closeTo(h2.dy, 8));
    expect(h2.dy, closeTo(h3.dy, 8));
    expect(m1.dy, lessThan(h1.dy));
    expect(m1.dx, lessThan(m2.dx));
    expect(m2.dx, lessThan(m3.dx));
    expect(m1.dx, closeTo(h1.dx, 8));
    expect(m3.dx, closeTo(h3.dx, 8));
    final card = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('mid-lab-grade-3')));
    expect(card.onPressed, isNotNull);
    expect(find.text('중3 · 준비 중'), findsNothing);
    for (final label in ['중1', '중2', '중3', '고1', '고2', '고3']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('중고등 학습소 고3은 준비중이고 누르면 안내만 나온다', (tester) async {
    await setSize(tester);
    final store = await storeWith({});
    await tester.pumpWidget(app(MidLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    final h1 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-1')));
    expect(h1.ready, isTrue);
    expect(h1.onPressed, isNotNull);
    expect(h1.badge, isNull);
    expect(find.text('개발자 오픈'), findsNothing);
    // 고2는 「함수의 극한과 연속」부터 열려 있다.
    final h2 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-2')));
    expect(h2.ready, isTrue);
    expect(h2.onPressed, isNotNull);
    expect(h2.badge, isNull);
    final h3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-3')));
    expect(h3.ready, isFalse);
    expect(h3.onPressed, isNull);
    expect(h3.badge, '준비중');
    expect(find.text('준비중'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('high-lab-grade-3')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('고3은 준비중이에요'), findsOneWidget);
    expect(find.byType(ElemCourseScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('중고등 학습소 고1은 관리자와 상관없이 모든 계정에서 열린다', (tester) async {
    await setSize(tester);
    final store = await storeWith({});
    await tester.pumpWidget(app(MidLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    final h1 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-1')));
    final h2 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-2')));
    final h3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('high-lab-grade-3')));
    expect(h1.ready, isTrue);
    expect(h1.onPressed, isNotNull);
    expect(h1.badge, isNull);
    expect(h2.ready, isTrue);
    expect(h2.onPressed, isNotNull);
    expect(h3.ready, isFalse);
    expect(h3.onPressed, isNull);
    expect(find.text('개발자 오픈'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('high-lab-grade-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCourseScreen), findsOneWidget);
    expect(find.textContaining('고1 수학'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('중고등 학습소는 폰 가로와 태블릿 크기에서 넘치지 않는다', (tester) async {
    for (final size in const [Size(800, 360), Size(920, 414), Size(1280, 800), Size(1024, 768)]) {
      await setSize(tester, size);
      final store = await storeWith({});
      await tester.pumpWidget(const ProviderScope(child: SizedBox()));
      await tester.pumpWidget(app(MidLabEntryScreen(enableSound: false, store: store)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      for (final key in ['mid-lab-grade-1', 'mid-lab-grade-3', 'high-lab-grade-1', 'high-lab-grade-3']) {
        final r = tester.getRect(find.byKey(ValueKey(key)));
        expect(r.left, greaterThanOrEqualTo(0), reason: '$key $size');
        expect(r.right, lessThanOrEqualTo(size.width), reason: '$key $size');
        expect(r.bottom, lessThanOrEqualTo(size.height), reason: '$key $size');
      }
    }
  });

  testWidgets('학년 선택 화면이 가로 화면에서 넘치지 않는다', (tester) async {
    await setSize(tester);
    final store = await storeWith({});
    await tester.pumpWidget(app(ElemLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(app(MidLabEntryScreen(enableSound: false, store: store)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('시안 C 화면을 파일로 남긴다', (tester) async {
    await setSize(tester, _capture);

    Future<void> pumpFresh(Widget home) async {
      await tester.pumpWidget(const ProviderScope(child: SizedBox()));
      await tester.pump();
      await tester.pumpWidget(app(home));
      await tester.pumpAndSettle();
      await tester.pump();
    }

    final empty = await storeWith({});
    await pumpFresh(ElemLabEntryScreen(enableSound: false, store: empty));
    await _saveShot(tester, 'impl_elem_first');

    final recent = await storeWith({
      ElemLabRecent.keyFor(middle: false): '2|g2-gugu|초2-구구-01|유형 연습',
    });
    await pumpFresh(ElemLabEntryScreen(enableSound: false, store: recent));
    await _saveShot(tester, 'impl_elem_resume');

    final midEmpty = await storeWith({});
    await pumpFresh(MidLabEntryScreen(enableSound: false, store: midEmpty));
    await _saveShot(tester, 'impl_mid_first');

    final midRecent = await storeWith({
      ElemLabRecent.keyFor(middle: true): '7||중1-좌표-01|개념정리',
    });
    await pumpFresh(MidLabEntryScreen(enableSound: false, store: midRecent));
    await _saveShot(tester, 'impl_mid_resume');
    expect(tester.takeException(), isNull);
  });
}

Future<void> _saveShot(WidgetTester tester, String name) async {
  final dir = Directory(_captureDir);
  dir.createSync(recursive: true);
  final file = File('${dir.path}\\$name.png');
  await tester.runAsync(() async {
    final boundary =
        tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
  expect(file.existsSync() && file.lengthSync() > 0, isTrue, reason: '캡처 파일 $name');
}
