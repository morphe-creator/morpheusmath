import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';

void main() {
  test('wordSpellingHint first letter and count', () {
    expect(wordSpellingHint('enable'), 'e·····  (6글자)');
    expect(wordSpellingHint('Enable'), 'e·····  (6글자)');
    expect(wordSpellingHint('make possible'), 'm···········  (12글자)');
    expect(wordSpellingHint('well-known'), 'w········  (9글자)');
    expect(wordSpellingHint(''), '');
  });
}
