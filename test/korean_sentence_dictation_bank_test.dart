import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_spelling.dart';
import 'package:morpheusmath/features/korean/data/korean_sentence_dictation_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_word_listen_bank.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('조사는 받침에 맞게 붙고 보기는 네 개다', () {
    expect(KoreanEojeol.asSubject('가방'), '가방이');
    expect(KoreanEojeol.asSubject('가게'), '가게가');
    expect(KoreanEojeol.asObject('책'), '책을');
    expect(KoreanEojeol.asObject('사과'), '사과를');
    expect(KoreanEojeol.asCompanion('학생'), '학생과');
    expect(KoreanEojeol.asCompanion('친구'), '친구와');
    expect(KoreanEojeol.asPlace('학교'), '학교에서');

    final choices = KoreanEojeol.fourChoices(
      answer: '책을',
      alternates: const ['물을', '공을', '밥을'],
      salt: 1,
    );
    expect(choices, hasLength(4));
    expect(choices.first, '책을');
    expect(choices.toSet(), hasLength(4));
  });

  test('5단계부터 다른 낱말은 하나이고 나머지는 실수 보기다', () {
    const alternates = ['물을', '공을', '밥을'];
    for (final level in [5, 6, 7, 8, 9, 12, 20]) {
      final choices = KoreanEojeol.choicesFor(
        answer: '책을',
        alternates: alternates,
        salt: level,
        level: level,
      );
      expect(choices, hasLength(KoreanEojeol.panelCount(level)));
      expect(choices.first, '책을');
      expect(choices.toSet(), hasLength(choices.length));
      expect(choices.where(alternates.contains), hasLength(1));
      expect(choices.where((choice) => choice == '책를'), isNotEmpty);
    }
    expect(
      KoreanEojeol.fourChoices(
        answer: '아이가',
        alternates: const ['엄마가', '아빠가', '친구가'],
        salt: 1,
      ),
      isNot(contains('아이이')),
    );
    for (var salt = 0; salt < 12; salt++) {
      final clock = KoreanEojeol.choicesFor(
        answer: '시계를',
        alternates: const ['가방을', '모자를', '연필을'],
        salt: salt,
        level: 2,
      );
      expect(clock.first, '시계를');
      for (final choice in clock) {
        expect(choice.runes.length, 3, reason: choice);
        expect(_addedAwkwardBatchim('시계를', choice), isFalse, reason: choice);
      }
    }
    expect(koreanSpeechText('선생님이 시계를 찾아요'), '선생님이 시게를 찾아요');
    expect(koreanSpeechText('예를 봐요'), '예를 봐요');
    expect(koreanSpeechText('사례'), '사례');

    expect(KoreanEojeol.panelCount(4), 4);
    expect(KoreanEojeol.panelCount(5), 4);
    expect(KoreanEojeol.panelCount(7), 5);
    expect(KoreanEojeol.panelCount(9), 6);
  });

  test('문장 받아쓰기 1~20단계는 50문장이고 어절 수와 어휘가 맞다', () async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final words = entries.map((entry) => entry.word).toSet();
    for (final verb in KoreanSentenceDictationBank.dictionaryVerbs) {
      expect(words, contains(verb));
    }
    final byWord = <String, KoreanFoundationVocabularyEntry>{};
    for (final entry in entries) {
      byWord.putIfAbsent(entry.word, () => entry);
    }
    final means = <int, double>{};

    for (
      var level = 1;
      level <= KoreanSentenceDictationBank.levelCount;
      level++
    ) {
      final bank = KoreanSentenceDictationBank.build(entries, level);
      expect(bank, hasLength(KoreanSentenceDictationBank.sentencesPerLevel));
      final sentences = <String>{};
      var maxSum = 0.0;
      for (final question in bank) {
        expect(question.levelNumber, level);
        expect(
          question.tokens,
          hasLength(KoreanSentenceDictationBank.eojeolCount(level)),
        );
        expect(sentences.add(question.sentence), isTrue);
        expect(question.sentence.contains('  '), isFalse);
        expect(
          question.tokens.map((token) => token.answer).join(' '),
          question.sentence,
        );
        expect(question.tokens.last.answer.endsWith('요'), isTrue);
        if (level >= 13) {
          expect(
            question.tokens.any((token) => _connectives.contains(token.answer)),
            isTrue,
            reason: question.sentence,
          );
        }
        var maxScore = 0;
        for (final token in question.tokens) {
          expect(token.choices, hasLength(KoreanEojeol.panelCount(level)));
          expect(token.choices.toSet(), hasLength(token.choices.length));
          expect(token.choices.first, token.answer);
          for (final choice in token.choices) {
            expect(
              choice.contains('이이'),
              isFalse,
              reason: '${token.answer} -> $choice / ${question.sentence}',
            );
            expect(
              _addedAwkwardBatchim(token.answer, choice, words),
              isFalse,
              reason: '${token.answer} -> $choice / ${question.sentence}',
            );
          }
          final stem = KoreanSentenceDictationBank.vocabularyStem(token.answer);
          if (stem == null) continue;
          expect(
            words,
            contains(stem),
            reason: '${token.answer} / $stem / ${question.sentence}',
          );
          final entry = byWord[stem]!;
          final score =
              entry.officialGrade * 100 +
              entry.syllableCount * 10 +
              (entry.hasComplexVowel ? 3 : 0) +
              (entry.hasFinalConsonant ? 1 : 0);
          if (score > maxScore) maxScore = score;
        }
        maxSum += maxScore;
      }
      means[level] = maxSum / bank.length;
    }

    expect(means[1]!, lessThan(means[10]!));
    expect(means[10]!, lessThan(means[20]!));
  });

  test('단어 듣고 찾기는 1~5단계마다 그 단계 낱말 20문제다', () async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    for (final level in KoreanDictationLevel.values.take(
      KoreanWordListenBank.wordLevelCount,
    )) {
      final levelWords = entries
          .where((entry) => entry.recommendedLevel == level)
          .where((entry) => RegExp(r'^[가-힣]+$').hasMatch(entry.word))
          .map((entry) => entry.word)
          .toSet();
      final bank = KoreanWordListenBank.build(entries, level);
      final knownWords = entries.map((entry) => entry.word).toSet();
      expect(bank, hasLength(KoreanWordListenBank.questionsPerLevel));
      final answers = <String>{};
      for (final question in bank) {
        expect(question.levelNumber, level.number);
        expect(answers.add(question.answer), isTrue);
        expect(question.choices.first, question.answer);
        expect(question.choices.toSet(), hasLength(question.choices.length));
        for (final choice in question.choices) {
          expect(
            _addedAwkwardBatchim(question.answer, choice, knownWords),
            isFalse,
            reason: '${question.answer} -> $choice',
          );
        }
        if (level.number < 5) {
          expect(question.choices, hasLength(4));
          expect(levelWords, containsAll(question.choices));
        } else {
          expect(
            question.choices,
            hasLength(KoreanEojeol.panelCount(level.number)),
          );
          final real = question.choices.where(levelWords.contains);
          expect(real, hasLength(2));
        }
      }
    }
  });
}

const _connectives = {'보고', '찾고', '가지고', '놓고'};

bool _addedAwkwardBatchim(String answer, String choice, [Set<String>? words]) {
  if (words != null) {
    if (words.contains(choice)) return false;
    final stem = KoreanSentenceDictationBank.vocabularyStem(choice);
    if (stem == null || words.contains(stem)) return false;
  }
  const awkward = {2, 3, 5, 6, 9, 10, 11, 12, 13, 14, 15, 18};
  final answerRunes = answer.runes.toList();
  final choiceRunes = choice.runes.toList();
  if (answerRunes.length != choiceRunes.length) return false;
  for (var i = 0; i < choiceRunes.length; i++) {
    final rune = choiceRunes[i];
    if (rune < 0xAC00 || rune > 0xAC00 + 11171) continue;
    final jong = (rune - 0xAC00) % 28;
    if (!awkward.contains(jong)) continue;
    final source = answerRunes[i];
    if (source < 0xAC00 || source > 0xAC00 + 11171) return true;
    if ((source - 0xAC00) % 28 != jong) return true;
  }
  return false;
}
