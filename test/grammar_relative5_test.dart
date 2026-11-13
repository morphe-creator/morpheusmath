import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('관계대명사5가 맵 65 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52N-T'), ids.indexOf('E-GR-D-52M-P') + 1);
    expect(ids.indexOf('E-GR-D-52N-P'), ids.indexOf('E-GR-D-52N-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-46-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52N-T');
    expect(theory.unitIndex, 65);
    expect(theory.titleKo, '65 관계대명사5');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('what'), isTrue);
  });

  test('관계대명사5 개념은 what과 that·간접의문을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52N-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52N-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('What I want'), isTrue);
    expect(texts.contains('the thing that'), isTrue);
    expect(texts.contains('I don\'t know what he bought'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52n-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52n-c2'), isTrue);
    expect(minis.any((q) => q.id == 'd52n-e1'), isTrue);
  });

  test('관계대명사5 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52N-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52N-P');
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
    final sample = samplePracticeFor('E-GR-D-52N-P', random: Random(1));
    expect(sample.length, 10);
  });
}
