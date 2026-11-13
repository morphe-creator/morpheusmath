import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('to부정사1–5가 맵 38–42에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-21-T'), ids.indexOf('E-GR-B-20C-P') + 1);
    expect(ids.indexOf('E-GR-B-21B-T'), ids.indexOf('E-GR-B-21-P') + 1);
    expect(ids.indexOf('E-GR-B-21C-T'), ids.indexOf('E-GR-B-21B-P') + 1);
    expect(ids.indexOf('E-GR-B-21D-T'), ids.indexOf('E-GR-B-21C-P') + 1);
    expect(ids.indexOf('E-GR-B-21E-T'), ids.indexOf('E-GR-B-21D-P') + 1);
    expect(ids.indexOf('E-GR-D-46-T'), ids.indexOf('E-GR-B-21E-P') + 1);

    final u1 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-21-T');
    expect(u1.unitIndex, 38);
    expect(u1.titleKo, '38 to부정사1');
    expect(u1.subtitleKo.contains('to + 동사원형'), isTrue);

    final u2 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-21B-T');
    expect(u2.unitIndex, 39);
    expect(u2.subtitleKo.contains('세 가지 역할'), isTrue);

    final u3 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-21C-T');
    expect(u3.unitIndex, 40);
    expect(u3.subtitleKo.contains('동명사'), isTrue);

    final u4 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-21D-T');
    expect(u4.unitIndex, 41);
    expect(u4.subtitleKo.contains('It'), isTrue);

    final u5 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-21E-T');
    expect(u5.unitIndex, 42);
    expect(u5.subtitleKo.contains('숙어'), isTrue);
  });

  test('to부정사1 이론은 to+원형·목적·전치사 to를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-21-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('I want to swim'))),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('look forward to')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-21-T'), isNotEmpty);
    final a3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b21-a3');
    expect(a3.isOxQuiz, isTrue);
    expect(a3.options[a3.correctIndex], 'O');
  });

  test('to부정사2 이론은 자리와 관계로 세 용법을 가른다', () {
    final pages = theoryPagesFor('E-GR-B-21B-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('homework to do')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-21B-T'), isNotEmpty);
    final d4 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b21b-d4');
    expect(d4.correctIndex, 1);
  });

  test('to부정사3 이론은 stop doing/to do와 의문사+to V를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-21C-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('He stopped smoking')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('what to do')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-21C-T'), isNotEmpty);
    final b1 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b21c-b1');
    expect(b1.options[b1.correctIndex], 'I enjoy reading.');
  });

  test('to부정사4 이론은 가주어·for/of·가목적어를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-21D-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('가주어')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-21D-T'), isNotEmpty);
    final b3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b21d-b3');
    expect(b3.options[b3.correctIndex], 'for는 행동·상황 평가, of는 사람의 성질·태도 평가');
  });

  test('to부정사5 이론은 too/enough와 be about to를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-21E-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('too tired to walk')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('be about to')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-21E-T'), isNotEmpty);
    final a1 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b21e-a1');
    expect(a1.options[a1.correctIndex], '그는 너무 피곤해서 걸을 수 없다');
  });

  test('to부정사1–5 작문은 개정최종본이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-21-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-21B-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-21C-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-21D-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-21E-P'), isTrue);

    final b21 = practiceBankFor('E-GR-B-21-P');
    expect(b21.length, 12);
    expect(b21.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      b21.any((item) => item.correctWords.join(' ') == 'I want to swim'),
      isTrue,
    );
    expect(
      b21.any(
        (item) =>
            item.correctWords.join(' ') == 'He went to the park to play soccer',
      ),
      isTrue,
    );

    final b21b = practiceBankFor('E-GR-B-21B-P');
    expect(b21b.length, 12);
    expect(
      b21b.any(
        (item) => item.correctWords.join(' ') == 'To learn English takes time',
      ),
      isTrue,
    );
    expect(
      b21b.any(
        (item) => item.correctWords.join(' ') == 'She needs a chair to sit on',
      ),
      isTrue,
    );

    final b21c = practiceBankFor('E-GR-B-21C-P');
    expect(b21c.length, 12);
    expect(
      b21c.any((item) => item.correctWords.join(' ') == 'He stopped smoking'),
      isTrue,
    );
    expect(
      b21c.any((item) => item.correctWords.join(' ') == 'He stopped to smoke'),
      isTrue,
    );

    final b21d = practiceBankFor('E-GR-B-21D-P');
    expect(b21d.length, 10);
    expect(
      b21d.any(
        (item) =>
            item.correctWords.join(' ') == 'It was kind of you to help me',
      ),
      isTrue,
    );

    final b21e = practiceBankFor('E-GR-B-21E-P');
    expect(b21e.length, 10);
    expect(
      b21e.any(
        (item) => item.correctWords.join(' ') == 'He is too tired to walk',
      ),
      isTrue,
    );
    expect(
      b21e.any(
        (item) =>
            item.correctWords.join(' ') == 'The train is about to leave',
      ),
      isTrue,
    );

    expect(samplePracticeFor('E-GR-B-21-P').length, 10);
    expect(samplePracticeFor('E-GR-B-21B-P').length, 10);
    expect(samplePracticeFor('E-GR-B-21C-P').length, 10);
    expect(samplePracticeFor('E-GR-B-21D-P').length, 10);
    expect(samplePracticeFor('E-GR-B-21E-P').length, 10);

    for (final id in [
      'E-GR-B-21-P',
      'E-GR-B-21B-P',
      'E-GR-B-21C-P',
      'E-GR-B-21D-P',
      'E-GR-B-21E-P',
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
