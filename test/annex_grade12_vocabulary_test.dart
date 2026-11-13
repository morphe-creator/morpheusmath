import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';

void main() {
  group('별관 1·2학년 어휘 자료', () {
    test('출제 단계는 0~12와 14이고, 13단계 민감 어휘는 빠진다', () {
      final numbers = AnnexGrade12Vocab.playableLevels.map((l) => l.number).toList();
      expect(numbers, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14]);
      expect(
        AnnexGrade12Vocab.playableLevels.any((level) => level.number == 13),
        isFalse,
      );
      final words = AnnexGrade12Vocab.questionEntries().map((e) => e.word).toSet();
      for (final word in AnnexGrade12Vocab.excludedSensitiveWords) {
        expect(words.contains(word), isFalse, reason: word);
      }
      expect(AnnexGrade12Vocab.excludedSensitiveWords, containsAll(['강도', '숨지다', '출산하다', '빨아먹다']));
    });

    test('0단계와 1단계는 처음부터 열려 있다', () {
      expect(AnnexGrade12Vocab.levelByNumber(0).openFromStart, isTrue);
      expect(AnnexGrade12Vocab.levelByNumber(1).openFromStart, isTrue);
      for (final level in AnnexGrade12Vocab.playableLevels) {
        if (level.number > 1) {
          expect(level.openFromStart, isFalse, reason: '${level.number}');
        }
      }
    });

    test('포함 낱말 470개 모두 짧은 어린이 뜻과 예문이 있고 식별자가 겹치지 않는다', () {
      final entries = AnnexGrade12Vocab.questionEntries();
      expect(entries, hasLength(470));
      expect(AnnexGrade12Vocab.levelByNumber(0).entries, hasLength(100));
      final ids = <String>{};
      final words = <String>{};
      var snow = 0;
      var eye = 0;
      for (final entry in entries) {
        expect(entry.id, isNotEmpty, reason: entry.word);
        expect(ids.add(entry.id), isTrue, reason: entry.id);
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
        if (entry.word == '눈') {
          if (entry.id.endsWith('날씨')) snow += 1;
          if (entry.id.endsWith('몸')) eye += 1;
        } else {
          expect(words.add(entry.word), isTrue, reason: entry.word);
        }
        expect(entry.inQuestionPool, isTrue);
        expect(entry.sourceGrade, anyOf(1, 2));
      }
      expect(eye, 1);
      expect(snow, 1);
    });

    test('한 판은 6문항이고 5개를 처음에 맞히면 통과한다', () {
      expect(AnnexGrade12Vocab.questionsPerRound, 6);
      expect(AnnexGrade12Vocab.passesRound(5), isTrue);
      expect(AnnexGrade12Vocab.passesRound(4), isFalse);
      expect(AnnexGrade12Vocab.passesRound(8, total: 10), isTrue);
      expect(AnnexGrade12Vocab.passesRound(7, total: 10), isFalse);
      final round = AnnexGrade12Vocab.drawRound(1, random: Random(1));
      expect(round, hasLength(6));
      expect(round.map((e) => e.id).toSet(), hasLength(6));
      for (final entry in round) {
        expect(entry.levelNumber, 1);
      }
    });

    test('문 이름과 출처 문구가 초안과 같다', () {
      expect(AnnexGrade12Vocab.doorLabel, '1·2학년 어휘');
      expect(AnnexGrade12Vocab.activityId, 'annex_vocab');
      expect(AnnexGrade12Vocab.sourceLine, contains('국립국어원'));
      expect(AnnexGrade12Vocab.sourceLine, contains('국어 기초 어휘 선정 및 어휘 등급화 목록'));
      expect(AnnexGrade12Vocab.sourceLine, contains('공공누리 제1유형'));
      expect(AnnexGrade12VocabEntry.sourceAttribution, contains('공공누리 제1유형'));
    });

    test('진단 초급 풀 접근자는 출제 대상만 돌려준다', () {
      final pool = AnnexGrade12Vocab.diagnosticBeginnerPool();
      expect(pool, hasLength(AnnexGrade12Vocab.questionEntries().length));
      expect(pool.every((e) => e.childMeaning.isNotEmpty && e.inQuestionPool), isTrue);
      expect(pool.any((e) => AnnexGrade12Vocab.excludedSensitiveWords.contains(e.word)), isFalse);
    });
  });
}
