import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('관계대명사2가 맵 139 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52K-T'), ids.indexOf('E-GR-D-52J-P') + 1);
    expect(ids.indexOf('E-GR-D-52K-P'), ids.indexOf('E-GR-D-52K-T') + 1);
    expect(ids.indexOf('E-GR-D-52L-T'), ids.indexOf('E-GR-D-52K-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-43-T'), isFalse);
    expect(ids.contains('E-GR-B-24-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52K-T');
    expect(theory.unitIndex, 62);
    expect(theory.titleKo, '62 관계대명사2');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('who'), isTrue);
  });

  test('관계대명사2 개념은 선행사와 who/which/that을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52K-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52K-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('who is running'), isTrue);
    expect(texts.contains('which is on the desk'), isTrue);
    expect(texts.contains('I know that he is honest'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52k-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52k-c3'), isTrue);
    expect(minis.any((q) => q.id == 'd52k-d2'), isTrue);
  });

  test('관계대명사2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52K-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52K-P');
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
    final sample = samplePracticeFor('E-GR-D-52K-P', random: Random(1));
    expect(sample.length, 10);
  });

  test('관계대명사2는 who/that 또는 which/that을 모두 받고 오답은 명백한 것만 둔다', () {
    final bank = practiceBankFor('E-GR-D-52K-P');
    for (final item in bank) {
      final extra = item.distractors.toSet();
      expect(item.correctWords.toSet().intersection(extra), isEmpty, reason: item.id);
      for (final variant in item.acceptedVariants) {
        expect(variant.toSet().intersection(extra), isEmpty, reason: item.id);
      }
      final hasWho = item.allAcceptedWordLists.any((words) => words.contains('who'));
      final hasWhich = item.allAcceptedWordLists.any((words) => words.contains('which'));
      final allowsThat = item.allAcceptedWordLists.any((words) => words.contains('that'));
      if (hasWho) {
        expect(item.poolWords.contains('who'), isTrue, reason: item.id);
        if (allowsThat) {
          expect(item.poolWords.contains('that'), isTrue, reason: item.id);
          expect(item.distractors.contains('that'), isFalse, reason: item.id);
          expect(
            item.distractors.every((token) => token == 'which' || token == 'where'),
            isTrue,
            reason: '${item.id} ${item.distractors}',
          );
        } else {
          expect(item.distractors.contains('that'), isTrue, reason: item.id);
        }
      } else if (hasWhich) {
        expect(item.poolWords.contains('which'), isTrue, reason: item.id);
        if (allowsThat) {
          expect(item.poolWords.contains('that'), isTrue, reason: item.id);
          expect(item.distractors.contains('that'), isFalse, reason: item.id);
          expect(
            item.distractors.every((token) => token == 'who' || token == 'where'),
            isTrue,
            reason: '${item.id} ${item.distractors}',
          );
        }
      }
    }
  });
}
