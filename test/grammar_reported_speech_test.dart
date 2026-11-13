import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_layout.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('화법이 완료진행형 다음 맵 85-1에 이어지고 기존 86을 밀지 않는다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-57B-T'), ids.indexOf('E-GR-D-57-P') + 1);
    expect(ids.indexOf('E-GR-D-57B-P'), ids.indexOf('E-GR-D-57B-T') + 1);
    expect(ids.indexOf('E-GR-D-58-T'), ids.indexOf('E-GR-D-57B-P') + 1);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-57B-T');
    expect(theory.unitIndex, 85);
    expect(theory.titleKo, '85-1 화법');
    expect(theory.branchFromUnitIndex, isNull);
    expect(theory.subtitleKo.contains('시제 후퇴'), isTrue);

    final thatRoles = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-58-T');
    expect(thatRoles.unitIndex, 86);
    expect(thatRoles.titleKo, '86 문장구조-심화1 · that의 다양한 역할');

    final geom = GrammarMapLayout(grammarBasicUnit1Levels);
    expect(geom.unitNameInside(theory), '화법');
    expect(
      geom.unitNameInside(
        grammarBasicUnit1Levels.firstWhere((l) => l.id == 'E-GR-D-57B-P'),
      ),
      '화법',
    );
  });

  test('화법 이론은 시제 후퇴·간접의문·명령을 다루고 that 역할로 잇는다', () {
    final pages = theoryPagesFor('E-GR-D-57B-T');
    expect(pages.length, inInclusiveRange(12, 16));
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.last.title, '마지막 한 줄');
    expect(glossaryFor('E-GR-D-57B-T'), isNotEmpty);

    final texts = pages.expand((p) => p.paragraphs).join('\n');
    expect(texts.contains('직접화법'), isTrue);
    expect(texts.contains('간접화법'), isTrue);
    expect(texts.contains('시제 후퇴'), isTrue);
    expect(texts.contains('if'), isTrue);
    expect(texts.contains('tell'), isTrue);
    expect(texts.contains('86'), isTrue);
    expect(texts.contains('59'), isTrue);

    final minis = pages.expand((p) => p.miniChecks).toList();
    expect(minis.length, greaterThanOrEqualTo(16));
    expect(minis.any((q) => q.id == 'd57b-a1'), isTrue);
    expect(minis.any((q) => q.id == 'd57b-b2'), isTrue);
    expect(minis.any((q) => q.id == 'd57b-c3'), isTrue);
    expect(
      minis.firstWhere((q) => q.id == 'd57b-a2').options[
          minis.firstWhere((q) => q.id == 'd57b-a2').correctIndex],
      'told',
    );
    expect(
      minis.firstWhere((q) => q.id == 'd57b-c2').options[
          minis.firstWhere((q) => q.id == 'd57b-c2').correctIndex],
      'She asked where I lived.',
    );
  });

  test('화법 작문은 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-57B-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-57B-P');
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
      bank.any(
        (item) =>
            item.correctWords.join(' ') == 'He said that he was tired',
      ),
      isTrue,
    );
    expect(
      bank.any(
        (item) =>
            item.correctWords.join(' ') == 'He asked if I was ready',
      ),
      isTrue,
    );
    expect(
      bank.any(
        (item) =>
            item.correctWords.join(' ') == 'He told me not to open the door',
      ),
      isTrue,
    );
    final sample = samplePracticeFor('E-GR-D-57B-P', random: Random(1));
    expect(sample.length, 10);
  });
}
