import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('접속사2가 맵 130 메인 스파인에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-52B-T'), ids.indexOf('E-GR-D-52-P') + 1);
    expect(ids.indexOf('E-GR-D-52B-P'), ids.indexOf('E-GR-D-52B-T') + 1);
    expect(ids.indexOf('E-GR-D-52C-T'), ids.indexOf('E-GR-D-52B-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    expect(ids.contains('E-GR-B-35-T'), isFalse);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-52B-T');
    expect(theory.unitIndex, 53);
    expect(theory.titleKo, '53 접속사2');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('병렬'), isTrue);
  });

  test('접속사2 개념은 병렬 범위·생략 가능 여부·상관 시작점을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-52B-T');
    expect(pages.length, inInclusiveRange(8, 12));
    expect(pages.first.title.contains('목표'), isTrue);
    expect(pages.last.title.contains('한 줄'), isTrue);
    expect(glossaryFor('E-GR-D-52B-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('opened the door'), isTrue);
    expect(texts.contains('You can'), isTrue);
    expect(texts.contains('Jane'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.any((q) => q.id == 'd52b-a3' && q.isOxQuiz), isTrue);
    expect(minis.any((q) => q.id == 'd52b-b3'), isTrue);
    expect(minis.any((q) => q.id == 'd52b-c1'), isTrue);
    expect(minis.any((q) => q.id == 'd52b-d2'), isTrue);
  });

  test('접속사2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-52B-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-52B-P');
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
    final sample = samplePracticeFor('E-GR-D-52B-P', random: Random(1));
    expect(sample.length, 10);
  });
}
