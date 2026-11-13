import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';

void main() {
  group('본관 3·4학년 어휘 자료', () {
    test('출제 단계는 1~14이고 민감 어휘는 빠진다', () {
      final numbers =
          Grade34Vocab.playableLevels.map((l) => l.number).toList();
      expect(numbers, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]);
      expect(Grade34Vocab.playableLevelCount, 14);
      final words = Grade34Vocab.questionEntries().map((e) => e.word).toSet();
      for (final word in Grade34Vocab.excludedSensitiveWords) {
        expect(words.contains(word), isFalse, reason: word);
      }
      expect(
        Grade34Vocab.excludedSensitiveWords,
        containsAll(['회초리', '고름', '새어머니', '짝짓다', '발사되다']),
      );
    });

    test('1단계와 2단계는 처음부터 열려 있다', () {
      expect(Grade34Vocab.levelByNumber(1).openFromStart, isTrue);
      expect(Grade34Vocab.levelByNumber(2).openFromStart, isTrue);
      for (final level in Grade34Vocab.playableLevels) {
        if (level.number > 2) {
          expect(level.openFromStart, isFalse, reason: '${level.number}');
        }
      }
    });

    test('포함 낱말 모두 짧은 어린이 뜻과 예문이 있고 식별자가 겹치지 않는다', () {
      final entries = Grade34Vocab.questionEntries();
      expect(entries, hasLength(484));
      final ids = <String>{};
      final words = <String>{};
      for (final entry in entries) {
        expect(entry.id, isNotEmpty, reason: entry.word);
        expect(ids.add(entry.id), isTrue, reason: entry.id);
        expect(words.add(entry.word), isTrue, reason: entry.word);
        expect(entry.childMeaning.trim(), isNotEmpty, reason: entry.word);
        expect(entry.example.trim(), isNotEmpty, reason: entry.word);
        expect(entry.childMeaning.contains('「'), isFalse, reason: entry.word);
        expect(entry.childMeaning.contains('은설'), isFalse);
        expect(entry.example.contains('은설'), isFalse);
        expect(entry.childMeaning.contains('흑설'), isFalse);
        expect(entry.example.contains('흑설'), isFalse);
        expect(entry.childMeaning.length, lessThanOrEqualTo(48), reason: entry.word);
        expect(entry.example.length, lessThanOrEqualTo(42), reason: entry.word);
        expect(
          entry.example.endsWith('요.') || entry.example.endsWith('요!'),
          isTrue,
          reason: '${entry.word} ${entry.example}',
        );
        expect(entry.inQuestionPool, isTrue);
        expect(entry.sourceGrade, 3);
      }
    });

    test('한 판은 6문항이고 5개를 처음에 맞히면 통과하며, 별은 본관 정답률 규칙을 따른다', () {
      expect(Grade34Vocab.questionsPerRound, 6);
      expect(Grade34Vocab.passesRound(5), isTrue);
      expect(Grade34Vocab.passesRound(4), isFalse);
      expect(Grade34Vocab.starsForRound(6), 3);
      expect(Grade34Vocab.starsForRound(5), 1);
      expect(Grade34Vocab.starsForRound(4), 0);
      final round = Grade34Vocab.drawRound(1, random: Random(1));
      expect(round, hasLength(6));
      expect(round.map((e) => e.id).toSet(), hasLength(6));
      for (final entry in round) {
        expect(entry.levelNumber, 1);
      }
    });

    test('문 이름과 출처 문구가 있다', () {
      expect(Grade34Vocab.doorLabel, '3·4학년 어휘');
      expect(Grade34Vocab.activityId, 'grade34_vocab');
      expect(Grade34Vocab.sourceLine, contains('국립국어원'));
      expect(Grade34Vocab.sourceLine, contains('국어 기초 어휘 선정 및 어휘 등급화 목록'));
      expect(Grade34Vocab.sourceLine, contains('공공누리 제1유형'));
      expect(Grade34VocabEntry.sourceAttribution, contains('공공누리 제1유형'));
    });

    test('진단 중급 풀 접근자는 출제 대상만 돌려준다', () {
      final pool = Grade34Vocab.diagnosticIntermediatePool();
      expect(pool, hasLength(Grade34Vocab.questionEntries().length));
      expect(
        pool.every((e) => e.childMeaning.isNotEmpty && e.inQuestionPool),
        isTrue,
      );
      expect(
        pool.any(
          (e) => Grade34Vocab.excludedSensitiveWords.contains(e.word),
        ),
        isFalse,
      );
    });

    test('별 기록으로 다음 단계가 열린다. 1·2단계는 처음부터 열려 있다', () {
      expect(Grade34Vocab.isLevelOpen(1, const {}), isTrue);
      expect(Grade34Vocab.isLevelOpen(2, const {}), isTrue);
      expect(Grade34Vocab.isLevelOpen(3, const {}), isFalse);
      expect(
        Grade34Vocab.isLevelOpen(3, {Grade34Vocab.stageIdForLevel(2): 1}),
        isTrue,
      );
      expect(
        Grade34Vocab.isLevelOpen(3, {Grade34Vocab.stageIdForLevel(2): 0}),
        isFalse,
      );
      expect(
        Grade34Vocab.isLevelOpen(4, {Grade34Vocab.stageIdForLevel(2): 3}),
        isFalse,
      );
    });
  });
}
