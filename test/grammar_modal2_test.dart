import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_layout.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('조동사2가 조동사1 다음 맵 31-1에 이어지고 기존 32를 밀지 않는다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-15B-T'), ids.indexOf('E-GR-B-15-P') + 1);
    expect(ids.indexOf('E-GR-B-15B-P'), ids.indexOf('E-GR-B-15B-T') + 1);
    expect(ids.indexOf('E-GR-B-17-T'), ids.indexOf('E-GR-B-15B-P') + 1);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-15B-T');
    expect(theory.unitIndex, 31);
    expect(theory.titleKo, '31-1 조동사2');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('had to'), isTrue);

    final participle = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-17-T');
    expect(participle.unitIndex, 32);
    expect(participle.titleKo, '32 분사1');

    final geom = GrammarMapLayout(grammarBasicUnit1Levels);
    expect(geom.unitNameInside(theory), '조동사2');
    expect(
      geom.unitNameInside(
        grammarBasicUnit1Levels.firstWhere((l) => l.id == 'E-GR-B-15B-P'),
      ),
      '조동사2',
    );
  });

  test('조동사2 이론은 확장 의미·had to·조동사 완료를 다루고 분사1로 잇는다', () {
    final pages = theoryPagesFor('E-GR-B-15B-T');
    expect(pages.length, inInclusiveRange(12, 16));
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.last.title, '마지막 한 줄');
    expect(glossaryFor('E-GR-B-15B-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('had to'), isTrue);
    expect(texts.contains('had better'), isTrue);
    expect(texts.contains('used to'), isTrue);
    expect(texts.contains('must have'), isTrue);
    expect(texts.contains('should have'), isTrue);
    expect(texts.contains('분사1'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.length, greaterThanOrEqualTo(16));
    expect(minis.any((q) => q.id == 'b15b-a1'), isTrue);
    expect(minis.any((q) => q.id == 'b15b-b2'), isTrue);
    expect(minis.any((q) => q.id == 'b15b-c5'), isTrue);
  });

  test('조동사2 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-15B-P'), isTrue);
    final bank = practiceBankFor('E-GR-B-15B-P');
    expect(bank.length, 30);
    expect(
      bank.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );
    final stems = <String>{};
    for (final item in bank) {
      expect(stems.add(item.koreanGloss), isTrue, reason: item.id);
      final correct = item.correctWords.map((w) => w.toLowerCase()).toSet();
      final extra = item.distractors.map((w) => w.toLowerCase()).toSet();
      expect(correct.intersection(extra), isEmpty, reason: item.id);
    }
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'I had to finish the report yesterday'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'You had better go now'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.contains('must') && item.correctWords.contains('have')),
      isTrue,
    );
    final sample = samplePracticeFor('E-GR-B-15B-P', random: Random(1));
    expect(sample.length, 10);
  });
}
