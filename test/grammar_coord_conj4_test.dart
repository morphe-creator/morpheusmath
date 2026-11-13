import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('접속사4가 맵 132 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52D-T'), ids.indexOf('E-GR-D-52C-P') + 1);
    expect(ids.indexOf('E-GR-D-52D-P'), ids.indexOf('E-GR-D-52D-T') + 1);
    expect(ids.indexOf('E-GR-D-52E-T'), ids.indexOf('E-GR-D-52D-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-36-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52D-T');
    expect(theory.unitIndex, 55);
    expect(theory.titleKo, '55 접속사4');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('전치사'), isTrue);
  });

  test('접속사4 개념은 절 vs 명사 덩어리로 접속사·전치사를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52D-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52D-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('because of'), isTrue);
    expect(texts.contains('despite'), isTrue);
    expect(texts.contains('during'), isTrue);
    expect(texts.contains('after school ended'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52d-a3' && q.isOxQuiz), isTrue);
    expect(minis.any((q) => q.id == 'd52d-b2'), isTrue);
    expect(minis.any((q) => q.id == 'd52d-c4'), isTrue);
    expect(minis.any((q) => q.id == 'd52d-d3'), isTrue);
  });

  test('접속사4 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52D-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52D-P');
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
    final sample = samplePracticeFor('E-GR-D-52D-P', random: Random(1));
    expect(sample.length, 10);
  });
}
