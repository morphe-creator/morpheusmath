import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_pronunciation.dart';
import 'package:morpheusmath/features/korean/presentation/hangul_level_list_screen.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_word_choice_levels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('낱말찾기 단계 문제은행', () {
    test('네 단계 모두 24문제 이상이고 정답 낱말이 단계끼리 겹치지 않는다', () {
      final seen = <String>{};
      for (var level = 1; level <= KoreanWordChoiceLevels.levelCount; level++) {
        final bank = KoreanWordChoiceLevels.bank(level);
        expect(bank.length, greaterThanOrEqualTo(24), reason: '$level단계');
        for (final item in bank) {
          expect(seen.add(item.answer), isTrue, reason: '${item.answer} 중복');
        }
      }
    });

    test('보기는 셋이고 서로 다르며 정답을 담고, 어색한 보기가 없다', () {
      const banned = {'비이', '눈이', '델', '혜', '문은', '문이', '공이', '책이'};
      for (var level = 1; level <= KoreanWordChoiceLevels.levelCount; level++) {
        for (final item in KoreanWordChoiceLevels.bank(level)) {
          expect(item.choices, hasLength(3), reason: item.id);
          expect(item.choices.toSet(), hasLength(3), reason: item.id);
          expect(item.choices, contains(item.answer), reason: item.id);
          for (final choice in item.choices) {
            expect(banned.contains(choice), isFalse, reason: item.id);
            // 정답에 조사를 붙인 보기는 쓰지 않는다.
            expect(
              choice != item.answer &&
                  choice.startsWith(item.answer) &&
                  choice.length == item.answer.length + 1,
              isFalse,
              reason: '${item.id} $choice',
            );
          }
          expect(item.objectLabel.trim(), isNotEmpty);
          expect(item.explanation, contains(item.answer));
        }
      }
    });

    test('어떤 문제의 정답이 다른 문제의 오답 보기로 나오지 않는다', () {
      final answers = <String>{};
      for (var level = 1; level <= KoreanWordChoiceLevels.levelCount; level++) {
        for (final item in KoreanWordChoiceLevels.bank(level)) {
          answers.add(item.answer);
        }
      }
      for (var level = 1; level <= KoreanWordChoiceLevels.levelCount; level++) {
        for (final item in KoreanWordChoiceLevels.bank(level)) {
          for (final choice in item.choices) {
            if (choice == item.answer) continue;
            expect(
              answers.contains(choice),
              isFalse,
              reason: '${item.id} $choice',
            );
          }
        }
      }
    });

    test('받침에 따라 이야/야를 바르게 붙인다', () {
      final level1 = KoreanWordChoiceLevels.bank(1);
      expect(
        level1.firstWhere((item) => item.answer == '나비').explanation,
        endsWith('정답은 나비야.'),
      );
      final level2 = KoreanWordChoiceLevels.bank(2);
      expect(
        level2.firstWhere((item) => item.answer == '수박').explanation,
        endsWith('정답은 수박이야.'),
      );
    });

    test('한 판은 그 단계 문제를 섞어 16개까지 낸다', () {
      final round = KoreanWordChoiceLevels.round(3, random: Random(1));
      expect(round, hasLength(KoreanWordChoiceLevels.roundSize));
      expect(round.map((item) => item.id).toSet(), hasLength(round.length));
    });
  });

  group('낱말찾기 문제은행 확장(2026-11-13)', () {
    const confusableFinals = {
      2,
      3,
      5,
      6,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      18,
      19,
      20,
      22,
      23,
      24,
      25,
      26,
      27,
    };
    const confusableVowels = {3, 7, 10, 11, 15, 19};

    List<(int, int)> parts(String word) => [
      for (final code in word.runes)
        if (code >= 0xAC00 && code <= 0xD7A3)
          (((code - 0xAC00) % 588) ~/ 28, (code - 0xAC00) % 28),
    ];

    bool hasFinal(String word) => parts(word).any((p) => p.$2 != 0);
    bool confusable(String word) => parts(word).any(
      (p) => confusableFinals.contains(p.$2) || confusableVowels.contains(p.$1),
    );

    test('단계마다 55문제 이상이고 기존 24문제 번호가 그대로다', () {
      for (var level = 1; level <= KoreanWordChoiceLevels.levelCount; level++) {
        final bank = KoreanWordChoiceLevels.bank(level);
        expect(bank.length, greaterThanOrEqualTo(55), reason: '$level단계');
        expect(
          bank.map((item) => item.id).toSet(),
          hasLength(bank.length),
          reason: '$level단계 번호 중복',
        );
      }
      expect(KoreanWordChoiceLevels.bank(1)[0].id, 'WLV1-01');
      expect(KoreanWordChoiceLevels.bank(1)[0].answer, '나비');
      expect(KoreanWordChoiceLevels.bank(2)[23].answer, '화분');
      expect(KoreanWordChoiceLevels.bank(3)[23].answer, '우체국');
      expect(KoreanWordChoiceLevels.bank(4)[23].answer, '개');
      expect(KoreanWordChoiceLevels.bank(4)[24].id, 'WLV4-25');
      expect(KoreanWordChoiceLevels.roundSize, 16);
    });

    test('새로 넣은 문제는 단계 규칙을 지키고 설명에 정답이 없다', () {
      for (var level = 1; level <= KoreanWordChoiceLevels.levelCount; level++) {
        final added = KoreanWordChoiceLevels.bank(level).skip(24);
        for (final item in added) {
          final word = item.answer;
          final syllables = parts(word).length;
          switch (level) {
            case 1:
              expect(hasFinal(word), isFalse, reason: '${item.id} $word');
              expect(confusable(word), isFalse, reason: '${item.id} $word');
            case 2:
              expect(syllables, 2, reason: '${item.id} $word');
              expect(hasFinal(word), isTrue, reason: '${item.id} $word');
              expect(confusable(word), isFalse, reason: '${item.id} $word');
            case 3:
              expect(syllables, 3, reason: '${item.id} $word');
              expect(confusable(word), isFalse, reason: '${item.id} $word');
            case 4:
              expect(confusable(word), isTrue, reason: '${item.id} $word');
          }
          final stem = word.endsWith('다') && word.length > 1
              ? word.substring(0, word.length - 1)
              : word;
          expect(item.objectLabel.contains(stem), isFalse, reason: item.id);
          expect(item.objectLabel, endsWith('요.'), reason: item.id);
        }
      }
    });
  });

  group('발음 연습 단계', () {
    test('여섯 단계 모두 20문제 이상이고 한 판은 12문제를 넘지 않는다', () {
      for (
        var stage = 1;
        stage <= KoreanHangulPronunciation.stageCount;
        stage++
      ) {
        final all = KoreanHangulPronunciation.stageQuestions(stage);
        expect(all.length, greaterThanOrEqualTo(20), reason: '$stage단계');
        expect(all.map((q) => q.id).toSet(), hasLength(all.length));
        final round = KoreanHangulPronunciation.drawStage(stage, Random(stage));
        expect(
          round.length,
          min(all.length, KoreanHangulPronunciation.roundSize),
        );
      }
    });

    test('1단계는 자음, 5단계는 된소리 문제만 낸다', () {
      for (final q in KoreanHangulPronunciation.stageQuestions(1)) {
        expect(KoreanHangulPronunciation.consonants, contains(q.answer));
      }
      final tense = KoreanHangulPronunciation.stageQuestions(5);
      expect(tense.any((q) => q.answer == 'ㄲ'), isTrue);
      expect(tense.any((q) => q.answer == 'ㄱ'), isFalse);
    });
  });

  group('단계 진도 저장', () {
    test('80% 이상이면 통과하고 다음 단계가 열린다', () async {
      final progress = await KoreanHangulLevelProgress.load();
      expect(progress.isUnlocked(KoreanHangulActivity.word, 1), isTrue);
      expect(progress.isUnlocked(KoreanHangulActivity.word, 2), isFalse);

      expect(
        await progress.record(
          activity: KoreanHangulActivity.word,
          level: 1,
          correct: 12,
          total: 16,
        ),
        isFalse,
      );
      expect(progress.clearedLevel(KoreanHangulActivity.word), 0);

      expect(
        await progress.record(
          activity: KoreanHangulActivity.word,
          level: 1,
          correct: 13,
          total: 16,
        ),
        isTrue,
      );
      expect(progress.clearedLevel(KoreanHangulActivity.word), 1);
      expect(progress.isUnlocked(KoreanHangulActivity.word, 2), isTrue);
      expect(progress.isUnlocked(KoreanHangulActivity.word, 3), isFalse);
    });

    test('잠긴 단계 결과는 저장하지 않고, 통과한 단계를 다시 풀어도 진도는 줄지 않는다', () async {
      final progress = await KoreanHangulLevelProgress.load();
      await progress.record(
        activity: KoreanHangulActivity.pronounce,
        level: 3,
        correct: 12,
        total: 12,
      );
      expect(progress.clearedLevel(KoreanHangulActivity.pronounce), 0);
      await progress.record(
        activity: KoreanHangulActivity.pronounce,
        level: 1,
        correct: 12,
        total: 12,
      );
      await progress.record(
        activity: KoreanHangulActivity.pronounce,
        level: 2,
        correct: 10,
        total: 12,
      );
      expect(progress.clearedLevel(KoreanHangulActivity.pronounce), 2);
      await progress.record(
        activity: KoreanHangulActivity.pronounce,
        level: 1,
        correct: 0,
        total: 12,
      );
      expect(progress.clearedLevel(KoreanHangulActivity.pronounce), 2);
      expect(progress.clearedLevel(KoreanHangulActivity.word), 0);
    });

    test('단계 수는 개념 6(저장만), 발음 6, 받아쓰기 17(1, 2-1~5-4), 낱말찾기 4, 상황 3, 문장 받아쓰기 12다', () {
      expect(KoreanHangulActivity.levelCount(KoreanHangulActivity.concept), 6);
      expect(
        KoreanHangulActivity.levelCount(KoreanHangulActivity.sentenceDictation),
        12,
      );
      expect(
        KoreanHangulActivity.levelCount(KoreanHangulActivity.pronounce),
        6,
      );
      expect(
        KoreanHangulActivity.levelCount(KoreanHangulActivity.dictation),
        17,
      );
      expect(KoreanHangulActivity.levelCount(KoreanHangulActivity.word), 4);
      expect(KoreanHangulActivity.levelCount(KoreanHangulActivity.speech), 3);
      expect(
        KoreanHangulActivity.levelCount(KoreanHangulActivity.annexVocab),
        14,
      );
      expect(
        KoreanHangulActivity.initiallyOpenThrough(
          KoreanHangulActivity.annexVocab,
        ),
        2,
      );
      expect(
        KoreanHangulActivity.initiallyOpenThrough(KoreanHangulActivity.word),
        1,
      );
    });
  });

  for (final size in [
    const Size(800, 360),
    const Size(1280, 800),
    const Size(360, 640),
  ]) {
    testWidgets(
      '${size.width.toInt()}x${size.height.toInt()} 단계 목록은 통과하면 다음 단계를 연다',
      (tester) async {
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final opened = <int>[];
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: HangulLevelListScreen(
                activityId: KoreanHangulActivity.word,
                title: '낱말찾기',
                description: '설명',
                icon: Icons.search,
                levels: const [
                  HangulLevelSpec(title: '하나', subtitle: '첫 단계'),
                  HangulLevelSpec(title: '둘', subtitle: '둘째 단계'),
                  HangulLevelSpec(title: '셋', subtitle: '셋째 단계'),
                  HangulLevelSpec(title: '넷', subtitle: '넷째 단계'),
                ],
                onOpenLevel: (level) async {
                  opened.add(level);
                  final progress = await KoreanHangulLevelProgress.load();
                  await progress.record(
                    activity: KoreanHangulActivity.word,
                    level: level,
                    correct: 16,
                    total: 16,
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(find.text('잠김'), findsWidgets);
        await tester.tap(find.byKey(const Key('hangul-level-word-2')));
        await tester.pump();
        expect(opened, isEmpty);
        await tester.tap(find.byKey(const Key('hangul-level-word-1')));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(opened, [1]);
        expect(find.text('1단계 통과! 2단계가 열렸어요.'), findsOneWidget);
        expect(find.text('통과'), findsOneWidget);
        expect(find.text('도전'), findsOneWidget);
        await tester.tap(find.byKey(const Key('hangul-level-word-2')));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(opened, [1, 2]);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('모든 레벨 열기는 다음 단계마다 노랑별 75개를 사용한다', (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.redStars: 0,
      StorageKeys.blueStars: 0,
      StorageKeys.yellowStars: 75,
      StorageKeys.starsTriColorMigrated: true,
      StorageKeys.starsStarterPackV2: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: HangulLevelListScreen(
            activityId: KoreanHangulActivity.word,
            title: '낱말찾기',
            description: '설명',
            icon: Icons.search,
            levels: const [
              HangulLevelSpec(title: '하나', subtitle: '첫 단계'),
              HangulLevelSpec(title: '둘', subtitle: '둘째 단계'),
              HangulLevelSpec(title: '셋', subtitle: '셋째 단계'),
            ],
            onOpenLevel: (_) async {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const Key('hangul-unlock-next-word')));
    await tester.pumpAndSettle();

    final progress = await KoreanHangulLevelProgress.load();
    expect(progress.openThrough(KoreanHangulActivity.word), 2);
    expect(prefs.getInt(StorageKeys.yellowStars), 0);
    expect(find.text('2단계를 열었어요. 노랑별 75개를 사용했어요.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
