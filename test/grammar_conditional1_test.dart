import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('가정법1이 맵 77 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52Z-T'), ids.indexOf('E-GR-D-52Y-P') + 1);
    expect(ids.indexOf('E-GR-D-52Z-P'), ids.indexOf('E-GR-D-52Z-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-58-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52Z-T');
    expect(theory.unitIndex, 77);
    expect(theory.titleKo, '77 가정법1');
    expect(theory.subtitleKo.contains('현실'), isTrue);
  });

  test('가정법1 개념은 현실 조건과 거리를 둔 가정을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52Z-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52Z-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('If it rains tomorrow'), isTrue);
    expect(texts.contains('If I were a bird'), isTrue);
    expect(texts.contains('If I knew the answer'), isTrue);
    expect(texts.contains('If I were you'), isTrue);
    expect(texts.contains('If Mina was at home yesterday'), isTrue);
    expect(texts.contains('If I won the lottery'), isTrue);
    expect(texts.contains('현실이 아님'), isTrue);
    expect(texts.contains('가정법 과거완료'), isFalse);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52z-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52z-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd52z-g15'), isTrue);
  });

  test('가정법1 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52Z-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52Z-P');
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
    expect(samplePracticeFor('E-GR-D-52Z-P', random: Random(1)).length, 10);
  });
}
