import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('비교2가 맵 74 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52W-T'), ids.indexOf('E-GR-D-52V-P') + 1);
    expect(ids.indexOf('E-GR-D-52W-P'), ids.indexOf('E-GR-D-52W-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-55-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52W-T');
    expect(theory.unitIndex, 74);
    expect(theory.titleKo, '74 비교2');
    expect(theory.subtitleKo.contains('차이'), isTrue);
  });

  test('비교2 개념은 차이·배수·대용·순위를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52W-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52W-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('much larger'), isTrue);
    expect(texts.contains('twice as large as'), isTrue);
    expect(texts.contains('one of the tallest students'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52w-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52w-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd52w-g15'), isTrue);
  });

  test('비교2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52W-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52W-P');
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
    expect(samplePracticeFor('E-GR-D-52W-P', random: Random(1)).length, 10);
  });
}
