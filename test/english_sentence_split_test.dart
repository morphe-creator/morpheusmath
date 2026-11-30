import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/passage_append_utils.dart';

void main() {
  group('EnglishPassage.splitSentences', () {
    test('단어 끝 al. / ms. / dr. 는 약어가 아니므로 문장을 나눈다', () {
      const text =
          'Be professional. Be friendly. They solved the problems. However, it was hard. He is a doctor. Then he left.';
      expect(EnglishPassage.splitSentences(text), [
        'Be professional.',
        'Be friendly.',
        'They solved the problems.',
        'However, it was hard.',
        'He is a doctor.',
        'Then he left.',
      ]);
    });
    test('OCR·직접 입력도 Mr. Miss. 에서는 문장을 나누지 않는다', () {
      const text =
          'Mr. Kim left early. Miss. Park stayed. Dr. Lee arrived later.';
      expect(EnglishPassage.splitSentences(text), [
        'Mr. Kim left early.',
        'Miss. Park stayed.',
        'Dr. Lee arrived later.',
      ]);
    });

    test('OCR은 U.S. 와 이니셜 J. K. 에서도 나누지 않는다', () {
      const text =
          'J. K. Rowling visited the U.S. last year. She returned home.';
      expect(EnglishPassage.splitSentences(text), [
        'J. K. Rowling visited the U.S. last year.',
        'She returned home.',
      ]);
    });

    test('OCR은 실제 문장 끝 . ! ? 에서는 나눈다', () {
      const text = 'Hello there. How are you? I am fine!';
      expect(EnglishPassage.splitSentences(text), [
        'Hello there.',
        'How are you?',
        'I am fine!',
      ]);
    });

    test('AI // 구분이 있으면 Mr. 를 한 문장으로 둔다', () {
      const text = 'Mr. Kim left early. // She stayed until noon.';
      expect(EnglishPassage.splitSentences(text), [
        'Mr. Kim left early.',
        'She stayed until noon.',
      ]);
    });

    test('http:// 는 문장 구분으로 쓰지 않는다', () {
      const text =
          'Visit http://example.com for details. // Then go home.';
      expect(EnglishPassage.splitSentences(text), [
        'Visit http://example.com for details.',
        'Then go home.',
      ]);
    });

    test('표시용 지문에서는 // 가 빠진다', () {
      const text = 'Mr. Kim left early. // She stayed.';
      expect(
        EnglishPassage.toDisplayText(text),
        'Mr. Kim left early. She stayed.',
      );
      expect(
        const EnglishPassage(id: 'p', title: 't', text: text).displayText,
        'Mr. Kim left early. She stayed.',
      );
    });
  });

  group('PassageAppendUtils AI markers', () {
    test('AI 지문을 이어 붙이면 // 경계가 유지된다', () {
      const existing = 'Mr. Kim left early. // She stayed.';
      const incoming = 'Dr. Lee arrived later. // They talked.';
      final result = PassageAppendUtils.append(
        existingText: existing,
        incomingText: incoming,
      );
      expect(result.sentences, [
        'Mr. Kim left early.',
        'She stayed.',
        'Dr. Lee arrived later.',
        'They talked.',
      ]);
      expect(EnglishPassage.hasSentenceMarkers(result.combinedText), isTrue);
      expect(
        EnglishPassage.splitSentences(result.combinedText),
        result.sentences,
      );
    });

    test('OCR 이어붙이기는 마침표 분리와 하이픈 잇기를 유지한다', () {
      final result = PassageAppendUtils.append(
        existingText: 'The experiment was',
        incomingText: 'successful after all.',
      );
      expect(result.sentences.single, 'The experiment was successful after all.');
      expect(EnglishPassage.hasSentenceMarkers(result.combinedText), isFalse);
    });
  });
}
