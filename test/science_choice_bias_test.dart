// ignore_for_file: avoid_print

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_item_registry.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_choice_balance.dart';

void main() {
  // 풀·매개변수형으로 등록된 슬롯은 출제 때마다 달라지므로 정적 기준선(래칫)에서 뺀다.
  // 그 슬롯은 science_item_pool_test / science_param_item_test 가 따로 잰다.
  final generatedSlots = ScienceItemRegistry.instance.slotIds.toSet();
  final items = [
    for (final level in PhysicsForest.allLevels)
      if (level.isQuiz)
        for (final item in PhysicsCurriculumPractice.forLevelId(level.id))
          if (!generatedSlots.contains(item.id)) item,
  ];

  // 암기 퀴즈(핵심 기억 뒤). 화면에서는 보기를 섞어 보여 준다.
  final quizzes = <SciencePredictItem>[
    for (final topic in {
      for (final level in PhysicsForest.allLevels)
        if (!level.isLab) PhysicsForest.topicIdOf(level.id),
    })
      ...?ScienceMemoryPacks.forTopic(topic)?.quizzes,
  ];

  test('과학 원본 문항의 정답 위치와 최장 보기 편향을 측정한다', () {
    final position = <int, int>{};
    final topicStats = <String, List<int>>{};
    final examples = <String>[];
    final unit1Examples = <String>[];
    var longestCorrect = 0;
    var longestComparable = 0;
    for (final item in items) {
      position[item.correctIndex] = (position[item.correctIndex] ?? 0) + 1;
      final maxLength = item.choices.map((choice) => choice.length).reduce(max);
      final longest = [
        for (var i = 0; i < item.choices.length; i++)
          if (item.choices[i].length == maxLength) i,
      ];
      if (longest.length == 1) {
        longestComparable++;
        if (longest.single == item.correctIndex) longestCorrect++;
      }
      final topic = item.id.replaceFirst(RegExp(r'-P-\d+$'), '');
      final stats = topicStats.putIfAbsent(topic, () => [0, 0]);
      stats[0]++;
      if (longest.length == 1 && longest.single == item.correctIndex) {
        stats[1]++;
        final gap =
            item.choices[item.correctIndex].length -
            item.choices
                .where((choice) => choice != item.choices[item.correctIndex])
                .map((choice) => choice.length)
                .reduce(max);
        if (gap >= 8) {
          if (examples.length < 12) {
            examples.add('${item.id}: ${item.choices[item.correctIndex]}');
          }
          if (item.id.startsWith('S-INQ-01') ||
              item.id.startsWith('S-LIFE-01')) {
            unit1Examples.add('${item.id}: ${item.choices[item.correctIndex]}');
          }
        }
      }
    }
    print('science choice source position=$position');
    print('science longest-correct=$longestCorrect/$longestComparable');
    print('science longest-correct by topic=$topicStats');
    print('science long-answer examples=$examples');
    print('science unit1 long-answer examples=$unit1Examples');
    expect(
      unit1Examples,
      isEmpty,
      reason: '탐구 과정·과학과 삶 단원에서 길이만으로 정답을 추측할 수 있는 문항이 다시 생김',
    );
    expect(items, isNotEmpty);
    expect(position.keys, contains(0));
    expect(position.keys, contains(1));
    expect(position.keys, contains(2));
  });

  test('보기 섞기 뒤 정답 인덱스가 함께 이동하고 모든 위치를 사용한다', () {
    final fourChoice = items.firstWhere((item) => item.choices.length == 4);
    final seen = <int>{};
    for (var seed = 0; seed < 200; seed++) {
      final shuffled = fourChoice.shuffledChoices(Random(seed));
      expect(
        shuffled.choices[shuffled.correctIndex],
        fourChoice.choices[fourChoice.correctIndex],
      );
      seen.add(shuffled.correctIndex);
    }
    expect(seen, {0, 1, 2, 3});
  });

  test('5지선다 위치 기준은 정답 비율 20 %를 중심으로 계산한다', () {
    final items = [
      for (var correct = 0; correct < 5; correct++)
        SciencePredictItem(
          id: 'TEST-X-$correct',
          question: '문제',
          choices: const ['1', '2', '3', '4', '5'],
          correctIndex: correct,
          why: '해설',
        ),
    ];
    expect(
      ScienceChoiceBalance.positionShares(items, 5),
      everyElement(closeTo(0.2, 0.0001)),
    );
    expect(ScienceChoiceBalance.positionLowFor(5), 0.16);
    expect(ScienceChoiceBalance.positionHighFor(5), 0.24);
  });

  test('보기 순서 고정 문항은 복사본에서도 고정 설정을 유지한다', () {
    const item = SciencePredictItem(
      id: 'TEST-X-FIXED',
      question: '문제',
      choices: ['1', '2', '3', '4', '5'],
      correctIndex: 2,
      why: '해설',
      keepChoiceOrder: true,
    );
    final shuffled = item.shuffledChoices(Random(7));
    expect(shuffled.choices, item.choices);
    expect(shuffled.keepChoiceOrder, isTrue);
  });

  test('암기 퀴즈를 포함해 섞기 시뮬레이션(퀴즈마다 200회)의 정답 위치 분포를 잰다', () {
    expect(quizzes, isNotEmpty);
    final original = <int, int>{};
    for (final quiz in quizzes) {
      original[quiz.correctIndex] = (original[quiz.correctIndex] ?? 0) + 1;
    }
    // 3지선다 퀴즈 기준(2·4지선다는 출력만).
    final shuffled = <int, int>{};
    var total = 0;
    final random = Random(20261002);
    for (final quiz in quizzes.where((q) => q.choices.length == 3)) {
      for (var trial = 0; trial < 200; trial++) {
        final s = quiz.shuffledChoices(random);
        expect(s.choices[s.correctIndex], quiz.choices[quiz.correctIndex]);
        shuffled[s.correctIndex] = (shuffled[s.correctIndex] ?? 0) + 1;
        total++;
      }
    }
    print('science quiz source position=$original (count=${quizzes.length})');
    print('science quiz shuffled position=$shuffled total=$total');
    for (var position = 0; position < 3; position++) {
      final share = (shuffled[position] ?? 0) / total;
      expect(
        share,
        inInclusiveRange(0.30, 0.37),
        reason: '섞은 뒤 정답이 $position번에 오는 비율 $share',
      );
    }
  });

  test('최장 보기가 정답인 비율은 현재 기준선보다 나빠지지 않는다(래칫)', () {
    double ratio(List<SciencePredictItem> list) {
      var comparable = 0;
      var correctLongest = 0;
      for (final item in list) {
        final maxLength = item.choices.map((c) => c.length).reduce(max);
        final longest = [
          for (var i = 0; i < item.choices.length; i++)
            if (item.choices[i].length == maxLength) i,
        ];
        if (longest.length != 1) continue;
        comparable++;
        if (longest.single == item.correctIndex) correctLongest++;
      }
      print('science longest-correct ratchet: $correctLongest/$comparable');
      return comparable == 0 ? 0 : correctLongest / comparable;
    }

    final practice = ratio(items);
    final quiz = ratio(quizzes);
    expect(
      practice,
      lessThanOrEqualTo(_practiceLongestBaseline),
      reason: '연습·심화의 최장 보기 정답 비율이 기준선을 넘음. 개선되면 기준선을 낮춘다.',
    );
    expect(
      quiz,
      lessThanOrEqualTo(_quizLongestBaseline),
      reason: '암기 퀴즈의 최장 보기 정답 비율이 기준선을 넘음. 개선되면 기준선을 낮춘다.',
    );
  });
}

/// 현재값 기준선(2026-10-02). 단원이 재작성되면 낮춘다. 올리면 안 된다.
const double _practiceLongestBaseline = 0.665; // 598/900
const double _quizLongestBaseline = 0.564; // 98/174
