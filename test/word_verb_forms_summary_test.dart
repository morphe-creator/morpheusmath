import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_verb_forms_summary.dart';

void main() {
  group('WordVerbFormsSummary', () {
    test('parts lists present past participle', () {
      const forms = VerbForms(
        base: 'comfort',
        past: 'comforted',
        presentParticiple: 'comforting',
        pastParticiple: 'comforted',
      );
      final parts = WordVerbFormsSummary.parts(forms);
      expect(parts.map((p) => p.label).toList(), ['현재', '과거', '분사']);
      expect(parts[0].form, 'comfort');
      expect(parts[1].form, 'comforted');
      expect(parts[2].form, 'comforting/comforted');
    });

    test('enrich fills missing participles for prefix verbs', () {
      const forms = VerbForms(
        base: 'combine',
        thirdSingular: 'combines',
        past: 'combined',
      );
      final enriched = WordVerbFormsSummary.enrich(forms);
      expect(enriched.past, 'combined');
      expect(enriched.presentParticiple, 'combining');
      expect(enriched.pastParticiple, 'combined');

      final parts = WordVerbFormsSummary.parts(forms);
      expect(parts.length, 3);
      expect(parts[2].form, 'combining/combined');
    });

    test('formsForDisplay uses word pos when groups exist', () {
      const word = WordEntry(en: 'go', ko: '가다', pos: 'verb');
      final forms = WordVerbFormsSummary.formsForDisplay(word: word);
      expect(forms?.base, 'go');
      expect(forms?.past, 'goed');
      expect(forms?.presentParticiple, 'going');
    });

    test('formsForDisplay uses cloze verb_forms for middle verbs', () {
      const word = WordEntry(en: 'combine', ko: '결합하다', pos: 'verb');
      final cloze = WordClozeData(
        sentence: 'Farmers _____ milk.',
        blankForm: 'combine',
        exampleKo: '',
        agreement: VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'plural',
          wordClass: 'verb',
        ),
        verbForms: VerbForms(
          base: 'combine',
          past: 'combined',
        ),
      );
      final forms = WordVerbFormsSummary.formsForDisplay(
        word: word,
        cloze: cloze,
      );
      expect(forms?.presentParticiple, 'combining');
    });

    test('formsForDisplay returns null for nouns', () {
      const word = WordEntry(en: 'comfort', ko: '편안함', pos: 'noun');
      final cloze = WordClozeData(
        sentence: 'Warm tea brings _____.',
        blankForm: 'comfort',
        exampleKo: '',
        agreement: VerbAgreement(
          tense: 'present',
          person: 'third',
          number: 'singular',
          wordClass: 'adjective',
        ),
        verbForms: const VerbForms(base: 'comfort', past: 'comfort'),
      );
      expect(
        WordVerbFormsSummary.formsForDisplay(word: word, cloze: cloze),
        isNull,
      );
    });
  });
}