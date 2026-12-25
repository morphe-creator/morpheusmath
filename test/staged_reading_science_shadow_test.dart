import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_narrated_comic.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const id = 'SR-science-S1-02';
  final unit = StagedReadingCatalog.byId(id)!;

  test(
    'registers only in the science reading ladder with distinct questions',
    () {
      expect(StagedReadingCatalog.regularUnits('science', 1).map((u) => u.id), [
        'SR-science-S1-01',
        id,
        'SR-science-S1-03',
        'SR-science-S1-04',
      ]);
      expect(StagedReadingCatalog.previousOf(unit)?.id, 'SR-science-S1-01');
      expect(unit.questions.map((q) => q.answerIndex), [1, 3, 0, 2, 0]);
      expect(unit.questions.map((q) => q.passageRef), [
        'story',
        'story',
        'story',
        'explain',
        'explain',
      ]);
      expect(unit.questions.every((q) => q.choices.length == 4), isTrue);
      expect(unit.questions.map((q) => q.id).toSet(), hasLength(5));
      expect(
        StagedReadingCatalog.diagnosticQuestions(field: 'science', stages: {1}),
        isEmpty,
      );
      expect(usesPhilosophyPassageSpeech(unit), isTrue);
      expect(
        philosophySpokenSpans(unit).where((s) => s.source == 'story'),
        isNotEmpty,
      );
    },
  );

  test(
    'comic is bundled and all four narration cues map to separate cuts',
    () async {
      final asset = stagedReadingComicAsset(unit);
      expect(asset, endsWith('science_s1_02_shadow.webp'));
      final bytes = await rootBundle.load(asset!);
      expect(bytes.lengthInBytes, 124734);
      final indexes = [1, 2, 4, 5];
      final scenes = [
        for (final i in indexes)
          stagedReadingComicScene(
            unit,
            PhilosophyPassageHighlight(
              source: 'story',
              paragraphIndex: i,
              start: 0,
              end: unit.storyParagraphs[i].length,
            ),
          ),
      ];
      expect(scenes, [0, 1, 2, 3]);
    },
  );

  testWidgets('chapter 2 opens in the existing reader with read-aloud', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: StagedReadingUnitScreen(fieldId: 'science', unitId: id),
        ),
      ),
    );
    await tester.pump();
    final open = find.text('이야기 열어 보기');
    if (open.evaluate().isNotEmpty) {
      await tester.tap(open);
      await tester.pump();
    }
    expect(find.textContaining('별 그림자가 사라진 까닭'), findsWidgets);
    expect(find.text('오늘의 읽기 목표'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('philosophy-passage-read-aloud')),
      findsOneWidget,
    );
    final narration = find.byKey(
      const ValueKey('philosophy-passage-read-aloud'),
    );
    await tester.ensureVisible(narration);
    await tester.tap(narration);
    await tester.pump();
    expect(find.byType(StagedReadingNarratedComic), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
