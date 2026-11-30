import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_entry_screen.dart';

/// 2400×1080 가로 폰(밀도 약 2.6)의 논리 크기.
const _landscape = Size(920, 414);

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

  testWidgets('초등 학습소에서 학년을 고르면 그 학년 개념정리·연산 과정이 열린다', (tester) async {
    await setSize(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ElemLabEntryScreen(enableSound: false))),
    );
    await tester.pump();
    expect(find.text('초등 학습소'), findsOneWidget);
    expect(find.text('학년을 고르면 그 학년 개념정리·연산으로 바로 가요.'), findsOneWidget);
    for (var g = 1; g <= 6; g++) {
      expect(find.byKey(ValueKey('elem-lab-grade-$g')), findsOneWidget);
      expect(find.text('초$g'), findsOneWidget);
    }
    // 학년 버튼은 한 줄.
    final first = tester.getCenter(find.byKey(const ValueKey('elem-lab-grade-1')));
    final last = tester.getCenter(find.byKey(const ValueKey('elem-lab-grade-6')));
    expect(first.dy, closeTo(last.dy, 4));
    expect(first.dx, lessThan(last.dx));

    await tester.tap(find.byKey(const ValueKey('elem-lab-grade-1')));
    await tester.pumpAndSettle();
    expect(find.byType(ElemCourseScreen), findsOneWidget);
    expect(find.text('9까지의 수'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('학년 선택 화면이 가로 화면에서 넘치지 않는다', (tester) async {
    await setSize(tester);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ElemLabEntryScreen(enableSound: false))),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
