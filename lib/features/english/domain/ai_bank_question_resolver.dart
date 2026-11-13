import 'dart:math';

import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/english_option_translation_utils.dart';
import 'package:morpheusmath/core/services/ai_gap_fill_utils.dart';
import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';

/// AI 뱅크(Map good/bad·correct/incorrect 또는 questions 리스트) → 퀴즈 문항 변환.
class AiBankQuestionResolver {
  AiBankQuestionResolver._();

  static Map<String, dynamic>? pickRandom(
    String bankKey,
    dynamic bank,
    Random rnd, {
    int maxPool = 8,
  }) {
    final list = resolvedQuestions(bankKey, bank, maxCount: maxPool, random: rnd);
    if (list.isEmpty) return null;
    return Map<String, dynamic>.from(list[rnd.nextInt(list.length)]);
  }

  static List<Map<String, dynamic>> resolvedQuestions(
    String bankKey,
    dynamic bank, {
    int maxCount = 8,
    Random? random,
  }) {
    final stored = McQuestionUtils.normalizeQuestions(
      AiProblemBankUtils.questionsFromBank(bank),
    );
    if (stored.isNotEmpty) return stored;

    if (AiProblemBankUtils.isTitleBankKey(bankKey)) {
      return _titleFromGoodBad(
        bankKey,
        bank,
        maxCount: maxCount,
        random: random,
      );
    }
    if (bankKey == 'content_ko' || bankKey == 'content_en') {
      return _contentFromLists(
        bank,
        isKorean: bankKey == 'content_ko',
        maxCount: maxCount,
        random: random,
      );
    }
    return [];
  }

  static List<Map<String, dynamic>> _titleFromGoodBad(
    String bankKey,
    dynamic bank, {
    required int maxCount,
    Random? random,
  }) {
    if (bank is! Map) return [];

    final englishTitleEarly = bankKey == 'title_en';
    var good = (bank['good'] as List? ?? [])
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
    var bad = (bank['bad'] as List? ?? [])
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
    good = AiGapFillUtils.filterSimilarLength(
      good,
      textKey: 'title',
      useChars: !englishTitleEarly,
      minKeep: 1,
    );
    bad = AiGapFillUtils.filterSimilarLength(
      bad,
      textKey: 'title',
      useChars: !englishTitleEarly,
      minKeep: McQuestionUtils.distractorCount,
    );
    if (good.isEmpty || bad.length < McQuestionUtils.distractorCount) {
      return [];
    }

    final englishTitle = englishTitleEarly;
    final rnd = random ?? Random();
    final questions = <Map<String, dynamic>>[];
    final usedGood = <String>{};
    final allPools = [...good, ...bad];

    for (var i = 0; i < maxCount; i++) {
      Map<String, String> chosenGood;
      do {
        chosenGood = good[rnd.nextInt(good.length)];
      } while (usedGood.contains(chosenGood['title']) &&
          usedGood.length < good.length);
      usedGood.add(chosenGood['title']!);

      final built = McQuestionUtils.buildFiveChoices(
        correct: chosenGood['title']!,
        distractorPool: bad.map((b) => b['title'] ?? ''),
        random: rnd,
      );
      if (built == null) continue;

      final entry = <String, dynamic>{
        'question': englishTitle
            ? 'Which of the following is the most appropriate title for the passage?'
            : '지문의 가장 적절한 제목은?',
        'options': built.options,
        'correctIndex': built.correctIndex,
        'explanation': chosenGood['reason'] ??
            (englishTitle
                ? 'This title best reflects the main idea of the passage.'
                : '지문의 주제와 핵심을 가장 잘 나타내는 제목입니다.'),
      };
      if (englishTitle) {
        entry['optionTranslations'] =
            EnglishOptionTranslationUtils.forOptions(built.options, allPools);
      }
      questions.add(entry);
    }
    return questions;
  }

  static List<Map<String, dynamic>> _contentFromLists(
    dynamic bank, {
    required bool isKorean,
    required int maxCount,
    Random? random,
  }) {
    if (bank is! Map) return [];

    var correct = (bank['correct'] as List? ?? bank['good'] as List? ?? [])
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
    var incorrect =
        (bank['incorrect'] as List? ?? bank['bad'] as List? ?? [])
            .map((e) => Map<String, String>.from(e as Map))
            .toList();
    correct = AiGapFillUtils.filterSimilarLength(
      correct,
      textKey: 'text',
      useChars: isKorean,
      minKeep: 1,
    );
    incorrect = AiGapFillUtils.filterSimilarLength(
      incorrect,
      textKey: 'text',
      useChars: isKorean,
      minKeep: 1,
    );
    if (correct.isEmpty || incorrect.isEmpty) return [];

    const questionKoCorrect = '지문의 내용과 일치하는 것은?';
    const questionEnCorrect =
        'Which of the following is consistent with the passage?';
    const questionKoIncorrect = '지문의 내용과 일치하지 않는 것은?';
    const questionEnIncorrect =
        'Which of the following is NOT consistent with the passage?';

    final rnd = random ?? Random();
    final questions = <Map<String, dynamic>>[];
    final allPools = [...correct, ...incorrect];

    for (var i = 0; i < maxCount; i++) {
      final isAskingCorrect = i % 2 == 0;
      final target = isAskingCorrect
          ? correct[rnd.nextInt(correct.length)]
          : incorrect[rnd.nextInt(incorrect.length)];
      final distractorsSource = isAskingCorrect ? incorrect : correct;
      final built = McQuestionUtils.buildFiveChoices(
        correct: target['text'] ?? '',
        distractorPool: distractorsSource.map((d) => d['text'] ?? ''),
        random: rnd,
      );
      if (built == null) continue;

      final baseQ = isKorean
          ? (isAskingCorrect ? questionKoCorrect : questionKoIncorrect)
          : (isAskingCorrect ? questionEnCorrect : questionEnIncorrect);

      final entry = <String, dynamic>{
        'question': baseQ,
        'options': built.options,
        'correctIndex': built.correctIndex,
        'explanation': target['explanation'] ??
            (isAskingCorrect
                ? (isKorean
                    ? '지문 내용과 일치합니다.'
                    : 'This is consistent with the passage.')
                : (isKorean
                    ? '지문 내용과 일치하지 않습니다.'
                    : 'This is NOT consistent with the passage.')),
        'isAskingCorrect': isAskingCorrect,
      };
      if (!isKorean) {
        entry['optionTranslations'] =
            EnglishOptionTranslationUtils.forOptions(built.options, allPools);
      }
      questions.add(entry);
    }
    return questions;
  }
}