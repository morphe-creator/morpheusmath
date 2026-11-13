import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_generators.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

/// 태그나 보기 라벨만 다른 stem은 같은 꼴로 센다.
String _canonicalStem(String question) {
  final lines = question.split('\n');
  final stem = <String>[];
  for (final line in lines) {
    if (RegExp(r'^\d+\.\s').hasMatch(line)) break;
    stem.add(line.trim());
  }
  var key = stem.join(' ').replaceAll(RegExp(r'\s+'), ' ');
  key = key.replaceAll(RegExp(r'\(식 묶음 \d+\)'), '');
  key = key.replaceAll(RegExp(r'\(보기 묶음 \d+\)'), '');
  key = key.replaceAll(RegExp(r', 보기 [가나다AB]'), '');
  key = key.replaceAll(RegExp(r'보기 [가나다AB]의 '), '');
  key = key.replaceAll(RegExp(r'보기 [가나다AB], '), '');
  return key.trim();
}

void _assertAnswerSlots(List<int> slots) {
  final counts = List<int>.filled(6, 0);
  for (final s in slots) {
    counts[s]++;
  }
  final vals = [for (var s = 1; s <= 5; s++) counts[s]];
  final mx = vals.reduce((a, b) => a > b ? a : b);
  final mn = vals.reduce((a, b) => a < b ? a : b);
  expect(mx - mn, lessThanOrEqualTo(1), reason: '$slots');
  var doubles = 0;
  for (var i = 1; i < slots.length; i++) {
    if (slots[i] == slots[i - 1]) {
      doubles++;
      if (i >= 2) {
        expect(slots[i - 1] == slots[i - 2], isFalse, reason: '3-run $slots');
      }
    }
  }
  expect(doubles, lessThanOrEqualTo(2), reason: '$slots');
  for (final p in [2, 3, 4, 5]) {
    if (slots.length < p * 2) continue;
    final head = slots.sublist(0, p);
    var periodic = true;
    for (var i = 0; i < slots.length; i++) {
      if (slots[i] != head[i % p]) {
        periodic = false;
        break;
      }
    }
    expect(periodic, isFalse, reason: 'period $p $slots');
  }
}

void _assertUniqueCorrect(String question, String answer) {
  final choiceLine = RegExp(r'^([1-5])\. (.*)$');
  final choices = <String>[];
  for (final row in question.split('\n')) {
    final match = choiceLine.firstMatch(row);
    if (match != null) choices.add(match.group(2)!);
  }
  expect(choices, hasLength(5), reason: question);
  expect(choices.toSet(), hasLength(5), reason: '보기 중복: $question');
  final idx = int.parse(answer) - 1;
  final correct = choices[idx];
  expect(choices.where((c) => c == correct).length, 1);
}

