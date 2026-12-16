import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(820, 390)]) {
    testWidgets('본문 목표 접기 및 저장: ${size.width}', (t) async {
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({
        StorageKeys.nonfictionTreeOwned: true,
      });
      final prefs = await SharedPreferences.getInstance();
      Future<void> open() async {
        await t.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: const MaterialApp(
              home: StagedReadingUnitScreen(
                fieldId: 'science',
                unitId: 'SR-science-S1-01',
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final start = find.text('이야기 열어 보기');
        if (start.evaluate().isNotEmpty) {
          await t.tap(start);
          await t.pumpAndSettle();
        }
      }

      final goal = find.byKey(const ValueKey('staged-reading-reading-goal'));
      final toggle = find.byKey(const ValueKey('staged-reading-goal-toggle'));
      final sound = find.text('사운드 설정');
      await open();
      expect(sound, findsOneWidget);
      expect(goal, findsOneWidget);
      expect(find.text('목표 숨기기'), findsOneWidget);
      final story = find.text('본문');
      final before = t.getTopLeft(story).dy;
      await t.tap(toggle);
      await t.pumpAndSettle();
      expect(goal, findsNothing);
      expect(find.text('목표 보이기'), findsOneWidget);
      expect(t.getTopLeft(story).dy, lessThan(before));
      expect(sound, findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await open();
      expect(goal, findsNothing);
      await t.tap(toggle);
      await t.pumpAndSettle();
      expect(goal, findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
