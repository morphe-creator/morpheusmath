import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';

void main() {
  for (final (grade, id, prefix, graph) in [
    (3, 'g3-picgraph', '초3-그림그래프-01', true),
    (4, 'g4-bar', '초4-막대-01', true),
    (4, 'g4-poly', '초4-다각형-01', false),
    (6, 'g6-graph', '초6-그래프-01', true),
  ]) {
    test('$id 기존 진도와 총괄평가 키를 유지하며 문장제 3유형을 함께 출제한다', () {
      final unit = ElemCourses.forGrade(grade)!.units.singleWhere((u) => u.id == id);
      final tree = unit.trees.single;
      expect(tree.stages, hasLength(2));
      expect(tree.stages.first.id, '$prefix/compute');
      final story = tree.stages.last;
      expect(story.id, '$prefix/story');
      expect(ElemFinalAssessment.stageId(tree), '$prefix/final');
      final finalStage = ElemFinalAssessment.treeFor(tree).stages.single;
      for (var seed = 0; seed < 4; seed++) {
        expect(finalStage.gen(Random(seed), 0).prompt, tree.stages.first.gen(Random(seed), 0).prompt);
        for (var variety = 0; variety < 3; variety++) {
          final sample = story.gen(Random(seed), variety);
          if (sample.choices == null) {
            expect(int.parse(sample.answer), greaterThan(0));
          } else {
            expect(sample.choices!.where((c) => c == sample.answer), hasLength(1));
          }
          expect(sample.explanation, isNotEmpty);
          expect(sample.figure != null, graph);
          expect(finalStage.gen(Random(seed), 2 * variety + 1).prompt, sample.prompt);
        }
        expect(story.buildSet(Random(seed), count: 30).map((p) => p.key).toSet(), hasLength(30));
        expect(finalStage.buildSet(Random(seed), count: 30).map((p) => p.key).toSet(), hasLength(30));
      }
    });
  }
  test('초4 꺾은선그래프의 총괄평가가 값 읽기와 상황 판단을 모두 출제한다', () {
    final unit = ElemCourses.forGrade(4)!.units.singleWhere((u) => u.id == 'g4-linegraph');
    final tree = unit.trees.single;
    expect(tree.stages, hasLength(2));
    final story = tree.stages.last;
    final items = List.generate(12, (i) => story.gen(Random(i), i));
    expect(items.every((p) => p.figure != null && int.parse(p.answer) > 0), isTrue);
    expect(items.any((p) => p.explanation.contains('처음과 마지막만 비교하면')), isTrue);
    final finalStage = ElemFinalAssessment.treeFor(tree).stages.single;
    expect(finalStage.gen(Random(1), 0).prompt, tree.stages.first.gen(Random(1), 0).prompt);
    expect(finalStage.gen(Random(1), 1).prompt, story.gen(Random(1), 0).prompt);
    expect(finalStage.gen(Random(1), 2).prompt, tree.stages.first.gen(Random(1), 1).prompt);
    expect(finalStage.buildSet(Random(44), count: 30).map((p) => p.key).toSet(), hasLength(30));
  });

  test('초등 한 소단원 구조와 평가 출제원 점검', () {
    var total = 0, single = 0, oneStage = 0, withExam = 0, withoutLadder = 0;
    for (var grade = 1; grade <= 6; grade++) {
      final units = ElemCourses.forGrade(grade)!.units;
      total += units.length;
      withoutLadder += units.where((u) => !ElemAdvancedRegistry.hasUnit(u.id)).length;
      final oneTree = units.where((u) => u.trees.length == 1).toList();
      single += oneTree.length;
      final cases = <String>[];
      for (final unit in oneTree) {
        final t = unit.trees.single;
        final hasExam = ElemAdvancedRegistry.hasUnit(unit.id);
        if (hasExam) withExam++;
        if (ElemFinalAssessment.exists(t) && t.stages.length == 1) {
          oneStage++;
          cases.add('${unit.title}(${unit.id}, 대단원평가=${hasExam ? "있음" : "없음"})');
        }
      }
      print('초$grade 단원 ${units.length}, 소단원 1개 ${oneTree.length}, 유형 1개 ${cases.length}: ${cases.join(", ")}');
    }
    print('합계 단원 $total, 소단원 1개 $single, 유형 1개 $oneStage, '
        '소단원 1개 중 대단원평가 $withExam, 심화 사다리 미등록 $withoutLadder');
    expect(total, greaterThan(0));
    expect(oneStage, 0);
  });
}
