import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('등위접속사1이 맵 52 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52-T'), ids.indexOf('E-GR-D-51-P') + 1);
    expect(ids.indexOf('E-GR-D-52-P'), ids.indexOf('E-GR-D-52-T') + 1);
    expect(ids.indexOf('E-GR-D-52B-T'), ids.indexOf('E-GR-D-52-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-34-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52-T');
    expect(theory.unitIndex, 52);
    expect(theory.titleKo, '52 등위접속사1');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('등위'), isTrue);
  });

  test('등위접속사1 개념은 대등·관계·생략·상관접속사를 다룬다', () {
    final pages = theoryPagesFor('E-GR-D-52-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('both A and B'), isTrue);
    expect(texts.contains('neither A nor B'), isTrue);
    expect(texts.contains('not only A but also B'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52-a3' && q.isOxQuiz), isTrue);
    expect(minis.any((q) => q.id == 'd52-b1'), isTrue);
    expect(minis.any((q) => q.id == 'd52-c2'), isTrue);
    expect(minis.any((q) => q.id == 'd52-d1'), isTrue);
  });

  test('등위접속사1 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52-P');
    expect(bank.length, 33);
    expect(bank.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    final sample = samplePracticeFor('E-GR-D-52-P', random: Random(1));
    expect(sample.length, 10);
    expect(sample.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
  });
}
