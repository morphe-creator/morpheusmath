import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('사역동사1–4와 지각이 맵 43–47에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-46-T'), ids.indexOf('E-GR-B-21E-P') + 1);
    expect(ids.indexOf('E-GR-D-47-T'), ids.indexOf('E-GR-D-46-P') + 1);
    expect(ids.indexOf('E-GR-D-48-T'), ids.indexOf('E-GR-D-47-P') + 1);
    expect(ids.indexOf('E-GR-D-48B-T'), ids.indexOf('E-GR-D-48-P') + 1);
    expect(ids.indexOf('E-GR-D-49-T'), ids.indexOf('E-GR-D-48B-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');

    final u1 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-46-T');
    expect(u1.unitIndex, 43);
    expect(u1.titleKo, '43 사역동사1');
    expect(u1.subtitleKo.contains('동사원형'), isTrue);

    final u2 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-47-T');
    expect(u2.unitIndex, 44);
    expect(u2.subtitleKo.contains('make'), isTrue);

    final u3 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-48-T');
    expect(u3.unitIndex, 45);
    expect(u3.subtitleKo.contains('되게 하다'), isTrue);

    final u4 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-48B-T');
    expect(u4.unitIndex, 46);
    expect(u4.titleKo, '46 사역동사4');
    expect(u4.subtitleKo.contains('총정리'), isTrue);

    final perc = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-49-T');
    expect(perc.unitIndex, 47);
    expect(perc.titleKo, '47 지각동사1');
  });

  test('사역동사 개념확인 A는 내용 절에, B는 끝에 한 번이다', () {
    for (final id in [
      'E-GR-D-46-T',
      'E-GR-D-47-T',
      'E-GR-D-48-T',
      'E-GR-D-48B-T',
    ]) {
      final pages = theoryPagesFor(id);
      final checkPages =
          pages.where((page) => page.title.startsWith('개념확인')).toList();
      expect(checkPages.length, 1, reason: id);
      expect(checkPages.single.title.startsWith('개념확인 B'), isTrue, reason: id);
      expect(pages[pages.length - 2].title.startsWith('개념확인 B'), isTrue);
      expect(pages.last.title, '마지막 한 줄');
      expect(
        pages.any(
          (page) =>
              !page.title.startsWith('개념확인') &&
              page.title != '마지막 한 줄' &&
              page.miniChecks.isNotEmpty,
        ),
        isTrue,
        reason: id,
      );
    }
  });

  test('사역동사1 이론은 원형 목적격보어와 make 구조를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-46-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I made him clean the room')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-46-T'), isNotEmpty);
    final a3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd46-a3');
    expect(a3.correctIndex, 1);
  });

  test('사역동사2 이론은 make/let/have의 관여 방식을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-47-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('The teacher let us leave')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-47-T'), isNotEmpty);
    final a2 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd47-a2');
    expect(a2.options[a2.correctIndex], '밖에 나가도록 허락했다');
  });

  test('사역동사3 이론은 get/help와 O+p.p.·수동을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-48-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I had my hair cut')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('be made')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-48-T'), isNotEmpty);
    final d1 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd48-d1');
    expect(d1.options[d1.correctIndex], 'He was made to wait.');
  });

  test('사역동사4 이론은 목적어가 행동하는지 받는지를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-48B-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I had the room cleaned')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-48B-T'), isNotEmpty);
    final d4 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd48b-d4');
    expect(d4.correctIndex, 1);
  });

  test('사역동사1–4 작문은 개정최종본이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-46-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-D-47-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-D-48-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-D-48B-P'), isTrue);

    final d46 = practiceBankFor('E-GR-D-46-P');
    expect(d46.length, 30);
    expect(d46.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      d46.any(
        (item) => item.correctWords.join(' ') == 'I made him clean the room',
      ),
      isTrue,
    );
    expect(
      d46.any((item) => item.correctWords.join(' ') == 'She made a cake'),
      isTrue,
    );

    final d47 = practiceBankFor('E-GR-D-47-P');
    expect(d47.length, 30);
    expect(
      d47.any((item) => item.correctWords.join(' ') == 'She made me stay'),
      isTrue,
    );
    expect(
      d47.any((item) => item.correctWords.join(' ') == 'She let me stay'),
      isTrue,
    );
    expect(
      d47.any((item) => item.correctWords.join(' ') == 'She had me stay'),
      isTrue,
    );

    final d48 = practiceBankFor('E-GR-D-48-P');
    expect(d48.length, 30);
    expect(
      d48.any((item) => item.correctWords.join(' ') == 'I had my hair cut'),
      isTrue,
    );
    expect(
      d48.any(
        (item) =>
            item.correctWords.join(' ') == 'We were made to stay after school',
      ),
      isTrue,
    );

    final d48b = practiceBankFor('E-GR-D-48B-P');
    expect(d48b.length, 30);
    expect(
      d48b.any((item) => item.correctWords.join(' ') == 'I had the car washed'),
      isTrue,
    );
    expect(
      d48b.any(
        (item) =>
            item.correctWords.join(' ') == 'We were made to wait outside',
      ),
      isTrue,
    );

    expect(samplePracticeFor('E-GR-D-46-P').length, 10);
    expect(samplePracticeFor('E-GR-D-47-P').length, 10);
    expect(samplePracticeFor('E-GR-D-48-P').length, 10);
    expect(samplePracticeFor('E-GR-D-48B-P').length, 10);

    for (final id in [
      'E-GR-D-46-P',
      'E-GR-D-47-P',
      'E-GR-D-48-P',
      'E-GR-D-48B-P',
    ]) {
      for (final item in practiceBankFor(id)) {
        final correct = item.correctWords.toSet();
        expect(
          item.distractors.any(correct.contains),
          isFalse,
          reason: item.id,
        );
      }
    }
  });
}