void main() {
  test('H-FN-23 answer slots obey balance rules for many seeds', () {
    for (final seed in [1, 7, 15, 42, 99, 150, 200, 333]) {
      final round = FunctionDefinitionBank.round(
        count: 10,
        typeId: 'map_table_fn',
        random: Random(seed),
      );
      expect(round, hasLength(10));
      final slots = [
        for (final problem in round) int.parse(problem.answer),
      ];
      _assertAnswerSlots(slots);
    }
  });

  test('H-FN-23 round has no duplicate canonical stems', () {
    for (final typeId in [
      'def',
      'rational',
      'piece',
      'value',
      'expr',
      'graph',
      'yesGraph',
    ]) {
      final round = FunctionDefinitionBank.round(
        count: 10,
        typeId: typeId,
        random: Random(11),
      );
      final stems = round.map((p) => _canonicalStem(p.question)).toSet();
      expect(stems.length, 10, reason: typeId);
    }
  });

  test('H-FN-23 generative types yield >=30 unique canonical stems', () {
    const targets = [
      'map_table_fn',
      'codomain_range_myth',
      'model',
      'def',
      'names',
      'expr',
      'graph',
      'yesGraph',
      'rational',
      'piece',
      'value',
    ];
    final failures = <String>[];
    for (final typeId in targets) {
      final stems = <String>{};
      for (var seed = 0; seed < 80; seed++) {
        final batch = FunctionDefinitionGenerators.generate(
          typeId: typeId,
          count: 15,
          random: Random(seed * 17 + 3),
        );
        for (final problem in batch) {
          stems.add(_canonicalStem(problem.question));
          _assertUniqueCorrect(problem.question, problem.answer);
        }
        final mixed = FunctionDefinitionBank.round(
          count: 10,
          typeId: typeId,
          random: Random(seed * 31 + 5),
        );
        for (final problem in mixed) {
          stems.add(_canonicalStem(problem.question));
        }
      }
      if (stems.length < 30) {
        failures.add('$typeId=${stems.length}');
      }
    }
    expect(failures, isEmpty, reason: failures.join(', '));
  });

  test('H-FN-23 graph sketches include required shape families', () {
    final yes = <String>{};
    final no = <String>{};
    for (var seed = 0; seed < 40; seed++) {
      for (final problem in FunctionDefinitionGenerators.generate(
        typeId: 'yesGraph',
        count: 12,
        random: Random(seed * 13 + 2),
      )) {
        yes.add(problem.geometryExtras!.labels.first);
      }
      for (final problem in FunctionDefinitionGenerators.generate(
        typeId: 'graph',
        count: 12,
        random: Random(seed * 19 + 4),
      )) {
        no.add(problem.geometryExtras!.labels.first);
      }
    }
    expect(yes.length, greaterThanOrEqualTo(10), reason: '$yes');
    expect(no.length, greaterThanOrEqualTo(8), reason: '$no');
    expect(yes.contains('line'), isTrue);
    expect(yes.contains('zigZag') || yes.contains('step'), isTrue);
    expect(yes.contains('upParabola') || yes.contains('absX'), isTrue);
    expect(yes.contains('gapPoints') || yes.contains('holeLine'), isTrue);
    expect(no.contains('circle'), isTrue);
    expect(no.contains('vline'), isTrue);
  });

  test('H-FN-23 Word B numeric snapshots remain in bank pool', () {
    final defRound = FunctionDefinitionBank.round(
      count: 10,
      typeId: 'def',
      random: Random(0),
    );
    final rationalRound = FunctionDefinitionBank.round(
      count: 10,
      typeId: 'rational',
      random: Random(0),
    );
    final pieceRound = FunctionDefinitionBank.round(
      count: 10,
      typeId: 'piece',
      random: Random(0),
    );
    final defText = defRound.map((p) => p.question).join('\n');
    final rationalText = rationalRound.map((p) => p.question).join('\n');
    final pieceText = pieceRound.map((p) => p.question).join('\n');
    expect(defText.contains('64'), isTrue);
    expect(defText.contains('27'), isTrue);
    expect(defText.contains('48'), isTrue);
    expect(defText.contains('50'), isTrue);
    expect(rationalText.contains('12'), isTrue);
    expect(pieceText.contains('−7') || pieceText.contains('-7'), isTrue);
  });

  test('H-FN-23 questions do not show answer-number guidance', () {
    final round = FunctionDefinitionBank.round(
      count: 20,
      random: Random(2),
    );
    for (final problem in round) {
      expect(problem.question.contains('번호만'), isFalse);
      expect(problem.question.contains('숫자만'), isFalse);
      _assertUniqueCorrect(problem.question, problem.answer);
    }
  });

  test('H-FN-23 default session is 20 and gate still all types', () {
    expect(FunctionDefinitionPractice.types, hasLength(11));
    expect(FunctionDefinitionPractice.sessionCount, 20);
    expect(FunctionDefinitionPractice.totalCount, 20);
    expect(FunctionDefinitionPractice.sessionMin, 10);
    expect(FunctionDefinitionPractice.sessionMax, 40);
    expect(FunctionDefinitionPractice.sessionCounts, [10, 15, 20, 25, 30, 35, 40]);
    expect(FunctionDefinitionPractice.perTypeCount, 10);
    expect(FunctionDefinitionPractice.passCorrect, 9);
    final scores = {
      for (final type in FunctionDefinitionPractice.types)
        type.id: FunctionTypeScore(correct: 9, total: 10, passed: true),
    };
    expect(FunctionDefinitionPractice.allPassed(scores), isTrue);
    scores['def'] = const FunctionTypeScore(
      correct: 8,
      total: 10,
      passed: false,
    );
    expect(FunctionDefinitionPractice.allPassed(scores), isFalse);
  });

  test('H-FN-23 full rounds 10-40 spread types, unique stems, slot rules', () {
    const typeCount = 11;
    for (final count in FunctionDefinitionPractice.sessionCounts) {
      for (final seed in [1, 7, 15, 42, 99]) {
        final round = FunctionDefinitionBank.round(
          count: count,
          random: Random(seed * 17 + count),
        );
        expect(round, hasLength(count), reason: 'count $count seed $seed');
        final counts = <String, int>{};
        for (final problem in round) {
          final id = problem.practiceTypeId!;
          counts[id] = (counts[id] ?? 0) + 1;
        }
        final expectedTypes = count < typeCount ? count : typeCount;
        expect(counts.length, expectedTypes, reason: 'count $count $counts');
        final vals = counts.values.toList()..sort();
        expect(vals.last - vals.first, lessThanOrEqualTo(1), reason: '$counts');
        expect(
          round.map((p) => _canonicalStem(p.question)).toSet(),
          hasLength(count),
        );
        _assertAnswerSlots([
          for (final problem in round) int.parse(problem.answer),
        ]);
        for (final problem in round) {
          _assertUniqueCorrect(problem.question, problem.answer);
        }
      }
    }
  });

  test('H-FN-23 selected types share a session evenly', () {
    for (final count in [10, 20, 25, 40]) {
      final round = FunctionDefinitionBank.round(
        count: count,
        typeId: 'def,graph,expr',
        random: Random(21 + count),
      );
      expect(round, hasLength(count));
      final counts = <String, int>{};
      for (final problem in round) {
        final id = problem.practiceTypeId!;
        counts[id] = (counts[id] ?? 0) + 1;
      }
      expect(counts.keys.toSet(), {'def', 'graph', 'expr'});
      final vals = counts.values.toList()..sort();
      expect(vals.last - vals.first, lessThanOrEqualTo(1));
      expect(
        round.map((p) => _canonicalStem(p.question)).toSet(),
        hasLength(count),
      );
    }
  });
}

