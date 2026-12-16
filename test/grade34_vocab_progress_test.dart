import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/grade34_diagnostic_hook.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_album.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_unlock.dart';
import 'package:morpheusmath/features/korean/presentation/grade34_vocab_play_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('3·4학년 어휘 진도와 도감', () {
    test('표시 단계는 14개이고 1·2단계가 처음부터 열린다', () {
      expect(Grade34Vocab.playableLevelCount, 14);
      expect(Grade34Vocab.levelNumberForDisplay(1), 1);
      expect(Grade34Vocab.levelNumberForDisplay(14), 14);
      expect(Grade34Vocab.displayIndexOf(1), 1);
      expect(Grade34Vocab.displayIndexOf(14), 14);
      expect(Grade34Vocab.stageIdForLevel(1), 'kv34:MV34-01');
    });

    test('본관 별 저장소에 통과(별 1개 이상)를 기록하면 다음 단계가 열린다', () async {
      expect(Grade34Vocab.isLevelOpen(1, const {}), isTrue);
      expect(Grade34Vocab.isLevelOpen(2, const {}), isTrue);
      expect(Grade34Vocab.isLevelOpen(3, const {}), isFalse);

      final stars = await KoreanVocabularyStars.recordPractice(
        stageId: Grade34Vocab.stageIdForLevel(2),
        correct: 5,
        total: 6,
      );
      expect(stars, 1);
      final all = await KoreanVocabularyStars.readAll();
      expect(all[Grade34Vocab.stageIdForLevel(2)], 1);
      expect(Grade34Vocab.isLevelOpen(3, all), isTrue);
      expect(Grade34Vocab.isLevelOpen(4, all), isFalse);

      final perfect = await KoreanVocabularyStars.recordPractice(
        stageId: Grade34Vocab.stageIdForLevel(2),
        correct: 6,
        total: 6,
      );
      expect(perfect, 3);
      final best = await KoreanVocabularyStars.readAll();
      expect(best[Grade34Vocab.stageIdForLevel(2)], 3);
    });

    test('도감은 모은 낱말을 겹치지 않게 쌓는다', () async {
      final first = Grade34Vocab.questionEntries(1).first;
      final second = Grade34Vocab.questionEntries(2).first;
      var ids = await Grade34VocabAlbum.add([first.id, first.id]);
      expect(ids, {first.id});
      ids = await Grade34VocabAlbum.add([second.id]);
      expect(ids, {first.id, second.id});
      expect(Grade34VocabAlbum.collectedInLevel(1, ids), 1);
      expect(Grade34VocabAlbum.collectedInLevel(2, ids), 1);
      expect(StorageKeys.grade34VocabAlbum, 'grade34_vocab_album_v1');
    });

    test('진단 중급 훅은 출제 대상만 주고 민감 어휘를 빼다', () {
      final pool = Grade34DiagnosticHook.intermediatePool();
      expect(pool, hasLength(Grade34Vocab.diagnosticIntermediatePool().length));
      expect(pool, hasLength(484));
      expect(
        pool.any(
          (entry) => Grade34Vocab.excludedSensitiveWords.contains(entry.word),
        ),
        isFalse,
      );
    });
  });

  group('3·4학년 어휘 파란별', () {
    test('1·2단계는 파란별이 들지 않고, 입장 비용은 본관 어휘 묶음과 같다', () {
      expect(StarEconomy.koreanVocabularyAttemptCost, 1);
      expect(StarEconomy.freeLessonChapterCount, 2);
      expect(Grade34Vocab.isBlueStarFree(1), isTrue);
      expect(Grade34Vocab.isBlueStarFree(2), isTrue);
      expect(Grade34Vocab.isBlueStarFree(3), isFalse);
      expect(Grade34Vocab.isBlueStarFree(14), isFalse);
    });

    testWidgets('1·2단계는 이용권 없이도 파란별이 들지 않는다', (tester) async {
      final prefs = await _walletPrefs(red: 0, blue: 3);
      await _pumpGrade34Tree(tester, prefs);

      for (final number in [1, 2]) {
        await _openGrade34Level(tester, number);
        expect(find.byType(Grade34VocabPlayScreen), findsOneWidget);
        expect(prefs.getInt(StorageKeys.blueStars), 3);
        await _closePlayScreen(tester);
      }
      expect(find.text('파란별 3'), findsOneWidget);
    });

    testWidgets('1단계는 파란별이 없어도 열리고, 3단계는 파란별이 없으면 열리지 않는다', (
      tester,
    ) async {
      final prefs = await _walletPrefs(
        red: 0,
        blue: 0,
        extra: {
          StorageKeys.koreanVocabStars: jsonEncode({
            Grade34Vocab.stageIdForLevel(2): 1,
          }),
        },
      );
      await _pumpGrade34Tree(tester, prefs);

      await _openGrade34Level(tester, 3);
      expect(find.byType(Grade34VocabPlayScreen), findsNothing);
      expect(find.text('파란별이 부족해.'), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 0);
      expect(find.text('파란별 0'), findsOneWidget);

      await _openGrade34Level(tester, 1);
      expect(find.byType(Grade34VocabPlayScreen), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 0);
    });

    testWidgets('3단계부터는 열 때마다 파란별이 1개 든다', (tester) async {
      final prefs = await _walletPrefs(
        red: 0,
        blue: 3,
        extra: {
          StorageKeys.koreanVocabStars: jsonEncode({
            Grade34Vocab.stageIdForLevel(2): 1,
          }),
        },
      );
      await _pumpGrade34Tree(tester, prefs);

      await _openGrade34Level(tester, 3);
      expect(find.byType(Grade34VocabPlayScreen), findsOneWidget);
      expect(prefs.getInt(StorageKeys.blueStars), 2);
      expect(prefs.getInt(StorageKeys.redStars), 0);
    });

    testWidgets('초등 고학년 학습 자유이용권은 3·4학년 단계의 파란별을 면제하지 않는다', (
      tester,
    ) async {
      final prefs = await _walletPrefs(
        red: 0,
        blue: 3,
        extra: {
          KoreanVocabularyTrainingBand.elementary5to6.treePassStorageKey: true,
          StorageKeys.koreanVocabStars: jsonEncode({
            Grade34Vocab.stageIdForLevel(2): 1,
          }),
        },
      );
      await _pumpGrade34Tree(tester, prefs);

      await _openGrade34Level(tester, 3);
      expect(find.byType(Grade34VocabPlayScreen), findsOneWidget);
      expect(
        prefs.getInt(StorageKeys.blueStars),
        2,
        reason: '다른 학년 이용권은 3·4학년 파란별을 면제하지 않는다',
      );
    });

    testWidgets('낱말 도감을 열 때는 파란별이 들지 않는다', (tester) async {
      final prefs = await _walletPrefs(red: 0, blue: 3);
      await _pumpGrade34Tree(tester, prefs);

      final album = find.byKey(const ValueKey('korean-vocab-grade34-album'));
      await tester.ensureVisible(album);
      await tester.pumpAndSettle();
      await tester.tap(album);
      await tester.pumpAndSettle();
      expect(prefs.getInt(StorageKeys.blueStars), 3);
    });
  });
}

Future<void> _openGrade34Level(WidgetTester tester, int number) async {
  final finder = find.byKey(ValueKey('korean-vocab-grade34-level-$number'));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _closePlayScreen(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(Grade34VocabPlayScreen))).pop();
  await tester.pumpAndSettle();
}

Future<SharedPreferences> _walletPrefs({
  required int red,
  required int blue,
  Map<String, Object> extra = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.yellowStars: 0,
    ...extra,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pumpGrade34Tree(
  WidgetTester tester,
  SharedPreferences prefs,
) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: [
            KoreanVocabularyTrainingEntry(
              id: 'tree-가건물',
              band: KoreanVocabularyTrainingBand.elementary5to6,
              word: '가건물',
              meaning: '임시로 지은 건물.',
              partOfSpeech: '명사',
              source: '시험',
              example: '가건물은 임시로 지은 건물이다.',
            ),
          ],
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.byKey(const ValueKey('korean-vocab-grade34')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
