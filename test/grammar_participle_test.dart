import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('분사1·2·3이 맵 32–34에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-17-T'), ids.indexOf('E-GR-B-15B-P') + 1);
    expect(ids.indexOf('E-GR-B-18-T'), ids.indexOf('E-GR-B-17-P') + 1);
    expect(ids.indexOf('E-GR-B-19-T'), ids.indexOf('E-GR-B-18-P') + 1);
    expect(ids.indexOf('E-GR-B-20-T'), ids.indexOf('E-GR-B-19-P') + 1);

    final p1 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-17-T');
    expect(p1.unitIndex, 32);
    expect(p1.titleKo, '32 분사1');
    expect(p1.subtitleKo, '현재분사 · 명사가 하는 일을 붙이다');

    final p2 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-18-T');
    expect(p2.unitIndex, 33);
    expect(p2.subtitleKo.contains('받은 일과 결과'), isTrue);

    final p3 = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-B-19-T');
    expect(p3.unitIndex, 34);
    expect(p3.subtitleKo, '3단변화 · -ed와 불규칙');
  });

  test('분사1 이론은 진행형과 수식 자리, 승객 예문을 다룬다', () {
    final pages = theoryPagesFor('E-GR-B-17-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.any((page) => page.title.contains('진행형') || page.paragraphs.any((p) => p.contains('is flying'))), isTrue);
    expect(
      pages.any((page) => page.paragraphs.any((p) => p.contains('Waiting passengers'))),
      isTrue,
    );
    expect(glossaryFor('E-GR-B-17-T'), isNotEmpty);
    final checks = pages.expand((page) => page.miniChecks).toList();
    expect(checks.length, greaterThanOrEqualTo(12));
  });

  test('분사2 이론은 받은 일·완료된 결과와 fallen leaves를 가른다', () {
    final pages = theoryPagesFor('E-GR-B-18-T');
    expect(pages.any((page) => page.paragraphs.any((p) => p.contains('fallen leaves'))), isTrue);
    expect(pages.any((page) => page.paragraphs.any((p) => p.contains('was broken'))), isTrue);
    expect(glossaryFor('E-GR-B-18-T'), isNotEmpty);
    final a5 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b18-a5');
    expect(a5.options[a5.correctIndex], 'fallen leaves');
  });

  test('분사3 이론은 cut–cut–cut을 불규칙 세 칸으로 읽고 함정을 가른다', () {
    final pages = theoryPagesFor('E-GR-B-19-T');
    expect(pages.any((page) => page.title.contains('함정')), isTrue);
    final a3 = pages
        .expand((page) => page.miniChecks)
        .firstWhere((q) => q.id == 'b19-a3');
    expect(a3.correctIndex, 1);
    expect(a3.explanation.contains('끝소리 때문에 -ed를 못 붙이는 일반 규칙'), isTrue);
    expect(glossaryFor('E-GR-B-19-T'), isNotEmpty);
  });

  test('분사1·2·3 작문은 최종본 30문항이며 작문만 한다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-B-17-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-18-P'), isTrue);
    expect(grammarPracticeIsComposeOnly('E-GR-B-19-P'), isTrue);

    final b17 = practiceBankFor('E-GR-B-17-P');
    expect(b17.length, 30);
    expect(b17.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      b17.any((item) => item.correctWords.join(' ') == 'Waiting passengers stood at the gate'),
      isTrue,
    );
    expect(
      b17.any((item) => item.correctWords.join(' ') == 'A bird is flying'),
      isTrue,
    );

    final b18 = practiceBankFor('E-GR-B-18-P');
    expect(b18.length, 30);
    expect(
      b18.any((item) => item.correctWords.join(' ') == 'I saw a broken window'),
      isTrue,
    );
    expect(
      b18.any((item) => item.correctWords.join(' ') == 'The news surprised me'),
      isTrue,
    );

    final b19 = practiceBankFor('E-GR-B-19-P');
    expect(b19.length, 30);
    expect(
      b19.any((item) => item.correctWords.join(' ') == 'She cut the paper'),
      isTrue,
    );
    expect(
      b19.any((item) => item.correctWords.join(' ') == 'The ball was thrown'),
      isTrue,
    );

    expect(samplePracticeFor('E-GR-B-17-P'), hasLength(10));
    expect(samplePracticeFor('E-GR-B-18-P'), hasLength(10));
    expect(samplePracticeFor('E-GR-B-19-P'), hasLength(10));
  });

  test('분사 작문 오답 칩이 정답 토큰과 겹치지 않는다', () {
    for (final id in ['E-GR-B-17-P', 'E-GR-B-18-P', 'E-GR-B-19-P']) {
      final overlap = <String>[];
      for (final item in practiceBankFor(id)) {
        if (!item.isBuild) continue;
        final correct = item.correctWords.toSet();
        final dup = item.distractors.where(correct.contains).toList();
        if (dup.isNotEmpty) overlap.add('${item.id} $dup');
      }
      expect(overlap, isEmpty, reason: '$id\n${overlap.join('\n')}');
    }
  });
}
