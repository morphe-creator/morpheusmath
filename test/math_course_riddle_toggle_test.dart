import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';

void main() {
  for (final size in [const Size(920, 540), const Size(390, 780)]) {
    testWidgets('수수께끼 접기·펼치기와 설정 유지 ($size)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      const screen = ProviderScope(
        child: MaterialApp(home: ElemCourseScreen(grade: 5, enableSound: false)),
      );
      const toggleKey = ValueKey('elem-riddle-toggle');
      const mapKey = ValueKey('elem-unit-list');
      final riddle = find.byType(ElemRiddleBanner);
      final button = find.byKey(toggleKey);
      final map = find.byKey(mapKey);
      await tester.pumpWidget(screen);
      await tester.pumpAndSettle();
      expect(riddle, findsOneWidget);
      final originalHeight = tester.getSize(map).height;
      if (size.width > 900) {
        expect(tester.getCenter(button).dy,
            closeTo(tester.getCenter(find.byKey(const ValueKey('elem-count-30'))).dy, 1));
      }
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(riddle, findsNothing);
      expect(tester.getSize(map).height, greaterThan(originalHeight));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(screen);
      await tester.pumpAndSettle();
      expect(riddle, findsNothing);
      expect(find.text('수수께끼 보이기'), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(riddle, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
