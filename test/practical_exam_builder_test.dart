import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/ai_bank_question_resolver.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/practical_exam_builder.dart';

void main() {
  group('PracticalExamBuilder', () {
    test('title_ko good/bad 뱅크에서 실전 시험 문항 생성', () {
      final passage = EnglishPassage(
        id: 'p1',
        title: 'Test',
        text:
            'One two three four. Five six seven eight. Nine ten eleven twelve.',
        aiProblemBanks: {
          'title_ko': {
            'good': [
              {'title': 'Good Title A', 'reason': 'r1'},
              {'title': 'Good Title B', 'reason': 'r2'},
            ],
            'bad': [
              {'title': 'Bad 1', 'reason': 'b1'},
              {'title': 'Bad 2', 'reason': 'b2'},
              {'title': 'Bad 3', 'reason': 'b3'},
              {'title': 'Bad 4', 'reason': 'b4'},
            ],
          },
        },
      );

      final questions = PracticalExamBuilder.build(
        passages: [passage],
        totalQuestions: 3,
        random: Random(1),
      );

      expect(questions, isNotEmpty);
      expect(questions.first['_compositeType'], 'title_ko');
      expect(questions.first['options'], hasLength(5));
    });

    test('content_ko correct/incorrect 뱅크에서 문항 생성', () {
      final passage = EnglishPassage(
        id: 'p2',
        title: 'Content',
        text: 'Alpha beta gamma delta. Epsilon zeta eta theta.',
        aiProblemBanks: {
          'content_ko': {
            'correct': [
              {'text': '알파는 베타다', 'explanation': 'ok'},
            ],
            'incorrect': [
              {'text': '알파는 오메가다', 'explanation': 'no'},
              {'text': '감마는 델타다', 'explanation': 'no2'},
              {'text': '세타는 이타다', 'explanation': 'no3'},
              {'text': '카파는 람다다', 'explanation': 'no4'},
            ],
          },
        },
      );

      final resolved = AiBankQuestionResolver.resolvedQuestions(
        'content_ko',
        passage.aiProblemBanks!['content_ko'],
      );
      expect(resolved, isNotEmpty);

      final questions = PracticalExamBuilder.build(
        passages: [passage],
        totalQuestions: 2,
        random: Random(2),
      );
      expect(questions, isNotEmpty);
    });
  });
}