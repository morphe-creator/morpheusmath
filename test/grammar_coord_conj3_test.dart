import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('접속사3이 맵 131 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52C-T'), ids.indexOf('E-GR-D-52B-P') + 1);
    expect(ids.indexOf('E-GR-D-52C-P'), ids.indexOf('E-GR-D-52C-T') + 1);
    expect(ids.indexOf('E-GR-D-52D-T'), ids.indexOf('E-GR-D-52C-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-36-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52C-T');
    expect(theory.unitIndex, 54);
    expect(theory.titleKo, '54 접속사3');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('종속'), isTrue);
  });

  test('접속사3 개념은 because/so · although/but을 구조로 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52C-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52C-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('because of'), isTrue);
    expect(texts.contains('Although I was tired, but I studied'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52c-a3' && q.isOxQuiz), isTrue);
    expect(minis.any((q) => q.id == 'd52c-b3'), isTrue);
    expect(minis.any((q) => q.id == 'd52c-c3'), isTrue);
    expect(minis.any((q) => q.id == 'd52c-d3'), isTrue);
  });

  test('접속사3 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52C-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52C-P');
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
    final sample = samplePracticeFor('E-GR-D-52C-P', random: Random(1));
    expect(sample.length, 10);
  });
}
