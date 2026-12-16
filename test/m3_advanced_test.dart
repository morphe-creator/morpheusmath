// 중3 심화 사다리(Lv 2~4) 기본 단위 테스트: 등록부(중1 + 중2 + 중3 누적), 사다리 구성, 문항 세트, 풀이 요령, 대단원 평가.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

const _m1Units = ['m1-prime', 'm1-integer', 'm1-letter', 'm1-equation', 'm1-coord', 'm1-geo', 'm1-construct', 'm1-plane', 'm1-stat'];
const _m2Units = [
  'm2-rational', 'm2-expr', 'm2-ineq', 'm2-system', 'm2-linfn', 'm2-fneq', //
  'm2-triangle', 'm2-quad', 'm2-similar', 'm2-pyth', 'm2-prob',
];
const _m2Trees = [
  '중2-순환-01', '중2-식-01', '중2-부등식-01', '중2-연립-01', '중2-일차함수-01', '중2-함수방정식-01', //
  '중2-삼각형-01', '중2-사각형-01', '중2-닮음-01', '중2-피타고라스-01', '중2-확률-01',
];
const _m3Units = [
  'm3-root', 'm3-radical', 'm3-factor', 'm3-quadeq', 'm3-quadfn', //
  'm3-quadrel', 'm3-trig', 'm3-circle', 'm3-stat',
];
const _m3Trees = [
  '중3-제곱근-01', '중3-근호계산-01', '중3-인수분해-01', '중3-이차방정식-01', '중3-이차함수-01', //
  '중3-이차관계-01', '중3-삼각비-01', '중3-원의성질-01', '중3-통계-01',
];

Iterable<ElemAdvancedLadder> get _m3 => ElemAdvancedRegistry.mid.where((l) => l.unitId.startsWith('m3-'));

void main() {
  group('등록부(중1 + 중2 + 중3 누적)', () {
    test('all 24 · high 16(고1·고2·고3 + 절댓값 추가학습), mid는 중1 9개 + 중2 11개 + 중3 9개 = 29개', () {
      expect(ElemAdvancedRegistry.all.length, 24);
      expect(ElemAdvancedRegistry.high.length, greaterThanOrEqualTo(16));
      expect(ElemAdvancedRegistry.mid.map((l) => l.unitId).toList(), [..._m1Units, ..._m2Units, ..._m3Units]);
      expect(ElemAdvancedRegistry.mid.skip(9).take(11).map((l) => l.treeId).toList(), _m2Trees);
      expect(_m3.map((l) => l.treeId).toList(), _m3Trees);
    });
    test('unitId · treeId가 겹치지 않는다', () {
      final every = [...ElemAdvancedRegistry.all, ...ElemAdvancedRegistry.high, ...ElemAdvancedRegistry.mid];
      expect(every.map((l) => l.unitId).toSet().length, every.length);
      expect(every.map((l) => l.treeId).toSet().length, every.length);
    });
    test('forUnit · forTree로 중1 · 중2 · 중3 사다리를 모두 찾는다', () {
      for (final l in ElemAdvancedRegistry.mid) {
        expect(ElemAdvancedRegistry.forUnit(l.unitId), same(l));
        expect(ElemAdvancedRegistry.forTree(l.treeId), same(l));
        expect(ElemAdvancedRegistry.hasUnit(l.unitId), isTrue);
      }
    });
    test('중1 · 중2 · 중3 unitId · treeId가 각 코스에 실제로 있다', () {
      for (final l in ElemAdvancedRegistry.mid) {
        final course = l.unitId.startsWith('m1-')
            ? middle1Course
            : l.unitId.startsWith('m2-')
                ? middle2Course
                : middle3Course;
        final unit = course.units.firstWhere((u) => u.id == l.unitId);
        expect(unit.trees.any((t) => t.id == l.treeId), isTrue, reason: l.unitId);
      }
    });
    test('중3 코스의 9개 대단원이 모두 사다리를 가진다', () {
      expect(middle3Course.units.map((u) => u.id).toList(), _m3Units);
      for (final u in middle3Course.units) {
        expect(ElemAdvancedRegistry.hasUnit(u.id), isTrue, reason: u.id);
      }
    });
  });

  for (final ladder in _m3) {
    group(ladder.unitId, () {
      final unit = middle3Course.units.firstWhere((u) => u.id == ladder.unitId);
      final base = unit.trees.firstWhere((t) => t.id == ladder.treeId);

      test('Lv 2 · 3 · 4 세 단계, 유형 5개, 제한 시간, 풀이 요령이 읽힌다', () {
        expect(ladder.steps.map((s) => s.level.number).toList(), [2, 3, 4]);
        expect(ladder.levels, [1, 2, 3, 4]);
        expect(ladder.steps.map((s) => s.seconds).toList(), [80, 100, 120]);
        for (final s in ladder.steps) {
          expect(s.typeTitles.length, 5);
          expect(s.typeTitles.last, '풀이 1 vs 풀이 2');
          expect(s.typeTitles[3], startsWith('〈보기〉'));
          final screens = s.guideScreens;
          expect(screens, isNotEmpty);
          expect(screens.every((sc) => sc.lines.isNotEmpty), isTrue);
          expect(s.guideSource, contains('@unit ${ladder.unitId}'));
          expect(s.guideSource, contains('@level ${s.level.number}'));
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
                expect(p.prompt.contains('^'), isFalse, reason: p.prompt);
                expect(RegExp(r'√[^{]').hasMatch(p.prompt + p.explanation), isFalse, reason: p.prompt);
                expect(RegExp(r'm3-|중3-').hasMatch(p.prompt + p.explanation), isFalse, reason: p.prompt);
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

      test('〈보기〉 합답형과 풀이 비교가 세트에 들어 있다', () {
        for (final s in ladder.steps) {
          final stage = ElemAdvanced.treeFor(base, s).stages.single;
          final set = stage.buildSet(Random(7), count: 30);
          expect(set.any((p) => p.prompt.contains('〈보기〉')), isTrue, reason: s.level.badge);
          expect(set.any((p) => p.prompt.contains('풀이 1:')), isTrue, reason: s.level.badge);
        }
      });

      test('대단원 평가 하 · 중 · 상 20문항', () {
        for (final d in ElemExamDifficulty.values) {
          for (var seed = 0; seed < 3; seed++) {
            final exam = ElemUnitExam.build(unit, ladder, d, Random(seed));
            expect(exam.length, 20, reason: d.id);
          }
        }
      });
    });
  }
}
