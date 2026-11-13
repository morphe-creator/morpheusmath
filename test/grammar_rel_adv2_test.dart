import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('관계부사2가 맵 67 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52P-T'), ids.indexOf('E-GR-D-52O-P') + 1);
    expect(ids.indexOf('E-GR-D-52P-P'), ids.indexOf('E-GR-D-52P-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-48-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52P-T');
    expect(theory.unitIndex, 67);
    expect(theory.titleKo, '67 관계부사2');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('생략'), isTrue);
  });

  test('관계부사2 개념은 생략·how·-ever를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52P-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52P-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('the day when we met'), isTrue);
    expect(texts.contains('the way how'), isTrue);
    expect(texts.contains('the reason why'), isTrue);
    expect(texts.contains('Eat whatever you want'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52p-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52p-a4'), isTrue);
    expect(minis.any((q) => q.id == 'd52p-b8'), isTrue);
  });

  test('관계부사2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52P-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52P-P');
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
    final sample = samplePracticeFor('E-GR-D-52P-P', random: Random(1));
    expect(sample.length, 10);
  });
}
