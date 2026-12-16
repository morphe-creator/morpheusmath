import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/domain/philosophy_passage_speakers.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_field_screen.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_narrated_comic.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_unit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const titles = {
    'people': '지우는 왜 두 번째 지도를 그렸을까?',
    'arts': '회색 거리에서 빨간 우산이 쏙!',
    'social_science': '같은 책을 빌리고 싶어요',
  };

  test('초등 3분야의 첫 단원과 15개 문항이 서로 섞이지 않는다', () {
    final all = <String>{};
    for (final entry in titles.entries) {
      final unit = StagedReadingCatalog.regularUnits(entry.key, 1).single;
      expect(unit.title, entry.value);
      expect(StagedReadingCatalog.previousOf(unit), isNull);
      expect(usesPhilosophyPassageSpeech(unit), isTrue);
      expect(philosophySpokenSpans(unit), isNotEmpty);
      expect(unit.questions, hasLength(5));
      for (final q in unit.questions) {
        expect(all.add(q.id), isTrue);
        expect(q.answerIndex, inInclusiveRange(0, 3));
        expect(q.choices.toSet(), hasLength(4));
        expect(unit.passageFor(q), isNotEmpty);
      }
    }
  });

  testWidgets('초등 분야 목록에 새 3개 분야가 별도 카드로 표시된다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: StagedReadingFieldScreen(track: StagedReadingTrack.elementary),
        ),
      ),
    );
    for (final field in titles.keys) {
      final tile = find.byKey(ValueKey('staged-reading-field-$field'));
      await t.scrollUntilVisible(tile, 180);
      expect(tile, findsOneWidget);
    }
    expect(t.takeException(), isNull);
  });

  test('세 분야 4컷의 앱 번들 디코딩과 대사 순서를 확인한다', () async {
    for (final field in titles.keys) {
      final unit = StagedReadingCatalog.regularUnits(field, 1).single;
      final bytes = await rootBundle.load(stagedReadingComicAsset(unit)!);
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect([frame.image.width, frame.image.height], [1536, 1024]);
      frame.image.dispose();
      codec.dispose();
      final cuts = <int>{};
      for (var k = 0; k < unit.storyParagraphs.length; k++) {
        final p = unit.storyParagraphs[k];
        for (var i = 0; i <= p.length; i++) {
          cuts.add(
            stagedReadingComicScene(
              unit,
              PhilosophyPassageHighlight(
                source: 'story',
                paragraphIndex: k,
                start: 0,
                end: i,
              ),
            ),
          );
        }
      }
      expect(cuts.toList(), [0, 1, 2, 3], reason: field);
    }
  });

  testWidgets('예술 1단계에서 만화 읽어주기로 전환된다', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: StagedReadingUnitScreen(
            fieldId: 'arts',
            unitId: 'SR-arts-S1-01',
          ),
        ),
      ),
    );
    await t.pump();
    final open = find.text('이야기 열어 보기');
    if (open.evaluate().isNotEmpty) {
      await t.tap(open);
      await t.pump();
    }
    final read = find.byKey(const ValueKey('philosophy-passage-read-aloud'));
    expect(read, findsOneWidget);
    await t.ensureVisible(read);
    await t.tap(read);
    await t.pump();
    expect(find.byType(StagedReadingNarratedComic), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('그림이 없는 과학 2단계는 본문 화면의 낭독을 사용한다', (t) async {
    const id = 'SR-science-S2-01';
    SharedPreferences.setMockInitialValues({
      StorageKeys.nonfictionTreeOwned: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: StagedReadingUnitScreen(fieldId: 'science', unitId: id),
        ),
      ),
    );
    await t.pump();
    final open = find.text('이야기 열어 보기');
    if (open.evaluate().isNotEmpty) {
      await t.tap(open);
      await t.pump();
    }
    expect(
      find.byKey(const ValueKey('philosophy-passage-speech-bar')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('philosophy-passage-stop')),
      findsOneWidget,
    );
    expect(usesPhilosophyPassageSpeech(StagedReadingCatalog.byId(id)!), isTrue);
    expect(t.takeException(), isNull);
  });
}
