import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/grammar_complain_utils.dart';

void main() {
  group('GrammarComplainUtils', () {
    test('removeLinkedData는 trap 키에 맞는 pool·캐시 제거', () {
      final bank = {
        'pool': [
          {
            'sentenceIndex': 2,
            'wrongSentence': 'He go to school.',
            'errorPhrase': 'go',
            'correctPhrase': 'goes',
          },
          {
            'sentenceIndex': 3,
            'wrongSentence': 'They was happy.',
            'errorPhrase': 'was',
            'correctPhrase': 'were',
          },
        ],
        'questions': [
          {
            'trapSentenceIndex': 2,
            'wrongSentence': 'He go to school.',
            'displayPassage': 'passage A',
          },
        ],
      };
      final question = {
        'trapSentenceIndex': 2,
        'wrongSentence': 'He go to school.',
        'displayPassage': 'passage A',
      };

      final out = GrammarComplainUtils.removeLinkedData(
        Map<String, dynamic>.from(bank),
        question,
      );

      expect((out['pool'] as List).length, 1);
      expect((out['questions'] as List).length, 0);
    });

    test('parseReviewResponse — fix 액션 파싱', () {
      final review = GrammarComplainUtils.parseReviewResponse('''
{
  "verdict": "user_correct",
  "action": "fix",
  "newCorrectIndex": 1,
  "aiMessage": "②가 정답입니다.",
  "explanation": "수정된 해설",
  "poolItem": {
    "sentenceIndex": 3,
    "wrongSentence": "They was happy.",
    "correctPhrase": "were",
    "errorPhrase": "was",
    "explanation": "수일치"
  }
}
''');

      expect(review, isNotNull);
      expect(review!.action, 'fix');
      expect(review.newCorrectIndex, 1);
      expect(review.poolItem?['sentenceIndex'], 2);
    });
  });
}