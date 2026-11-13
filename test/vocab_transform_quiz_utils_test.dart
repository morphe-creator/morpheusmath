import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';

void main() {
  group('VocabTransformQuizUtils', () {
    Map<String, dynamic> sampleEntry({
      String targetWord = 'important',
      String sentence =
          'This is an important decision for our future and community.',
      List<Map<String, dynamic>>? variants,
    }) {
      return {
        'sentenceIndex': 0,
        'targetWord': targetWord,
        'original': sentence,
        'variants': variants ??
            [
              {
                'replacementWord': 'important',
                'originalWord': 'important',
                'replacementType': 'antonym',
                'contextuallyAppropriate': false,
                'sentence': sentence,
              },
              {
                'replacementWord': 'crucial',
                'originalWord': 'important',
                'replacementType': 'synonym',
                'contextuallyAppropriate': true,
                'sentence':
                    'This is an crucial decision for our future and community.',
              },
              {
                'replacementWord': 'trivial',
                'originalWord': 'important',
                'replacementType': 'antonym',
                'contextuallyAppropriate': false,
                'sentence':
                    'This is an trivial decision for our future and community.',
              },
            ],
      };
    }

    test('sanitizeSentenceEntry — 원문과 동일한 교체어는 항상 적절', () {
      final sanitized = VocabTransformQuizUtils.sanitizeSentenceEntry(
        sampleEntry(),
        'This is an important decision for our future and community.',
      );
      final variants = (sanitized['variants'] as List).cast<Map>();

      final sameWord = variants.firstWhere(
        (v) => (v['replacementWord'] as String).toLowerCase() == 'important',
      );
      expect(sameWord['replacementType'], 'original');
      expect(sameWord['contextuallyAppropriate'], isTrue);
      expect(
        VocabTransformQuizUtils.isAntonymVariant(sameWord, 'important'),
        isFalse,
      );
      expect(
        VocabTransformQuizUtils.isAppropriateVariant(sameWord, 'important'),
        isTrue,
      );
    });

    test('sanitizeSentenceEntry — contextuallyAppropriate 누락 시 유의어로 간주', () {
      final sanitized = VocabTransformQuizUtils.sanitizeSentenceEntry(
        {
          'sentenceIndex': 0,
          'targetWord': 'rapid',
          'original':
              'The rapid growth of technology changes how students learn today.',
          'variants': [
            {
              'replacementWord': 'swift',
              'originalWord': 'rapid',
              'replacementType': 'synonym',
              'sentence':
                  'The swift growth of technology changes how students learn today.',
            },
            {
              'replacementWord': 'slow',
              'originalWord': 'rapid',
              'replacementType': 'antonym',
              'contextuallyAppropriate': false,
              'sentence':
                  'The slow growth of technology changes how students learn today.',
            },
          ],
        },
        'The rapid growth of technology changes how students learn today.',
      );
      final missingFlag = (sanitized['variants'] as List)
          .cast<Map>()
          .firstWhere((v) => v['replacementWord'] == 'swift');

      expect(missingFlag['contextuallyAppropriate'], isTrue);
      expect(
        VocabTransformQuizUtils.isAntonymVariant(missingFlag, 'rapid'),
        isFalse,
      );
    });

    test('buildQuestions — 정답(함정)에 원문 동일어가 선택되지 않음', () {
      final sentences = [
        'The research shows that exercise improves mental health significantly over time.',
        'Scientists have discovered new methods to measure brain activity more accurately.',
        'Regular practice helps students develop stronger critical thinking skills quickly.',
        'Many educators believe that personalized learning transforms classroom outcomes today.',
        'Recent studies indicate that sleep quality affects academic performance in adolescents.',
        'Teachers often encourage collaboration to build confidence among young learners effectively.',
      ];

      Map<String, dynamic> entryFor(
        int index,
        String target,
        String antonym,
      ) {
        final sentence = sentences[index];
        return {
          'sentenceIndex': index,
          'targetWord': target,
          'original': sentence,
          'variants': [
            {
              'replacementWord': target,
              'originalWord': target,
              'replacementType': 'antonym',
              'contextuallyAppropriate': false,
              'sentence': sentence,
            },
            {
              'replacementWord': antonym,
              'originalWord': target,
              'replacementType': 'antonym',
              'contextuallyAppropriate': false,
              'sentence': sentence.replaceAll(target, antonym),
            },
            {
              'replacementWord': '${target}x',
              'originalWord': target,
              'replacementType': 'synonym',
              'contextuallyAppropriate': true,
              'sentence': sentence.replaceAll(target, '${target}x'),
            },
          ],
        };
      }

      final bank = {
        'sentenceVariants': [
          entryFor(0, 'exercise', 'inactivity'),
          entryFor(1, 'discovered', 'ignored'),
          entryFor(2, 'practice', 'neglect'),
          entryFor(3, 'learning', 'ignorance'),
          entryFor(4, 'sleep', 'wakefulness'),
          entryFor(5, 'collaboration', 'isolation'),
        ],
      };

      final questions = VocabTransformQuizUtils.buildQuestions(
        sentences,
        bank,
        maxCount: 3,
        random: Random(7),
      );

      expect(questions, isNotEmpty);

      for (final q in questions) {
        final trapPos = q['correctIndex'] as int;
        final explanation = q['explanation'] as String;
        final trapMarker = VocabTransformQuizUtils.markers[trapPos];
        final trapMatch = RegExp(
          '밑줄 $trapMarker "([^"]+)"\\(원문: ([^)]+)\\)',
        ).firstMatch(explanation);
        expect(trapMatch, isNotNull, reason: explanation);

        final trapWord = trapMatch!.group(1)!;
        final originalWord = trapMatch.group(2)!;
        expect(
          trapWord.toLowerCase(),
          isNot(equals(originalWord.toLowerCase())),
          reason: '함정 밑줄이 원문과 동일하면 안 됨: $explanation',
        );
      }
    });

    test('parseSentenceVariants — 동일어 반의어 오표기를 정규화', () {
      final raw = '''
{
  "sentences": [
    {
      "sentenceIndex": 0,
      "original": "Students gain valuable experience through consistent daily practice sessions.",
      "targetWord": "valuable",
      "variants": [
        {
          "replacementWord": "valuable",
          "originalWord": "valuable",
          "replacementType": "antonym",
          "contextuallyAppropriate": false
        },
        {
          "replacementWord": "worthless",
          "originalWord": "valuable",
          "replacementType": "antonym",
          "contextuallyAppropriate": false,
          "sentence": "Students gain worthless experience through consistent daily practice sessions."
        },
        {
          "replacementWord": "useful",
          "originalWord": "valuable",
          "replacementType": "synonym",
          "contextuallyAppropriate": true,
          "sentence": "Students gain useful experience through consistent daily practice sessions."
        }
      ]
    }
  ]
}
''';

      final parsed = VocabTransformQuizUtils.parseSentenceVariants(raw);
      expect(parsed, hasLength(1));

      final variants = (parsed.first['variants'] as List).cast<Map>();
      final sameWord = variants.firstWhere((v) => v['replacementWord'] == 'valuable');
      expect(sameWord['replacementType'], 'original');
      expect(sameWord['contextuallyAppropriate'], isTrue);
    });
  });
}