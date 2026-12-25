import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_narrated_comic.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const id = 'SR-science-S1-03';
  final unit = StagedReadingCatalog.byId(id)!;

  test('자석 편은 그림자 뒤이고 이야기 3개·설명 2개로 구성', () {
    expect(StagedReadingCatalog.previousOf(unit)?.id, 'SR-science-S1-02');
    expect(StagedReadingCatalog.stagesFor('science'), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(unit.questions.map((q) => q.answerIndex), [1, 2, 0, 3, 0]);
    expect(unit.questions.map((q) => q.passageRef), [
      'story',
      'story',
      'story',
      'explain',
      'explain',
    ]);
    expect(unit.questions.every((q) => q.choices.toSet().length == 4), isTrue);
    expect(usesPhilosophyPassageSpeech(unit), isTrue);
  });

  test('앱 번들의 자석 4컷과 읽기 장면이 일치한다', () async {
    final data = await rootBundle.load(stagedReadingComicAsset(unit)!);
    expect(data.lengthInBytes, 169300);
    const indices = [1, 2, 3, 5];
    expect(
      [
        for (final i in indices)
          stagedReadingComicScene(
            unit,
            PhilosophyPassageHighlight(
              source: 'story',
              paragraphIndex: i,
              start: 0,
              end: unit.storyParagraphs[i].length,
            ),
          ),
      ],
      [0, 1, 2, 3],
    );
  });

  testWidgets('자석 편은 공용 읽기 화면과 만화 낭독 화면을 연다', (tester) async {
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
    expect(find.text('오늘의 읽기 목표'), findsOneWidget);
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
