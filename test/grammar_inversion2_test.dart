import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('도치2가 맵 82 메인 스파인 끝에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-54B-T'), ids.indexOf('E-GR-D-54-P') + 1);
    expect(ids.indexOf('E-GR-D-54B-P'), ids.indexOf('E-GR-D-54B-T') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-63-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-54B-T');
    expect(theory.unitIndex, 82);
    expect(theory.titleKo, '82 도치2');
    expect(theory.subtitleKo.contains('부정'), isTrue);
  });

  test('도치2 개념은 Never·Only·Not until·No sooner를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-54B-T');
    expect(pages.length, inInclusiveRange(8, 14));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-54B-T'), isNotEmpty);
    expect(pages.any((p) => p.tables.isNotEmpty), isTrue);
    expect(pages.any((p) => p.steps.isNotEmpty), isTrue);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('Never have I seen'), isTrue);
    expect(texts.contains('Only Mina knew the answer'), isTrue);
    expect(texts.contains('Only then did Mina understand'), isTrue);
    expect(texts.contains('Not until Mina explained it'), isTrue);
    expect(texts.contains('Not only did Mina solve the problem'), isTrue);
    expect(texts.contains('No sooner had Joon arrived home'), isTrue);
    expect(texts.contains('Hardly had Mina closed the door'), isTrue);
    expect(texts.contains('Little did I expect'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd54b-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd54b-b10'), isTrue);
    expect(minis.any((q) => q.id == 'd54b-g15'), isTrue);
  });

  test('도치2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-54B-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-54B-P');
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
    expect(samplePracticeFor('E-GR-D-54B-P', random: Random(1)).length, 10);
  });
}
