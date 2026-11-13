import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('지각동사1–3이 맵 47–49에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-49-T'), ids.indexOf('E-GR-D-48B-P') + 1);
    expect(ids.indexOf('E-GR-D-49B-T'), ids.indexOf('E-GR-D-49-P') + 1);
    expect(ids.indexOf('E-GR-D-49C-T'), ids.indexOf('E-GR-D-49B-P') + 1);
    expect(ids.indexOf('E-GR-D-50-T'), ids.indexOf('E-GR-D-49C-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');

    final u1 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-49-T');
    expect(u1.unitIndex, 47);
    expect(u1.titleKo, '47 지각동사1');
    expect(u1.subtitleKo.contains('보고'), isTrue);

    final u2 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-49B-T');
    expect(u2.unitIndex, 48);
    expect(u2.titleKo, '48 지각동사2');
    expect(u2.subtitleKo.contains('p.p.'), isTrue);

    final u3 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-49C-T');
    expect(u3.unitIndex, 49);
    expect(u3.titleKo, '49 지각동사3');
    expect(u3.subtitleKo.contains('감각동사'), isTrue);
  });

  test('지각동사 개념확인 A는 내용 절에, B는 끝에 한 번이다', () {
    for (final id in ['E-GR-D-49-T', 'E-GR-D-49B-T', 'E-GR-D-49C-T']) {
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
    expect(
      theoryPagesFor('E-GR-D-49-T').any(
        (page) => page.title.startsWith('8. 뒤 동사는'),
      ),
      isTrue,
    );
  });

  test('지각동사1 이론은 원형과 V-ing, 사역과 자리를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-49-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I saw him run')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I made him leave')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-49-T'), isNotEmpty);
    final a3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd49-a3');
    expect(a3.isOxQuiz, isTrue);
    expect(a3.options[a3.correctIndex], 'O');
  });

  test('지각동사2 이론은 O+p.p.와 be seen to V를 가른다', () {
    final pages = theoryPagesFor('E-GR-D-49B-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I heard my name called')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('was seen to enter')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-49B-T'), isNotEmpty);
    final d1 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd49b-d1');
    expect(d1.options[d1.correctIndex], 'He was seen to enter the building.');
  });

  test('지각동사3 이론은 2형식 감각과 5형식 지각을 가른다', () {
    final pages = theoryPagesFor('E-GR-D-49C-T');
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('The soup smells good')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I felt the ground shake')),
      ),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-49C-T'), isNotEmpty);
    final c3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'd49c-c3');
    expect(c3.correctIndex, 1);
  });

  test('지각동사1·2 작문은 개정최종본이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-49-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-D-49B-P'), isTrue);

    final d49 = practiceBankFor('E-GR-D-49-P');
    expect(d49.length, 30);
    expect(d49.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      d49.any((item) => item.correctWords.join(' ') == 'I saw him run'),
      isTrue,
    );
    expect(
      d49.any((item) => item.correctWords.join(' ') == 'I saw him running'),
      isTrue,
    );
    expect(
      d49.any((item) => item.correctWords.join(' ') == 'I felt the ground shake'),
      isTrue,
    );

    final d49b = practiceBankFor('E-GR-D-49B-P');
    expect(d49b.length, 30);
    expect(
      d49b.any(
        (item) => item.correctWords.join(' ') == 'I heard my name called',
      ),
      isTrue,
    );
    expect(
      d49b.any(
        (item) =>
            item.correctWords.join(' ') == 'He was seen to enter the building',
      ),
      isTrue,
    );

    expect(samplePracticeFor('E-GR-D-49-P').length, 10);
    expect(samplePracticeFor('E-GR-D-49B-P').length, 10);

    expect(grammarPracticeIsComposeOnly('E-GR-D-49C-P'), isTrue);
    final d49c = practiceBankFor('E-GR-D-49C-P');
    expect(d49c.length, 30);
    expect(d49c.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      d49c.any((item) => item.correctWords.join(' ') == 'She looks tired'),
      isTrue,
    );
    expect(
      d49c.any((item) => item.correctWords.join(' ') == 'I felt the ground shake'),
      isTrue,
    );
    expect(samplePracticeFor('E-GR-D-49C-P').length, 10);

    for (final id in ['E-GR-D-49-P', 'E-GR-D-49B-P', 'E-GR-D-49C-P']) {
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
