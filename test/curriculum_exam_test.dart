import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';
import 'package:morpheusmath/features/history/data/history_world_exam.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_domains.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_exam.dart';

void main() {
  test('범위 모의시험 노랑별은 문항 2개당 1개다', () {
    expect(StarEconomy.rangeExamYellowCost(10), 5);
    expect(StarEconomy.rangeExamYellowCost(20), 10);
    expect(StarEconomy.rangeExamYellowCost(30), 15);
    expect(StarEconomy.rangeExamYellowCost(0), 0);
    expect(CurriculumExam.yellowStarCost(10), 5);
    expect(CurriculumExam.questionCounts, [10, 20, 30]);
  });

  test('출제는 무작위로 중복 없이 뽑고, 요청 수가 풀보다 크면 있는 만큼만 뽑는다', () {
    final pool = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: {'h2-111'},
    );
    expect(pool, isNotEmpty);
    final small = pool.take(7).toList(growable: false);
    expect(CurriculumExam.cappedCount(30, small.length), 7);
    final picked = CurriculumExam.pick(small, 30, random: Random(3));
    expect(picked, hasLength(7));
    expect(picked.map((item) => item.id).toSet(), hasLength(7));
    expect(CurriculumExam.pick(const [], 10), isEmpty);
  });

  test('한국사 범위 필터는 고른 존의 연습문제만 모은다', () {
    final mid = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: {'h2-111'},
    );
    expect(mid, isNotEmpty);
    for (final item in mid) {
      expect(item.id.startsWith('HST2-111-'), isTrue, reason: item.id);
    }
  });

  test('국어 문법 범위 필터는 고른 존의 연습문제만 모은다', () {
    final scopes = KoreanGrammarExam.scopesOf(KoreanGrammarDomain.phoneme);
    expect(scopes, isNotEmpty);
    final first = scopes.first;
    final pool = KoreanGrammarExam.practicePool(
      domain: KoreanGrammarDomain.phoneme,
      zoneIds: {first.id},
    );
    expect(pool, isNotEmpty);
    final otherId = scopes.length > 1 ? scopes[1].id : first.id;
    if (otherId != first.id) {
      final other = KoreanGrammarExam.practicePool(
        domain: KoreanGrammarDomain.phoneme,
        zoneIds: {otherId},
      );
      final ids = pool.map((item) => item.id).toSet();
      for (final item in other) {
        expect(ids.contains(item.id), isFalse, reason: item.id);
      }
    }
  });

  test('세계사 범위 필터는 고른 대단원의 연습문제만 모으며 보기 순서를 유지한다', () {
    final scopes = HistoryWorldExam.scopesOf();
    expect(scopes, isNotEmpty);
    final first = scopes.first;
    final pool = HistoryWorldExam.practicePool({first.id});
    expect(pool, isNotEmpty);
    for (final item in pool) {
      expect(item.keepChoiceOrder, isTrue);
      expect(item.choices, isNotEmpty);
      expect(item.correctIndex, inInclusiveRange(0, item.choices.length - 1));
    }
    if (scopes.length > 1) {
      final other = HistoryWorldExam.practicePool({scopes[1].id});
      final ids = pool.map((item) => item.id).toSet();
      for (final item in other) {
        expect(ids.contains(item.id), isFalse, reason: item.id);
      }
    }
  });
}
