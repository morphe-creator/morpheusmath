// 중1 심화 사다리(Lv 2~4) 기본 단위 테스트: 등록부, 사다리 구성, 문항 세트, 풀이 요령, 대단원 평가.
// 중2 사다리가 mid에 함께 들어간 뒤로는 mid 중 중1(m1-) 부분만 본다(중2는 m2_advanced_test.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

const _m1Units = ['m1-prime', 'm1-integer', 'm1-letter', 'm1-equation', 'm1-coord', 'm1-geo', 'm1-construct', 'm1-plane', 'm1-stat'];

Iterable<ElemAdvancedLadder> get _m1 => ElemAdvancedRegistry.mid.where((l) => l.unitId.startsWith('m1-'));

void main() {
  group('등록부', () {
    test('초등 all은 24개 그대로, 중등 mid의 앞 9개는 중1', () {
      expect(ElemAdvancedRegistry.all.length, 24);
      expect(ElemAdvancedRegistry.mid.take(9).map((l) => l.unitId).toList(), _m1Units);
      expect(_m1.length, 9);
      expect(ElemAdvancedRegistry.high.length, greaterThanOrEqualTo(16));
    });
    test('forUnit · forTree로 중1 사다리를 찾는다', () {
      for (final l in _m1) {
        expect(ElemAdvancedRegistry.forUnit(l.unitId), same(l));
        expect(ElemAdvancedRegistry.forTree(l.treeId), same(l));
        expect(ElemAdvancedRegistry.hasUnit(l.unitId), isTrue);
      }
    });
    test('unitId · treeId가 중1 코스에 실제로 있다', () {
      for (final l in _m1) {
        final unit = middle1Course.units.firstWhere((u) => u.id == l.unitId);
        expect(unit.trees.any((t) => t.id == l.treeId), isTrue, reason: l.unitId);
      }
    });
  });

  for (final ladder in _m1) {
    group(ladder.unitId, () {
      final unit = middle1Course.units.firstWhere((u) => u.id == ladder.unitId);
      final base = unit.trees.firstWhere((t) => t.id == ladder.treeId);

      test('Lv 2 · 3 · 4 세 단계, 유형 5개, 풀이 요령이 읽힌다', () {
        expect(ladder.steps.map((s) => s.level.number).toList(), [2, 3, 4]);
        expect(ladder.levels, [1, 2, 3, 4]);
        for (final s in ladder.steps) {
          expect(s.typeTitles.length, ladder.unitId == 'm1-integer' && s.level == ElemAdvancedLevel.deep ? 6 : 5);
          expect(s.seconds, greaterThan(0));
          final screens = s.guideScreens;
          expect(screens, isNotEmpty);
          expect(screens.every((sc) => sc.lines.isNotEmpty), isTrue);
        }
      });

      test('10 · 30문항 세트: 개수, 같은 문항 없음, 보기 · 해설 형식', () {
        for (final s in ladder.steps) {
          final stage = ElemAdvanced.treeFor(base, s).stages.single;
          for (var seed = 0; seed < 5; seed++) {
            for (final n in const [10, 30]) {
              final set = stage.buildSet(Random(seed * 31 + n), count: n);
              expect(set.length, n, reason: '${s.level.badge} seed $seed');
              expect(set.map((p) => p.sessionKey).toSet().length, n, reason: '${s.level.badge} seed $seed');
              for (final p in set) {
                expect(p.explanation, contains('발상 트리거'));
                expect(p.prompt.contains('함의'), isFalse);
                final ch = p.choices;
                if (ch != null) {
                  expect(ch.length, 5, reason: p.prompt);
                  expect(ch.where((c) => c == p.answer).length, 1, reason: p.prompt);
                  expect(ch.toSet().length, 5, reason: p.prompt);
                } else {
                  expect(RegExp(r'^\d+$').hasMatch(p.answer), isTrue, reason: '${p.prompt} → ${p.answer}');
                }
              }
            }
          }
        }
      });

      test('대단원 평가 하 · 중 · 상 20문항', () {
        for (final d in ElemExamDifficulty.values) {
          for (var seed = 0; seed < 3; seed++) {
            expect(ElemUnitExam.build(unit, ladder, d, Random(seed)).length, 20, reason: d.id);
          }
        }
      });
    });
  }
}
