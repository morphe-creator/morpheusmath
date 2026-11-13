import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('가정법3이 맵 79 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-53B-T'), ids.indexOf('E-GR-D-53-P') + 1);
    expect(ids.indexOf('E-GR-D-53B-P'), ids.indexOf('E-GR-D-53B-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-60-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-53B-T');
    expect(theory.unitIndex, 79);
    expect(theory.titleKo, '79 가정법3');
    expect(theory.subtitleKo.contains('wish'), isTrue);
  });

  test('가정법3 개념은 wish·as if·숨은 조건·도치를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-53B-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-53B-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('I wish I knew the answer'), isTrue);
    expect(texts.contains('I wish I had studied harder'), isTrue);
    expect(texts.contains('I wish it would stop raining'), isTrue);
    expect(texts.contains('as if he knew everything'), isTrue);
    expect(texts.contains('It looks as if it is going to rain'), isTrue);
    expect(texts.contains('Without your help'), isTrue);
    expect(texts.contains('Had I known the truth'), isTrue);
    expect(texts.contains('Should you need help'), isTrue);
    expect(texts.contains('If the plan were to fail'), isTrue);
    expect(texts.contains('I hope she will come tomorrow'), isTrue);
    expect(texts.contains("It's time you went to bed"), isTrue);
    expect(texts.contains('I would rather you didn\'t tell anyone'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd53b-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd53b-a13'), isTrue);
    expect(minis.any((q) => q.id == 'd53b-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd53b-g15'), isTrue);
    expect(minis.any((q) => q.id == 'd53b-g16'), isTrue);
  });

  test('가정법3 작문은 36문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-53B-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-53B-P');
    expect(bank.length, 36);
    expect(
      bank.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );
    for (final item in bank) {
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(samplePracticeFor('E-GR-D-53B-P', random: Random(1)).length, 10);
  });
}
