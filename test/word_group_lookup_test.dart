import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

void main() {
  group('WordTheme.groupFor', () {
    const comfortGroup = WordGroup(
      essentialEn: 'comfort',
      essentialKo: '위로하다',
      synonyms: [
        SynAntEntry(en: 'soothe', ko: '진정시키다', example: ''),
        SynAntEntry(en: 'calm', ko: '차분하게 하다', example: ''),
      ],
      antonyms: [
        SynAntEntry(en: 'worry', ko: '걱정시키다', example: ''),
        SynAntEntry(en: 'annoy', ko: '짜증나게 하다', example: ''),
      ],
      mainExample: 'The warm tea comforted my cold body.',
      difference: '',
    );

    const frightenGroup = WordGroup(
      essentialEn: 'frighten',
      essentialKo: '겁먹게 하다',
      synonyms: [
        SynAntEntry(en: 'scare', ko: '무섭게 하다', example: ''),
      ],
      antonyms: [
        SynAntEntry(en: 'calm', ko: '진정시키다', example: ''),
        SynAntEntry(en: 'comfort', ko: '위로하다', example: ''),
      ],
      mainExample: 'The sudden lightning frightened the children.',
      difference: '',
    );

    final theme = WordTheme(
      id: 'middle_emotion_verbs',
      gradeBand: GradeBand.middle,
      nameKo: '감정동사',
      nameEn: 'Emotion Verbs',
      quizType: WordQuizType.clozeHandwriting,
      words: const [],
      groups: [frightenGroup, comfortGroup],
    );

    test('essential group wins over earlier antonym reference', () {
      final group = theme.groupFor('comfort');
      expect(group?.essentialEn, 'comfort');
      expect(group?.synonyms.first.en, 'soothe');
      expect(group?.antonyms.first.en, 'worry');
    });

    test('essential group wins when word appeared as synonym earlier', () {
      const interestGroup = WordGroup(
        essentialEn: 'interest',
        essentialKo: '흥미를 끌다',
        synonyms: [
          SynAntEntry(en: 'attract', ko: '끌다', example: ''),
        ],
        antonyms: [
          SynAntEntry(en: 'bore', ko: '지루하게 하다', example: ''),
        ],
        mainExample: 'Space travel interests many students.',
        difference: '',
      );
      const boreGroup = WordGroup(
        essentialEn: 'bore',
        essentialKo: '지루하게 하다',
        synonyms: [
          SynAntEntry(en: 'tire', ko: '지치게 하다', example: ''),
          SynAntEntry(en: 'interest', ko: '흥미를 끌다', example: ''),
        ],
        antonyms: const [],
        mainExample: 'The long speech bored the students.',
        difference: '',
      );
      final mixed = WordTheme(
        id: 'test',
        gradeBand: GradeBand.middle,
        nameKo: '테스트',
        nameEn: 'Test',
        words: const [],
        groups: [interestGroup, boreGroup],
        quizType: WordQuizType.clozeHandwriting,
      );
      expect(mixed.groupFor('bore')?.essentialEn, 'bore');
      expect(mixed.groupFor('interest')?.essentialEn, 'interest');
    });
  });
}