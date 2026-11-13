import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('부사절접속사가 맵 133 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52E-T'), ids.indexOf('E-GR-D-52D-P') + 1);
    expect(ids.indexOf('E-GR-D-52E-P'), ids.indexOf('E-GR-D-52E-T') + 1);
    expect(ids.indexOf('E-GR-D-52F-T'), ids.indexOf('E-GR-D-52E-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-37-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52E-T');
    expect(theory.unitIndex, 56);
    expect(theory.titleKo, '56 부사절접속사');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('시간'), isTrue);
  });

  test('부사절접속사 개념은 여섯 관계와 시간·조건절 현재형을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52E-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52E-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('when I arrive'), isTrue);
    expect(texts.contains('so that'), isTrue);
    expect(texts.contains('such'), isTrue);
    expect(texts.contains('even though'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52e-b2'), isTrue);
    expect(minis.any((q) => q.id == 'd52e-d3'), isTrue);
    expect(minis.any((q) => q.id == 'd52e-e4'), isTrue);
  });

  test('부사절접속사 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52E-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52E-P');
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
    final sample = samplePracticeFor('E-GR-D-52E-P', random: Random(1));
    expect(sample.length, 10);
  });
}
