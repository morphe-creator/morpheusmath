import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/writing_card_quiz_utils.dart';

void main() {
  group('WritingCardQuizUtils', () {
    test('answersMatch는 대소문자·구두점 무시', () {
      expect(
        WritingCardQuizUtils.answersMatch(
          'What IS occurring in your brain!',
          'what is occurring in your brain',
        ),
        isTrue,
      );
    });

    test('shuffledCardPool은 seed가 같으면 동일 순서', () {
      final correct = ['what', 'is', 'occurring'];
      final distractors = ['are', 'was'];
      final a = WritingCardQuizUtils.shuffledCardPool(
        correct,
        distractors,
        seed: 42,
      );
      final b = WritingCardQuizUtils.shuffledCardPool(
        correct,
        distractors,
        seed: 42,
      );
      expect(a, equals(b));
      expect(a.toSet(), containsAll([...correct, ...distractors]));
    });

    test('normalizeItem은 prompt_display 없을 때 prefix+hint+suffix 조합', () {
      final item = WritingCardQuizUtils.normalizeItem({
        'prefix_en': "Let's look at",
        'localized_hint': '너의 뇌에서 일어나는 것',
        'suffix_en': 'a quick dopamine activity.',
        'target': 'what is occurring in your brain when scrolling on social media',
        'correct_cards': [
          'what',
          'is',
          'occurring',
          'in',
          'your',
          'brain',
          'when',
          'scrolling',
          'on',
          'social',
          'media',
        ],
        'distractors': ['are', 'was', 'that'],
      });

      expect(item, isNotNull);
      expect(
        item!['prompt_display'],
        "Let's look at 너의 뇌에서 일어나는 것 a quick dopamine activity.",
      );
    });

    test('normalizeItem은 레거시 question 필드도 허용', () {
      final item = WritingCardQuizUtils.normalizeItem({
        'question': '핵심 구를 작문하세요.',
        'target': 'the results show that',
        'correct_cards': ['the', 'results', 'show', 'that'],
        'distractors': ['is', 'was'],
      });

      expect(item, isNotNull);
      expect(item!['prompt_display'], '핵심 구를 작문하세요.');
    });

    test('correct_cards 부족 시 target에서 토큰화', () {
      final item = WritingCardQuizUtils.normalizeItem({
        'prompt_display': 'test hint',
        'target': 'one two three four',
        'distractors': ['five', 'six'],
      });

      expect(item, isNotNull);
      expect(item!['correct_cards'], ['one', 'two', 'three', 'four']);
    });
  });
}