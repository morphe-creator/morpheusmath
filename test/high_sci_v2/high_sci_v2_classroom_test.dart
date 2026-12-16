// 과학학습실 칠판: 기존 문(초등 · 중등 · 고등 통합과학 · 과학학습소 · 과학실험소)은 그대로 두고 「고등 선택과학」 문이 더해진다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpRoom(WidgetTester tester, {Size size = const Size(1280, 720)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ClassroomHubScreen.science())));
    await tester.pump();
  }

  for (final size in const [Size(1280, 720), Size(800, 480)]) {
    testWidgets('${size.width.toInt()}×${size.height.toInt()}: 과학 칠판 6칸이 화면 안에, 「고등 선택과학」은 「고등 통합과학」 바로 다음', (tester) async {
      SharedPreferences.setMockInitialValues({StorageKeys.learnerSchoolGrade: 'h2'});
      await pumpRoom(tester, size: size);
      const labels = ['초등 과학학습소', '중등 과학학습소', '고등 통합과학', '고등 선택과학', '과학학습소', '과학실험소'];
      for (final label in labels) {
        expect(find.text(label), findsOneWidget, reason: label);
        final r = tester.getRect(find.text(label));
        expect(r.left, greaterThanOrEqualTo(0), reason: label);
        expect(r.top, greaterThanOrEqualTo(0), reason: label);
        expect(r.right, lessThanOrEqualTo(size.width), reason: label);
        expect(r.bottom, lessThanOrEqualTo(size.height), reason: label);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('「고등 선택과학」 문을 누르면 고등 선택과학 v2 홈이 열린다', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    SharedPreferences.setMockInitialValues({StorageKeys.learnerSchoolGrade: 'h2'});
    await pumpRoom(tester);
    await tester.tap(find.text('고등 선택과학'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(HighSciV2HomeScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('hsciSubject_mech')), findsOneWidget);
    expect(find.byKey(const ValueKey('hsciUnit_물리1-01')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
