import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

void main() {
  test('OX 문항은 보기 순서를 바꾸지 않는다', () {
    const original = GrammarMcProblem.ox(
      id: 'b17-m1',
      prompt: '확인',
      sentence: '진술',
      correctIsO: false,
      explanation: '해설',
    );

    final balanced = original.balancedForDisplay();

    expect(original.isOxQuiz, isTrue);
    expect(balanced.options, ['O', 'X']);
    expect(balanced.correctIndex, 1);
    expect(balanced.options[balanced.correctIndex], 'X');
    expect(balanced.correctLabel, 'X');
  });

  test('보기 재배치 후에도 정답 문구와 해설을 보존한다', () {
    const original = GrammarMcProblem(
      id: 'b12-1',
      prompt: '질문',
      sentence: '문장',
      options: ['오답 A', '정답', '오답 B', '오답 C'],
      correctIndex: 1,
      explanation: '해설',
      summary: '요점',
      solution: '풀이',
    );

    final balanced = original.balancedForDisplay();

    expect(balanced.options[balanced.correctIndex], '정답');
    expect(balanced.options.toSet(), original.options.toSet());
    expect(balanced.explanation, original.explanation);
    expect(balanced.summary, original.summary);
    expect(balanced.solution, original.solution);
    expect(balanced.balancedForDisplay().options, balanced.options);
    expect(balanced.balancedForDisplay().correctIndex, balanced.correctIndex);
  });

  test('관사 단원은 주어의 수 다음, 명사 곁길·핵심문장5·전치사구·1형식 앞에 온다', () {
    final ids = grammarBasicUnit1Levels.map((level) => level.id).toList();
    expect(ids.indexOf('E-GR-B-01B-T'), ids.indexOf('E-GR-B-01-P') + 1);
    expect(ids.indexOf('E-GR-B-ART-T'), ids.indexOf('E-GR-B-01B-P') + 1);
    expect(ids.indexOf('E-GR-B-ART-P'), ids.indexOf('E-GR-B-ART-T') + 1);
    expect(ids.indexOf('E-GR-B-ARTB-T'), ids.indexOf('E-GR-B-ART-P') + 1);
    expect(ids.indexOf('E-GR-B-NOUN-T'), ids.indexOf('E-GR-B-ARTB-P') + 1);
    expect(ids.indexOf('E-GR-B-NOUN-P'), ids.indexOf('E-GR-B-NOUN-T') + 1);
    expect(ids.indexOf('E-GR-B-FIVE-T'), ids.indexOf('E-GR-B-NOUN-P') + 1);
    expect(ids.indexOf('E-GR-B-FIVE-P'), ids.indexOf('E-GR-B-FIVE-T') + 1);
    expect(ids.indexOf('E-GR-B-PREP-T'), ids.indexOf('E-GR-B-FIVE-P') + 1);
    expect(ids.indexOf('E-GR-B-PREP-P'), ids.indexOf('E-GR-B-PREP-T') + 1);
    expect(ids.indexOf('E-GR-B-QTY-T'), ids.indexOf('E-GR-B-PREP-P') + 1);
    expect(ids.indexOf('E-GR-B-QTY-P'), ids.indexOf('E-GR-B-QTY-T') + 1);
    expect(ids.indexOf('E-GR-B-02-T'), ids.indexOf('E-GR-B-QTY-P') + 1);
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-ART-T')
          .unitIndex,
      3,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-ARTB-T')
          .unitIndex,
      4,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-NOUN-T')
          .unitIndex,
      5,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-NOUN-T')
          .branchFromUnitIndex,
      4,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-FIVE-T')
          .unitIndex,
      6,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-FIVE-T')
          .branchFromUnitIndex,
      isNull,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-PREP-T')
          .unitIndex,
      7,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-PREP-T')
          .branchFromUnitIndex,
      4,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-QTY-T')
          .branchFromUnitIndex,
      4,
    );
    expect(
      grammarBasicUnit1Levels
          .firstWhere((level) => level.id == 'E-GR-B-02-T')
          .unitIndex,
      8,
    );
  });

  test('관사2·명사 곁길 연습 샘플이 비지 않는다', () {
    final artb = samplePracticeFor('E-GR-B-ARTB-P', random: math.Random(1));
    final noun = samplePracticeFor('E-GR-B-NOUN-P', random: math.Random(1));
    final five = samplePracticeFor('E-GR-B-FIVE-P', random: math.Random(1));
    final prep = samplePracticeFor('E-GR-B-PREP-P', random: math.Random(1));
    final qty = samplePracticeFor('E-GR-B-QTY-P', random: math.Random(1));
    expect(artb, isNotEmpty);
    expect(noun, isNotEmpty);
    expect(five, isNotEmpty);
    expect(prep, isNotEmpty);
    expect(qty, isNotEmpty);
    expect(
      artb.every((item) => item.kind == GrammarPracticeKind.interpret),
      isTrue,
    );
    expect(
      noun.every((item) => item.kind == GrammarPracticeKind.interpret),
      isTrue,
    );
    expect(
      five.every((item) => item.kind == GrammarPracticeKind.interpret),
      isTrue,
    );
    expect(
      prep.every((item) => item.kind == GrammarPracticeKind.interpret),
      isTrue,
    );
    expect(
      qty.every((item) => item.kind == GrammarPracticeKind.interpret),
      isTrue,
    );
  });

  test('연습은 기본적으로 작문 위주, 순환1 퀴즈 캡스톤만 해석', () {
    const composeIds = ['E-GR-B-00-P', 'E-GR-B-01-P', 'E-GR-B-07-P'];
    for (final id in composeIds) {
      final session = samplePracticeFor(id, random: math.Random(1));
      expect(session, hasLength(10), reason: id);
      expect(
        session.every((item) => item.kind == GrammarPracticeKind.compose),
        isTrue,
        reason: id,
      );
    }

    const applyIds = [
      'E-GR-B-08-P',
      'E-GR-B-08B-P',
      'E-GR-B-11-P',
      'E-GR-B-17-P',
      'E-GR-B-ART-P',
      'E-GR-B-18-P',
      'E-GR-B-20-P',
    ];
    for (final id in applyIds) {
      final session = samplePracticeFor(id, random: math.Random(2));
      final writing = session.where((item) => item.isBuild).length;
      final interpret = session
          .where((item) => item.kind == GrammarPracticeKind.interpret)
          .length;
      expect(writing >= interpret, isTrue, reason: id);
      expect(interpret <= 2, isTrue, reason: id);
    }

    final b19 = samplePracticeFor('E-GR-B-19-P', random: math.Random(2));
    expect(b19, hasLength(10));
    expect(
      b19.every((item) => item.kind == GrammarPracticeKind.compose),
      isTrue,
    );

    final a = samplePracticeFor(
      'E-GR-B-17-P',
      random: math.Random(3),
    ).map((item) => item.id).toList();
    final b = samplePracticeFor(
      'E-GR-B-17-P',
      random: math.Random(4),
    ).map((item) => item.id).toList();
    expect(a, isNot(equals(b)));
  });

  test('단원별 표시 정답은 40% 이하이고 같은 위치가 3연속 나오지 않는다', () {
    void verify(String id, List<GrammarMcProblem> problems) {
      final choices = problems
          .where((problem) => !problem.isOxQuiz && problem.options.length >= 2)
          .toList(growable: false);
      if (choices.isEmpty) return;

      for (var i = 2; i < choices.length; i++) {
        expect(
          choices[i - 2].correctIndex == choices[i - 1].correctIndex &&
              choices[i - 1].correctIndex == choices[i].correctIndex,
          isFalse,
          reason:
              '$id: ${choices[i - 2].id}, ${choices[i - 1].id}, ${choices[i].id}',
        );
      }

      final optionLengths = choices
          .map((problem) => problem.options.length)
          .toSet();
      for (final optionLength in optionLengths) {
        final sameSize = choices
            .where((problem) => problem.options.length == optionLength)
            .toList(growable: false);
        if (sameSize.length < 3) continue;
        final counts = List<int>.filled(optionLength, 0);
        for (final problem in sameSize) {
          counts[problem.correctIndex]++;
        }
        final highest = counts.reduce(math.max);
        final mathematicallyLowestShare =
            (sameSize.length / optionLength).ceil() / sameSize.length;
        final allowedShare = math.max(0.4, mathematicallyLowestShare);
        expect(
          highest / sameSize.length,
          lessThanOrEqualTo(allowedShare),
          reason: '$id ($optionLength choices): $counts / ${sameSize.length}',
        );
      }
    }

    for (final level in grammarBasicUnit1Levels.where(
      (level) => level.isTheory,
    )) {
      final pages = balanceGrammarTheoryPagesForDisplay(
        theoryPagesFor(level.id),
      );
      verify(
        level.familyId,
        pages.expand((page) => page.miniChecks).toList(growable: false),
      );
    }

    for (final level in grammarBasicUnit1Levels.where(
      (level) => level.isPractice,
    )) {
      final items = balanceGrammarPracticeItemsForDisplay(
        practiceBankFor(
          level.id,
        ).where((item) => item.kind == GrammarPracticeKind.interpret),
      );
      verify(
        level.familyId,
        items.map((item) => item.asMcProblem()).toList(growable: false),
      );
    }
  });

  test('공개 원본 API도 별도 재배치 호출 없이 정답 위치가 고르다', () {
    void verify(String id, Iterable<GrammarMcProblem> source) {
      final problems = source
          .where((problem) => !problem.isOxQuiz && problem.options.length >= 2)
          .toList(growable: false);
      for (var i = 2; i < problems.length; i++) {
        expect(
          problems[i - 2].correctIndex == problems[i - 1].correctIndex &&
              problems[i - 1].correctIndex == problems[i].correctIndex,
          isFalse,
          reason: '$id: 같은 위치가 3번 연속 노출됨',
        );
      }
      for (final optionLength
          in problems.map((q) => q.options.length).toSet()) {
        final sameSize = problems
            .where((q) => q.options.length == optionLength)
            .toList(growable: false);
        if (sameSize.length < 3) continue;
        final counts = List<int>.filled(optionLength, 0);
        for (final problem in sameSize) {
          counts[problem.correctIndex]++;
        }
        final allowed = math.max(
          0.4,
          (sameSize.length / optionLength).ceil() / sameSize.length,
        );
        expect(
          counts.reduce(math.max) / sameSize.length,
          lessThanOrEqualTo(allowed),
          reason: '$id: $counts',
        );
      }
    }

    for (final level in grammarBasicUnit1Levels.where(
      (level) => level.isTheory,
    )) {
      verify(
        level.id,
        theoryPagesFor(level.id).expand((page) => page.miniChecks),
      );
    }
    for (final level in grammarBasicUnit1Levels.where(
      (level) => level.isPractice,
    )) {
      verify(
        level.id,
        practiceBankFor(level.id)
            .where((item) => item.kind == GrammarPracticeKind.interpret)
            .map((item) => item.asMcProblem()),
      );
    }
  });

  test('OX가 두 문항 이상인 단원은 O/X가 40~60%로 나뉘다', () {
    final violations = <String>[];
    for (final level in grammarBasicUnit1Levels.where(
      (level) => level.isTheory,
    )) {
      final ox = theoryPagesFor(level.id)
          .expand((page) => page.miniChecks)
          .where((problem) => problem.isOxQuiz)
          .toList(growable: false);
      if (ox.length < 2) continue;
      final oCount = ox.where((problem) => problem.correctIndex == 0).length;
      final ratio = oCount / ox.length;
      final minimumBalancedRatio = (ox.length ~/ 2) / ox.length;
      final maximumBalancedRatio = ((ox.length + 1) ~/ 2) / ox.length;
      if (ratio < minimumBalancedRatio || ratio > maximumBalancedRatio) {
        final answers = ox
            .map(
              (problem) =>
                  '${problem.id}:${problem.correctIndex == 0 ? 'O' : 'X'}',
            )
            .join(', ');
        violations.add(
          '${level.familyId}: O $oCount / ${ox.length} ($answers)',
        );
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
