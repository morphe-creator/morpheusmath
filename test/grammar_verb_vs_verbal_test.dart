import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('동사 vs 준동사가 맵 89 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-59B-T'), ids.indexOf('E-GR-D-59-P') + 1);
    expect(ids.indexOf('E-GR-D-59B-P'), ids.indexOf('E-GR-D-59B-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-S-05-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-59B-T');
    expect(theory.unitIndex, 89);
    expect(theory.titleKo.contains('준동사'), isTrue);
  });

  test('동사 vs 준동사 개념은 절 경계·중심동사구·남은 자리를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-59B-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-59B-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('The students waiting outside are my classmates'), isTrue);
    expect(texts.contains('Mina has been studying English for two hours'), isTrue);
    expect(texts.contains('The man standing by the door is my uncle'), isTrue);
    expect(texts.contains('The book written by Mina became popular'), isTrue);
    expect(texts.contains('Having finished the report'), isTrue);
    expect(texts.contains('What Mina wants to buy is expensive'), isTrue);
    expect(texts.contains('E-GR-S-05'), isFalse);
    expect(texts.contains('앱 맵 87'), isFalse);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd59b-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd59b-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd59b-g15'), isTrue);
  });

  test('동사 vs 준동사 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-59B-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-59B-P');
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
    expect(samplePracticeFor('E-GR-D-59B-P', random: Random(1)).length, 10);
  });
}
