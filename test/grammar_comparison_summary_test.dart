import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('비교 총정리가 맵 76 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52Y-T'), ids.indexOf('E-GR-D-52X-P') + 1);
    expect(ids.indexOf('E-GR-D-52Y-P'), ids.indexOf('E-GR-D-52Y-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-57-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52Y-T');
    expect(theory.unitIndex, 76);
    expect(theory.titleKo, '76 비교 총정리');
    expect(theory.subtitleKo.contains('원급'), isTrue);
  });

  test('비교 총정리 개념은 대상·기준·확장 기능을 한 체계로 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52Y-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52Y-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('Mina is as tall as Jisu'), isTrue);
    expect(texts.contains('twice as large as'), isTrue);
    expect(texts.contains('The more you practice'), isTrue);
    expect(texts.contains('more careful than clever'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52y-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52y-a12'), isTrue);
    expect(minis.any((q) => q.id == 'd52y-b10'), isTrue);
  });

  test('비교 총정리 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52Y-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52Y-P');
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
    expect(samplePracticeFor('E-GR-D-52Y-P', random: Random(1)).length, 10);
  });
}
