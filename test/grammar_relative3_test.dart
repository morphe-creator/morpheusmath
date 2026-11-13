import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('관계대명사3이 맵 140 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52L-T'), ids.indexOf('E-GR-D-52K-P') + 1);
    expect(ids.indexOf('E-GR-D-52L-P'), ids.indexOf('E-GR-D-52L-T') + 1);
    expect(ids.indexOf('E-GR-D-52M-T'), ids.indexOf('E-GR-D-52L-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-43-T'), isFalse);
    expect(ids.contains('E-GR-B-44-T'), isFalse);
    expect(ids.contains('E-GR-B-24-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52L-T');
    expect(theory.unitIndex, 63);
    expect(theory.titleKo, '63 관계대명사3');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('주격'), isTrue);
  });

  test('관계대명사3 개념은 주격·목적격·생략·축약을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52L-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52L-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('who helped me'), isTrue);
    expect(texts.contains('who I helped'), isTrue);
    expect(texts.contains('The boy happy'), isTrue);
    expect(texts.contains('I bought yesterday'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52l-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52l-c1'), isTrue);
    expect(minis.any((q) => q.id == 'd52l-f1'), isTrue);
  });

  test('관계대명사3 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52L-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52L-P');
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
    final sample = samplePracticeFor('E-GR-D-52L-P', random: Random(1));
    expect(sample.length, 10);
  });

  test('관계대명사3은 가능한 who/that/which를 오답 파편에 두지 않는다', () {
    final bank = practiceBankFor('E-GR-D-52L-P');
    for (final item in bank) {
      final extra = item.distractors.toSet();
      expect(item.correctWords.toSet().intersection(extra), isEmpty, reason: item.id);
      final accepted = item.allAcceptedWordLists.expand((words) => words).toSet();
      expect(accepted.intersection(extra), isEmpty, reason: item.id);
    }

    final subject = bank.firstWhere((item) => item.id == 'd52l-w1');
    expect(
      subject.acceptsBuilt(['The', 'boy', 'who', 'helped', 'me', 'was', 'kind']),
      isTrue,
    );
    expect(
      subject.acceptsBuilt(['The', 'boy', 'that', 'helped', 'me', 'was', 'kind']),
      isTrue,
    );

    final omit = bank.firstWhere((item) => item.id == 'd52l-w3');
    expect(
      omit.acceptsBuilt(['The', 'book', 'I', 'bought', 'was', 'expensive']),
      isTrue,
    );
    expect(
      omit.acceptsBuilt(['The', 'book', 'that', 'I', 'bought', 'was', 'expensive']),
      isTrue,
    );
    expect(
      omit.acceptsBuilt(['The', 'book', 'which', 'I', 'bought', 'was', 'expensive']),
      isTrue,
    );
    expect(omit.distractors.contains('that'), isFalse);
    expect(omit.distractors.contains('which'), isFalse);
  });
}
