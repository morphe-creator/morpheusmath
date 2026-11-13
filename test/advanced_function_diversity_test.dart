import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/advanced/function/advanced_function_units.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

String _stem(MathProblem p) => p.question.split('\n1.').first.trim();

List<String> _options(MathProblem p) => [
  for (final line in p.question.split('\n'))
    if (RegExp(r'^\d+\. ').hasMatch(line)) line.replaceFirst(RegExp(r'^\d+\. '), ''),
];

/// 함수 라인 심화 칸 전체(23-1 … 53)를 같은 기준으로 훑는다.
void main() {
  final units = AdvancedFunctionUnits.all;

  test('심화 칸은 9개이고 칸마다 유형 5개', () {
    expect(units.map((u) => u.levelId).toList(), [
      'H-FN-23-1',
      'H-FN-24-1',
      'H-FN-24-2',
      'H-FN-25-1',
      'H-FN-25-2',
      'H-FN-27-1',
      'H-FN-28-1',
      'H-FN-29-1',
      'H-FN-53',
    ]);
    for (final u in units) {
      expect(u.defs, hasLength(5), reason: u.levelId);
    }
  });

  test('유형마다 여러 회차에서 고유 발문이 30개 이상이고 회차 안 중복이 없다', () {
    FixedDeck.reset();
    for (final u in units) {
      for (final d in u.defs) {
        final stems = <String>{};
        for (var seed = 0; seed < 12; seed++) {
          final round = u.round(count: AdvUnit.perTypeCount, typeId: d.id, random: Random(seed));
          expect(round, hasLength(10), reason: '${u.levelId} ${d.id}');
          final inRound = round.map(_stem).toList();
          expect(inRound.toSet(), hasLength(inRound.length), reason: '${d.id} 회차 안 중복');
          stems.addAll(inRound);
        }
        expect(stems.length, greaterThanOrEqualTo(30), reason: '${u.levelId} ${d.id}: ${stems.length}');
      }
    }
  });

  test('유형마다 묻는 방식이 4가지 이상이고 실제로 섞여 나온다', () {
    for (final u in units) {
      for (final d in u.defs) {
        expect(d.modes.length, greaterThanOrEqualTo(4), reason: '${u.levelId} ${d.id}');
        final seen = <String>{};
        for (var seed = 0; seed < 4; seed++) {
          for (final g in u.generate(typeId: d.id, count: 60, random: Random(seed))) {
            expect(d.modes.containsKey(g.mode), isTrue, reason: '${d.id} 모드 이름 ${g.mode}');
            seen.add(g.mode);
          }
        }
        expect(seen.length, greaterThanOrEqualTo(4), reason: '${u.levelId} ${d.id}: $seen');
      }
    }
  });

  test('생성기는 정답을 전수·격자로 다시 계산해 어긋남이 없다', () {
    for (final u in units) {
      u.check.reset();
      for (final d in u.defs) {
        final items = u.generate(typeId: d.id, count: 120, random: Random(7));
        expect(items.length, greaterThanOrEqualTo(60), reason: '${u.levelId} ${d.id}');
        for (final item in items) {
          final options = {item.correct, ...item.wrong};
          expect(options.length, item.wrong.length + 1, reason: item.stem);
          expect(item.wrong.length, greaterThanOrEqualTo(4), reason: item.stem);
          expect(item.wrong.contains(item.correct), isFalse, reason: item.stem);
        }
      }
      expect(u.check.failures, 0, reason: '${u.levelId} ${u.check.sites}');
    }
  });

  test('보기는 5개이고 정답 번호는 고르게 놓이며 규칙을 지킨다', () {
    for (final u in units) {
      for (final count in [10, 20, 30, 40]) {
        for (var seed = 0; seed < 4; seed++) {
          final round = u.round(count: count, random: Random(seed));
          expect(round, hasLength(count), reason: u.levelId);
          for (final p in round) {
            final opts = _options(p);
            expect(opts, hasLength(5), reason: _stem(p));
            expect(opts.toSet(), hasLength(5), reason: _stem(p));
            expect(p.question.contains('(답:'), isFalse);
          }
          final slots = [for (final p in round) int.parse(p.answer)];
          final counts = [for (var s = 1; s <= 5; s++) slots.where((x) => x == s).length];
          expect(counts.reduce(max) - counts.reduce(min), lessThanOrEqualTo(1), reason: '${u.levelId} $count/$seed $counts');
          var pairs = 0;
          for (var i = 1; i < slots.length; i++) {
            if (slots[i] == slots[i - 1]) pairs++;
            if (i >= 2 && slots[i] == slots[i - 1] && slots[i] == slots[i - 2]) {
              fail('3연속: ${u.levelId} $slots');
            }
          }
          expect(pairs, lessThanOrEqualTo(2), reason: '${u.levelId} $slots');
          for (var period = 2; period <= 4; period++) {
            if (slots.length < period * 3) continue;
            var periodic = true;
            for (var i = period; i < slots.length; i++) {
              if (slots[i] != slots[i - period]) {
                periodic = false;
                break;
              }
            }
            expect(periodic, isFalse, reason: '${u.levelId} 주기 $period: $slots');
          }
        }
      }
    }
  });

  test('발문과 보기는 문어체이고 금지어와 "^"를 쓰지 않는다', () {
    final casual = RegExp(r'(야|해|어|봐|돼|줘|거야|래|네|죠|까)[.?]?$|일대일 X|\(답:');
    final banned = RegExp(r'입력|출력|단사|전사|대응 기계|onto|⊆|높이|\^');
    for (final u in units) {
      final rounds = [
        for (var seed = 0; seed < 6; seed++) ...u.round(count: 40, random: Random(seed + 300)),
      ];
      for (final p in rounds) {
        for (final line in p.question.split('\n')) {
          final text = line.replaceFirst(RegExp(r'^\d+\. '), '').trim();
          if (text.isEmpty) continue;
          if (RegExp(r'^[ㄱㄴㄷㄹ]\. ').hasMatch(text)) continue;
          expect(casual.hasMatch(text), isFalse, reason: '${u.levelId} $text');
        }
        expect(banned.hasMatch(p.question), isFalse, reason: '${u.levelId} ${_stem(p)}');
        expect(banned.hasMatch(p.explanation), isFalse, reason: '${u.levelId} ${p.explanation}');
      }
    }
  });

  test('전체 유형으로 섞으면 유형이 같은 수로 나오고 회차 안 중복이 없다', () {
    for (final u in units) {
      final round = u.round(count: 30, random: Random(5));
      for (final d in u.defs) {
        expect(round.where((p) => p.practiceTypeId == d.id), hasLength(6), reason: '${u.levelId} ${d.id}');
      }
      final stems = round.map(_stem).toList();
      expect(stems.toSet(), hasLength(stems.length), reason: u.levelId);
    }
  });

  test('고정 문항은 30회차(전체 20문항) 안에 모두 나오고, 유형 하나만 골라도 나온다', () {
    for (final u in units) {
      final fixedStems = {for (final f in u.fixed) f.stem: f.typeId};
      expect(fixedStems.length, greaterThanOrEqualTo(10), reason: u.levelId);
      for (final d in u.defs) {
        expect(fixedStems.values.where((t) => t == d.id).length, greaterThanOrEqualTo(1), reason: '${u.levelId} ${d.id}');
      }
      FixedDeck.reset();
      final hit = <String>{};
      for (var s = 0; s < 30; s++) {
        final round = u.round(count: 20, random: Random(5000 + s));
        final keys = round.map(_stem).toList();
        expect(keys.toSet(), hasLength(keys.length), reason: '${u.levelId} 회차 내 중복');
        hit.addAll(keys.where(fixedStems.containsKey));
      }
      expect(fixedStems.keys.where((k) => !hit.contains(k)).toList(), isEmpty, reason: '${u.levelId} 안 나온 고정 문항');
      for (final d in u.defs) {
        FixedDeck.reset();
        final ofType = {
          for (final e in fixedStems.entries)
            if (e.value == d.id) e.key,
        };
        final seenType = <String>{};
        for (var s = 0; s < 30; s++) {
          for (final p in u.round(count: 20, typeId: d.id, random: Random(7000 + s))) {
            if (ofType.contains(_stem(p))) seenType.add(_stem(p));
          }
        }
        expect(seenType, ofType, reason: '유형 하나만 ${u.levelId} ${d.id}');
      }
    }
  });
}
