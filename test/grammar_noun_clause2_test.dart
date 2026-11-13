import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('명사절접속사2가 맵 135 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52G-T'), ids.indexOf('E-GR-D-52F-P') + 1);
    expect(ids.indexOf('E-GR-D-52G-P'), ids.indexOf('E-GR-D-52G-T') + 1);
    expect(ids.indexOf('E-GR-D-52H-T'), ids.indexOf('E-GR-D-52G-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-39-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52G-T');
    expect(theory.unitIndex, 58);
    expect(theory.titleKo, '58 명사절접속사2');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('whether'), isTrue);
  });

  test('명사절접속사2 개념은 명사절 if와 조건 if, 미래형을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52G-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52G-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('if it will rain'), isTrue);
    expect(texts.contains('조건 부사절'), isTrue);
    expect(texts.contains('whether to go'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52g-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52g-c1'), isTrue);
    expect(minis.any((q) => q.id == 'd52g-d2'), isTrue);
  });

  test('명사절접속사2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52G-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52G-P');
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
    final sample = samplePracticeFor('E-GR-D-52G-P', random: Random(1));
    expect(sample.length, 10);
  });
}
