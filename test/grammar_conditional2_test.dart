import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('가정법2가 맵 78 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-53-T'), ids.indexOf('E-GR-D-52Z-P') + 1);
    expect(ids.indexOf('E-GR-D-53-P'), ids.indexOf('E-GR-D-53-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-59-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-53-T');
    expect(theory.unitIndex, 78);
    expect(theory.titleKo, '78 가정법2');
    expect(theory.subtitleKo.contains('과거'), isTrue);
  });

  test('가정법2 개념은 실제 과거와 다시 상상한 과거를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-53-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-53-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('If I had left home earlier'), isTrue);
    expect(texts.contains('Mina had left before I arrived'), isTrue);
    expect(texts.contains('If I had known her number'), isTrue);
    expect(texts.contains('If I had had more time yesterday'), isTrue);
    expect(texts.contains('I would not be so tired now'), isTrue);
    expect(texts.contains('If Mina were more careful'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd53-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd53-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd53-g15'), isTrue);
  });

  test('가정법2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-53-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-53-P');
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
    expect(samplePracticeFor('E-GR-D-53-P', random: Random(1)).length, 10);
  });
}
