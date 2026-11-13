import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/word_arrangement_quiz_utils.dart';

void main() {
  group('WordArrangementQuizUtils', () {
    test('tokenize — 동일 단어가 여러 번 있어도 모두 유지', () {
      expect(
        WordArrangementQuizUtils.tokenize('This is is a simple test sentence here.'),
        ['This', 'is', 'is', 'a', 'simple', 'test', 'sentence', 'here'],
      );
    });

    test('buildMcQuestion — 중복 단어 문장도 문항 생성', () {
      final q = WordArrangementQuizUtils.buildMcQuestion(
        'What is is not always what seems to be true here.',
      );
      expect(q, isNotNull);
      expect(q!['correctIndex'], greaterThanOrEqualTo(0));
      expect((q['options'] as List).length, 5);
    });
  });
}