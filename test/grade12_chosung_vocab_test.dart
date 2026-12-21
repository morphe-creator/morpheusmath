import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade12_chosung_vocab.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/grade12_vocab_study_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/features/korean/presentation/widgets/grade12_vocab_illustration.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Grade12ChosungVocab 데이터 및 카드 덱 정합성', () {
    test('초성 추출이 완성형 한글 음절에 대해 정확히 동작한다', () {
      expect(Grade12ChosungVocab.extractChosung('학교'), ['ㅎ', 'ㄱ']);
      expect(Grade12ChosungVocab.extractChosung('사과'), ['ㅅ', 'ㄱ']);
      expect(Grade12ChosungVocab.extractChosung('선생님'), ['ㅅ', 'ㅅ', 'ㄴ']);
      expect(Grade12ChosungVocab.extractChosung('꽃'), ['ㄲ']);
      expect(Grade12ChosungVocab.chosungHintText('운동장'), 'ㅇ ㄷ ㅈ');
    });

    test('전 단원(14개, 전체 출제 어휘)의 초성 카드 덱이 초성 일치와 정답 포함을 만족한다', () {
      final rng = Random(42);
      final allEntries = AnnexGrade12Vocab.questionEntries();
      expect(AnnexGrade12Vocab.playableLevelCount, 14);
      expect(allEntries.length, greaterThanOrEqualTo(400));

      for (final entry in allEntries) {
        final answerSyllables = Grade12ChosungVocab.extractSyllables(entry.word);
        final allowedChosungs = Grade12ChosungVocab.extractChosung(entry.word).toSet();
        final deck = Grade12ChosungVocab.buildChosungCardDeck(
          entry.word,
          random: rng,
        );

        // 1) 모든 카드는 정답 낱말에 쓰인 초성 중 하나만 가져야 한다.
        for (final card in deck) {
          expect(
            allowedChosungs.contains(card.chosung),
            isTrue,
            reason: '${entry.word}의 카드 ${card.syllable}(${card.chosung})가 허용 초성 $allowedChosungs 밖입니다.',
          );
          expect(
            Grade12ChosungVocab.chosungOfChar(card.syllable),
            card.chosung,
            reason: '카드 글자 ${card.syllable}의 초성이 ${card.chosung}와 다릅니다.',
          );
        }

        // 2) 정답 글자들이 중복 포함 모두 덱에 들어 있어야 한다.
        final remaining = [for (final c in deck) c.syllable];
        for (final needed in answerSyllables) {
          final idx = remaining.indexOf(needed);
          expect(
            idx,
            greaterThanOrEqualTo(0),
            reason: '${entry.word}의 정답 글자 $needed가 덱에 없습니다.',
          );
          remaining.removeAt(idx);
        }

        // 3) 오답 보기 카드가 최소 2장 이상 포함되어야 한다.
        expect(deck.length, greaterThanOrEqualTo(answerSyllables.length + 2));
      }
    });

    test('세션 카드 선택·취소·오답 재시도·정답 판정이 정확히 동작한다', () {
      final entry = AnnexGrade12Vocab.levelByNumber(0).questionEntries.first; // 학교
      final session = Grade12ChosungSession.fromEntries(
        levelNumber: 0,
        entries: [entry],
        random: Random(7),
      );
      final q = session.current;

      // 오답 글자 2개 고르기
      final wrongIdx1 = q.cards.indexWhere((c) => c.syllable != q.answerSyllables[0]);
      final wrongIdx2 = q.cards.indexWhere(
        (c) => c.syllable != q.answerSyllables[1] && c.id != q.cards[wrongIdx1].id,
      );
      expect(session.toggleCard(wrongIdx1), isTrue);
      expect(session.toggleCard(wrongIdx2), isTrue);
      expect(session.isCompleteSelection, isTrue);
      expect(session.submit(), isFalse);
      expect(session.lastWrong, isTrue);
      expect(session.resolved, isFalse);

      // 슬롯 제거 및 초기화 후 정답 선택
      expect(session.removeSlotAt(0), isTrue);
      expect(session.placedSyllables.length, 1);
      session.clearSelection();
      expect(session.placedSyllables, isEmpty);

      final right1 = q.cards.indexWhere((c) => c.syllable == q.answerSyllables[0]);
      final right2 = q.cards.indexWhere(
        (c) => c.syllable == q.answerSyllables[1] && c.id != q.cards[right1].id,
      );
      expect(session.toggleCard(right1), isTrue);
      expect(session.toggleCard(right2), isTrue);
      expect(session.submit(), isTrue);
      expect(session.resolved, isTrue);
      // 한 번 틀렸으므로 firstTryCorrect는 0
      expect(session.firstTryCorrect, 0);
      expect(session.collectedIds, contains(entry.id));

      session.next();
      expect(session.finished, isTrue);
    });
  });


  group('단계별 초성 카드 수', () {
    test('1단계 5장에서 시작해 뒤 단계로 갈수록 점진적으로 늘어난다', () {
      final expected = [5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 12, 12, 12];
      expect(AnnexGrade12Vocab.playableLevelCount, expected.length);
      for (var i = 0; i < expected.length; i++) {
        expect(Grade12ChosungVocab.cardCountForLevelIndex(i), expected[i]);
      }
      for (var i = 1; i < expected.length; i++) {
        expect(expected[i], greaterThanOrEqualTo(expected[i - 1]));
      }
    });

    test('모든 단원에서 실제 카드 수가 단계 기준과 맞고 정답 글자 수 이상이다', () {
      final rng = Random(99);
      for (final level in AnnexGrade12Vocab.playableLevels) {
        final idx = Grade12ChosungVocab.levelIndexOf(level.number);
        final base = Grade12ChosungVocab.cardCountForLevelIndex(idx);
        for (final entry in level.questionEntries) {
          final answerLen =
              Grade12ChosungVocab.extractSyllables(entry.word).length;
          final q = Grade12ChosungQuestion.fromEntry(
            entry,
            random: rng,
            levelIndex: idx,
          );
          expect(
            q.cards.length,
            max(base, answerLen),
            reason: '${level.title} / ${entry.word}',
          );
          expect(q.cards.length, greaterThanOrEqualTo(answerLen));
        }
      }
      final first = Grade12ChosungSession.forLevel(
        AnnexGrade12Vocab.playableLevels.first.number,
        random: rng,
      );
      for (final q in first.questions) {
        expect(
          q.cards.length,
          max(5, q.answerSyllables.length),
        );
      }
    });
  });

  group('Grade12VocabStudyScreen 위젯 테스트', () {
    testWidgets('개념정리에 간단 이미지·뜻·예문이 나오고 AppBar 대비가 진한 잉크색이다', (tester) async {
      tester.view.physicalSize = const Size(1000, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final entries = AnnexGrade12Vocab.levelByNumber(0).questionEntries.take(2).toList();
      final session = Grade12ChosungSession.fromEntries(
        levelNumber: 0,
        entries: entries,
        random: Random(1),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData.dark(), // 전역 다크 테마에서도 밝은 배경 AppBar 글씨 대비 확인
            home: Grade12VocabStudyScreen(
              levelNumber: 0,
              session: session,
              autoSpeak: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(appBar.foregroundColor, SocialStudyChrome.ink);
      expect(find.byType(Grade12VocabIllustration), findsOneWidget);
      expect(find.byKey(const ValueKey('grade12-concept-word')), findsOneWidget);
      expect(find.text(entries[0].word), findsOneWidget);
      expect(find.text(entries[0].childMeaning), findsOneWidget);
      expect(find.byKey(const ValueKey('grade12-concept-tts')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('grade12-concept-next')));
      await tester.pumpAndSettle();
      expect(find.text(entries[1].word), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('넓은 화면에서 왼쪽 문제 / 오른쪽 초성 한글카드 2단으로 배치되고 정답을 맞힐 수 있다', (tester) async {
      tester.view.physicalSize = const Size(1080, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final entries = AnnexGrade12Vocab.levelByNumber(0).questionEntries.take(1).toList();
      final session = Grade12ChosungSession.fromEntries(
        levelNumber: 0,
        entries: entries,
        random: Random(3),
      );
      var finishedCorrect = -1;
      var finishedTotal = -1;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Grade12VocabStudyScreen(
              levelNumber: 0,
              session: session,
              initialPhase: Grade12StudyPhase.quiz,
              autoSpeak: false,
              onFinished: (c, t, _) {
                finishedCorrect = c;
                finishedTotal = t;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final problemRect = tester.getRect(find.byKey(const ValueKey('grade12-problem-pane')));
      final cardsRect = tester.getRect(find.byKey(const ValueKey('grade12-cards-pane')));
      expect(problemRect.left, lessThan(cardsRect.left));

      final q = session.current;
      final usedIndices = <int>{};
      for (final needed in q.answerSyllables) {
        final idx = q.cards.indexWhere(
          (c) => c.syllable == needed && !usedIndices.contains(q.cards.indexOf(c)),
        );
        usedIndices.add(idx);
        await tester.tap(find.byKey(ValueKey('grade12-card-$idx')));
        await tester.pump();
      }

      await tester.tap(find.byKey(const ValueKey('grade12-submit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('grade12-feedback-correct')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('grade12-next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('grade12-result-card')), findsOneWidget);
      expect(finishedCorrect, 1);
      expect(finishedTotal, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('좁은 세로 화면에서는 오버플로우 없이 상하로 배치된다', (tester) async {
      tester.view.physicalSize = const Size(390, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final entries = AnnexGrade12Vocab.levelByNumber(0).questionEntries.take(1).toList();
      final session = Grade12ChosungSession.fromEntries(
        levelNumber: 0,
        entries: entries,
        random: Random(5),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Grade12VocabStudyScreen(
              levelNumber: 0,
              session: session,
              initialPhase: Grade12StudyPhase.quiz,
              autoSpeak: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final problemRect = tester.getRect(find.byKey(const ValueKey('grade12-problem-pane')));
      final cardsRect = tester.getRect(find.byKey(const ValueKey('grade12-cards-pane')));
      expect(problemRect.top, lessThan(cardsRect.top));
      expect(tester.takeException(), isNull);
    });
  });

  group('초등 어휘학습소 1·2학년 어휘 연결 테스트', () {
    testWidgets('초등 범위에서 1·2학년 어휘 칩이 보이고 단원을 열면 Grade12VocabStudyScreen이 열린다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KoreanVocabularyTreeScreen(
              entries: [
                for (final word in ['가게', '나무'])
                  KoreanVocabularyTrainingEntry(
                    id: 'e-$word',
                    band: KoreanVocabularyTrainingBand.elementary5to6,
                    word: word,
                    meaning: '$word 뜻.',
                    partOfSpeech: '명사',
                    source: '시험',
                    example: '$word 예문.',
                  ),
              ],
              scope: KoreanVocabularyScope.elementary,
              initialGrade34: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('korean-vocab-grade12')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('korean-vocab-grade12')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('korean-vocab-grade12-level-0')), findsOneWidget);
      expect(find.text('기초 낱말'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('중·고등 범위에서는 1·2학년 어휘 칩이 보이지 않는다', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: KoreanVocabularyTreeScreen(
              entries: const [
                KoreanVocabularyTrainingEntry(
                  id: 'm-가게',
                  band: KoreanVocabularyTrainingBand.middle1,
                  word: '가게',
                  meaning: '물건을 파는 곳.',
                  partOfSpeech: '명사',
                  source: '시험',
                  example: '가게에 갔다.',
                ),
              ],
              scope: KoreanVocabularyScope.secondary,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('korean-vocab-grade12')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
