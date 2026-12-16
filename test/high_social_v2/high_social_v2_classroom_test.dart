// 사회학습실 칠판: 기존 「고등 통합사회」(29단원)는 그대로 두고 「고등 사회학습소」(v2 49단원) 문이 더해진다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpRoom(WidgetTester tester, {Size size = const Size(1280, 720)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(home: ClassroomHubScreen.social())));
    await tester.pump();
  }

  for (final size in const [Size(1280, 720), Size(800, 480)]) {
    testWidgets('${size.width.toInt()}×${size.height.toInt()}: 사회 칠판 4칸(초등 · 중등 · 고등 통합사회 · 고등 사회학습소)이 화면 안에', (tester) async {
      SharedPreferences.setMockInitialValues({StorageKeys.learnerSchoolGrade: 'h1'});
      await pumpRoom(tester, size: size);
      for (final label in ['초등 사회학습소', '중등 사회학습소', '고등 통합사회', '고등 사회학습소']) {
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

  testWidgets('「고등 사회학습소」 문을 누르면 고등 사회 v2 홈이 열린다', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    SharedPreferences.setMockInitialValues({StorageKeys.learnerSchoolGrade: 'h1'});
    await pumpRoom(tester);
    await tester.tap(find.text('고등 사회학습소'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.byType(HighSocV2HomeScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('hsv2Subject_eastasia')), findsOneWidget);
    expect(find.byKey(const ValueKey('hsv2Unit_통사1-01')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
