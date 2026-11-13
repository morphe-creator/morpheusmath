import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/data/cloze_surface_form.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';

void main() {
  group('ClozeSurfaceForm', () {
    test('third singular surface form', () {
      const forms = VerbForms(base: 'interest', thirdSingular: 'interests');
      const agreement = VerbAgreement(
        tense: 'present',
        person: 'third',
        number: 'singular',
      );
      expect(
        ClozeSurfaceForm.surface(
          lemma: 'interest',
          forms: forms,
          agreement: agreement,
        ),
        'interests',
      );
    });

    test('agreement hint for missing -s', () {
      const forms = VerbForms(base: 'interest', thirdSingular: 'interests');
      const agreement = VerbAgreement(
        tense: 'present',
        person: 'third',
        number: 'singular',
      );
      final hint = ClozeSurfaceForm.agreementHint(
        typed: 'interest',
        correct: 'interests',
        forms: forms,
        agreement: agreement,
      );
      expect(hint, contains('interests'));
    });

    test('matches answer ignores case', () {
      expect(ClozeSurfaceForm.matchesAnswer('Interests', 'interests'), isTrue);
    });

    test('adjective participle surface uses past form', () {
      const forms = VerbForms(base: 'excite', past: 'excited');
      const agreement = VerbAgreement(
        wordClass: 'adjective',
        usage: 'participle',
        tense: 'present',
        person: 'third',
        number: 'plural',
      );
      expect(
        ClozeSurfaceForm.surface(
          lemma: 'excited',
          forms: forms,
          agreement: agreement,
        ),
        'excited',
      );
    });

    test('will + blank requires base form, not third singular', () {
      const cloze = WordClozeData(
        sentence: 'He will _____ home after the school festival ends.',
        blankForm: 'return',
        exampleKo: '…',
        // 잘못된 agreement (과거 데이터 오류 시뮬레이션)
        agreement: VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'singular',
          usage: 'finite',
        ),
        verbForms: VerbForms(
          base: 'return',
          thirdSingular: 'returns',
          past: 'returned',
        ),
      );
      expect(
        ClozeSurfaceForm.surfaceForTarget(
          lemma: 'return',
          essentialLemma: 'return',
          cloze: cloze,
        ),
        'return',
      );
    });

    test('will + blank: typing returns gets modal hint', () {
      const forms = VerbForms(
        base: 'return',
        thirdSingular: 'returns',
        past: 'returned',
      );
      final hint = ClozeSurfaceForm.agreementHint(
        typed: 'returns',
        correct: 'return',
        forms: forms,
        agreement: const VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'singular',
        ),
        sentence: 'He will _____ home after the school festival ends.',
      );
      expect(hint, isNotNull);
      expect(hint, contains('return'));
    });

    test('to-infinitive forces base even if agreement says 3sg', () {
      const cloze = WordClozeData(
        sentence: 'The town decided to _____ the bridge after the flood.',
        blankForm: 'rebuild',
        exampleKo: '…',
        agreement: VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'singular',
        ),
        verbForms: VerbForms(
          base: 'rebuild',
          thirdSingular: 'rebuilds',
          past: 'rebuilt',
        ),
      );
      expect(
        ClozeSurfaceForm.surfaceForTarget(
          lemma: 'rebuild',
          essentialLemma: 'rebuild',
          cloze: cloze,
        ),
        'rebuild',
      );
    });

    test('did + bare infinitive forces base, not past', () {
      const cloze = WordClozeData(
        sentence: 'How did she _____ to the surprising news?',
        blankForm: 'react',
        exampleKo: '…',
        agreement: VerbAgreement(
          tense: 'past',
          person: 'third',
          number: 'singular',
        ),
        verbForms: VerbForms(
          base: 'react',
          thirdSingular: 'reacts',
          past: 'reacted',
        ),
      );
      expect(
        ClozeSurfaceForm.surfaceForTarget(
          lemma: 'react',
          essentialLemma: 'react',
          cloze: cloze,
        ),
        'react',
      );
    });

    test('finite 3sg present still uses -s form', () {
      const cloze = WordClozeData(
        sentence: 'Space travel _____ many students.',
        blankForm: 'interests',
        exampleKo: '…',
        agreement: VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'singular',
        ),
        verbForms: VerbForms(
          base: 'interest',
          thirdSingular: 'interests',
          past: 'interested',
        ),
      );
      expect(
        ClozeSurfaceForm.surfaceForTarget(
          lemma: 'interest',
          essentialLemma: 'interest',
          cloze: cloze,
        ),
        'interests',
      );
    });

    test('synonym follows blank morph slot (base after will)', () {
      const cloze = WordClozeData(
        sentence: 'He will _____ home soon.',
        blankForm: 'return',
        exampleKo: '…',
        agreement: VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'singular',
        ),
        verbForms: VerbForms(
          base: 'return',
          thirdSingular: 'returns',
          past: 'returned',
        ),
      );
      expect(
        ClozeSurfaceForm.surfaceForTarget(
          lemma: 'leave',
          essentialLemma: 'return',
          cloze: cloze,
        ),
        'leave',
      );
    });

    test('essential blank_form used when no modal context', () {
      const cloze = WordClozeData(
        sentence: 'They _____ the old windows with new ones.',
        blankForm: 'replaced',
        exampleKo: '…',
        agreement: VerbAgreement(
          tense: 'past',
          person: 'third',
          number: 'plural',
        ),
        verbForms: VerbForms(
          base: 'replace',
          thirdSingular: 'replaces',
          past: 'replaced',
        ),
      );
      expect(
        ClozeSurfaceForm.surfaceForTarget(
          lemma: 'replace',
          essentialLemma: 'replace',
          cloze: cloze,
        ),
        'replaced',
      );
    });
  });
}
