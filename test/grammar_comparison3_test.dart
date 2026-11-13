import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('비교3이 맵 75 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52X-T'), ids.indexOf('E-GR-D-52W-P') + 1);
    expect(ids.indexOf('E-GR-D-52X-P'), ids.indexOf('E-GR-D-52X-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-56-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52X-T');
    expect(theory.unitIndex, 75);
    expect(theory.titleKo, '75 비교3');
    expect(theory.subtitleKo.contains('변화'), isTrue);
  });

  test('비교3 개념은 점진·연동·as·수량·성질 대조를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52X-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52X-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('colder and colder'), isTrue);
    expect(texts.contains('The more you practice'), isTrue);
    expect(texts.contains('as soon as possible'), isTrue);
    expect(texts.contains('more careful than clever'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52x-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52x-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd52x-g15'), isTrue);
  });

  test('비교3 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52X-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52X-P');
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
    expect(samplePracticeFor('E-GR-D-52X-P', random: Random(1)).length, 10);
  });
}
