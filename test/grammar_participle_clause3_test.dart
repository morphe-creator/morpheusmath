import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';

void main() {
  test('분사구문3이 맵 71 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52T-T'), ids.indexOf('E-GR-D-52S-P') + 1);
    expect(ids.indexOf('E-GR-D-52T-P'), ids.indexOf('E-GR-D-52T-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-52-T'), isFalse);
    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52T-T');
    expect(theory.unitIndex, 71);
    expect(theory.titleKo, '71 분사구문3');
  });

  test('분사구문3 개념은 독립분사·with·관용 표현을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52T-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('The weather being fine'), isTrue);
    expect(texts.contains('With the baby sleeping'), isTrue);
    expect(texts.contains('Generally speaking'), isTrue);
    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52t-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52t-b3'), isTrue);
  });

  test('분사구문3 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52T-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52T-P');
    expect(bank.length, 30);
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(samplePracticeFor('E-GR-D-52T-P', random: Random(1)).length, 10);
  });
}
