import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';

void main() {
  group('AiProblemBankUtils.hasBankData', () {
    test('title_ko는 good·bad가 모두 있을 때만 true', () {
      expect(
        AiProblemBankUtils.hasBankData('title_ko', {
          'good': [{'title': 'a', 'reason': 'r'}],
          'bad': [],
        }),
        isFalse,
      );
      expect(
        AiProblemBankUtils.hasBankData('title_ko', {
          'good': [{'title': 'a', 'reason': 'r'}],
          'bad': [{'title': 'b', 'reason': 'r'}],
        }),
        isTrue,
      );
    });

    test('title_en도 questions가 있으면 true', () {
      expect(
        AiProblemBankUtils.hasBankData('title_en', {
          'questions': [
            {'question': 'q', 'options': ['a'], 'correctIndex': 0},
          ],
        }),
        isTrue,
      );
    });

    test('writing_card는 4개 이상일 때만 true', () {
      expect(
        AiProblemBankUtils.hasBankData('writing_card', [
          {'question': 'q1'},
          {'question': 'q2'},
        ]),
        isFalse,
      );
      expect(
        AiProblemBankUtils.hasBankData('writing_card', [
          {'question': 'q1'},
          {'question': 'q2'},
          {'question': 'q3'},
          {'question': 'q4'},
        ]),
        isTrue,
      );
    });
  });
}