import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';

void main() {
  test('M-GEO-66은 원7이고 부분 이름 이론이 있다', () {
    final level = middleGeometrySkillLevels.firstWhere(
      (l) => l.id == 'M-GEO-66',
    );
    expect(level.titleKo, '원7 (원의 부분)');
    expect(level.levelNumber, 7);
    expect(level.conceptRevised, isTrue);
    expect(middleCircleLevelIds[6], 'M-GEO-66');
    expect(middleGeometryDisplayLevel('M-GEO-66'), 7);
    expect(MiddleGeometryTheoryPages.hasTheory('M-GEO-66'), isTrue);

    final place = curriculumPlacementFor('M-GEO-66');
    expect(place?.unit, '원');

    final pages = MiddleGeometryTheoryPages.pagesFor('M-GEO-66');
    final joined = pages.join('\n');
    for (final phrase in ['원주라고', '현이라고', '호라고', '할선이라고', '활꼴이라고', '원주각이라고']) {
      expect(joined.contains(phrase), isTrue, reason: phrase);
    }
    const markers = [
      '__DIAGRAM:mgeo_part_circumference__',
      '__DIAGRAM:mgeo_part_chord__',
      '__DIAGRAM:mgeo_part_arc__',
      '__DIAGRAM:mgeo_part_secant__',
      '__DIAGRAM:mgeo_part_segment__',
      '__DIAGRAM:mgeo_part_inscribed__',
    ];
    for (final marker in markers) {
      expect(pages, contains(marker), reason: marker);
    }
    expect(joined.contains('탈레스'), isFalse);
    expect(joined.contains('중심각/2'), isFalse);
    expect(joined.contains('÷ 2'), isFalse);
    expect(joined.contains('절반'), isFalse);

    final shared = MiddleGeometryTheoryPages.pagesFor('M-GEO-47').join('\n');
    expect(shared.contains('활꼴'), isFalse);
    expect(shared.contains('할선'), isFalse);
    expect(shared.contains('mgeo_part_'), isFalse);
  });

  test('M-GEO-66 그림 보고 이름 24문항', () {
    final gen = MiddleGeometryProblemGenerator(random: Random(1));
    final problems = gen.generate('M-GEO-66', 24);
    expect(problems.length, 24);
    const names = {
      'partChord': '현',
      'partArc': '호',
      'partSecant': '할선',
      'partSegment': '활꼴',
      'partCircumference': '원주',
      'partInscribed': '원주각',
    };
    final modes = <String>{};
    final stems = <String>{};
    final answerPositions = <String>{};
    for (final problem in problems) {
      final extras = problem.geometryExtras;
      expect(extras, isNotNull);
      expect(extras!.kind, GeometryDiagramKind.middleCircleProperty);
      expect(extras.highlightOption, isNotNull);
      final mode = extras.labels.first;
      final name = names[mode];
      expect(name, isNotNull, reason: mode);
      modes.add(mode);
      final lines = problem.question.split('\n');
      final stem = lines.first;
      stems.add(stem);
      expect(stem.contains(name!), isFalse, reason: stem);
      if (name == '원주' || name == '원주각') {
        expect(stem.contains('원주'), isFalse, reason: stem);
      }
      final answerPosition = int.parse(problem.answer);
      expect(answerPosition, inInclusiveRange(1, 5));
      expect(lines[answerPosition], '$answerPosition. $name');
      answerPositions.add(problem.answer);
      expect(problem.question.contains('탈레스'), isFalse);
      expect(problem.explanation.contains('중심각/2'), isFalse);
    }
    expect(modes, names.keys.toSet());
    expect(stems.length, 24);
    expect(answerPositions.length, greaterThan(1));
  });
}
