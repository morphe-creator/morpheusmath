import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('명사절접속사1이 맵 134 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52F-T'), ids.indexOf('E-GR-D-52E-P') + 1);
    expect(ids.indexOf('E-GR-D-52F-P'), ids.indexOf('E-GR-D-52F-T') + 1);
    expect(ids.indexOf('E-GR-D-52G-T'), ids.indexOf('E-GR-D-52F-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-38-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52F-T');
    expect(theory.unitIndex, 57);
    expect(theory.titleKo, '57 명사절접속사1');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('that'), isTrue);
  });

  test('명사절접속사1 개념은 목적어 that절과 여러 that을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52F-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52F-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('that he is honest'), isTrue);
    expect(texts.contains('지시대명사'), isTrue);
    expect(texts.contains('관계대명사'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52f-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52f-c1'), isTrue);
    expect(minis.any((q) => q.id == 'd52f-d2'), isTrue);
  });

  test('명사절접속사1 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52F-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52F-P');
    expect(bank.length, 33);
    expect(
      bank.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    final sample = samplePracticeFor('E-GR-D-52F-P', random: Random(1));
    expect(sample.length, 10);
  });
}
