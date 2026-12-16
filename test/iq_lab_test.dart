import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_item_bank.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item_type.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_plan.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_estimate.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_result.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';

void main() {
  test('유형이 여덟 개다', () {
    expect(IqItemTypes.all, hasLength(8));
    expect(IqItemTypes.all.map((e) => e.labelKo).toList(), [
      '행렬',
      '수열',
      '유추',
      '다른 것 찾기',
      '회전',
      '접기',
      '규칙',
      '대칭',
    ]);
    expect(IqGeneratorCatalog.generators, hasLength(8));
  });

  test('구성은 30문항 진단 뒤 6~8단계로 적응 분기한다', () {
    expect(IqSessionPlan.levels, 8);
    expect(IqSessionPlan.itemsPerLevel, 6);
    expect(IqSessionPlan.itemCount, 30);
    expect(IqSessionPlan.composition, hasLength(5));
    for (final row in IqSessionPlan.composition) {
      expect(row, hasLength(6));
    }
    final totals = IqSessionPlan.typeTotals();
    expect(totals[IqItemTypes.matrix.id], 5);
    expect(totals[IqItemTypes.series.id], 5);
    expect(totals[IqItemTypes.analogy.id], 5);
    expect(totals[IqItemTypes.oddOne.id], 3);
    expect(totals[IqItemTypes.rotation.id], 4);
    expect(totals[IqItemTypes.folding.id], 3);
    expect(totals[IqItemTypes.numberRule.id], 2);
    expect(totals[IqItemTypes.symmetry.id], 3);
    expect(totals.values.reduce((a, b) => a + b), 30);
    expect(IqSessionPlan.advancedComposition, hasLength(16));
    expect(IqSessionPlan.challengeComposition, hasLength(8));
  });

  test('같은 시드는 같은 문항을 만든다', () {
    for (final gen in IqGeneratorCatalog.generators) {
      for (final difficulty in [1, 3, 5, 6, 8]) {
        final a = gen.generate(seed: 42, difficulty: difficulty);
        final b = gen.generate(seed: 42, difficulty: difficulty);
        expect(a.id, b.id);
        expect(a.puzzleKey, b.puzzleKey);
        expect(a.stem, b.stem);
        expect(a.choices, b.choices);
        expect(a.answerIndex, b.answerIndex);
        expect(a.answerIndex, inInclusiveRange(0, a.choices.length - 1));
        expect(a.choices, hasLength(4));
        expect(a.explanationKo.trim(), isNotEmpty);
        expect(a.difficulty, difficulty);
      }
    }
  });

  test('세션은 30문항이고 진단 1단계부터 5단계로 올라간다', () {
    final session = IqGeneratorCatalog.startSession(
      const IqSessionArgs(seed: 20261125),
    );
    expect(session.items, hasLength(30));
    for (var level = 1; level <= 5; level++) {
      final slice = session.items.sublist((level - 1) * 6, level * 6);
      expect(slice, hasLength(6));
      expect(slice.every((e) => e.difficulty == level), isTrue);
    }
    for (var i = 1; i < session.items.length; i++) {
      expect(
        session.items[i].difficulty,
        greaterThanOrEqualTo(session.items[i - 1].difficulty),
      );
    }
  });

  test('단계 안의 뒤 3문항이 앞 3문항보다 어렵지 않게는 않다', () {
    final session = IqGeneratorCatalog.startSession(
      const IqSessionArgs(seed: 99),
    );
    for (var level = 1; level <= 5; level++) {
      final slice = session.items.sublist((level - 1) * 6, level * 6);
      final easyMax = slice.take(3).map((e) => e.complexity).reduce(max);
      final hardMin = slice.skip(3).map((e) => e.complexity).reduce(min);
      expect(hardMin, greaterThanOrEqualTo(easyMax), reason: 'level $level');
    }
  });

  test('한 세션의 지문은 겹치지 않는다', () {
    for (final seed in [1, 7, 20261125]) {
      final items = IqItemBank.buildSessionItems(seed: seed);
      expect(items.map((e) => e.puzzleKey).toSet(), hasLength(30));
    }
  });

  test('정답 자리는 40~60% 범위이고 한쪽으로 치우치지 않는다', () {
    for (final seed in [1, 2, 7, 99, 20261125]) {
      final items = IqItemBank.buildSessionItems(seed: seed);
      final counts = List<int>.filled(4, 0);
      for (final item in items) {
        expect(item.answerIndex, inInclusiveRange(0, 3));
        counts[item.answerIndex]++;
      }
      final early = counts[0] + counts[1];
      expect(early, inInclusiveRange(12, 18), reason: 'seed $seed counts=$counts');
      for (var i = 0; i < 4; i++) {
        expect(counts[i], inInclusiveRange(5, 10), reason: 'pos $i seed $seed');
      }
    }
  });

  test('은행은 유형×단계마다 30개 이상이고 지문이 서로 다르다', () {
    for (final type in IqItemTypes.all) {
      for (var level = 1; level <= 8; level++) {
        final items = IqItemBank.itemsFor(type.id, level);
        expect(
          items.length,
          greaterThanOrEqualTo(IqSessionPlan.minBankPerBucket),
          reason: '${type.id} $level count=${items.length}',
        );
        expect(
          items.map((e) => e.puzzleKey).toSet().length,
          items.length,
          reason: '${type.id} $level unique',
        );
        expect(items.every((e) => e.difficulty == level), isTrue);
        expect(items.every((e) => e.typeId == type.id), isTrue);
      }
    }
  });

  test('같은 시드는 같은 세션이고 다른 시드는 반복이 적다', () {
    final a = IqItemBank.buildSessionItems(seed: 11);
    final b = IqItemBank.buildSessionItems(seed: 11);
    expect(
      a.map((e) => e.puzzleKey).toList(),
      b.map((e) => e.puzzleKey).toList(),
    );
    final c = IqItemBank.buildSessionItems(seed: 12);
    final overlap = a.map((e) => e.puzzleKey).toSet().intersection(
      c.map((e) => e.puzzleKey).toSet(),
    );
    expect(overlap.length, lessThan(14));
    expect(IqSessionArgs.fresh().hasTimeLimit, isFalse);
    expect(
      const IqSessionArgs(seed: 1, timeLimitSeconds: 1500).hasTimeLimit,
      isTrue,
    );
  });

  test('결과는 유형별·단계별과 난이도를 반영한 추정 IQ가 있다', () {
    final session = IqGeneratorCatalog.startSession(
      const IqSessionArgs(seed: 20261125),
    );
    for (var i = 0; i < session.length; i++) {
      session.answer(i, session.items[i].answerIndex);
      if (i + 1 == session.length) IqItemBank.extendAdaptiveSession(session);
    }
    final result = session.toResult();
    expect(result.total, 46);
    expect(result.correct, 46);
    expect(result.reachedLevel, 8);
    expect(result.byLevel.length, 6);
    expect(result.byType.length, 8);
    expect(result.noteKo, contains('연습용'));
    expect(result.iqEstimate, IqEstimate.maxIq);
    expect(result.toJson()['iqEstimate'], IqEstimate.maxIq);
    expect(result.toJson().containsKey('iqScore'), isFalse);
    expect(result.toJson()['reachedLevel'], 8);
    for (final score in result.byLevel.values) {
      expect(score.correct, score.attempted);
    }
  });

  test('도달 단계는 과반을 연속으로 맞힌 최고 단계다', () {
    final session = IqGeneratorCatalog.startSession(
      const IqSessionArgs(seed: 3),
    );
    for (var i = 0; i < session.length; i++) {
      final item = session.items[i];
      final correct = item.answerIndex;
      final pass = item.difficulty <= 3;
      session.answer(i, pass ? correct : (correct + 1) % 4);
    }
    final result = session.toResult();
    expect(result.reachedLevel, 3);
    expect(result.byLevel[3]!.correct, 6);
    expect(result.byLevel[4]!.correct, 0);
    expect(result.correct, 18);
    expect(
      IqResult.computeReachedLevel({
        1: const IqTypeScore(attempted: 8, correct: 4),
        2: const IqTypeScore(attempted: 8, correct: 3),
        3: const IqTypeScore(attempted: 8, correct: 8),
      }),
      1,
    );
  });

  test('틀린 답은 유형별·단계별로만 센다', () {
    final session = IqGeneratorCatalog.startSession(
      const IqSessionArgs(seed: 7),
    );
    for (var i = 0; i < session.length; i++) {
      final correct = session.items[i].answerIndex;
      session.answer(i, i.isEven ? correct : (correct + 1) % 4);
    }
    final result = session.toResult();
    expect(result.correct, 15);
    expect(result.total, 30);
    var typed = 0;
    for (final score in result.byType.values) {
      typed += score.attempted;
      expect(score.correct, inInclusiveRange(0, score.attempted));
    }
    expect(typed, 30);
    var leveled = 0;
    for (final score in result.byLevel.values) {
      leveled += score.attempted;
    }
    expect(leveled, 30);
    expect(result.iqEstimate, inInclusiveRange(IqEstimate.minIq, IqEstimate.maxIq));
    expect(result.toJson().containsKey('iqEstimate'), isTrue);
  });
}
