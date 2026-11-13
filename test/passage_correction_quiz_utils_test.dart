import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/passage_correction_quiz_utils.dart';

void main() {
  group('PassageCorrectionQuizUtils', () {
    test('scoreAnswer — 3개 중 2개 맞으면 부분점수', () {
      final question = {
        '_isDescriptive': true,
        'corrections': [
          {'label': 'a', 'correctWord': 'shows'},
          {'label': 'd', 'correctWord': 'their'},
          {'label': 'e', 'correctWord': 'occurred'},
        ],
      };

      final scored = PassageCorrectionQuizUtils.scoreAnswer(question, [
        (label: 'a', word: 'shows'),
        (label: 'd', word: 'they'),
        (label: 'e', word: 'occurred'),
      ]);

      expect(scored.earned, 2);
      expect(scored.max, 3);
      expect(scored.isFullyCorrect, isFalse);
    });

    test('scoreAnswer — 전부 맞으면 만점', () {
      final question = {
        'corrections': [
          {'label': 'a', 'correctWord': 'shows'},
          {'label': 'b', 'correctWord': 'have'},
          {'label': 'c', 'correctWord': 'quickly'},
        ],
      };

      final scored = PassageCorrectionQuizUtils.scoreAnswer(question, [
        (label: 'A', word: 'Shows'),
        (label: 'b', word: 'have'),
        (label: 'c', word: 'quickly'),
      ]);

      expect(scored.earned, 3);
      expect(scored.isFullyCorrect, isTrue);
    });

    test('buildFromVocabBank — 원문 동일어를 틀린 부분으로 쓰지 않음', () {
      final sentences = [
        'The research shows that exercise improves mental health significantly over time.',
        'Scientists have discovered new methods to measure brain activity more accurately.',
        'Regular practice helps students develop stronger critical thinking skills quickly.',
        'Many educators believe that personalized learning transforms classroom outcomes today.',
        'Recent studies indicate that sleep quality affects academic performance in adolescents.',
      ];
      final bank = {
        'sentenceVariants': [
          {
            'sentenceIndex': 0,
            'targetWord': 'exercise',
            'original': sentences[0],
            'variants': [
              {
                'replacementWord': 'exercise',
                'originalWord': 'exercise',
                'replacementType': 'antonym',
                'contextuallyAppropriate': false,
                'sentence': sentences[0],
              },
              {
                'replacementWord': 'inactivity',
                'originalWord': 'exercise',
                'replacementType': 'antonym',
                'contextuallyAppropriate': false,
                'sentence': sentences[0].replaceAll('exercise', 'inactivity'),
              },
              {
                'replacementWord': 'exercisex',
                'originalWord': 'exercise',
                'replacementType': 'synonym',
                'contextuallyAppropriate': true,
                'sentence': sentences[0].replaceAll('exercise', 'exercisex'),
              },
            ],
          },
          {
            'sentenceIndex': 1,
            'targetWord': 'discovered',
            'original': sentences[1],
            'variants': [
              {
                'replacementWord': 'ignored',
                'originalWord': 'discovered',
                'replacementType': 'antonym',
                'contextuallyAppropriate': false,
                'sentence': sentences[1].replaceAll('discovered', 'ignored'),
              },
              {
                'replacementWord': 'found',
                'originalWord': 'discovered',
                'replacementType': 'synonym',
                'contextuallyAppropriate': true,
                'sentence': sentences[1].replaceAll('discovered', 'found'),
              },
            ],
          },
          {
            'sentenceIndex': 2,
            'targetWord': 'practice',
            'original': sentences[2],
            'variants': [
              {
                'replacementWord': 'neglect',
                'originalWord': 'practice',
                'replacementType': 'antonym',
                'contextuallyAppropriate': false,
                'sentence': sentences[2].replaceAll('practice', 'neglect'),
              },
              {
                'replacementWord': 'practicex',
                'originalWord': 'practice',
                'replacementType': 'synonym',
                'contextuallyAppropriate': true,
                'sentence': sentences[2].replaceAll('practice', 'practicex'),
              },
            ],
          },
        ],
      };

      final q = PassageCorrectionQuizUtils.buildFromVocabBank(sentences, bank);
      expect(q, isNotNull);

      final wrongParts = (q!['parts'] as List)
          .cast<Map>()
          .where((p) => p['isWrong'] == true);
      expect(wrongParts, isNotEmpty);
      for (final part in wrongParts) {
        final wrong = (part['word'] ?? '').toString().toLowerCase();
        final correct = (part['correctWord'] ?? '').toString().toLowerCase();
        expect(wrong, isNot(equals(correct)));
      }
    });

    test('buildFromGrammarPool — pool 3개 이상이면 문항 생성', () {
      final sentences = [
        'The results show clear evidence of change.',
        'Researchers have found that the data indicates growth.',
        'They quickly adapted to the new environment.',
        'This approach helps students learn more effectively.',
        'Many experts believe the trend will continue rapidly.',
        'Students often struggle with complex grammar patterns.',
      ];
      final pool = [
        {
          'sentenceIndex': 0,
          'wrongSentence': 'The results shows clear evidence of change.',
          'correctPhrase': 'show',
          'errorPhrase': 'shows',
        },
        {
          'sentenceIndex': 1,
          'wrongSentence': 'Researchers has found that the data indicates growth.',
          'correctPhrase': 'have',
          'errorPhrase': 'has',
        },
        {
          'sentenceIndex': 2,
          'wrongSentence': 'They quick adapted to the new environment.',
          'correctPhrase': 'quickly',
          'errorPhrase': 'quick',
        },
      ];

      final q = PassageCorrectionQuizUtils.buildFromGrammarPool(sentences, pool);
      expect(q, isNotNull);
      expect(q!['parts'], isA<List>());
      expect((q['parts'] as List).length, greaterThanOrEqualTo(5));
      expect((q['corrections'] as List).length, 3);
      expect(PassageCorrectionQuizUtils.isDescriptiveQuestion(q), isTrue);
    });
  });
}