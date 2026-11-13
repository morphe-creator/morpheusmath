import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_option_translation_utils.dart';

void main() {
  group('EnglishOptionTranslationUtils', () {
    test('forOptions maps English text to Korean translation', () {
      final pools = [
        {'title': 'A Good Title', 'translation': '좋은 제목', 'reason': 'r1'},
        {'title': 'Bad One', 'translation': '나쁜 제목', 'reason': 'r2'},
      ];
      final options = ['Bad One', 'A Good Title', 'Other', 'X', 'Y'];

      final result = EnglishOptionTranslationUtils.forOptions(options, pools);

      expect(result, [
        '나쁜 제목',
        '좋은 제목',
        '',
        '',
        '',
      ]);
    });

    test('textKeyForItem prefers title then text', () {
      expect(
        EnglishOptionTranslationUtils.textKeyForItem({'title': 't'}),
        'title',
      );
      expect(
        EnglishOptionTranslationUtils.textKeyForItem({'text': 't'}),
        'text',
      );
    });

    test('translationMap skips empty keys or translations', () {
      final map = EnglishOptionTranslationUtils.translationMap([
        {'text': 'Hello', 'translation': '안녕'},
        {'text': '', 'translation': '무시'},
        {'text': 'Empty', 'translation': ''},
      ]);

      expect(map, {'Hello': '안녕'});
    });
  });
}