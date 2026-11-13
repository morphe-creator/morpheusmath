import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('분사구문 총정리가 맵 72 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52U-T'), ids.indexOf('E-GR-D-52T-P') + 1);
    expect(ids.indexOf('E-GR-D-52U-P'), ids.indexOf('E-GR-D-52U-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-53-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52U-T');
    expect(theory.unitIndex, 72);
    expect(theory.titleKo, '72 분사구문 총정리');
    expect(theory.subtitleKo.contains('의미상 주어') || theory.subtitleKo.contains('주어'), isTrue);
  });

  test('분사구문 총정리 개념은 주어·방향·시간·자체 주어를 한 체계로 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52U-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52U-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('Knowing the answer, Mina raised her hand'), isTrue);
    expect(texts.contains('The weather being fine, we went for a walk'), isTrue);
    expect(texts.contains('Generally speaking'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52u-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52u-b8'), isTrue);
  });

  test('분사구문 총정리 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52U-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52U-P');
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
    expect(samplePracticeFor('E-GR-D-52U-P', random: Random(1)).length, 10);
  });
}
