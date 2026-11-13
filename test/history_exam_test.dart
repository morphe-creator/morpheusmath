import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';

void main() {
  test('범위 필터는 고른 존의 연습문제만 모은다', () {
    final mid = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: {'h2-111'},
    );
    expect(mid, isNotEmpty);
    for (final item in mid) {
      expect(item.id.startsWith('HST2-111-'), isTrue, reason: item.id);
    }

    final other = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: {'h2-112'},
    );
    expect(other, isNotEmpty);
    final midIds = mid.map((item) => item.id).toSet();
    for (final item in other) {
      expect(item.id.startsWith('HST2-112-'), isTrue, reason: item.id);
      expect(midIds.contains(item.id), isFalse, reason: item.id);
    }

    final high = HistoryExam.practicePool(
      tree: HistoryTree.standard,
      zoneIds: {'hs-111'},
    );
    expect(high, isNotEmpty);
    for (final item in high) {
      expect(item.id.startsWith('HST1-111-'), isTrue, reason: item.id);
    }

    expect(
      HistoryExam.practicePool(
        tree: HistoryTree.foundation,
        zoneIds: const [],
      ),
      isEmpty,
    );
  });

  test('출제는 무작위로 중복 없이 뽑고, 같은 씨앗이면 같은 순서다', () {
    final pool = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: HistoryExam.zonesOf(HistoryTree.foundation).map((zone) => zone.id),
    );
    expect(pool.length, greaterThan(30));

    final first = HistoryExam.pick(pool, 20, random: Random(1));
    final again = HistoryExam.pick(pool, 20, random: Random(1));
    expect(first.map((item) => item.id).toList(), hasLength(20));
    expect(first.map((item) => item.id).toSet(), hasLength(20));
    expect(
      first.map((item) => item.id).toList(),
      again.map((item) => item.id).toList(),
    );

    final otherSeed = HistoryExam.pick(pool, 20, random: Random(2));
    expect(otherSeed.map((item) => item.id).toSet(), hasLength(20));
  });

  test('요청한 문항 수가 풀보다 크면 있는 만큼만 뽑는다', () {
    final pool = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: {'h2-111'},
    );
    expect(pool.length, greaterThan(0));
    expect(HistoryExam.questionCounts, [10, 20, 30]);

    final small = pool.take(7).toList(growable: false);
    expect(HistoryExam.cappedCount(30, small.length), 7);
    final picked = HistoryExam.pick(small, 30, random: Random(3));
    expect(picked, hasLength(7));
    expect(picked.map((item) => item.id).toSet(), hasLength(7));
    expect(HistoryExam.pick(const [], 10), isEmpty);
    expect(HistoryExam.cappedCount(10, 0), 0);

    if (pool.length >= 10) {
      expect(HistoryExam.pick(pool, 10, random: Random(4)), hasLength(10));
    }
  });

  test('모의시험 풀은 보기 순서와 정답 인덱스를 원본 그대로 둔다', () {
    const topic = 'HST2-111-01';
    final raw = HistoryPractice.rawForTopic(topic);
    expect(raw, isNotEmpty);
    final pool = HistoryExam.practicePool(
      tree: HistoryTree.foundation,
      zoneIds: {'h2-111'},
    );
    for (final item in pool.where((entry) => entry.id.startsWith('$topic-'))) {
      final base = raw.firstWhere((entry) => entry.id == item.id);
      expect(item.choices, base.choices);
      expect(item.correctIndex, base.correctIndex);
      expect(item.choices[item.correctIndex], base.choices[base.correctIndex]);
    }
  });
}
