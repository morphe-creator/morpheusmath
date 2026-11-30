import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/prep_adverb_contrast.dart';

void main() {
  group('PrepAdverbContrastGuide', () {
    test('core text explains object vs no object', () {
      expect(PrepAdverbContrastGuide.coreSummaryKo, contains('명사'));
      expect(PrepAdverbContrastGuide.coreBodyKo, contains('전치사'));
      expect(PrepAdverbContrastGuide.coreBodyKo, contains('부사'));
      expect(PrepAdverbContrastGuide.coreBodyKo, contains('The cat is in the box.'));
      expect(PrepAdverbContrastGuide.coreBodyKo, contains('Please come in.'));
    });

    test('covers banked preposition-adverb overlap lemmas', () {
      const must = [
        'up',
        'down',
        'in',
        'out',
        'on',
        'off',
        'over',
        'through',
        'before',
        'after',
        'around',
        'inside',
        'outside',
        'near',
        'past',
        'since',
        'along',
        'across',
        'behind',
        'below',
        'above',
        'about',
        'by',
        'under',
        'toward',
        'towards',
        'instead',
        'instead of',
        'out of',
      ];
      for (final lemma in must) {
        expect(
          PrepAdverbContrastGuide.isOverlapLemma(lemma),
          isTrue,
          reason: 'missing $lemma',
        );
      }
      expect(PrepAdverbContrastGuide.overlapLemmas.length, greaterThanOrEqualTo(must.length));
    });

    test('in contrast compares prep object with adverb alone', () {
      final c = PrepAdverbContrastGuide.contrastFor('IN')!;
      expect(c.prepExampleEn.toLowerCase(), contains('in the box'));
      expect(c.advExampleEn.toLowerCase(), contains('come in'));
      expect(c.tipKo, contains('명사'));
      expect(c.studyNoteKo, contains('전치사'));
      expect(c.studyNoteKo, contains('부사'));
    });

    test('instead and instead of are distinguished', () {
      final adv = PrepAdverbContrastGuide.contrastFor('instead')!;
      final prep = PrepAdverbContrastGuide.contrastFor('instead of')!;
      expect(adv.tipKo, contains('instead of'));
      expect(prep.prepExampleEn.toLowerCase(), contains('instead of coffee'));
      expect(prep.advExampleEn.toLowerCase(), contains('instead.'));
    });

    test('objectAfterBlank reads a noun phrase after the gap', () {
      expect(
        PrepAdverbContrastGuide.objectAfterBlank(
          'My lost earbud was hiding _____ the sofa like a shy ninja.',
        ),
        'the sofa',
      );
      expect(
        PrepAdverbContrastGuide.objectAfterBlank(
          'The cat ran _____ the tree.',
        ),
        'the tree',
      );
      expect(
        PrepAdverbContrastGuide.objectAfterBlank('Please come _____.'),
        isNull,
      );
      expect(PrepAdverbContrastGuide.objectAfterBlank('no blank here'), isNull);
    });

    test('question hint for cloze names the object and preposition use', () {
      final hint = PrepAdverbContrastGuide.questionHint(
        lemma: 'in',
        pos: 'preposition',
        clozeSentence:
            'My lost earbud was hiding _____ the sofa like a shy ninja.',
      );
      expect(hint, isNotNull);
      expect(hint, contains('전치사'));
      expect(hint, contains('the sofa'));
      expect(hint, isNot(contains('정답')));
    });

    test('question hint for adverb meaning quiz mentions standing alone', () {
      final hint = PrepAdverbContrastGuide.questionHint(
        lemma: 'instead',
        pos: 'adverb',
      );
      expect(hint, contains('부사'));
      expect(hint, contains('명사'));
    });

    test('explanation says why a form is a preposition or adverb', () {
      final prep = PrepAdverbContrastGuide.explanation(
        lemma: 'up',
        pos: 'preposition',
        clozeSentence: 'The cat ran _____ the tree.',
      )!;
      expect(prep, contains('전치사'));
      expect(prep, contains('the tree'));
      expect(prep, contains('stand up'));

      final adv = PrepAdverbContrastGuide.explanation(
        lemma: 'instead',
        pos: 'adverb',
      )!;
      expect(adv, contains('부사'));
      expect(adv, contains('instead of'));
    });
  });

  test('elementary prep/adv themes include a concept intro', () {
    final file = File('assets/words/elementary_words.json');
    expect(file.existsSync(), isTrue);
    final root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final themes = (root['themes'] as List).cast<Map<String, dynamic>>();

    Map<String, dynamic> theme(String id) =>
        themes.firstWhere((t) => t['id'] == id);

    final prep = theme('elementary_prep_01');
    final adv = theme('elementary_adv_01');
    expect(prep['concept_intro'], isA<Map>());
    expect(adv['concept_intro'], isA<Map>());
    expect(
      (prep['concept_intro'] as Map)['note_ko'] as String,
      contains('명사'),
    );
    expect(
      (adv['concept_intro'] as Map)['note_ko'] as String,
      contains('부사'),
    );

    // 초등 전치사 겹침 단어의 뜻은 전치사답게 '~' 표시를 쓴다.
    final words = (prep['words'] as List).cast<Map<String, dynamic>>();
    String ko(String en) => words
        .firstWhere((w) => (w['en'] as String).toLowerCase() == en)['ko']
        as String;
    expect(ko('up'), startsWith('~'));
    expect(ko('down'), startsWith('~'));
    expect(ko('up'), isNot(equals('위로')));
    expect(ko('down'), isNot(equals('아래로')));
  });

  test('middle preposition file has a shared concept intro', () {
    final file = File('assets/words/middle_prepositions.json');
    expect(file.existsSync(), isTrue);
    final root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    expect(root['concept_intro'], isA<Map>());
    final note = (root['concept_intro'] as Map)['note_ko'] as String;
    expect(note, contains('전치사'));
    expect(note, contains('부사'));
    expect(note, contains('명사'));

    // about의 전치사 뜻에 부사 '대략'을 섞지 않는다.
    final themes = (root['themes'] as List).cast<Map<String, dynamic>>();
    for (final t in themes) {
      for (final w in (t['words'] as List).cast<Map<String, dynamic>>()) {
        if ((w['en'] as String).toLowerCase() == 'about') {
          expect(w['ko'] as String, isNot(contains('대략')));
        }
        if ((w['en'] as String).toLowerCase() == 'around') {
          expect(w['ko'] as String, isNot(contains('여기저기')));
        }
      }
    }
  });
}
