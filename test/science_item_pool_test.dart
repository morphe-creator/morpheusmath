// ignore_for_file: avoid_print

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 보기 풀 문항: 풀 규칙(크기·중복·태그·충돌), 시드 재현성, 정답 위치 분포,
/// 정답이 가장 긴 보기인 문항 비율(목표 0.3 이내), 해설 길이를 검사한다.
/// 실행: flutter test test/science_item_pool_test.dart
void main() {
  final pools = [
    for (final s in ScienceItemRegistry.instance.sources)
      if (s is ScienceChoicePool) s,
  ];

  ScienceChoiceCandidate cand(
    String id,
    String text, {
    String? tag,
    String? group,
    List<String> conflicts = const [],
  }) =>
      ScienceChoiceCandidate(
        id: id,
        text: text,
        note: '$id 해설 조각이다. 이유를 한 줄로 쓴다. 이유를 한 줄로 쓴다.',
        tag: tag,
        conflictGroup: group,
        conflictsWith: conflicts,
      );

  test('등록된 풀이 하나 이상 있고 풀 규칙 검사를 통과한다', () {
    expect(pools, isNotEmpty);
    for (final pool in pools) {
      expect(pool.validate(), isEmpty, reason: pool.slotId);
      expect(pool.corrects.length, greaterThanOrEqualTo(ScienceChoicePool.minCorrects));
      expect(pool.wrongs.length, greaterThanOrEqualTo(ScienceChoicePool.minWrongs));
    }
  });

  test('모든 오답 후보에 오개념 태그와 해설 조각이 있다', () {
    for (final pool in pools) {
      for (final w in pool.wrongs) {
        expect(w.tag, isNotNull, reason: '${pool.slotId} ${w.id}');
        expect(w.tag!.trim(), isNotEmpty, reason: '${pool.slotId} ${w.id}');
        expect(w.note.trim(), isNotEmpty, reason: '${pool.slotId} ${w.id}');
      }
    }
  });

  test('충돌 그룹·충돌 쌍이 한 문항에 함께 나오지 않는다(시드 4000개)', () {
    for (final pool in pools) {
      final byText = {
        for (final c in [...pool.corrects, ...pool.wrongs]) c.text: c,
      };
      for (var seed = 0; seed < 4000; seed++) {
        final item = pool
            .materialize(ScienceItemSlots.randomFor(seed, pool.slotId))
            .item;
        final cands = [for (final t in item.choices) byText[t]!];
        for (var i = 0; i < cands.length; i++) {
          for (var j = i + 1; j < cands.length; j++) {
            expect(cands[i].conflictsWithCandidate(cands[j]), isFalse,
                reason: '${pool.slotId} seed=$seed ${cands[i].id}/${cands[j].id}');
          }
        }
      }
    }
  });

  test('구체화 결과는 기존 형식이고 정답 1 + 오답 3, 보기 중복 0이다', () {
    for (final pool in pools) {
      for (var seed = 0; seed < 1000; seed++) {
        final item = pool
            .materialize(ScienceItemSlots.randomFor(seed, pool.slotId))
            .item;
        expect(item.id, pool.slotId);
        expect(item.choices.length, pool.choiceCount);
        expect(item.choices.toSet().length, item.choices.length);
        final correctTexts = {for (final c in pool.corrects) c.text};
        final wrongTexts = {for (final w in pool.wrongs) w.text};
        expect(correctTexts.contains(item.choices[item.correctIndex]), isTrue);
        expect(
          item.choices.where(correctTexts.contains).length,
          1,
          reason: '정답 후보는 한 문항에 하나만 나온다',
        );
        expect(
          item.choices.where(wrongTexts.contains).length,
          pool.choiceCount - 1,
        );
      }
    }
  });

  test('같은 시드는 같은 문항, 시드가 다르면 조합이 달라진다', () {
    for (final pool in pools) {
      ScienceMaterializedItem make(int seed) => pool.materialize(
            ScienceItemSlots.randomFor(seed, pool.slotId),
            seed: seed,
          );
      final a = make(7);
      final b = make(7);
      expect(a.item.choices, b.item.choices);
      expect(a.item.correctIndex, b.item.correctIndex);
      expect(a.item.why, b.item.why);
      expect(a.traceId, '${pool.slotId}#7');
      final signatures = {for (var s = 0; s < 200; s++) make(s).signature};
      expect(signatures.length, greaterThan(50), reason: '조합 가짓수');
    }
  });

  test('정답 위치가 균등하다(시드 4000개, 위치별 22~28%)', () {
    for (final pool in pools) {
      final items = ScienceChoiceBalance.simulate(pool);
      final shares = ScienceChoiceBalance.positionShares(items, pool.choiceCount);
      print('${pool.slotId} position shares=$shares');
      for (var i = 0; i < shares.length; i++) {
        expect(shares[i], inInclusiveRange(ScienceChoiceBalance.positionLow, ScienceChoiceBalance.positionHigh),
            reason: '${pool.slotId} 위치 $i');
      }
    }
  });

  test('정답이 가장 긴 보기인 문항 비율이 0.3 이내이고 8자 이상 긴 정답은 10% 이하다', () {
    for (final pool in pools) {
      final report = ScienceChoiceBalance.analyzePool(pool);
      print(report.toText());
      expect(report.stats.longestRatio,
          lessThanOrEqualTo(ScienceChoiceBalance.targetLongestRatio),
          reason: '${pool.slotId} 최장 보기 정답 비율');
      expect(report.stats.bigGapRatioOfAll,
          lessThanOrEqualTo(ScienceChoiceBalance.targetBigGapRatio),
          reason: '${pool.slotId} 8자 이상 더 긴 정답');
    }
  });

  test('해설(정답 조각 + 오답 조각)은 40~130자다', () {
    for (final pool in pools) {
      for (var seed = 0; seed < 2000; seed++) {
        final item = pool
            .materialize(ScienceItemSlots.randomFor(seed, pool.slotId))
            .item;
        expect(item.why.length,
            inInclusiveRange(ScienceChoicePool.minWhyLength, ScienceChoicePool.maxWhyLength),
            reason: '${pool.slotId} seed=$seed');
      }
    }
  });

  group('검증 도구 자체', () {
    test('정답 후보만 유난히 긴 풀은 최장 보기 비율 목표를 넘는 것으로 잡는다', () {
      final bad = ScienceChoicePool(
        slotId: 'T-01-P-1',
        question: '질문이다?',
        corrects: [
          cand('A1', '이 보기는 정답이라서 일부러 아주 길게 늘여 쓴 문장이다 하나'),
          cand('A2', '이 보기는 정답이라서 일부러 아주 길게 늘여 쓴 문장이다 둘'),
          cand('A3', '이 보기는 정답이라서 일부러 아주 길게 늘여 쓴 문장이다 셋'),
        ],
        wrongs: [
          for (var i = 1; i <= 8; i++) cand('D$i', '짧은 오답 $i', tag: '태그$i'),
        ],
      );
      expect(bad.validate(), isEmpty);
      final report = ScienceChoiceBalance.analyzePool(bad, draws: 500);
      expect(report.meetsLongestTarget, isFalse);
      expect(report.stats.longestRatio, greaterThan(0.9));
      expect(report.toText(), contains('주의'));
    });

    test('길이가 비슷한 풀은 목표를 만족하는 것으로 본다', () {
      final ok = ScienceChoicePool(
        slotId: 'T-01-P-2',
        question: '질문이다?',
        corrects: [for (var i = 1; i <= 3; i++) cand('A$i', '정답 문장 열 두 글자 $i번')],
        wrongs: [
          for (var i = 1; i <= 8; i++) cand('D$i', '오답 문장 열 두 글자 $i번', tag: '태그$i'),
        ],
      );
      final report = ScienceChoiceBalance.analyzePool(ok, draws: 500);
      expect(report.stats.longestRatio, 0);
      expect(report.meetsLongestTarget, isTrue);
    });

    test('길이 통계는 단독 최장이 아닌 동률 문항을 비교 대상에서 뺀다', () {
      const tie = SciencePredictItem(
        id: 'x', question: 'q', choices: ['가나다', '라마바', '사아'],
        correctIndex: 0, why: 'w');
      const win = SciencePredictItem(
        id: 'y', question: 'q', choices: ['가나다라', '라마바', '사아'],
        correctIndex: 0, why: 'w');
      final stats = ScienceChoiceBalance.measure([tie, win]);
      expect(stats.total, 2);
      expect(stats.comparable, 1);
      expect(stats.correctLongest, 1);
      expect(stats.longestRatio, 1);
      expect(stats.longestRatioOfAll, 0.5);
    });

    test('풀 규칙 위반을 잡는다(크기·중복·태그·충돌 대상·해설 길이)', () {
      final small = ScienceChoicePool(
        slotId: 'T-01-P-3',
        question: '질문이다?',
        corrects: [cand('A1', '정답 하나'), cand('A1', '정답 하나')],
        wrongs: [
          cand('D1', '오답 하나'),
          ScienceChoiceCandidate(
            id: 'D2', text: '오답 둘', note: '짧다', tag: '태그',
            conflictsWith: const ['없는id'],
          ),
        ],
      );
      final problems = small.validate().join('\n');
      expect(problems, contains('정답 후보 2개'));
      expect(problems, contains('오답 후보 2개'));
      expect(problems, contains('후보 id 중복 A1'));
      expect(problems, contains('보기 문장 중복'));
      expect(problems, contains('D1 오개념 태그가 없다'));
      expect(problems, contains('충돌 대상 없는id'));
    });

    test('충돌 때문에 오답을 채울 수 없는 풀은 검증과 출제가 모두 실패한다', () {
      final stuck = ScienceChoicePool(
        slotId: 'T-01-P-4',
        question: '질문이다?',
        corrects: [
          for (var i = 1; i <= 3; i++) cand('A$i', '정답 문장 $i번', group: 'g'),
        ],
        wrongs: [
          for (var i = 1; i <= 8; i++)
            cand('D$i', '오답 문장 $i번', tag: '태그$i', group: i <= 6 ? 'g' : null),
        ],
      );
      expect(stuck.validate().join('\n'), contains('충돌 없이 오답 3개를 뽑을 수 없다'));
      expect(() => stuck.materialize(Random(1)), throwsStateError);
    });

    test('보기 3개짜리 풀(암기 퀴즈용)도 만든다', () {
      final three = ScienceChoicePool(
        slotId: 'T-01-M-1',
        question: '질문이다?',
        choiceCount: 3,
        explainWrongCount: 1,
        corrects: [for (var i = 1; i <= 3; i++) cand('A$i', '정답 문장 열 두 글자 $i번')],
        wrongs: [
          for (var i = 1; i <= 8; i++) cand('D$i', '오답 문장 열 두 글자 $i번', tag: '태그$i'),
        ],
      );
      expect(three.validate(), isEmpty);
      final items = ScienceChoiceBalance.simulate(three, draws: 3000);
      expect(items.every((i) => i.choices.length == 3), isTrue);
      final shares = ScienceChoiceBalance.positionShares(items, 3);
      for (final s in shares) {
        expect(s, inInclusiveRange(0.30, 0.37));
      }
    });
  });
}
