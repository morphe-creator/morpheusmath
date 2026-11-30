import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_levels.dart'
    show geometryOperationCategories;
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// 개념별 보기 줄 수 (skill_tree_map.dart `_rowCount`와 같은 규칙).
int _conceptRowCount(MathSkillTab tab, GradeBand band) {
  final levels = levelsForTabAndBand(tab, band);
  if (levels.isEmpty) return 0;
  if (tab == MathSkillTab.geometry) {
    return switch (band) {
      GradeBand.elementary => elementaryGeometrySkillTreeSections.length,
      GradeBand.middle => geometrySkillTreeSections.length,
      GradeBand.high => highGeometrySkillTreeSections.length,
    };
  }
  if (tab == MathSkillTab.equations) {
    return band == GradeBand.elementary
        ? elementaryEquationSkillTreeSections.length
        : equationSkillTreeSections.length;
  }
  final order = switch (tab) {
    MathSkillTab.numbersAndExpressions => numbersOperationCategories,
    MathSkillTab.probability => probabilityOperationCategories,
    MathSkillTab.functions => functionOperationCategories,
    MathSkillTab.sequences => sequenceOperationCategories,
    MathSkillTab.matrices => matricesOperationCategories,
    MathSkillTab.sets => setsOperationCategories,
    MathSkillTab.calculus => calculusOperationCategories,
    _ => null,
  };
  final elementaryNumbers = tab == MathSkillTab.numbersAndExpressions;
  OperationCategory display(SkillLevelDefinition level) {
    if (band == GradeBand.high &&
        level.tab == MathSkillTab.probability &&
        level.category == OperationCategory.permutation) {
      return OperationCategory.combination;
    }
    if (band == GradeBand.middle &&
        (level.category == OperationCategory.multiplicationFormulas ||
            level.category == OperationCategory.factorization)) {
      return OperationCategory.divisorMultiple;
    }
    if (band != GradeBand.elementary || !elementaryNumbers) {
      return level.category;
    }
    return switch (level.category) {
      OperationCategory.addition ||
      OperationCategory.subtraction => OperationCategory.addition,
      OperationCategory.multiplication ||
      OperationCategory.division => OperationCategory.multiplication,
      _ => OperationCategory.placeValue,
    };
  }

  final present = {for (final level in levels) display(level)};
  if (band == GradeBand.elementary && elementaryNumbers) return present.length;
  if (order != null) return order.where(present.contains).toSet().length;
  return present.length;
}

