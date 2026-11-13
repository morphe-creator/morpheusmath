import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('that vs what이 맵 87 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-58B-T'), ids.indexOf('E-GR-D-58-P') + 1);
    expect(ids.indexOf('E-GR-D-58B-P'), ids.indexOf('E-GR-D-58B-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-S-03-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-58B-T');
    expect(theory.unitIndex, 87);
    expect(theory.titleKo.contains('what'), isTrue);
  });

  test('that vs what 개념은 선행사·빈자리·의문 의미를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-58B-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-58B-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('I know that Mina is honest'), isTrue);
    expect(texts.contains('I know what Mina wants'), isTrue);
    expect(texts.contains('The thing that I need'), isTrue);
    expect(texts.contains('What I need is time'), isTrue);
    expect(texts.contains('Take what you need'), isTrue);
    expect(texts.contains('I asked what she bought') ||
        texts.contains('I asked what Mina wanted'), isTrue);
    expect(texts.contains('I do not know what to do'), isTrue);
    expect(texts.contains('the thing what I need'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd58b-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd58b-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd58b-g15'), isTrue);
  });

  test('that vs what 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-58B-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-58B-P');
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
    expect(samplePracticeFor('E-GR-D-58B-P', random: Random(1)).length, 10);
  });
}
