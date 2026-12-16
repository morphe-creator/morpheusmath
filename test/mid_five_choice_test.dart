/// 중등 객관식 5지선다: 여러 seed에서 보기 5개가 서로 다르고,
/// 값을 해석할 수 있으면 정답과 같은 값은 정확히 하나인지 확인한다.
/// 참/거짓·O/X와 3갈래 비교(>, <, = 및 그에 해당하는 분류)는 그대로 둔다.
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

bool _keepTwo(ElemProblem p) {
  final a = p.answer;
  final pr = p.prompt;
  const pairs = [
    ['예', '아니요'],
    ['O', 'X'],
    ['양수', '음수'],
    ['유리수', '무리수'],
    ['유한소수', '무한소수'],
    ['평행하다', '평행하지 않다'],
    ['만들 수 있다', '만들 수 없다'],
    ['합동이다', '합동이라고 할 수 없다'],
    ['직각삼각형이다', '직각삼각형이 아니다'],
    ['평행사변형이다', '평행사변형이라고 할 수 없다'],
    ['1반', '2반'],
  ];
  for (final pair in pairs) {
    if (pair.contains(a) && (p.choices ?? []).every((c) => pair.contains(c))) {
      return true;
    }
  }
  if (pr.contains('더 큰 수는') || pr.contains('더 작은 수는') || pr.contains('더 큰 것은') || pr.contains('더 작은 것은') || pr.contains('중에서 더 큰') || pr.contains('중에서 더 작은')) {
    return (p.choices?.length ?? 0) == 2;
  }
  if (pr.contains('값의 부호는') || pr.contains('더 높은 반은') || pr.contains('대푯값은?') && (p.choices?.length ?? 0) == 2) {
    return true;
  }
  if (pr.contains('해일까요?') || pr.contains('만들 수 있을까요') || pr.contains('직각삼각형일까요') || pr.contains('평행할까요') || pr.contains('평행사변형일까요') || pr.contains('유리수일까요') || pr.contains('유한소수일까요') || pr.contains('무한소수일까요') || pr.contains('배수일까요')) {
    return true;
  }
  return false;
}

bool _keepThree(ElemProblem p) {
  final pr = p.prompt;
  final a = p.answer;
  if (pr.contains('어떤 삼각형일까요') || pr.contains('어떤 사각형일까요')) return true;
  if (pr.contains('기준각으로 할 때, 높이는') || pr.contains('기준각으로 할 때, 밑변은')) return true;
  if (pr.contains('∠C에 대한 설명') || pr.contains('크기가 90°인 각은')) return true;
  if (pr.contains('상관관계')) return true;
  if (pr.contains('더 고르게 분포된 반은') || pr.contains('위치 관계는') || pr.contains('해에 대한 설명으로 옳은 것은') || pr.contains('외심은 어디에')) return true;
  if (pr.contains('더 큰 반은?') || pr.contains('더 작은 반은?')) return true;
  const tri = ['예각삼각형', '둔각삼각형', '직각삼각형'];
  const quad = ['직사각형', '마름모', '정사각형'];
  const rel = ['양의 상관관계', '음의 상관관계', '상관관계가 없다'];
  const pos = ['한 점에서 만난다', '평행하다', '일치한다'];
  const sol = ['해가 한 쌍뿐이다', '해가 없다', '해가 무수히 많다'];
  const circ = ['삼각형의 내부', '빗변의 중점', '삼각형의 외부'];
  for (final group in [tri, quad, rel, pos, sol, circ]) {
    if (group.contains(a) && (p.choices ?? []).every((c) => group.contains(c) || c == '알 수 없다' || c == '두 반이 같다')) {
      return true;
    }
  }
  final cs = p.choices ?? [];
  if (cs.length == 3 && {'1반', '2반', '두 반이 같다', '알 수 없다'}.containsAll(cs)) return true;
  return false;
}

void main() {
  test('mid computed distractors are distinct, clean, and never the answer', () {
    const samples = ['12', '{3/4}', '−5', '2√{3}', 'y = 2x + 3', 'x > 4', '(3, −2)', 'a^{2}', '32⁄3π'];
    for (final ans in samples) {
      final d = midComputedDistractors(ans);
      expect(d.toSet(), hasLength(d.length), reason: 'duplicate distractors for $ans: $d');
      expect(d, isNot(contains(ans)));
      for (final o in d) {
        expect(midChoicesEquivalent(ans, o), isFalse, reason: '$o ≡ $ans');
      }
      expect(d.length, greaterThanOrEqualTo(3), reason: 'too few distractors for $ans: $d');
    }
  });

  test('mid objective stages: 5 distinct choices, exactly one equals the answer when parseable', () {
    final keep2 = <String>{};
    final keep3 = <String>{};
    final five = <String>{};
    final other = <String>{};
    var checked = 0;
    for (final grade in [7, 8, 9]) {
      final course = ElemCourses.forGrade(grade)!;
      for (final unit in course.units) {
        for (final tree in unit.allTrees) {
          for (final stage in tree.stages) {
            for (var seed = 0; seed < 24; seed++) {
              final r = Random(seed * 7919 + stage.id.hashCode);
              for (var i = 0; i < 10; i++) {
                final p = stage.gen(r, i);
                if (!p.isChoice) continue;
                final choices = p.choices!;
                checked++;
                final label = '${stage.id} seed=$seed i=$i ${p.prompt}';
                expect(choices.toSet(), hasLength(choices.length), reason: 'duplicate choices $label $choices');
                expect(choices.where((c) => c == p.answer || midChoicesEquivalent(c, p.answer)).length, 1,
                    reason: 'answer ${p.answer} not uniquely in $choices :: $label');
                if (_keepTwo(p)) {
                  expect(choices, hasLength(2), reason: 'keep-2 $label $choices');
                  keep2.add('${stage.id} | ${p.prompt}');
                  continue;
                }
                if (_keepThree(p)) {
                  expect(choices, hasLength(3), reason: 'keep-3 $label $choices');
                  keep3.add('${stage.id} | ${p.prompt}');
                  continue;
                }
                if (choices.length != 5) {
                  other.add('${stage.id} (${choices.length}) ${p.prompt} :: $choices');
                  continue;
                }
                five.add(stage.id);
                final parsed = [for (final c in choices) midParseChoiceValue(c)];
                if (parsed.every((v) => v != null) || midParseChoiceValue(p.answer) != null) {
                  final ansV = midParseChoiceValue(p.answer);
                  if (ansV != null) {
                    final hits = [for (final c in choices) if (midChoicesEquivalent(c, p.answer)) c];
                    expect(hits, hasLength(1), reason: 'parseable answer not unique $label $choices');
                  }
                }
              }
            }
          }
        }
      }
    }
    // ignore: avoid_print
    print('checked $checked choice items; keep2 prompts ${keep2.length}, keep3 ${keep3.length}, five-stages ${five.length}, other ${other.length}');
    for (final o in other.take(20)) {
      // ignore: avoid_print
      print('NOT5 $o');
    }
    expect(other, isEmpty, reason: 'stages still not 5: $other');
  });
}
