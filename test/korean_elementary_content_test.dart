import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

void main() {
  test('3단계 낱말찾기는 네 개의 발음 유사 보기와 쉬운 설명을 사용한다', () {
    final questions = KoreanElementaryGrammar.randomWordChoices(
      count: 30,
      phoneticChoices: true,
    );

    for (final question in questions) {
      expect(question.choices, hasLength(4), reason: question.id);
      expect(question.choices.toSet(), hasLength(4), reason: question.id);
      expect(question.choices, contains(question.answer), reason: question.id);
      if (question.simpleLabel.isNotEmpty) {
        expect(
          question.simpleLabel,
          isNot(contains(RegExp(r'[\u3400-\u9FFF]'))),
        );
      }
    }
  });

  test('1단계 낱말찾기는 전용 생활 낱말 문제은행을 사용한다', () {
    final questions = KoreanElementaryGrammar.randomWordChoices(
      count: 30,
      preschool: true,
    );

    expect(questions, hasLength(30));
    for (final question in questions) {
      expect(question.id, startsWith('PWORD-'));
      expect(question.choices, hasLength(3));
      expect(question.choices, contains(question.answer));
      expect(question.objectLabel.length, lessThanOrEqualTo(24));
    }
  });
}
