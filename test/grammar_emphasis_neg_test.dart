import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('강조·부정표현이 맵 83 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-55-T'), ids.indexOf('E-GR-D-54B-P') + 1);
    expect(ids.indexOf('E-GR-D-55-P'), ids.indexOf('E-GR-D-55-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-64-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-55-T');
    expect(theory.unitIndex, 83);
    expect(theory.titleKo, '83 강조·부정표현');
    expect(theory.subtitleKo.contains('강조'), isTrue);
  });

  test('강조·부정표현 개념은 강조 do·강조구문·부정 범위를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-55-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-55-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('I do understand your point'), isTrue);
    expect(texts.contains('Joon did finish the report'), isTrue);
    expect(texts.contains('It was Mina who solved the problem'), isTrue);
    expect(texts.contains('It was yesterday that Mina solved the problem'), isTrue);
    expect(texts.contains('It is important that you rest'), isTrue);
    expect(texts.contains('Not every student agreed'), isTrue);
    expect(texts.contains('Neither answer is correct'), isTrue);
    expect(texts.contains('Few students understood the question'), isTrue);
    expect(texts.contains('A little time remained'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd55-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd55-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd55-g15'), isTrue);
  });

  test('강조·부정표현 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-55-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-55-P');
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
    expect(samplePracticeFor('E-GR-D-55-P', random: Random(1)).length, 10);
  });
}
