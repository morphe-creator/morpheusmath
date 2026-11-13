import 'package:flutter_test/flutter_test.dart';

import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_dictation_generated_bank.dart';

KoreanFoundationVocabularyEntry entry({
  required String word,
  required int officialGrade,
  required int syllableCount,
  required bool hasFinalConsonant,
  required bool hasComplexVowel,
  required String partOfSpeech,
}) {
  return KoreanFoundationVocabularyEntry(
    id: word,
    officialGrade: officialGrade,
    word: word,
    meaning: '',
    partOfSpeech: partOfSpeech,
    syllableCount: syllableCount,
    hasFinalConsonant: hasFinalConsonant,
    hasComplexVowel: hasComplexVowel,
    difficultyBand: 'L1',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('basic syllables are assigned to the first dictation level', () {
    final item = entry(
      word: '가',
      officialGrade: 1,
      syllableCount: 1,
      hasFinalConsonant: false,
      hasComplexVowel: false,
      partOfSpeech: '명사',
    );

    expect(item.recommendedLevel, KoreanDictationLevel.syllable);
    expect(item.isBasicDictationCandidate, isTrue);
  });

  test('official grade prevents an advanced word from entering level one', () {
    final item = entry(
      word: '값',
      officialGrade: 3,
      syllableCount: 1,
      hasFinalConsonant: true,
      hasComplexVowel: false,
      partOfSpeech: '명사',
    );

    expect(item.recommendedLevel.index, greaterThanOrEqualTo(2));
  });

  test('longer vocabulary is available from level seven', () {
    final item = entry(
      word: '어린이집',
      officialGrade: 3,
      syllableCount: 4,
      hasFinalConsonant: true,
      hasComplexVowel: false,
      partOfSpeech: '명사',
    );

    expect(item.recommendedLevel, KoreanDictationLevel.wordInPhrase);
  });

  test('part of speech matching supports compound dictionary tags', () {
    final item = entry(
      word: '좋다',
      officialGrade: 1,
      syllableCount: 2,
      hasFinalConsonant: false,
      hasComplexVowel: false,
      partOfSpeech: '형용사/동사',
    );

    expect(item.hasPartOfSpeech('형용사'), isTrue);
    expect(item.hasPartOfSpeech('명사'), isFalse);
  });

  test('generated checkpoint bank uses official vocabulary entries', () async {
    final bank = await KoreanDictationGeneratedBank.load();
    expect(bank, isNotEmpty);
    expect(bank.map((question) => question.levelNumber).toSet(),
        containsAll(<int>[15, 23, 29]));
    expect(bank.where((question) => question.levelNumber == 15), hasLength(10));
    expect(bank.where((question) => question.levelNumber == 23), hasLength(10));
    expect(bank.where((question) => question.levelNumber == 29), hasLength(10));
    for (final question in bank) {
      for (final token in question.tokens) {
        expect(token.choices, hasLength(4));
        expect(token.choices.toSet(), hasLength(4));
        expect(token.choices, contains(token.answer));
      }
    }
  });
}
