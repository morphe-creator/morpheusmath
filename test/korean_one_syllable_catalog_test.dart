import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_one_syllable_catalog.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_progress_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_word_listen_bank.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_learning_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_hangul_vocabulary_stats_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const omittedBefore = [
    '걔',
    '고',
    '나',
    '다',
    '데',
    '떼',
    '띠',
    '벼',
    '뼈',
    '사',
    '소',
    '씨',
    '야',
    '여',
    '예',
    '이',
    '제',
    '지',
    '초',
    '코',
    '토',
    '파',
    '피',
    '혀',
    '호',
  ];

  test('한 글자 낱말은 1단계 은행에서 빠지지 않는다', () async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final words = KoreanOneSyllableCatalog.fromEntries(entries);
    final bank = KoreanWordListenBank.buildOneSyllable(entries);
    expect(words.length, greaterThan(400));
    expect(bank, hasLength(words.length));
    final answers = bank.map((question) => question.answer).toSet();
    expect(answers, words.map((word) => word.word).toSet());
    expect(answers, containsAll([...omittedBefore, '밥', '기', '집']));
    for (final question in bank) {
      expect(question.choices, hasLength(4));
      expect(question.choices.first, question.answer);
      expect(question.choices.toSet(), hasLength(4));
      expect(answers, containsAll(question.choices));
    }
    expect(
      KoreanWordListenBank.build(entries, KoreanDictationLevel.syllable),
      hasLength(KoreanWordListenBank.questionsPerLevel),
    );
  });

  test('한 판은 틀린 낱말과 아직 안 나온 낱말을 먼저 고른다', () {
    final bank = [
      for (var index = 0; index < 30; index++)
        KoreanWordListenQuestion(
          id: 'q$index',
          levelNumber: 1,
          vocabularyId: 'id-$index',
          answer: '가',
          choices: const ['가', '나', '다', '라'],
        ),
    ];
    final progress = {
      'id-3': const KoreanVocabularyProgress(wrongCount: 1),
      for (var index = 4; index < 30; index++)
        'id-$index': const KoreanVocabularyProgress(
          correctCount: 3,
          streak: 3,
          mastered: true,
        ),
    };
    final round = KoreanWordListenBank.oneSyllableRound(
      bank,
      progress,
      Random(1),
      count: 5,
    );
    expect(round, hasLength(5));
    expect(round.map((question) => question.vocabularyId), contains('id-3'));
    expect(
      round.where((question) => question.vocabularyId == 'id-0').length +
          round.where((question) => question.vocabularyId == 'id-1').length +
          round.where((question) => question.vocabularyId == 'id-2').length,
      greaterThan(0),
    );
    final onlyMissed = KoreanWordListenBank.oneSyllableRound(
      bank,
      progress,
      Random(1),
      count: 1,
    );
    expect(onlyMissed.single.vocabularyId, 'id-3');
  });

  test('맞힌 한 글자 낱말만 아는 낱말로 센다', () async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final words = KoreanOneSyllableCatalog.fromEntries(entries);
    final sample = words.firstWhere((word) => word.word == '나');
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await KoreanVocabularyProgressRepository(
      prefs,
    ).record(id: sample.primaryId, correct: true);
    final coverage = KoreanOneSyllableCatalog.coverage(
      words: words,
      progress: KoreanVocabularyProgressRepository(prefs).readAll(),
    );
    expect(coverage.total, words.length);
    expect(coverage.understood, 1);
    expect(coverage.mastered, 0);
    expect(coverage.remaining, words.length - 1);
    expect(
      coverage.rows.firstWhere((row) => row.word == '나').understood,
      isTrue,
    );
  });

  testWidgets('5~6세 어휘 통계는 맞힌 한 글자 수를 보여 준다', (tester) async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final words = KoreanOneSyllableCatalog.fromEntries(entries);
    final sample = words.firstWhere((word) => word.word == '나');
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await KoreanVocabularyProgressRepository(
      prefs,
    ).record(id: sample.primaryId, correct: true);
    await KoreanVocabularyProgressRepository(
      prefs,
    ).record(id: sample.primaryId, correct: true);
    await KoreanVocabularyProgressRepository(
      prefs,
    ).record(id: sample.primaryId, correct: true);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(800, 700);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      const MaterialApp(home: KoreanHangulVocabularyStatsScreen()),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pump();

    expect(find.byKey(const Key('hangul-vocab-stats')), findsOneWidget);
    expect(find.text('1 / ${words.length}'), findsOneWidget);
    expect(find.text('아는 낱말 1개'), findsOneWidget);
    expect(find.text('익힌 낱말 1개'), findsOneWidget);
    expect(find.text('아직 ${words.length - 1}개'), findsOneWidget);

    await tester.tap(find.byKey(const Key('hangul-vocab-filter-known')));
    await tester.pump();
    expect(find.byKey(const ValueKey('hangul-vocab-word-나')), findsOneWidget);
    expect(find.text('아는 낱말'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('한글 길의 마지막 문이 어휘 통계를 연다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: KoreanHangulLearningScreen()),
      ),
    );
    await tester.pump();
    final stats = find.byKey(const Key('hangul-door-vocab-stats'));
    await tester.scrollUntilVisible(
      stats,
      80,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('hangul-path-board')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    expect(find.widgetWithText(OutlinedButton, '어휘 통계'), findsOneWidget);
    await tester.tap(stats);
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pump();
    expect(find.byKey(const Key('hangul-vocab-stats')), findsOneWidget);
    expect(find.text('아는 낱말 0개'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
