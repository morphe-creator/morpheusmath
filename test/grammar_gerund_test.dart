import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('동명사1·2·3이 맵 35–37에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-20-T'), ids.indexOf('E-GR-B-19-P') + 1);
    expect(ids.indexOf('E-GR-B-20B-T'), ids.indexOf('E-GR-B-20-P') + 1);
    expect(ids.indexOf('E-GR-B-20C-T'), ids.indexOf('E-GR-B-20B-P') + 1);
    expect(ids.indexOf('E-GR-B-21-T'), ids.indexOf('E-GR-B-20C-P') + 1);

    final g1 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-20-T');
    expect(g1.unitIndex, 35);
    expect(g1.titleKo, '35 동명사1');
    expect(g1.subtitleKo.contains('같은 -ing'), isTrue);

    final g2 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-20B-T');
    expect(g2.unitIndex, 36);
    expect(g2.subtitleKo.contains('동사의 성질'), isTrue);

    final g3 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-20C-T');
    expect(g3.unitIndex, 37);
    expect(g3.subtitleKo.contains('전치사'), isTrue);
  });

  test('동명사1 이론은 진행형·현재분사·주어 자리를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-20-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('Swimming is fun'))),
      isTrue,
    );
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('a swimming boy'))),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-20-T'), isNotEmpty);
    final a1 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b20-a1');
    expect(a1.options[a1.correctIndex], '동명사');
  });

  test('동명사2 이론은 바깥 자리와 안쪽 목적어를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-20B-T');
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('Reading books'))),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-20B-T'), isNotEmpty);
    final a3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b20b-a3');
    expect(a3.correctIndex, 1);
  });

  test('동명사3 이론은 전치사 to와 enjoy 결합 습관을 가른다', () {
    final pages = theoryPagesFor('E-GR-B-20C-T');
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('look forward to'))),
      isTrue,
    );
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('모든 동사가'))),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-20C-T'), isNotEmpty);
    final b1 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b20c-b1');
    expect(b1.options[b1.correctIndex], '전치사');
  });

  test('동명사1·2·3 작문은 최종본 10문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-20-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-20B-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-20C-P'), isTrue);

    final b20 = practiceBankFor('E-GR-B-20-P');
    expect(b20.length, 10);
    expect(b20.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      b20.any((item) => item.correctWords.join(' ') == 'Swimming is fun'),
      isTrue,
    );
    expect(
      b20.any((item) => item.correctWords.join(' ') == 'The boy is swimming'),
      isTrue,
    );

    final b20b = practiceBankFor('E-GR-B-20B-P');
    expect(b20b.length, 10);
    expect(
      b20b.any(
        (item) => item.correctWords.join(' ') == 'I enjoy reading English books',
      ),
      isTrue,
    );

    final b20c = practiceBankFor('E-GR-B-20C-P');
    expect(b20c.length, 10);
    expect(
      b20c.any(
        (item) => item.correctWords.join(' ') == 'I look forward to seeing you',
      ),
      isTrue,
    );

    for (final id in ['E-GR-B-20-P', 'E-GR-B-20B-P', 'E-GR-B-20C-P']) {
      expect(samplePracticeFor(id).length, 10);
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