void main() {
  test('진도별 보기: 모든 학기·과목 트리는 5줄 이하', () {
    for (final tab in CurriculumProgressTab.values) {
      final lanes = CurriculumProgressTree.lanesFor(tab);
      expect(lanes.length, lessThanOrEqualTo(5), reason: tab.labelKo);
    }
    expect(
      CurriculumProgressTree.lanesFor(CurriculumProgressTab.middle1Term1),
      hasLength(5),
    );
    expect(
      CurriculumProgressTree.lanesFor(
        CurriculumProgressTab.middle1Term2,
      ).map((l) => l.title),
      contains('평면도형의 성질'),
    );
  });

  test('개념별 보기: 모든 탭·학교급 트리는 5줄 이하', () {
    for (final tab in MathSkillTab.values) {
      for (final band in GradeBand.values) {
        expect(
          _conceptRowCount(tab, band),
          lessThanOrEqualTo(5),
          reason: '${tab.name}/${band.name}',
        );
      }
    }
    expect(elementaryEquationSkillTreeSections, hasLength(5));
    expect(elementaryEquationSkillTreeSections.first.levelIds, [
      'E-EQ-01',
      'E-EQ-02',
      'E-EQ-10',
      'E-EQ-11',
      'E-EQ-13',
      'E-EQ-14',
    ]);
  });

  test('진도별 보기: 단원마다 기본 칸 번호가 Lv1~N으로 이어진다', () {
    for (final tab in CurriculumProgressTab.values) {
      for (final lane in CurriculumProgressTree.lanesFor(tab)) {
        final levels = lane.levels;
        final labels = progressLaneLevelLabels(levels);
        final basic = [
          for (final level in levels)
            if (!level.isAdvanced) labels[level.id],
        ];
        expect(
          basic,
          [for (var i = 1; i <= basic.length; i++) 'Lv$i'],
          reason: '${tab.labelKo}/${lane.title}',
        );
        for (final level in levels.where((l) => l.isAdvanced)) {
          expect(labels[level.id], endsWith(' 심화'), reason: level.id);
          final baseIndex = levels.indexWhere((l) => l.id == level.advancedOf);
          if (baseIndex >= 0) {
            expect(
              labels[level.id],
              '${labels[level.advancedOf]} 심화',
              reason: level.id,
            );
          }
        }
      }
    }
  });

  test('진도별 단원 순서가 개념별 학습 순서와 같다', () {
    List<String> lane(CurriculumProgressTab tab, String title) =>
        CurriculumProgressTree.lanesFor(
          tab,
        ).firstWhere((l) => l.title == title).levelIds;
    final m3 = CurriculumProgressTab.middle3Term1;
    expect(lane(m3, '이차방정식'), middleQuadraticEquationLevelIds);
    expect(
      lane(m3, '이차방정식'),
      equationSkillTreeSections
          .firstWhere((s) => s.branch == EquationSkillBranch.quadraticEquation)
          .levelIds,
    );
    expect(
      lane(CurriculumProgressTab.middle2Term1, '일차부등식'),
      equationSkillTreeSections
          .firstWhere((s) => s.branch == EquationSkillBranch.linearInequality)
          .levelIds,
    );
    final irrConcept = [
      for (final l in levelsForTabAndBand(
        MathSkillTab.numbersAndExpressions,
        GradeBand.middle,
      ))
        if (l.id.startsWith('M-IRR-')) l.id,
    ];
    expect(lane(m3, '제곱근과 실수'), irrConcept);
    final formulaConcept = [
      for (final l in levelsForTabAndBand(
        MathSkillTab.numbersAndExpressions,
        GradeBand.middle,
      ))
        if (l.category == OperationCategory.multiplicationFormulas ||
            l.category == OperationCategory.factorization)
          l,
    ]..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
    expect(lane(m3, '곱셈공식과 인수분해'), [for (final l in formulaConcept) l.id]);
    final statsConcept = [
      for (final l in levelsForTabAndBand(
        MathSkillTab.probability,
        GradeBand.middle,
      ))
        if (l.category == OperationCategory.statistics) l.id,
    ];
    expect(statsConcept, middleStatisticsLevelIds);
    expect(
      [
        ...lane(CurriculumProgressTab.middle1Term2, '자료의 정리와 해석'),
        ...lane(CurriculumProgressTab.middle3Term2, '통계'),
      ],
      statsConcept,
    );
  });

  test('M-GEO-41은 진도별 트리에 한 번만 나온다', () {
    final all = [
      for (final tab in CurriculumProgressTab.values)
        for (final lane in CurriculumProgressTree.lanesFor(tab))
          ...lane.levelIds,
    ];
    expect(all.where((id) => id == 'M-GEO-41'), hasLength(1));
    final quad = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle2Term2,
    ).firstWhere((l) => l.title == '사각형의 성질');
    expect(quad.levelIds.first, 'M-GEO-42');
  });

  test('개념별 번호: 수열·중등 도형·무리수·일차부등식', () {
    expect(highSequenceDisplayLevel('SEQ-13'), 13);
    expect(highSequenceDisplayLevel('SEQ-26'), 14);
    expect(highSequenceDisplayLevel('SEQ-27'), 15);
    expect(middleGeometryDisplayLevel('M-GEO-79'), 8);
    expect(middleGeometryDisplayLevel('M-GEO-69'), 9);
    expect(middleGeometryDisplayLevel('M-GEO-70'), 10);
    expect(middleGeometryDisplayLevel('M-GEO-68'), 9);
    expect(middleGeometryDisplayLevel('M-GEO-72'), 11);
    final sectionIds = [
      for (final s in geometrySkillTreeSections) ...s.levelIds,
    ];
    expect(
      sectionIds,
      containsAll(['M-GEO-68', 'M-GEO-69', 'M-GEO-70', 'M-GEO-71', 'M-GEO-72']),
    );
    expect(geometryOperationCategories, isNotEmpty);
    for (var i = 0; i < middleIrrationalLevelIds.length; i++) {
      expect(middleIrrationalDisplayLevel(middleIrrationalLevelIds[i]), i + 1);
    }
    for (var i = 0; i < middleLinearInequalityLevelIds.length; i++) {
      expect(
        middleLinearInequalityDisplayLevel(middleLinearInequalityLevelIds[i]),
        i + 1,
      );
    }
    final boxIds = elementaryEquationSkillTreeSections
        .firstWhere((s) => s.branch == EquationSkillBranch.elementaryBoxAddition)
        .levelIds;
    expect(boxIds, ['E-EQ-01', 'E-EQ-02', 'E-EQ-10', 'E-EQ-11', 'E-EQ-13', 'E-EQ-14']);
    for (var i = 0; i < boxIds.length; i++) {
      expect(elementaryBoxAdditionDisplayLevel(boxIds[i]), i + 1);
    }
    expect(elementaryBoxAdditionDisplayLevel('E-EQ-03'), isNull);
    expect(middleStatisticsDisplayLevel('M-ST-01'), 1);
    expect(middleStatisticsDisplayLevel('M-ST-11'), 2);
    expect(middleStatisticsDisplayLevel('M-ST-04'), 6);
    expect(middleStatisticsDisplayLevel('M-ST-05'), 7);
    expect(middleStatisticsDisplayLevel('M-ST-06'), 8);
    expect(middleStatisticsDisplayLevel('M-ST-07'), 9);
    expect(middleStatisticsDisplayLevel('M-ST-10'), 12);
  });

  test('줄을 합치거나 순서를 바꿔도 예전 순서로 열린 칸은 잠기지 않는다', () {
    final cleared = <String>{'M-QUAD-01', 'M-QUAD-02', 'M-QUAD-03'};
    final quad = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle3Term1,
    ).firstWhere((l) => l.title == '이차방정식');
    // 새 순서에서 M-QUAD-04는 M-QUAD-27 다음이지만, 예전 순서로는 03 다음이라 열려 있다.
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'M-QUAD-04',
        legacySegments: quad.legacySegments,
        isCleared: cleared.contains,
      ),
      isTrue,
    );
    final equations = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle1Term1,
    ).firstWhere((l) => l.title == '일차방정식');
    // 예전 「일차방정식의 활용」 줄의 첫 칸은 처음부터 열려 있었다.
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'M-EQ-13',
        legacySegments: equations.legacySegments,
        isCleared: (_) => false,
      ),
      isTrue,
    );
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'M-EQ-15',
        legacySegments: equations.legacySegments,
        isCleared: (_) => false,
      ),
      isFalse,
    );
    final stats = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.middle3Term2,
    ).firstWhere((l) => l.title == '통계');
    // 예전 중3 통계 첫 칸(분산)은 대푯값을 앞에 두어도 계속 열려 있다.
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'M-ST-07',
        legacySegments: stats.legacySegments,
        isCleared: (_) => false,
      ),
      isTrue,
    );
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'M-ST-08',
        legacySegments: stats.legacySegments,
        isCleared: (_) => false,
      ),
      isFalse,
    );
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'M-ST-08',
        legacySegments: stats.legacySegments,
        isCleared: (id) => id == 'M-ST-07',
      ),
      isTrue,
    );
  });
}