import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('관계대명사1이 맵 138 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52J-T'), ids.indexOf('E-GR-D-52I-P') + 1);
    expect(ids.indexOf('E-GR-D-52J-P'), ids.indexOf('E-GR-D-52J-T') + 1);
    expect(ids.indexOf('E-GR-D-52K-T'), ids.indexOf('E-GR-D-52J-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-42-T'), isFalse);
    expect(ids.contains('E-GR-B-24-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52J-T');
    expect(theory.unitIndex, 61);
    expect(theory.titleKo, '61 관계대명사1');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('명사'), isTrue);
  });

  test('관계대명사1 개념은 중심 서술·선행사·that 구분을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52J-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52J-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('who is running'), isTrue);
    expect(texts.contains('선행사'), isTrue);
    expect(texts.contains('I know that he is honest'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52j-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52j-c2'), isTrue);
    expect(minis.any((q) => q.id == 'd52j-d2'), isTrue);
  });

  test('관계대명사1 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52J-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52J-P');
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
    final sample = samplePracticeFor('E-GR-D-52J-P', random: Random(1));
    expect(sample.length, 10);
  });

  test('관계대명사1은 who/that 또는 which/that을 모두 받고 오답은 명백한 것만 둔다', () {
    final bank = practiceBankFor('E-GR-D-52J-P');
    var personCount = 0;
    var thingCount = 0;
    for (final item in bank) {
      final extra = item.distractors.toSet();
      expect(item.correctWords.toSet().intersection(extra), isEmpty, reason: item.id);
      for (final variant in item.acceptedVariants) {
        expect(variant.toSet().intersection(extra), isEmpty, reason: item.id);
      }
      final hasWho = item.allAcceptedWordLists.any((words) => words.contains('who'));
      final hasWhich = item.allAcceptedWordLists.any((words) => words.contains('which'));
      if (hasWho) {
        personCount++;
        expect(item.poolWords.contains('who'), isTrue, reason: item.id);
        expect(item.poolWords.contains('that'), isTrue, reason: item.id);
        expect(item.distractors.contains('who'), isFalse, reason: item.id);
        expect(item.distractors.contains('that'), isFalse, reason: item.id);
        expect(
          item.distractors.every((token) => token == 'which' || token == 'where'),
          isTrue,
          reason: '${item.id} ${item.distractors}',
        );
        final withWho = item.correctWords.contains('who')
            ? item.correctWords
            : item.acceptedVariants.firstWhere((words) => words.contains('who'));
        expect(item.acceptsBuilt(withWho), isTrue, reason: item.id);
        expect(
          item.acceptsBuilt(swapFirstToken(withWho, 'who', 'that')),
          isTrue,
          reason: item.id,
        );
      } else if (hasWhich) {
        thingCount++;
        expect(item.poolWords.contains('which'), isTrue, reason: item.id);
        expect(item.poolWords.contains('that'), isTrue, reason: item.id);
        expect(item.distractors.contains('which'), isFalse, reason: item.id);
        expect(item.distractors.contains('that'), isFalse, reason: item.id);
        expect(
          item.distractors.every((token) => token == 'who' || token == 'where'),
          isTrue,
          reason: '${item.id} ${item.distractors}',
        );
      }
    }
    expect(personCount, greaterThan(10));
    expect(thingCount, greaterThan(8));
  });
}
