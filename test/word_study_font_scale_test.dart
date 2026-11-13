import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_study_font_scale.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('WordStudyFontScale', () {
    testWidgets('WordStudyFontScaleControls 저장·복원', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.wordStudyFontScale: 1.1,
      });
      final prefs = await SharedPreferences.getInstance();
      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return const Scaffold(
                  body: WordStudyFontScaleControls(),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('110%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.remove));
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(
        prefs.getDouble(StorageKeys.wordStudyFontScale),
        closeTo(1.0, 0.001),
      );
      expect(capturedRef.read(wordStudyFontScaleProvider), closeTo(1.0, 0.001));
    });
  });
}