import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('to V vs V-ing이 맵 88 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-59-T'), ids.indexOf('E-GR-D-58B-P') + 1);
    expect(ids.indexOf('E-GR-D-59-P'), ids.indexOf('E-GR-D-59-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-S-04-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-59-T');
    expect(theory.unitIndex, 88);
    expect(theory.titleKo.contains('V-ing'), isTrue);
  });

  test('to V vs V-ing 개념은 결합 방식·의미 차이·전치사 to를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-59-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-59-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('I want to read the book'), isTrue);
    expect(texts.contains('I enjoy reading books'), isTrue);
    expect(texts.contains('I remember meeting Mina'), isTrue);
    expect(texts.contains('Mina stopped talking'), isTrue);
    expect(texts.contains('Mina stopped to talk to Joon'), isTrue);
    expect(texts.contains('I look forward to meeting you'), isTrue);
    expect(texts.contains('I used to get up early'), isTrue);
    expect(texts.contains('I am used to getting up early'), isTrue);
    expect(texts.contains('The car needs washing'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd59-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd59-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd59-g15'), isTrue);
  });

  test('to V vs V-ing 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-59-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-59-P');
    expect(bank.length, 30);
    expect(
      bank.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(samplePracticeFor('E-GR-D-59-P', random: Random(1)).length, 10);
  });
}
