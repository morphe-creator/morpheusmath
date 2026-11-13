import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';

void main() {
  test('수동태5가 수동태4 다음 맵 29에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-14D-T'), ids.indexOf('E-GR-B-14C-P') + 1);
    expect(ids.indexOf('E-GR-B-14D-P'), ids.indexOf('E-GR-B-14D-T') + 1);
    expect(ids.indexOf('E-GR-B-14E-T'), ids.indexOf('E-GR-B-14D-P') + 1);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-14D-T');
    expect(theory.unitIndex, 29);
    expect(theory.titleKo, '29 수동태(심화)5');
    expect(theory.subtitleKo, '자동사와 수동태');
  });

  test('수동태5 이론은 자동사·전치사 대상 관계·남은 전치사를 다룬다', () {
    final pages = theoryPagesFor('E-GR-B-14D-T');
    expect(pages, isNotEmpty);
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.any((page) => page.title.contains('자동사')), isTrue);
    expect(pages.any((page) => page.title.contains('전치사')), isTrue);
    expect(glossaryFor('E-GR-B-14D-T'), isNotEmpty);
    final checks = pages.expand((page) => page.miniChecks).toList();
    expect(checks.length, greaterThanOrEqualTo(12));
  });

  test('수동태5 작문은 전치사를 남긴 수동과 자동사 open을 가른다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-14D-P'), isTrue);
    final bank = practiceBankFor('E-GR-B-14D-P');
    expect(bank.length, greaterThanOrEqualTo(20));
    expect(
      bank.any(
        (item) => item.correctWords.join(' ') == 'Tom was laughed at by his classmates',
      ),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The door can open'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The door can be opened'),
      isTrue,
    );
    expect(samplePracticeFor('E-GR-B-14D-P'), isNotEmpty);
  });
}
