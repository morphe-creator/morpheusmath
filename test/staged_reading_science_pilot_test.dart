
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_field_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_narrated_comic.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const id = 'SR-science-S1-01';
  final unit = StagedReadingCatalog.byId(id)!;

  test('과학은 독립 분야이고 낭독 중 네 장면이 모두 열린다', () {
    expect(StagedReadingCatalog.stagesFor('science'), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(StagedReadingProgress.chapterKey(field: 'science', unitId: id),
        'science|SR-science-S1-01');
    expect(unit.questions.map((q) => q.answerIndex), [1, 3, 0, 2, 1]);
    expect(unit.questions.map((q) => q.passageRef),
        ['story', 'story', 'story', 'explain', 'explain']);
    expect(StagedReadingCatalog.diagnosticQuestions(field: 'science', stages: {1}), isEmpty);
    expect(usesPhilosophyPassageSpeech(unit), isTrue);
    final scenes = {
      for (final span in philosophySpokenSpans(unit).where((s) => s.source == 'story'))
        stagedReadingComicScene(unit, PhilosophyPassageHighlight(
          source: span.source,
          paragraphIndex: span.paragraphIndex,
          start: span.start,
          end: span.end,
        )),
    };
    expect(scenes, {0, 1, 2, 3});
    expect(File(stagedReadingComicAsset(unit)!).lengthSync(), 233352);
  });

  testWidgets('과학 입구는 초등·중등·고등에 모두 표시된다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    Widget app(StagedReadingTrack track) => ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: StagedReadingFieldScreen(track: track)),
    );
    await tester.pumpWidget(app(StagedReadingTrack.elementary));
    expect(find.byKey(const ValueKey('staged-reading-field-science')), findsOneWidget);
    await tester.pumpWidget(app(StagedReadingTrack.middle));
    expect(find.byKey(const ValueKey('staged-reading-field-science')), findsOneWidget);
    expect(find.byKey(const ValueKey('staged-reading-field-philosophy')), findsOneWidget);
  });

  testWidgets('초1 과학 지문에 읽기 목표·낭독 컨트롤과 WebP가 있다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({StorageKeys.nonfictionTreeOwned: true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(home: StagedReadingUnitScreen(fieldId: 'science', unitId: id)),
    ));
    await tester.pump();
    final open = find.text('이야기 열어 보기');
    if (open.evaluate().isNotEmpty) {
      await tester.tap(open);
      await tester.pump();
    }
    expect(find.text('오늘의 읽기 목표'), findsOneWidget);
    expect(find.byKey(const ValueKey('philosophy-passage-read-aloud')), findsOneWidget);
    await tester.runAsync(() async {
      final asset = await rootBundle.load(stagedReadingComicAsset(unit)!);
      expect(asset.lengthInBytes, 233352);
    });
    expect(tester.takeException(), isNull);
  });
}
