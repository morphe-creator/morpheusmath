import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';

void main() {
  group('별관 1·2학년 어휘 활동', () {
    test('예문 빈칸은 활용형이 달라도 긴 앞부분만 바꾸고, 짧은 겹침은 쓰지 않는다', () {
      expect(
        annexExampleBlankSpan('날아오르다', '새가 지붕 위로 날아올랐어요.'),
        '날아올',
      );
      expect(
        annexBlankPrompt('날아오르다', '새가 지붕 위로 날아올랐어요.'),
        '새가 지붕 위로 ____랐어요.',
      );
      expect(annexExampleBlankSpan('떡국', '설날에는 떡국을 먹어요.'), '떡국');
      expect(annexBlankPrompt('떡국', '설날에는 떡국을 먹어요.'), '설날에는 ____을 먹어요.');
      expect(annexExampleBlankSpan('보다', '창밖의 새를 봤어요.'), isNull);
      expect(annexBlankPrompt('보다', '창밖의 새를 봤어요.'), '빈칸에 알맞은 낱말을 넣어 봐요.');
      expect(annexExampleBlankSpan('재밌다', '이 놀이가 재밌어요.'), '재밌');
    });

    test('글자 카드는 낱말을 한 글자씩 나눈다', () {
      expect(annexSyllableBlocks('떡국'), ['떡', '국']);
      expect(annexSyllableBlocks('학교'), ['학', '교']);
      expect(annexSyllableBlocks(' 선생님 '), ['선', '생', '님']);
    });

    test('한 판은 6문항, 서로 다른 낱말, 활동은 세 가지이며 민감 어휘가 없다', () {
      for (final seed in [1, 7, 21]) {
        final round = AnnexVocabActivities.buildRound(
          levelNumber: 1,
          random: Random(seed),
        );
        expect(round, hasLength(6), reason: 'seed $seed');
        expect(round.map((q) => q.target.word).toSet(), hasLength(6));
        expect(round.every((q) => !q.isRetry), isTrue);
        final kinds = round.map((q) => q.kind).toSet();
        expect(kinds, hasLength(AnnexVocabActivities.kindsPerRound));
        for (var i = 1; i < round.length; i++) {
          expect(
            round[i].kind != round[i - 1].kind,
            isTrue,
            reason: 'seed $seed index $i',
          );
        }
        expect(
          round.any(
            (q) => AnnexGrade12Vocab.excludedSensitiveWords.contains(
              q.target.word,
            ),
          ),
          isFalse,
        );
      }
    });

    test('다섯 가지 활동을 한 단계 은행으로 만들 수 있다', () {
      final pool = AnnexGrade12Vocab.questionEntries(3);
      final fallback = AnnexGrade12Vocab.questionEntries(2);
      final target = pool.firstWhere((e) => e.word == '떡국');
      for (final kind in AnnexVocabActivityKind.values) {
        final question = AnnexVocabActivities.buildOne(
          target: target,
          kind: kind,
          pool: pool,
          fallback: fallback,
          random: Random(3),
        );
        expect(question, isNotNull, reason: kind.name);
        expect(question!.kind, kind);
        expect(question.target.word, '떡국');
        switch (kind) {
          case AnnexVocabActivityKind.meaningChoice:
            expect(question.choices, hasLength(4));
            expect(question.choices.toSet(), hasLength(4));
            expect(question.choices, contains(target.childMeaning));
            expect(question.answer, target.childMeaning);
          case AnnexVocabActivityKind.listenChoice:
            expect(question.choices, hasLength(4));
            expect(question.choices, contains('떡국'));
            expect(question.speakText, '떡국');
          case AnnexVocabActivityKind.blankDrag:
            expect(question.choices, hasLength(4));
            expect(question.choices, contains('떡국'));
            expect(question.prompt, contains('____'));
          case AnnexVocabActivityKind.syllableBlocks:
            expect(question.syllableSlots, ['떡', '국']);
            expect(question.syllablePool, containsAll(['떡', '국']));
            expect(question.syllablePool.length, greaterThan(2));
            expect(question.answer, '떡 국');
          case AnnexVocabActivityKind.cardMatch:
            expect(question.pairs, hasLength(4));
            expect(question.pairs.first.word, '떡국');
            expect(question.pairs.map((e) => e.word).toSet(), hasLength(4));
        }
      }
    });

    test('뜻 보기는 정답과 너무 비슷한 뜻을 넣지 않는다', () {
      final pool = AnnexGrade12Vocab.questionEntries(3);
      final target = pool.firstWhere((e) => e.word == '떡국');
      final choices = annexMeaningChoices(
        answer: target,
        pool: pool,
        random: Random(4),
        fallback: AnnexGrade12Vocab.questionEntries(2),
      );
      expect(choices, hasLength(4));
      expect(choices, contains(target.childMeaning));
      for (final choice in choices) {
        if (choice == target.childMeaning) continue;
        expect(
          koreanVocabularyMeaningsAreTooSimilar(target.childMeaning, choice),
          isFalse,
          reason: choice,
        );
      }
    });

    test('처음 틀린 문항은 점수에 넣지 않고 판 끝에 다시 나온다', () {
      final pool = AnnexGrade12Vocab.questionEntries(1);
      final fallback = AnnexGrade12Vocab.questionEntries(0);
      final questions = [
        for (var i = 0; i < 6; i++)
          AnnexVocabActivities.buildOne(
            target: pool[i],
            kind: AnnexVocabActivityKind.meaningChoice,
            pool: pool,
            fallback: fallback,
            random: Random(i + 1),
          )!,
      ];
      final session = AnnexVocabSession(questions);
      // 1번 틀림 → 다른 보기 맞힘 (점수 없음)
      expect(session.submit('틀린 보기'), isFalse);
      expect(session.firstTryCorrect, 0);
      expect(session.submit(session.current.answer), isTrue);
      expect(session.firstTryCorrect, 0);
      session.next();
      // 나머지 다섯은 한 번에 맞춤
      for (var i = 0; i < 5; i++) {
        expect(session.submit(session.current.answer), isTrue);
        expect(session.retryPhase, isFalse);
        session.next();
      }
      expect(session.firstTryCorrect, 5);
      expect(session.passed, isTrue);
      expect(session.retryPhase, isTrue);
      expect(session.finished, isFalse);
      expect(session.current.isRetry, isTrue);
      expect(session.current.target.id, questions.first.target.id);
      expect(session.submit(session.current.answer), isTrue);
      expect(session.firstTryCorrect, 5);
      expect(session.collectedIds, contains(questions.first.target.id));
      session.next();
      expect(session.finished, isTrue);
    });

    test('6문항 중 4개만 처음에 맞히면 통과하지 못한다', () {
      final pool = AnnexGrade12Vocab.questionEntries(2);
      final questions = [
        for (var i = 0; i < 6; i++)
          AnnexVocabActivities.buildOne(
            target: pool[i],
            kind: AnnexVocabActivityKind.listenChoice,
            pool: pool,
            random: Random(10 + i),
          )!,
      ];
      final session = AnnexVocabSession(questions);
      for (var i = 0; i < 6; i++) {
        if (i < 2) session.submit('아닌 말');
        session.submit(session.current.answer);
        session.next();
      }
      expect(session.firstTryCorrect, 4);
      expect(session.passed, isFalse);
      expect(session.retryPhase, isTrue);
    });
  });
}
