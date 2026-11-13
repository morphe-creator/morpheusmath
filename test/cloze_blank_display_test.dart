import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/word_training/domain/cloze_blank_display.dart';

void main() {
  group('ClozeBlankDisplay', () {
    test('hint shows parenthesized first letter', () {
      expect(ClozeBlankDisplay.hint('interests'), '( I )');
      expect(ClozeBlankDisplay.hint('comforted'), '( C )');
    });

    test('renderSentence replaces blank with hint', () {
      final sentence = ClozeBlankDisplay.renderSentence(
        template: 'Space travel _____ many students.',
        answerWord: 'interests',
      );
      expect(sentence, 'Space travel ( I ) many students.');
    });

    test('renderSentence fills correct answer when answered', () {
      final sentence = ClozeBlankDisplay.renderSentence(
        template: 'Space travel _____ many students.',
        answerWord: 'interests',
        filled: 'interest',
        answeredCorrect: true,
      );
      expect(sentence, 'Space travel interests many students.');
    });

    test('renderSentence fills recognized word into blank', () {
      final sentence = ClozeBlankDisplay.renderSentence(
        template: 'Space travel _____ many students.',
        answerWord: 'interests',
        filled: 'interest',
      );
      expect(sentence, 'Space travel interest many students.');
    });

    test('blankWordInSentence replaces surface form with placeholder', () {
      final sentence = ClozeBlankDisplay.blankWordInSentence(
        sentence: 'The warm tea comforted my cold body.',
        answerWord: 'comforted',
      );
      expect(sentence, 'The warm tea ( C ) my cold body.');
    });

    test('blankWordInSentence shows full word when answered correct', () {
      final sentence = ClozeBlankDisplay.blankWordInSentence(
        sentence: 'The warm tea comforted my cold body.',
        answerWord: 'comforted',
        answeredCorrect: true,
      );
      expect(sentence, 'The warm tea comforted my cold body.');
    });

    test('splitForDisplay isolates blank segment', () {
      final parts = ClozeBlankDisplay.splitForDisplay(
        template: 'The children were _____ about the trip.',
        answerWord: 'excited',
        filled: 'excit',
      );
      expect(parts.before, 'The children were ');
      expect(parts.blank, 'excit');
      expect(parts.after, ' about the trip.');
    });
  });
}