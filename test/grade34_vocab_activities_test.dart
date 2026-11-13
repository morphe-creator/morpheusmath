import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocab_activities.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';

void main() {
  group('본관 3·4학년 어휘 활동', () {
    test('예문 빈칸은 활용형이 달라도 긴 앞부분만 바꾸고, 짧은 겹침은 쓰지 않는다', () {
      expect(
        grade34ExampleBlankSpan('날아오르다', '새가 지붕 위로 날아올랐어요.'),
        '날아올',
      );
      expect(
        grade34BlankPrompt('날아오르다', '새가 지붕 위로 날아올랐어요.'),
        '새가 지붕 위로 ____랐어요.',
      );
      expect(grade34ExampleBlankSpan('단무지', '김밥에 단무지를 넣었어요.'), '단무지');
      expect(
        grade34BlankPrompt('단무지', '김밥에 단무지를 넣었어요.'),
        '김밥에 ____를 넣었어요.',
      );
    });

    test('초성 힌트는 기존 초성 함수와 같다', () {
      expect(grade34ChoseongBlocks('단무지'), koreanVocabChoseong('단무지').split(' '));
      expect(grade34ChoseongBlocks('학교'), ['ㅎ', 'ㄱ']);
    });

    test('한 판은 6문항, 서로 다른 낱말, 활동은 세 가지이며 민감 어휘가 없다', () {
      for (final seed in [1, 7, 21]) {
        final round = Grade34VocabActivities.buildRound(
          levelNumber: 3,
          random: Random(seed),
        );
        expect(round, hasLength(6), reason: 'seed $seed');
        expect(round.map((q) => q.target.word).toSet(), hasLength(6));
        expect(round.every((q) => !q.isRetry), isTrue);
        final kinds = round.map((q) => q.kind).toSet();
        expect(kinds.length, lessThanOrEqualTo(Grade34VocabActivities.kindsPerRound));
        expect(kinds, isNotEmpty);
        for (var i = 1; i < round.length; i++) {
          expect(
            round[i].kind != round[i - 1].kind,
            isTrue,
            reason: 'seed $seed index $i',
          );
        }
        expect(
          round.any(
            (q) => Grade34Vocab.excludedSensitiveWords.contains(q.target.word),
          ),
          isFalse,
        );
      }
    });

    test('뜻 고르기·빈칸·초성 쓰기·듣기 활동을 한 단계 은행으로 만들 수 있다', () {
      final pool = Grade34Vocab.questionEntries(3);
      final fallback = Grade34Vocab.questionEntries(2);
      final target = pool.firstWhere((e) => e.word == '단무지');
      const kinds = [
        Grade34VocabActivityKind.meaningChoice,
        Grade34VocabActivityKind.blankFill,
        Grade34VocabActivityKind.choseongWrite,
        Grade34VocabActivityKind.listenChoice,
      ];
      for (final kind in kinds) {
        final question = Grade34VocabActivities.buildOne(
          target: target,
          kind: kind,
          pool: pool,
          fallback: fallback,
          random: Random(3),
        );
        expect(question, isNotNull, reason: kind.name);
        expect(question!.kind, kind);
        expect(question.target.word, '단무지');
        switch (kind) {
          case Grade34VocabActivityKind.meaningChoice:
            expect(question.choices, hasLength(4));
            expect(question.choices.toSet(), hasLength(4));
            expect(question.choices, contains(target.childMeaning));
            expect(question.answer, target.childMeaning);
          case Grade34VocabActivityKind.listenChoice:
            expect(question.choices, hasLength(4));
            expect(question.choices, contains('단무지'));
            expect(question.speakText, '단무지');
          case Grade34VocabActivityKind.blankFill:
            expect(question.choices, hasLength(4));
            expect(question.choices, contains('단무지'));
            expect(question.prompt, contains('____'));
          case Grade34VocabActivityKind.choseongWrite:
            expect(question.choseongSlots, isNotEmpty);
            expect(question.answer, '단무지');
            expect(question.prompt, target.childMeaning);
          case Grade34VocabActivityKind.synonymAntonym:
            fail('이 대상은 비슷한말 시험이 아니다');
        }
      }
    });

    test('자료가 있는 비슷한말·반대말만 출제한다', () {
      final all = Grade34Vocab.questionEntries();
      final nearby = Grade34Vocab.questionEntries(13);
      final baby = all.firstWhere((e) => e.word == '갓난아이');
      final synonym = Grade34VocabActivities.buildOne(
        target: baby,
        kind: Grade34VocabActivityKind.synonymAntonym,
        pool: Grade34Vocab.questionEntries(13),
        fallback: nearby,
        random: Random(2),
      );
      expect(synonym, isNotNull);
      expect(synonym!.prompt, contains('비슷한 말'));
      expect(
        ['갓난아기', '갓난애'],
        contains(synonym.answer),
      );
      expect(synonym.choices, contains(synonym.answer));
      expect(synonym.choices, isNot(contains('갓난아이')));

      final fair = all.firstWhere((e) => e.word == '공정하다');
      final antonym = Grade34VocabActivities.buildOne(
        target: fair,
        kind: Grade34VocabActivityKind.synonymAntonym,
        pool: Grade34Vocab.questionEntries(13),
        fallback: all,
        random: Random(2),
      );
      expect(antonym, isNotNull);
      expect(antonym!.answer, '불공평하다');
      expect(antonym.prompt, contains('반대말'));

      final food = Grade34Vocab.questionEntries(3).firstWhere((e) => e.word == '단무지');
      final none = Grade34VocabActivities.buildOne(
        target: food,
        kind: Grade34VocabActivityKind.synonymAntonym,
        pool: Grade34Vocab.questionEntries(3),
        random: Random(2),
      );
      expect(none, isNull);
    });

    test('뜻 보기는 정답과 너무 비슷한 뜻을 넣지 않는다', () {
      final pool = Grade34Vocab.questionEntries(3);
      final target = pool.firstWhere((e) => e.word == '단무지');
      final choices = grade34MeaningChoices(
        answer: target,
        pool: pool,
        random: Random(4),
        fallback: Grade34Vocab.questionEntries(2),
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
      final pool = Grade34Vocab.questionEntries(1);
      final fallback = Grade34Vocab.questionEntries(2);
      final questions = [
        for (var i = 0; i < 6; i++)
          Grade34VocabActivities.buildOne(
            target: pool[i],
            kind: Grade34VocabActivityKind.meaningChoice,
            pool: pool,
            fallback: fallback,
            random: Random(i + 1),
          )!,
      ];
      final session = Grade34VocabSession(questions);
      expect(session.submit('틀린 보기'), isFalse);
      expect(session.firstTryCorrect, 0);
      expect(session.submit(session.current.answer), isTrue);
      expect(session.firstTryCorrect, 0);
      session.next();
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

    test('6문항 중 4개만 처음에 맞히면 통과하지 못하고 별은 0개다', () {
      final pool = Grade34Vocab.questionEntries(2);
      final questions = [
        for (var i = 0; i < 6; i++)
          Grade34VocabActivities.buildOne(
            target: pool[i],
            kind: Grade34VocabActivityKind.listenChoice,
            pool: pool,
            random: Random(10 + i),
          )!,
      ];
      final session = Grade34VocabSession(questions);
      for (var i = 0; i < 6; i++) {
        if (i < 2) session.submit('아닌 말');
        session.submit(session.current.answer);
        session.next();
      }
      expect(session.firstTryCorrect, 4);
      expect(session.passed, isFalse);
      expect(Grade34Vocab.starsForRound(session.firstTryCorrect), 0);
      expect(session.retryPhase, isTrue);
    });

    test('초성 보고 쓰기는 띄어쓰기를 무시하고 채점한다', () {
      final pool = Grade34Vocab.questionEntries(3);
      final target = pool.firstWhere((e) => e.word == '단무지');
      final question = Grade34VocabActivities.buildOne(
        target: target,
        kind: Grade34VocabActivityKind.choseongWrite,
        pool: pool,
        random: Random(1),
      )!;
      final session = Grade34VocabSession([
        question,
        for (var i = 0; i < 5; i++)
          Grade34VocabActivities.buildOne(
            target: pool[i + 1],
            kind: Grade34VocabActivityKind.listenChoice,
            pool: pool,
            random: Random(20 + i),
          )!,
      ]);
      expect(session.submit('단 무지'), isTrue);
      expect(session.firstTryCorrect, 1);
    });
  });
}
