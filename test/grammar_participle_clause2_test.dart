import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';

void main() {
  test('분사구문2가 맵 70 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52S-T'), ids.indexOf('E-GR-D-52R-P') + 1);
    expect(ids.contains('E-GR-B-51-T'), isFalse);
    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52S-T');
    expect(theory.unitIndex, 70);
    expect(theory.titleKo, '70 분사구문2');
  });

  test('분사구문2 개념은 V-ing·p.p.·Having을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52S-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);
    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('완료형 분사구문'), isTrue);
    expect(texts.contains('Encouraged by her teacher'), isTrue);
    expect(texts.contains('be동사를 지우는 과정'), isTrue);
    expect(texts.contains('Having been chosen'), isTrue);
    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52s-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52s-a11'), isTrue);
    expect(minis.any((q) => q.id == 'd52s-g15'), isTrue);
  });

  test('분사구문2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52S-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52S-P');
    expect(bank.length, 32);
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(samplePracticeFor('E-GR-D-52S-P', random: Random(1)).length, 10);
  });
}
