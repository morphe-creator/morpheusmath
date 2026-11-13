import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_confusable.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';

void main() {
  group('VerbConjugationConfusable', () {
    test('cut knownMistakes includes cutted', () {
      expect(
        VerbConjugationConfusable.knownMistakes['cut'],
        contains('cutted'),
      );
    });

    test('buildMeaningToFormsMc: 8 options, includes correct triple', () {
      final e = VerbConjugationEntry(
        base: 'cut',
        past: 'cut',
        pastParticiple: 'cut',
        presentParticiple: 'cutting',
        baseKo: '자르다',
        pastKo: '잘랐다',
        ppKo: '자른',
        ingKo: '자르는',
        baseExampleEn: 'Please cut the paper.',
        baseExampleKo: '종이를 자르세요.',
        pastExampleEn: 'She cut the ribbon.',
        pastExampleKo: '리본을 잘랐다.',
        ppExampleEn: 'The paper was cut.',
        ppExampleKo: '종이가 잘렸다.',
      );
      final built = VerbConjugationConfusable.buildMeaningToFormsMc(
        e,
        random: Random(42),
      );
      expect(built.promptMeanings, ['자르다', '잘랐다', '자른']);
      expect(built.correctForms, ['cut', 'cut', 'cut']);
      expect(built.options.length, 8);
      expect(built.options, contains('cut'));
      // 혼동형 중 하나 이상 포함
      final hasConfusable = built.options.any(
        (o) => o != 'cut' && (o.contains('cut') || o.endsWith('ed')),
      );
      expect(hasConfusable, isTrue);
    });

    test('go distractors include goed-style mistakes', () {
      final e = VerbConjugationEntry(
        base: 'go',
        past: 'went',
        pastParticiple: 'gone',
        presentParticiple: 'going',
        baseKo: '가다',
        pastKo: '갔다',
        ppKo: '간',
        ingKo: '가는',
        baseExampleEn: 'I go to school.',
        baseExampleKo: '학교에 간다.',
        pastExampleEn: 'I went home.',
        pastExampleKo: '집에 갔다.',
        ppExampleEn: 'She has gone.',
        ppExampleKo: '그녀는 갔다.',
      );
      final d = VerbConjugationConfusable.englishDistractors(
        e,
        random: Random(1),
        max: 12,
      );
      expect(d, isNot(contains('go')));
      expect(d, isNot(contains('went')));
      expect(d, isNot(contains('gone')));
      expect(
        d.any((x) => x == 'goed' || x == 'wented' || x == 'goned'),
        isTrue,
      );
    });
  });
}
