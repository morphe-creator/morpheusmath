import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('새 기초 단원·종합이 맵에 이어지고 B-Q/B-W는 없다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.contains('E-GR-B-Q'), isFalse);
    expect(ids.contains('E-GR-B-W'), isFalse);

    expect(ids.indexOf('E-GR-B-01B-T'), ids.indexOf('E-GR-B-01-P') + 1);
    expect(ids.indexOf('E-GR-B-01B-P'), ids.indexOf('E-GR-B-01B-T') + 1);
    expect(ids.indexOf('E-GR-B-ART-T'), ids.indexOf('E-GR-B-01B-P') + 1);
    expect(ids.indexOf('E-GR-B-ARTB-T'), ids.indexOf('E-GR-B-ART-P') + 1);
    expect(ids.indexOf('E-GR-B-ARTB-P'), ids.indexOf('E-GR-B-ARTB-T') + 1);
    expect(ids.indexOf('E-GR-B-NOUN-T'), ids.indexOf('E-GR-B-ARTB-P') + 1);
    expect(ids.indexOf('E-GR-B-FIVE-T'), ids.indexOf('E-GR-B-NOUN-P') + 1);
    expect(ids.indexOf('E-GR-B-PREP-T'), ids.indexOf('E-GR-B-FIVE-P') + 1);
    expect(ids.indexOf('E-GR-B-PREP-P'), ids.indexOf('E-GR-B-PREP-T') + 1);
    expect(ids.indexOf('E-GR-B-QTY-T'), ids.indexOf('E-GR-B-PREP-P') + 1);
    expect(ids.indexOf('E-GR-B-QTY-P'), ids.indexOf('E-GR-B-QTY-T') + 1);
    expect(ids.indexOf('E-GR-B-02-T'), ids.indexOf('E-GR-B-QTY-P') + 1);
    expect(ids.indexOf('E-GR-B-08B-T'), ids.indexOf('E-GR-B-08-P') + 1);
    expect(ids.indexOf('E-GR-B-08B-P'), ids.indexOf('E-GR-B-08B-T') + 1);
    expect(ids.indexOf('E-GR-B-09-T'), ids.indexOf('E-GR-B-08B-P') + 1);
    expect(ids.indexOf('E-GR-B-14C-T'), ids.indexOf('E-GR-B-14B-P') + 1);
    expect(ids.indexOf('E-GR-B-14C-P'), ids.indexOf('E-GR-B-14C-T') + 1);
    expect(ids.indexOf('E-GR-B-14D-T'), ids.indexOf('E-GR-B-14C-P') + 1);
    expect(ids.indexOf('E-GR-B-14D-P'), ids.indexOf('E-GR-B-14D-T') + 1);
    expect(ids.indexOf('E-GR-B-14E-T'), ids.indexOf('E-GR-B-14D-P') + 1);
    expect(ids.indexOf('E-GR-B-14E-P'), ids.indexOf('E-GR-B-14E-T') + 1);
    expect(ids.indexOf('E-GR-B-15-T'), ids.indexOf('E-GR-B-14E-P') + 1);
    expect(ids.indexOf('E-GR-B-20B-T'), ids.indexOf('E-GR-B-20-P') + 1);
    expect(ids.indexOf('E-GR-B-20C-T'), ids.indexOf('E-GR-B-20B-P') + 1);
    expect(ids.indexOf('E-GR-B-21-T'), ids.indexOf('E-GR-B-20C-P') + 1);
    expect(ids.indexOf('E-GR-B-21-P'), ids.indexOf('E-GR-B-21-T') + 1);
    expect(ids.indexOf('E-GR-B-21B-T'), ids.indexOf('E-GR-B-21-P') + 1);
    expect(ids.indexOf('E-GR-B-21B-P'), ids.indexOf('E-GR-B-21B-T') + 1);
    expect(ids.indexOf('E-GR-B-21C-T'), ids.indexOf('E-GR-B-21B-P') + 1);
    expect(ids.indexOf('E-GR-B-21C-P'), ids.indexOf('E-GR-B-21C-T') + 1);
    expect(ids.indexOf('E-GR-B-21D-T'), ids.indexOf('E-GR-B-21C-P') + 1);
    expect(ids.indexOf('E-GR-B-21D-P'), ids.indexOf('E-GR-B-21D-T') + 1);
    expect(ids.indexOf('E-GR-B-21E-T'), ids.indexOf('E-GR-B-21D-P') + 1);
    expect(ids.indexOf('E-GR-B-21E-P'), ids.indexOf('E-GR-B-21E-T') + 1);
    expect(ids.indexOf('E-GR-D-46-T'), ids.indexOf('E-GR-B-21E-P') + 1);
    expect(ids.contains('E-GR-B-16-T'), isFalse);
    expect(ids.contains('E-GR-B-22-T'), isFalse);
    expect(ids.contains('E-GR-B-C1-T'), isFalse);
    expect(ids.contains('E-GR-M-00-T'), isFalse);
    expect(ids.contains('E-GR-D-01-T'), isFalse);
    expect(ids.contains('E-GR-D-45-T'), isFalse);

    int unitOf(String id) => grammarBasicUnit1Levels
        .firstWhere((level) => level.id == id)
        .unitIndex;

    expect(unitOf('E-GR-B-01B-T'), 2);
    expect(unitOf('E-GR-B-ART-T'), 3);
    expect(unitOf('E-GR-B-ARTB-T'), 4);
    expect(unitOf('E-GR-B-NOUN-T'), 5);
    expect(unitOf('E-GR-B-FIVE-T'), 6);
    expect(unitOf('E-GR-B-PREP-T'), 7);
    expect(unitOf('E-GR-B-02-T'), 8);
    expect(unitOf('E-GR-B-08-T'), 14);
    expect(unitOf('E-GR-B-08B-T'), 15);
    expect(unitOf('E-GR-B-09-T'), 16);
    expect(unitOf('E-GR-B-11-T'), 19);
    expect(unitOf('E-GR-B-14B-T'), 27);
    expect(unitOf('E-GR-B-14C-T'), 28);
    expect(unitOf('E-GR-B-14D-T'), 29);
    expect(unitOf('E-GR-B-14E-T'), 30);
    expect(unitOf('E-GR-B-15-T'), 31);
    expect(unitOf('E-GR-B-20-T'), 35);
    expect(unitOf('E-GR-B-20B-T'), 36);
    expect(unitOf('E-GR-B-20C-T'), 37);
    expect(unitOf('E-GR-B-21-T'), 38);
    expect(unitOf('E-GR-B-21B-T'), 39);
    expect(unitOf('E-GR-B-21C-T'), 40);
    expect(unitOf('E-GR-B-21D-T'), 41);
    expect(unitOf('E-GR-B-21E-T'), 42);
    expect(unitOf('E-GR-D-46-T'), 43);
    expect(unitOf('E-GR-D-48B-T'), 46);
    expect(unitOf('E-GR-D-49-T'), 47);
    expect(unitOf('E-GR-D-49B-T'), 48);
    expect(unitOf('E-GR-D-49B-P'), 48);
    expect(unitOf('E-GR-D-49C-T'), 49);
    expect(unitOf('E-GR-D-49C-P'), 49);
    expect(unitOf('E-GR-D-50-T'), 50);
    expect(unitOf('E-GR-D-50-P'), 50);
    expect(unitOf('E-GR-D-51-T'), 51);
    expect(unitOf('E-GR-D-51-P'), 51);
    expect(unitOf('E-GR-D-52-T'), 52);
    expect(unitOf('E-GR-D-52-P'), 52);
    expect(unitOf('E-GR-D-52B-T'), 53);
    expect(unitOf('E-GR-D-52B-P'), 53);
    expect(unitOf('E-GR-D-52C-T'), 54);
    expect(unitOf('E-GR-D-52C-P'), 54);
    expect(unitOf('E-GR-D-52D-T'), 55);
    expect(unitOf('E-GR-D-52D-P'), 55);
    expect(unitOf('E-GR-D-52E-T'), 56);
    expect(unitOf('E-GR-D-52E-P'), 56);
    expect(unitOf('E-GR-D-52F-T'), 57);
    expect(unitOf('E-GR-D-52F-P'), 57);
    expect(unitOf('E-GR-D-52G-T'), 58);
    expect(unitOf('E-GR-D-52G-P'), 58);
    expect(unitOf('E-GR-D-52H-T'), 59);
    expect(unitOf('E-GR-D-52H-P'), 59);
    expect(unitOf('E-GR-D-52I-T'), 60);
    expect(unitOf('E-GR-D-52I-P'), 60);
    expect(unitOf('E-GR-D-52J-T'), 61);
    expect(unitOf('E-GR-D-52J-P'), 61);
    expect(unitOf('E-GR-D-52K-T'), 62);
    expect(unitOf('E-GR-D-52K-P'), 62);
    expect(unitOf('E-GR-D-52L-T'), 63);
    expect(unitOf('E-GR-D-52L-P'), 63);
    expect(unitOf('E-GR-D-52M-T'), 64);
    expect(unitOf('E-GR-D-52M-P'), 64);
    expect(unitOf('E-GR-D-52N-T'), 65);
    expect(unitOf('E-GR-D-52N-P'), 65);
    expect(unitOf('E-GR-D-52O-T'), 66);
    expect(unitOf('E-GR-D-52O-P'), 66);
    expect(unitOf('E-GR-D-52P-T'), 67);
    expect(unitOf('E-GR-D-52P-P'), 67);
    expect(unitOf('E-GR-D-52Q-T'), 68);
    expect(unitOf('E-GR-D-52Q-P'), 68);
    expect(unitOf('E-GR-D-52R-T'), 69);
    expect(unitOf('E-GR-D-52R-P'), 69);
    expect(unitOf('E-GR-D-52S-T'), 70);
    expect(unitOf('E-GR-D-52S-P'), 70);
    expect(unitOf('E-GR-D-52T-T'), 71);
    expect(unitOf('E-GR-D-52T-P'), 71);
    expect(unitOf('E-GR-D-52U-T'), 72);
    expect(unitOf('E-GR-D-52U-P'), 72);
    expect(unitOf('E-GR-D-52V-T'), 73);
    expect(unitOf('E-GR-D-52V-P'), 73);
    expect(unitOf('E-GR-D-52W-T'), 74);
    expect(unitOf('E-GR-D-52W-P'), 74);
    expect(unitOf('E-GR-D-52X-T'), 75);
    expect(unitOf('E-GR-D-52X-P'), 75);
    expect(unitOf('E-GR-D-52Y-T'), 76);
    expect(unitOf('E-GR-D-52Y-P'), 76);
    expect(unitOf('E-GR-D-52Z-T'), 77);
    expect(unitOf('E-GR-D-52Z-P'), 77);
    expect(unitOf('E-GR-D-53-T'), 78);
    expect(unitOf('E-GR-D-53-P'), 78);
    expect(unitOf('E-GR-D-53B-T'), 79);
    expect(unitOf('E-GR-D-53B-P'), 79);
    expect(unitOf('E-GR-D-53C-T'), 80);
    expect(unitOf('E-GR-D-53C-P'), 80);
    expect(unitOf('E-GR-D-54-T'), 81);
    expect(unitOf('E-GR-D-54-P'), 81);
    expect(unitOf('E-GR-D-54B-T'), 82);
    expect(unitOf('E-GR-D-54B-P'), 82);
    expect(unitOf('E-GR-D-55-T'), 83);
    expect(unitOf('E-GR-D-55-P'), 83);
    expect(unitOf('E-GR-D-56-T'), 84);
    expect(unitOf('E-GR-D-56-P'), 84);
    expect(unitOf('E-GR-D-57-T'), 85);
    expect(unitOf('E-GR-D-57-P'), 85);
    expect(unitOf('E-GR-D-58-T'), 86);
    expect(unitOf('E-GR-D-58-P'), 86);
    expect(unitOf('E-GR-D-58B-T'), 87);
    expect(unitOf('E-GR-D-58B-P'), 87);
    expect(unitOf('E-GR-D-59-T'), 88);
    expect(unitOf('E-GR-D-59-P'), 88);
    expect(unitOf('E-GR-D-59B-T'), 89);
    expect(unitOf('E-GR-D-59B-P'), 89);
    expect(ids.indexOf('E-GR-D-46-T'), ids.indexOf('E-GR-B-21E-P') + 1);
    expect(ids.indexOf('E-GR-D-48B-T'), ids.indexOf('E-GR-D-48-P') + 1);
    expect(ids.indexOf('E-GR-D-49-T'), ids.indexOf('E-GR-D-48B-P') + 1);
    expect(ids.indexOf('E-GR-D-49B-T'), ids.indexOf('E-GR-D-49-P') + 1);
    expect(ids.indexOf('E-GR-D-49B-P'), ids.indexOf('E-GR-D-49B-T') + 1);
    expect(ids.indexOf('E-GR-D-49C-T'), ids.indexOf('E-GR-D-49B-P') + 1);
    expect(ids.indexOf('E-GR-D-50-T'), ids.indexOf('E-GR-D-49C-P') + 1);
    expect(ids.indexOf('E-GR-D-51-T'), ids.indexOf('E-GR-D-50-P') + 1);
    expect(ids.indexOf('E-GR-D-52-T'), ids.indexOf('E-GR-D-51-P') + 1);
    expect(ids.indexOf('E-GR-D-52B-T'), ids.indexOf('E-GR-D-52-P') + 1);
    expect(ids.indexOf('E-GR-D-52C-T'), ids.indexOf('E-GR-D-52B-P') + 1);
    expect(ids.indexOf('E-GR-D-52D-T'), ids.indexOf('E-GR-D-52C-P') + 1);
    expect(ids.indexOf('E-GR-D-52E-T'), ids.indexOf('E-GR-D-52D-P') + 1);
    expect(ids.indexOf('E-GR-D-52F-T'), ids.indexOf('E-GR-D-52E-P') + 1);
    expect(ids.indexOf('E-GR-D-52G-T'), ids.indexOf('E-GR-D-52F-P') + 1);
    expect(ids.indexOf('E-GR-D-52H-T'), ids.indexOf('E-GR-D-52G-P') + 1);
    expect(ids.indexOf('E-GR-D-52I-T'), ids.indexOf('E-GR-D-52H-P') + 1);
    expect(ids.indexOf('E-GR-D-52J-T'), ids.indexOf('E-GR-D-52I-P') + 1);
    expect(ids.indexOf('E-GR-D-52K-T'), ids.indexOf('E-GR-D-52J-P') + 1);
    expect(ids.indexOf('E-GR-D-52L-T'), ids.indexOf('E-GR-D-52K-P') + 1);
    expect(ids.indexOf('E-GR-D-52M-T'), ids.indexOf('E-GR-D-52L-P') + 1);
    expect(ids.indexOf('E-GR-D-52N-T'), ids.indexOf('E-GR-D-52M-P') + 1);
    expect(ids.indexOf('E-GR-D-52O-T'), ids.indexOf('E-GR-D-52N-P') + 1);
    expect(ids.indexOf('E-GR-D-52P-T'), ids.indexOf('E-GR-D-52O-P') + 1);
    expect(ids.indexOf('E-GR-D-52Q-T'), ids.indexOf('E-GR-D-52P-P') + 1);
    expect(ids.indexOf('E-GR-D-52R-T'), ids.indexOf('E-GR-D-52Q-P') + 1);
    expect(ids.indexOf('E-GR-D-52S-T'), ids.indexOf('E-GR-D-52R-P') + 1);
    expect(ids.indexOf('E-GR-D-52T-T'), ids.indexOf('E-GR-D-52S-P') + 1);
    expect(ids.indexOf('E-GR-D-52U-T'), ids.indexOf('E-GR-D-52T-P') + 1);
    expect(ids.indexOf('E-GR-D-52V-T'), ids.indexOf('E-GR-D-52U-P') + 1);
    expect(ids.indexOf('E-GR-D-52W-T'), ids.indexOf('E-GR-D-52V-P') + 1);
    expect(ids.indexOf('E-GR-D-52X-T'), ids.indexOf('E-GR-D-52W-P') + 1);
    expect(ids.indexOf('E-GR-D-52Y-T'), ids.indexOf('E-GR-D-52X-P') + 1);
    expect(ids.indexOf('E-GR-D-52Z-T'), ids.indexOf('E-GR-D-52Y-P') + 1);
    expect(ids.indexOf('E-GR-D-53-T'), ids.indexOf('E-GR-D-52Z-P') + 1);
    expect(ids.indexOf('E-GR-D-53B-T'), ids.indexOf('E-GR-D-53-P') + 1);
    expect(ids.indexOf('E-GR-D-53C-T'), ids.indexOf('E-GR-D-53B-P') + 1);
    expect(ids.indexOf('E-GR-D-54-T'), ids.indexOf('E-GR-D-53C-P') + 1);
    expect(ids.indexOf('E-GR-D-54B-T'), ids.indexOf('E-GR-D-54-P') + 1);
    expect(ids.indexOf('E-GR-D-55-T'), ids.indexOf('E-GR-D-54B-P') + 1);
    expect(ids.indexOf('E-GR-D-56-T'), ids.indexOf('E-GR-D-55-P') + 1);
    expect(ids.indexOf('E-GR-D-57-T'), ids.indexOf('E-GR-D-56-P') + 1);
    expect(ids.indexOf('E-GR-D-58-T'), ids.indexOf('E-GR-D-57B-P') + 1);
    expect(ids.indexOf('E-GR-D-58B-T'), ids.indexOf('E-GR-D-58-P') + 1);
    expect(ids.indexOf('E-GR-D-59-T'), ids.indexOf('E-GR-D-58B-P') + 1);
    expect(ids.indexOf('E-GR-D-59B-T'), ids.indexOf('E-GR-D-59-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
  });

  test('unitIndex가 맵 순서와 같고 마지막은 89이다', () {
    final units = grammarBasicUnit1Levels.map((level) => level.unitIndex).toList();
    for (var i = 1; i < units.length; i++) {
      expect(units[i] >= units[i - 1], isTrue, reason: 'at $i');
    }
    expect(units.last, 89);
  });

  test('새 단원 이론·작문 뱅크가 비어 있지 않다', () {
    const theoryIds = [
      'E-GR-B-21-T',
      'E-GR-D-46-T',
      'E-GR-D-52-T',
      'E-GR-D-52M-T',
    ];
    for (final id in theoryIds) {
      final pages = theoryPagesFor(id);
      expect(pages, isNotEmpty, reason: id);
    }
    expect(theoryPagesFor('E-GR-B-08B-T').length, inInclusiveRange(4, 12));
    expect(practiceBankFor('E-GR-B-08B-P').length, greaterThanOrEqualTo(20));
    expect(theoryPagesFor('E-GR-B-01B-T').length, inInclusiveRange(4, 10));
    expect(practiceBankFor('E-GR-B-01B-P').length, 20);
    expect(theoryPagesFor('E-GR-B-ARTB-T').length, inInclusiveRange(4, 10));
    expect(practiceBankFor('E-GR-B-ARTB-P').length, greaterThanOrEqualTo(10));
    expect(
      practiceBankFor('E-GR-B-ARTB-P').every(
        (item) => item.kind == GrammarPracticeKind.interpret,
      ),
      isTrue,
    );
    expect(grammarInterpretOnlyIds.contains('E-GR-B-ARTB-P'), isTrue);
    expect(theoryPagesFor('E-GR-B-FIVE-T').length, inInclusiveRange(4, 8));
    expect(practiceBankFor('E-GR-B-FIVE-P').length, 4);
    expect(
      practiceBankFor('E-GR-B-FIVE-P').every(
        (item) => item.kind == GrammarPracticeKind.interpret,
      ),
      isTrue,
    );
    expect(grammarInterpretOnlyIds.contains('E-GR-B-FIVE-P'), isTrue);
    expect(theoryPagesFor('E-GR-B-PREP-T').length, inInclusiveRange(4, 8));
    expect(practiceBankFor('E-GR-B-PREP-P').length, 12);
    expect(
      practiceBankFor('E-GR-B-PREP-P').every(
        (item) => item.kind == GrammarPracticeKind.interpret,
      ),
      isTrue,
    );
    expect(grammarInterpretOnlyIds.contains('E-GR-B-PREP-P'), isTrue);
    expect(theoryPagesFor('E-GR-B-QTY-T').length, inInclusiveRange(4, 8));
    expect(practiceBankFor('E-GR-B-QTY-P').length, 12);
    expect(
      practiceBankFor('E-GR-B-QTY-P').every(
        (item) => item.kind == GrammarPracticeKind.interpret,
      ),
      isTrue,
    );
    expect(grammarInterpretOnlyIds.contains('E-GR-B-QTY-P'), isTrue);
    expect(
      practiceBankFor('E-GR-B-01B-P').every(
        (item) => item.kind == GrammarPracticeKind.complete,
      ),
      isTrue,
    );
    expect(grammarComposeOnlyIds.contains('E-GR-B-01B-P'), isTrue);
    const practiceIds = [
      'E-GR-B-21-P',
      'E-GR-D-46-P',
      'E-GR-D-52-P',
      'E-GR-D-52M-P',
    ];
    for (final id in practiceIds) {
      final bank = practiceBankFor(id);
      expect(bank.length, greaterThanOrEqualTo(10), reason: id);
      expect(
        bank.every((item) => item.kind == GrammarPracticeKind.compose),
        isTrue,
        reason: id,
      );
    }
    expect(practiceBankFor('E-GR-B-Q'), isNotEmpty);
    expect(practiceBankFor('E-GR-B-W'), isNotEmpty);
  });

  test('새 연습은 작문만 한다', () {
    const composeIds = [
      'E-GR-B-21-P',
      'E-GR-D-46-P',
      'E-GR-D-52-P',
      'E-GR-D-52M-P',
    ];
    for (final id in composeIds) {
      expect(grammarComposeOnlyIds.contains(id), isTrue, reason: id);
      final session = samplePracticeFor(id, random: math.Random(1));
      expect(session, hasLength(10), reason: id);
      expect(
        session.every((item) => item.kind == GrammarPracticeKind.compose),
        isTrue,
        reason: id,
      );
    }
  });

  test('새 gCompose 문항은 prompt에 한글이 없고 koreanGloss가 있다', () {
    const ids = [
      'E-GR-B-21-P',
      'E-GR-D-46-P',
      'E-GR-D-52-P',
      'E-GR-D-52M-P',
    ];
    for (final id in ids) {
      for (final item in practiceBankFor(id)) {
        if (item.kind != GrammarPracticeKind.compose) continue;
        expect(item.prompt, '한글로 주어진 말을 영어 문장으로 만드세요.');
        expect(item.prompt.contains(item.koreanGloss), isFalse, reason: item.id);
        expect(item.koreanGloss, isNotEmpty, reason: item.id);
        expect(
          item.explanation.trim().split(RegExp(r'[.。]')).length,
          greaterThanOrEqualTo(2),
          reason: item.id,
        );
      }
    }
  });
}
