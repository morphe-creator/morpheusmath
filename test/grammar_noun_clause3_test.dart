import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('명사절접속사3이 맵 136 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52H-T'), ids.indexOf('E-GR-D-52G-P') + 1);
    expect(ids.indexOf('E-GR-D-52H-P'), ids.indexOf('E-GR-D-52H-T') + 1);
    expect(ids.indexOf('E-GR-D-52I-T'), ids.indexOf('E-GR-D-52H-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-40-T'), isFalse);
    expect(ids.contains('E-GR-B-22B-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52H-T');
    expect(theory.unitIndex, 59);
    expect(theory.titleKo, '59 명사절접속사3');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('간접의문'), isTrue);
  });

  test('명사절접속사3 개념은 직접·간접의문과 주어-동사 순서를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52H-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52H-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('where he lives'), isTrue);
    expect(texts.contains('who came here'), isTrue);
    expect(texts.contains('whether he will come'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52h-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd52h-b2'), isTrue);
    expect(minis.any((q) => q.id == 'd52h-d2'), isTrue);
  });

  test('명사절접속사3 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52H-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52H-P');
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
    final sample = samplePracticeFor('E-GR-D-52H-P', random: Random(1));
    expect(sample.length, 10);
  });
}
