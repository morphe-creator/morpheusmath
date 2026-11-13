import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('관계사 총정리가 맵 68 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52Q-T'), ids.indexOf('E-GR-D-52P-P') + 1);
    expect(ids.indexOf('E-GR-D-52Q-P'), ids.indexOf('E-GR-D-52Q-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-49-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52Q-T');
    expect(theory.unitIndex, 68);
    expect(theory.titleKo, '68 관계대명사·관계부사 총정리');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('복원'), isTrue);
  });

  test('관계사 총정리 개념은 복원·명사 자리·부사 관계를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52Q-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52Q-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('The teacher who teaches science'), isTrue);
    expect(texts.contains('the house in which I live'), isTrue);
    expect(texts.contains('Eat whatever you want'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52q-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52q-b1'), isTrue);
    expect(minis.any((q) => q.id == 'd52q-g15'), isTrue);
  });

  test('관계사 총정리 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52Q-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52Q-P');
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
    final sample = samplePracticeFor('E-GR-D-52Q-P', random: Random(1));
    expect(sample.length, 10);
  });

  test('관계사 총정리는 who/that·which/that이 가능한 문항에서 둘 다 정답이다', () {
    final bank = practiceBankFor('E-GR-D-52Q-P');
    for (final item in bank) {
      final extra = item.distractors.toSet();
      expect(item.correctWords.toSet().intersection(extra), isEmpty, reason: item.id);
      final accepted = item.allAcceptedWordLists.expand((words) => words).toSet();
      expect(accepted.intersection(extra), isEmpty, reason: item.id);
    }

    final whoItem = bank.firstWhere((item) => item.id == 'd52q-w1');
    expect(
      whoItem.acceptsBuilt(['The', 'girl', 'who', 'sings', 'well', 'is', 'my', 'sister']),
      isTrue,
    );
    expect(
      whoItem.acceptsBuilt(['The', 'girl', 'that', 'sings', 'well', 'is', 'my', 'sister']),
      isTrue,
    );
    expect(whoItem.distractors.contains('that'), isFalse);
    expect(whoItem.poolWords.contains('that'), isTrue);

    final whichItem = bank.firstWhere((item) => item.id == 'd52q-w2');
    expect(
      whichItem.acceptsBuilt(['The', 'book', 'which', 'has', 'a', 'red', 'cover', 'is', 'mine']),
      isTrue,
    );
    expect(
      whichItem.acceptsBuilt(['The', 'book', 'that', 'has', 'a', 'red', 'cover', 'is', 'mine']),
      isTrue,
    );

    final omit = bank.firstWhere((item) => item.id == 'd52q-w4');
    expect(
      omit.acceptsBuilt(['The', 'movie', 'we', 'watched', 'last', 'night', 'was', 'exciting']),
      isTrue,
    );
    expect(
      omit.acceptsBuilt(['The', 'movie', 'that', 'we', 'watched', 'last', 'night', 'was', 'exciting']),
      isTrue,
    );
    expect(
      omit.acceptsBuilt(['The', 'movie', 'which', 'we', 'watched', 'last', 'night', 'was', 'exciting']),
      isTrue,
    );
  });
}
