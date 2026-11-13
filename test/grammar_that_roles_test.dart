import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('that의 다양한 역할이 맵 86 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-58-T'), ids.indexOf('E-GR-D-57B-P') + 1);
    expect(ids.indexOf('E-GR-D-58-P'), ids.indexOf('E-GR-D-58-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-S-02-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-58-T');
    expect(theory.unitIndex, 86);
    expect(theory.titleKo.contains('that'), isTrue);
  });

  test('that의 다양한 역할 개념은 자리·완전성·바깥 관계를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-58-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-58-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('That is my bag'), isTrue);
    expect(texts.contains('That bag is mine'), isTrue);
    expect(texts.contains('I know that Mina is honest'), isTrue);
    expect(texts.contains('The book that Mina bought'), isTrue);
    expect(texts.contains('The fact that Mina left'), isTrue);
    expect(texts.contains('The idea that changed my life'), isTrue);
    expect(texts.contains('The idea that we should leave early'), isTrue);
    expect(texts.contains('It is clear that'), isTrue);
    expect(texts.contains('It was Mina that solved the problem'), isTrue);
    expect(texts.contains('too tired to walk'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd58-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd58-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd58-g15'), isTrue);
  });

  test('that의 다양한 역할 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-58-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-58-P');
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
    expect(samplePracticeFor('E-GR-D-58-P', random: Random(1)).length, 10);
  });
}
