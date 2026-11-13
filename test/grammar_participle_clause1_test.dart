import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('분사구문1이 맵 69 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52R-T'), ids.indexOf('E-GR-D-52Q-P') + 1);
    expect(ids.indexOf('E-GR-D-52R-P'), ids.indexOf('E-GR-D-52R-T') + 1);
    expect(ids.contains('E-GR-B-50-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52R-T');
    expect(theory.unitIndex, 69);
    expect(theory.titleKo, '69 분사구문1');
    expect(theory.subtitleKo.contains('부사절'), isTrue);
  });

  test('분사구문1 개념은 공통 주어와 시제를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52R-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52R-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('Walking home, I met my teacher'), isTrue);
    expect(texts.contains('Cooking dinner, Jane was studying'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52r-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52r-b10'), isTrue);
  });

  test('분사구문1 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52R-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52R-P');
    expect(bank.length, 32);
    expect(
      bank.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(samplePracticeFor('E-GR-D-52R-P', random: Random(1)).length, 10);
  });
}
