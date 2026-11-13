import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';

void main() {
  test('수동태6이 수동태5 다음 맵 30에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-14E-T'), ids.indexOf('E-GR-B-14D-P') + 1);
    expect(ids.indexOf('E-GR-B-14E-P'), ids.indexOf('E-GR-B-14E-T') + 1);
    expect(ids.indexOf('E-GR-B-15-T'), ids.indexOf('E-GR-B-14E-P') + 1);

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-14E-T');
    expect(theory.unitIndex, 30);
    expect(theory.titleKo, '30 수동태6');
    expect(theory.subtitleKo, '전체정리');
  });

  test('수동태6 이론은 관점·문법 층·전치사 판단을 다룬다', () {
    final pages = theoryPagesFor('E-GR-B-14E-T');
    expect(pages, isNotEmpty);
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.any((page) => page.title.contains('카드')), isTrue);
    expect(pages.any((page) => page.title.contains('전치사')), isTrue);
    expect(glossaryFor('E-GR-B-14E-T'), isNotEmpty);
    final checks = pages.expand((page) => page.miniChecks).toList();
    expect(checks.length, greaterThanOrEqualTo(12));
  });

  test('수동태6 작문은 관점·상태·전치사 남을 가른다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-14E-P'), isTrue);
    final bank = practiceBankFor('E-GR-B-14E-P');
    expect(bank.length, greaterThanOrEqualTo(20));
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'My bag was stolen'),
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
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The door is open'),
      isTrue,
    );
    expect(
      bank.any(
        (item) =>
            item.correctWords.join(' ') ==
            'The child is being looked after by Mina now',
      ),
      isTrue,
    );
    expect(samplePracticeFor('E-GR-B-14E-P'), isNotEmpty);
  });
}
