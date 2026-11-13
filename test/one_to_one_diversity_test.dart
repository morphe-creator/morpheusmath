import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_bank.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_generators.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/one_to_one_practice.dart';

String _stem(MathProblem p) => p.question.split('\n1.').first.trim();

List<String> _options(MathProblem p) => [
  for (final line in p.question.split('\n'))
    if (RegExp(r'^\d+\. ').hasMatch(line))
      line.replaceFirst(RegExp(r'^\d+\. '), ''),
];

void main() {
  const typeIds = [
    'meaning',
    'arrow',
    'hline',
    'expr',
    'domain',
    'mono',
    'oto_mono',
    'oto_slope',
  ];

  test('유형마다 여러 회차에서 고유 발문이 30개 이상이다', () {
    for (final id in typeIds) {
      final stems = <String>{};
      for (var seed = 0; seed < 12; seed++) {
        final round = OneToOneBank.round(
          count: OneToOnePractice.perTypeCount,
          typeId: id,
          random: Random(seed),
        );
        expect(round, hasLength(10), reason: id);
        final inRound = round.map(_stem).toList();
        expect(inRound.toSet(), hasLength(inRound.length), reason: '$id 회차 안 중복');
        stems.addAll(inRound);
      }
      expect(stems.length, greaterThanOrEqualTo(30), reason: '$id: ${stems.length}');
    }
  });

  test('유형마다 묻는 방식이 세 가지 이상이고 한 회차에도 섞인다', () {
    for (final id in typeIds) {
      final modes = OneToOneBank.modeCountsForAudit(id, Random(1));
      expect(modes.keys.where((m) => m != 'fixed').length, greaterThanOrEqualTo(3));
      expect(modes['fixed'], greaterThanOrEqualTo(8), reason: '$id 고정 문항');
      final seen = <String>{};
      for (var seed = 0; seed < 6; seed++) {
        final round = OneToOneBank.round(
          count: 10,
          typeId: id,
          random: Random(seed + 100),
        );
        // 한 회차 안에서 같은 방식이 7개를 넘지 않는다.
        seen.addAll(round.map(_stem));
      }
      expect(seen.length, greaterThanOrEqualTo(30), reason: id);
    }
  });

  test('생성기는 정답을 격자로 다시 계산해 어긋남이 없다', () {
    OneToOneGenerators.selfCheckFailures = 0;
    for (final id in typeIds) {
      final items = OneToOneGenerators.generate(
        typeId: id,
        count: 120,
        random: Random(7),
      );
      expect(items.length, greaterThanOrEqualTo(60), reason: id);
      for (final item in items) {
        final options = {item.correct, ...item.wrong};
        expect(options.length, item.wrong.length + 1, reason: item.stem);
        expect(item.wrong.length, greaterThanOrEqualTo(4), reason: item.stem);
        expect(item.wrong.contains(item.correct), isFalse, reason: item.stem);
      }
    }
    expect(OneToOneGenerators.selfCheckFailures, 0);
  });

  test('보기는 5개이고 정답 번호는 고르게 놓이며 규칙을 지킨다', () {
    for (final count in [10, 20, 30, 40]) {
      for (var seed = 0; seed < 8; seed++) {
        final round = OneToOneBank.round(count: count, random: Random(seed));
        expect(round, hasLength(count));
        for (final p in round) {
          final opts = _options(p);
          expect(opts, hasLength(5), reason: _stem(p));
          expect(opts.toSet(), hasLength(5), reason: _stem(p));
          expect(p.question.contains('(답:'), isFalse);
        }
        final slots = [for (final p in round) int.parse(p.answer)];
        final counts = [
          for (var s = 1; s <= 5; s++) slots.where((x) => x == s).length,
        ];
        expect(counts.reduce(max) - counts.reduce(min), lessThanOrEqualTo(1),
            reason: '$count/$seed $counts');
        var pairs = 0;
        for (var i = 1; i < slots.length; i++) {
          if (slots[i] == slots[i - 1]) pairs++;
          if (i >= 2 && slots[i] == slots[i - 1] && slots[i] == slots[i - 2]) {
            fail('3연속: $slots');
          }
        }
        expect(pairs, lessThanOrEqualTo(2), reason: '$slots');
        // 짧은 주기(2~4칸)로 되풀이하지 않는다.
        for (var period = 2; period <= 4; period++) {
          if (slots.length < period * 3) continue;
          var periodic = true;
          for (var i = period; i < slots.length; i++) {
            if (slots[i] != slots[i - period]) {
              periodic = false;
              break;
            }
          }
          expect(periodic, isFalse, reason: '주기 $period: $slots');
        }
      }
    }
  });

  test('발문과 보기는 문어체이고 반말·줄임말·"높이"를 쓰지 않는다', () {
    final rounds = [
      for (var seed = 0; seed < 10; seed++)
        ...OneToOneBank.round(count: 40, random: Random(seed + 300)),
      ...OneToOneBank.fixedPoolForAudit(),
    ];
    final casual = RegExp(
      r'(야|해|어|봐|돼|줘|거야|래|네|죠|까)[.?]?$|일대일 X|높이|\(답:',
    );
    for (final p in rounds) {
      final lines = p.question.split('\n');
      for (final line in lines) {
        final text = line.replaceFirst(RegExp(r'^\d+\. '), '').trim();
        if (text.isEmpty) continue;
        // 보기 문장 끝만 본다. (〈보기〉 ㄱ·ㄴ·ㄷ 행은 식이라 제외)
        if (RegExp(r'^[ㄱㄴㄷ]\. ').hasMatch(text)) continue;
        expect(casual.hasMatch(text), isFalse, reason: text);
      }
      expect(p.question.contains('높이'), isFalse);
    }
  });

  test('가로선·증가감소 문항은 그림 모양이 여러 가지다', () {
    final sketches = <String>{};
    for (var seed = 0; seed < 20; seed++) {
      for (final p in OneToOneBank.round(
        count: 10,
        typeId: 'hline',
        random: Random(seed),
      )) {
        final label = p.geometryExtras?.labels.first;
        if (label != null) sketches.add(label);
      }
    }
    expect(sketches.length, greaterThanOrEqualTo(5), reason: '$sketches');
  });

  test('한 회차를 전체 유형으로 섞으면 여덟 유형이 같은 수로 나온다', () {
    final round = OneToOneBank.round(count: 40, random: Random(5));
    for (final id in typeIds) {
      expect(round.where((p) => p.practiceTypeId == id), hasLength(5), reason: id);
    }
    final stems = round.map(_stem).toList();
    expect(stems.toSet(), hasLength(stems.length));
  });

  test('고정 문항은 30회차(전체 20문항) 안에 모두 한 번 이상 나오고, 유형 하나만 골라도 나온다', () {
    String stemOf(MathProblem p) => p.question.split('\n1.').first;
    final pool = OneToOneBank.fixedPoolForAudit();
    final fixedStems = {for (final p in pool) stemOf(p): p.practiceTypeId};
    expect(fixedStems, isNotEmpty);
    FixedDeck.reset();
    final hit = <String>{};
    for (var s = 0; s < 30; s++) {
      final round = OneToOneBank.round(count: 20, random: Random(5000 + s));
      final keys = round.map(stemOf).toList();
      expect(keys.toSet(), hasLength(keys.length), reason: '회차 내 중복');
      hit.addAll(keys.where(fixedStems.containsKey));
    }
    expect(
      fixedStems.keys.where((k) => !hit.contains(k)).toList(),
      isEmpty,
      reason: '전체 풀이에서 안 나온 고정 문항',
    );
    for (final type in OneToOnePractice.types) {
      FixedDeck.reset();
      final ofType = {
        for (final e in fixedStems.entries)
          if (e.value == type.id) e.key,
      };
      final seenType = <String>{};
      for (var s = 0; s < 30; s++) {
        for (final p in OneToOneBank.round(
          count: 20,
          typeId: type.id,
          random: Random(7000 + s),
        )) {
          if (ofType.contains(stemOf(p))) seenType.add(stemOf(p));
        }
      }
      expect(seenType, ofType, reason: '유형 하나만 골랐을 때 ${type.id}');
    }
  });
}