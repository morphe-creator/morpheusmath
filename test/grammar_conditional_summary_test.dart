import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('가정법 총정리가 맵 80 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-53C-T'), ids.indexOf('E-GR-D-53B-P') + 1);
    expect(ids.indexOf('E-GR-D-53C-P'), ids.indexOf('E-GR-D-53C-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-61-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-53C-T');
    expect(theory.unitIndex, 80);
    expect(theory.titleKo, '80 가정법 총정리');
    expect(theory.subtitleKo.contains('시간'), isTrue);
  });

  test('가정법 총정리 개념은 시간·현실성·숨은 조건을 한 체계로 가른다', () {
    final pages = theoryPagesFor('E-GR-D-53C-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-53C-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('If Mina studies hard'), isTrue);
    expect(texts.contains('If I had more time'), isTrue);
    expect(texts.contains('If I had had more time yesterday'), isTrue);
    expect(texts.contains('If Mina was at home yesterday'), isTrue);
    expect(texts.contains('I would not be so tired now'), isTrue);
    expect(texts.contains('I wish I knew the answer'), isTrue);
    expect(texts.contains('Had I known the truth'), isTrue);
    expect(texts.contains('If the plan were to fail'), isTrue);
    expect(texts.contains('가정법1~가정법3'), isTrue);
    expect(texts.contains('I hope she will come'), isTrue);
    expect(texts.contains("It's time you started"), isTrue);
    expect(texts.contains('I would rather you didn\'t wait'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd53c-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd53c-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd53c-g15'), isTrue);
    expect(minis.any((q) => q.id == 'd53c-g16'), isTrue);
  });

  test('가정법 총정리 작문은 34문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-53C-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-53C-P');
    expect(bank.length, 34);
    expect(
      bank.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(samplePracticeFor('E-GR-D-53C-P', random: Random(1)).length, 10);
  });
}
