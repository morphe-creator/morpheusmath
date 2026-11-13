import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('총괄평가1이 맵 50에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-50-T'), ids.indexOf('E-GR-D-49C-P') + 1);
    expect(ids.indexOf('E-GR-D-51-T'), ids.indexOf('E-GR-D-50-P') + 1);
    expect(ids.indexOf('E-GR-D-52-T'), ids.indexOf('E-GR-D-51-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');

    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-50-T');
    expect(theory.unitIndex, 50);
    expect(theory.titleKo, '50 총괄평가1');
    expect(theory.subtitleKo.contains('뼈대'), isTrue);
  });

  test('총괄평가1 개념은 영역 설명 뒤 개념확인 A, 끝은 영역 진단이다', () {
    final pages = theoryPagesFor('E-GR-D-50-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.last.title, grammarEvalDiagnosisTitle);
    expect(
      pages[pages.length - 2].title,
      '마지막 한 줄',
    );
    expect(
      pages.any((page) => page.title.startsWith('개념확인 B')),
      isTrue,
    );
    expect(
      pages.any(
        (page) =>
            !page.title.startsWith('개념확인') &&
            page.title != '마지막 한 줄' &&
            page.title != grammarEvalDiagnosisTitle &&
            page.miniChecks.isNotEmpty,
      ),
      isTrue,
    );
    expect(
      pages.expand((page) => page.miniChecks).every((q) => q.areaId.isNotEmpty),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-50-T'), isNotEmpty);
  });

  test('총괄평가1 작문은 영역 태그 30문항이며 세션은 무작위 10문항이다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-50-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-50-P');
    expect(bank.length, 30);
    expect(bank.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(bank.every((item) => item.areaId.isNotEmpty), isTrue);
    expect(
      eval1Areas.every((area) => bank.any((item) => item.areaId == area.id)),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'The dog barked loudly at night'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'They kept the room clean'),
      isTrue,
    );

    for (final item in bank) {
      expect(item.distractors.any(item.correctWords.contains), isFalse, reason: item.id);
      expect(item.prompt, '한글로 주어진 말을 영어 문장으로 만드세요.');
      expect(item.koreanGloss.contains(item.correctWords.join(' ')), isFalse);
    }

    final a = samplePracticeFor('E-GR-D-50-P', random: Random(1));
    final b = samplePracticeFor('E-GR-D-50-P', random: Random(2));
    expect(a.length, 10);
    expect(b.length, 10);
    expect(a.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(
      a.map((item) => item.id).toList(),
      isNot(bank.take(10).map((item) => item.id).toList()),
    );
    expect(
      a.map((item) => item.id).join(','),
      isNot(b.map((item) => item.id).join(',')),
    );
  });

  test('총괄평가 영역 점수는 맞은 영역과 다시 볼 영역을 가른다', () {
    final scores = scoreGrammarAreas(
      areas: eval1Areas,
      results: const [
        GrammarItemResult(areaId: 'core', correct: true),
        GrammarItemResult(areaId: 'core', correct: true),
        GrammarItemResult(areaId: 'oc', correct: true),
        GrammarItemResult(areaId: 'oc', correct: false),
        GrammarItemResult(areaId: 'pattern', correct: false),
      ],
    );
    expect(scores.firstWhere((s) => s.area.id == 'core').allCorrect, isTrue);
    expect(scores.firstWhere((s) => s.area.id == 'oc').hasWrong, isTrue);
    expect(scores.firstWhere((s) => s.area.id == 'apply').attempted, isFalse);
  });

  test('총괄평가2가 맵 51에 이어진다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-D-51-T'), ids.indexOf('E-GR-D-50-P') + 1);
    expect(ids.indexOf('E-GR-D-52-T'), ids.indexOf('E-GR-D-51-P') + 1);
    expect(ids.last, 'E-GR-D-59B-P');
    final theory = grammarBasicUnit1Levels
        .firstWhere((level) => level.id == 'E-GR-D-51-T');
    expect(theory.unitIndex, 51);
    expect(theory.titleKo, '51 총괄평가2');
    expect(theory.subtitleKo.contains('안쪽'), isTrue);
  });

  test('총괄평가2 개념은 영역 설명 뒤 개념확인 A, 끝은 영역 진단이다', () {
    final pages = theoryPagesFor('E-GR-D-51-T');
    expect(pages.first.title, '이 단원의 목표');
    expect(pages.last.title, grammarEvalDiagnosisTitle);
    expect(pages[pages.length - 2].title, '마지막 한 줄');
    expect(pages.any((page) => page.title.startsWith('개념확인 B')), isTrue);
    expect(
      pages.expand((page) => page.miniChecks).every((q) => q.areaId.isNotEmpty),
      isTrue,
    );
    expect(glossaryFor('E-GR-D-51-T'), isNotEmpty);
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('I saw the boy swimming')),
      ),
      isTrue,
    );
    expect(
      pages.any(
        (page) => page.paragraphs.any((p) => p.contains('He was seen to enter')),
      ),
      isTrue,
    );
  });

  test('총괄평가2 작문은 영역 태그 30문항이며 세션은 무작위 10문항이다', () {
    expect(grammarPracticeIsComposeOnly('E-GR-D-51-P'), isTrue);
    final bank = practiceBankFor('E-GR-D-51-P');
    expect(bank.length, 30);
    expect(bank.every((item) => item.kind == GrammarPracticeKind.compose), isTrue);
    expect(bank.every((item) => item.areaId.isNotEmpty), isTrue);
    expect(
      eval2Areas.every((area) => bank.any((item) => item.areaId == area.id)),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'I saw the boy swimming'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'I got my phone fixed'),
      isTrue,
    );
    expect(
      bank.any((item) => item.correctWords.join(' ') == 'He was made to wait'),
      isTrue,
    );
    for (final item in bank) {
      expect(item.distractors.any(item.correctWords.contains), isFalse, reason: item.id);
      expect(item.prompt, '한글로 주어진 말을 영어 문장으로 만드세요.');
      expect(item.koreanGloss.contains(item.correctWords.join(' ')), isFalse);
    }
    final a = samplePracticeFor('E-GR-D-51-P', random: Random(1));
    final b = samplePracticeFor('E-GR-D-51-P', random: Random(2));
    expect(a.length, 10);
    expect(b.length, 10);
    expect(
      a.map((item) => item.id).join(','),
      isNot(b.map((item) => item.id).join(',')),
    );
  });
}
