import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';

void main() {
  test('수동태4가 수동태3 다음 맵 28에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-14C-T'), ids.indexOf('E-GR-B-14B-P') + 1);
    expect(ids.indexOf('E-GR-B-14C-P'), ids.indexOf('E-GR-B-14C-T') + 1);
    expect(ids.indexOf('E-GR-B-14D-T'), ids.indexOf('E-GR-B-14C-P') + 1);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-14C-T');
    expect(theory.unitIndex, 28);
    expect(theory.titleKo, '28 수동태4');
    expect(theory.subtitleKo, '조동사가 수동태와 만날 때');
  });

  test('수동태4 이론은 목표·자동사 구분·조동사 층을 다룬다', () {
    final pages = theoryPagesFor('E-GR-B-14C-T');
    expect(pages, isNotEmpty);
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.any((page) => page.title.contains('자동사')), isTrue);
    expect(pages.any((page) => page.title.contains('cannot') || page.title.contains('부정')), isTrue);
    expect(glossaryFor('E-GR-B-14C-T'), isNotEmpty);
    final checks = pages.expand((page) => page.miniChecks).toList();
    expect(checks.length, greaterThanOrEqualTo(12));
  });

  test('수동태4 작문 뱅크는 조동사 + be + p.p.를 세운다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-14C-P'), isTrue);
    final bank = practiceBankFor('E-GR-B-14C-P');
    expect(bank.length, greaterThanOrEqualTo(20));
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'This machine can be used'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The door cannot be opened'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The door must not be opened'),
      isTrue,
    );
  });
}
