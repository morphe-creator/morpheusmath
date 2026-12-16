import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/floor5/presentation/floor5_hub_screen.dart';
import 'package:morpheusmath/features/tech_home/tech_home_classroom.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (enabled, size) in [
    (false, const Size(360, 800)),
    (true, const Size(360, 800)),
    (true, const Size(980, 550)),
  ]) {
    testWidgets('기술·가정 5층 gate=$enabled, 실제 선택 폭 ${size.width}', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await t.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(home: Floor5HubScreen(techHomeEnabled: enabled)),
        ),
      );
      await t.pump();
      final entry = find.byKey(const ValueKey('floor5-tech-home-open'));
      expect(entry, enabled ? findsOneWidget : findsNothing);
      if (enabled) {
        await t.tapAt(t.getCenter(entry));
        await t.pump();
        await t.pump(const Duration(milliseconds: 350));
        expect(find.byType(TechHomeClassroom), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    });
  }
}
