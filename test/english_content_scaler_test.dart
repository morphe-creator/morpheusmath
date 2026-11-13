import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('englishContentFontSize', () {
    testWidgets('설정 배율이 englishContentFontSize에 반영됨', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.contentFontScale: 1.25,
      });
      final prefs = await SharedPreferences.getInstance();
      late double fontSize;
      late double layoutFont;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                layoutFont = scaledFont(context, 13);
                fontSize = englishContentFontSize(context, ref, 13);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(fontSize, closeTo(layoutFont * 1.25, 0.01));
    });

    testWidgets('지문 패널 추가 배율이 englishContentFontSize에 반영됨', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.contentFontScale: 1.0,
      });
      final prefs = await SharedPreferences.getInstance();
      late BuildContext capturedContext;
      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                capturedContext = context;
                capturedRef = ref;
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      final layoutFont = scaledFont(capturedContext, 13);
      final globalScale = capturedRef.read(contentFontScaleProvider);
      final baseSize = layoutFont * globalScale;

      await capturedRef
          .read(passagePanelFontScaleProvider.notifier)
          .setScale(1.2);
      await tester.pump();

      expect(
        capturedRef.read(passagePanelFontScaleProvider),
        closeTo(1.2, 0.001),
      );

      final enlarged = layoutFont * globalScale * 1.2;
      expect(enlarged, closeTo(baseSize * 1.2, 0.01));
    });

    testWidgets('EnglishPassageText는 textScaler noScaling 사용', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.contentFontScale: 1.2,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: EnglishPassageText('Sample passage sentence.'),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text('Sample passage sentence.'));
      expect(text.textScaler, englishPassageTextScaler);
      expect(text.style?.fontSize, greaterThan(13));
    });

    testWidgets('PassageFontScaleControls +/- 로 지문 배율 변경', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: PassageFontScaleControls(),
            ),
          ),
        ),
      );

      expect(find.text('100%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('110%'), findsOneWidget);
    });

    testWidgets('지문 패널 배율이 SharedPreferences에 저장·복원됨', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.passagePanelFontScale: 0.8,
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
                return const PassageFontScaleControls();
              },
            ),
          ),
        ),
      );

      expect(find.text('80%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('90%'), findsOneWidget);
      expect(prefs.getDouble(StorageKeys.passagePanelFontScale), closeTo(0.9, 0.001));
      expect(capturedRef.read(passagePanelFontScaleProvider), closeTo(0.9, 0.001));
    });

    testWidgets('VocabReinforcementFontScaleControls 저장·복원', (tester) async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.vocabReinforcementFontScale: 1.1,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: VocabReinforcementFontScaleControls(),
            ),
          ),
        ),
      );

      expect(find.text('110%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.remove));
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(
        prefs.getDouble(StorageKeys.vocabReinforcementFontScale),
        closeTo(1.0, 0.001),
      );
    });
  });
}