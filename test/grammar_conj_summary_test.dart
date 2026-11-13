import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('접속사총정리가 맵 137 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52I-T'), ids.indexOf('E-GR-D-52H-P') + 1);
    expect(ids.indexOf('E-GR-D-52I-P'), ids.indexOf('E-GR-D-52I-T') + 1);
    expect(ids.indexOf('E-GR-D-52J-T'), ids.indexOf('E-GR-D-52I-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-41-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52I-T');
    expect(theory.unitIndex, 60);
    expect(theory.titleKo, '60 접속사총정리');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('같은 급'), isTrue);
  });

  test('접속사총정리 개념은 등위·부사절·명사절과 뒤 구조를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52I-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52I-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('because of the rain'), isTrue);
    expect(texts.contains('if it will rain'), isTrue);
    expect(texts.contains('where she lives'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52i-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52i-b3'), isTrue);
    expect(minis.any((q) => q.id == 'd52i-d3'), isTrue);
  });

  test('접속사총정리 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52I-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52I-P');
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
    final sample = samplePracticeFor('E-GR-D-52I-P', random: Random(1));
    expect(sample.length, 10);
  });
}
