import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUnit(
    WidgetTester tester, {
    required String unitId,
    Size size = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: StagedReadingUnitScreen(fieldId: 'philosophy', unitId: unitId),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final openStory = find.text('이야기 열어 보기');
    if (openStory.evaluate().isNotEmpty) {
      await tester.tap(openStory);
      await tester.pump();
    }
  }

  testWidgets('철학 1단계 본문 상단에 읽어주기와 사운드 설정이 있다', (tester) async {
    await pumpUnit(tester, unitId: 'SR-philosophy-S1-01');

    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('philosophy-passage-read-aloud')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('philosophy-passage-stop')), findsNothing);
    expect(
      find.byKey(const ValueKey('philosophy-passage-replay')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('elem-sound-settings')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('staged-reading-story-SR-philosophy-S1-01')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<PhilosophyPassageSpeechHost>(
            find.byType(PhilosophyPassageSpeechHost),
          )
          .storyOnly,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('elem-sound-settings')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('elem-sound-settings-dialog')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('elem-sound-read-aloud')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('elem-sound-narrator-volume')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('elem-sound-bgm')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('읽어주기는 전체화면 만화로 열리고 닫으면 본문·해설로 돌아온다', (tester) async {
    await pumpUnit(tester, unitId: 'SR-philosophy-S1-01');
    expect(find.textContaining('지우는 색연필로'), findsOneWidget);
    expect(find.text('해설'), findsNWidgets(2));

    await tester.tap(
      find.byKey(const ValueKey('philosophy-passage-read-aloud')),
    );
    await tester.pump();

    expect(
      find.byKey(
        const ValueKey(
          'staged-reading-narration-fullscreen-SR-philosophy-S1-01',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('philosophy-narration-close')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('philosophy-narration-pause')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('philosophy-narration-replay')),
      findsOneWidget,
    );
    expect(find.text('해설'), findsNothing);
    final image = tester.getRect(
      find.byKey(const ValueKey('staged-reading-comic-SR-philosophy-S1-01-0')),
    );
    final caption = tester.getRect(
      find.byKey(const ValueKey('staged-reading-comic-caption-pane')),
    );
    final closeButton = tester.getRect(
      find.byKey(const ValueKey('philosophy-narration-close')),
    );
    final pauseButton = tester.getRect(
      find.byKey(const ValueKey('philosophy-narration-pause')),
    );
    expect(caption.top, greaterThanOrEqualTo(image.bottom));
    expect(closeButton.left, greaterThanOrEqualTo(image.right));
    expect(pauseButton.left, closeButton.left);
    expect(pauseButton.top, greaterThan(closeButton.bottom));

    await tester.tap(find.byKey(const ValueKey('philosophy-narration-close')));
    await tester.pump();

    expect(find.textContaining('지우는 색연필로'), findsOneWidget);
    expect(find.text('해설'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('철학 2단계 본문에도 읽어주기 단추가 있다', (tester) async {
    await pumpUnit(tester, unitId: 'SR-philosophy-S2-01');
    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('철학 3단계 본문에도 읽어주기 단추가 있다', (tester) async {
    await pumpUnit(tester, unitId: 'SR-philosophy-S3-01');
    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('철학 4단계와 6단계 본문에는 읽어주기 단추가 없다', (tester) async {
    await pumpUnit(tester, unitId: 'SR-philosophy-S4-01');
    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('philosophy-passage-read-aloud')),
      findsNothing,
    );

    await pumpUnit(tester, unitId: 'SR-philosophy-S6-01');
    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('philosophy-passage-read-aloud')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('휴대폰 너비에서도 철학 1단계 본문 상단 단추가 넘치지 않는다', (tester) async {
    await pumpUnit(
      tester,
      unitId: 'SR-philosophy-S1-01',
      size: const Size(390, 844),
    );
    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
