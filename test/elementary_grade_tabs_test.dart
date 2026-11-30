import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_difficulty.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

/// 2026-11-17: 진도별 「초등」 탭(303칸)을 초1~초6 탭으로 나눴다.
void main() {
  final previousIds = [
    for (final lane in elementaryAreaLanes) ...lane.levelIds,
  ];
  final gradeIds = [
    for (final tab in elementaryProgressTabs)
      for (final lane in CurriculumProgressTree.lanesFor(tab)) ...lane.levelIds,
  ];

  test('예전 초등 탭의 레벨 ID는 여섯 학년 탭에 정확히 한 번씩, 그대로 들어 있다', () {
    expect(previousIds, hasLength(303));
    expect(previousIds.toSet(), hasLength(303));
    expect(gradeIds, hasLength(previousIds.length));
    for (final id in previousIds) {
      expect(gradeIds.where((g) => g == id), hasLength(1), reason: id);
      expect(findSkillLevel(id), isNotNull, reason: id);
    }
    expect(gradeIds.toSet(), previousIds.toSet());
  });

  test('초등 레벨은 다른 학년·학교급 탭에 나오지 않는다', () {
    final others = <String>{
      for (final tab in CurriculumProgressTab.values)
        if (!tab.isElementary)
          for (final lane in CurriculumProgressTree.lanesFor(tab))
            ...lane.levelIds,
    };
    expect(others.intersection(previousIds.toSet()), isEmpty);
  });

  test('학년 탭: 초1~초6 순서, 학기 줄과 심화·중학 맛보기 위치', () {
    expect(
      [for (final t in elementaryProgressTabs) t.labelKo],
      ['초1', '초2', '초3', '초4', '초5', '초6'],
    );
    expect(CurriculumProgressTab.values.take(6), elementaryProgressTabs);
    List<String> titles(CurriculumProgressTab tab) => [
      for (final lane in CurriculumProgressTree.lanesFor(tab)) lane.title,
    ];
    expect(titles(CurriculumProgressTab.elementary1), ['1학기', '2학기']);
    expect(titles(CurriculumProgressTab.elementary2), ['1학기', '2학기', '심화']);
    expect(titles(CurriculumProgressTab.elementary3), ['1학기', '2학기', '심화']);
    expect(titles(CurriculumProgressTab.elementary4), ['1학기', '2학기']);
    expect(titles(CurriculumProgressTab.elementary5), ['1학기', '2학기']);
    expect(
      titles(CurriculumProgressTab.elementary6),
      ['1학기', '2학기', '심화', '중학 맛보기'],
    );
    for (final tab in elementaryProgressTabs) {
      expect(tab.gradeBand, GradeBand.elementary);
      expect(elementaryProgressTabForGrade(tab.elementaryGrade!), tab);
      expect(CurriculumProgressTree.lanesFor(tab).length, lessThanOrEqualTo(5));
    }

    List<String> lane(CurriculumProgressTab tab, String title) =>
        CurriculumProgressTree.lanesFor(
          tab,
        ).firstWhere((l) => l.title == title).levelIds;
    expect(lane(CurriculumProgressTab.elementary2, '심화'), [
      for (var i = 10; i <= 20; i++) 'mul_$i',
    ]);
    expect(lane(CurriculumProgressTab.elementary3, '심화'), [
      for (var i = 10; i <= 20; i++) 'div_$i',
    ]);
    expect(lane(CurriculumProgressTab.elementary6, '심화'), [
      'E-PCT-09',
      'E-PCT-10',
    ]);
    expect(lane(CurriculumProgressTab.elementary6, '중학 맛보기'), hasLength(25));
    // 생성기 범위로 정한 칸
    expect(
      lane(CurriculumProgressTab.elementary3, '1학기'),
      containsAll(['E-MUL-10', 'E-INEQ-07']),
    );
    expect(lane(CurriculumProgressTab.elementary1, '2학기'), contains('E-NUM-06'));
    expect(lane(CurriculumProgressTab.elementary2, '2학기'), contains('E-INEQ-06'));
    expect(lane(CurriculumProgressTab.elementary4, '2학기'), contains('add_20'));
    expect(
      lane(CurriculumProgressTab.elementary6, '중학 맛보기'),
      containsAll(['E-EX-10', 'E-EX-11', 'E-EX-15', 'E-EX-18', 'E-EX-19']),
    );
    expect(CurriculumProgressTree.tabOf('E-QUAD-01'), CurriculumProgressTab.elementary5);
    expect(CurriculumProgressTree.tabOf('M-EQ-01'), CurriculumProgressTab.middle1Term1);
  });

  test('예전 줄 순서로 열려 있던 칸은 학년 탭에서도 다시 잠기지 않는다', () {
    // 예전 「수와 연산」 줄: add_01 → add_02. add_01만 깬 학생은 add_02가 열려 있었다.
    final old = elementaryAreaLanes.first.levelIds;
    expect(old.indexOf('add_02'), old.indexOf('add_01') + 1);
    final e1t2 = CurriculumProgressTree.lanesFor(
      CurriculumProgressTab.elementary1,
    ).firstWhere((l) => l.title == '2학기');
    final levels = e1t2.levels;
    final index = levels.indexWhere((l) => l.id == 'add_02');
    expect(index, greaterThan(0));
    bool cleared(String id) => id == 'add_01';
    expect(
      isMathLevelUnlocked(
        levels: levels,
        index: index,
        unlockAll: false,
        isCleared: cleared,
      ),
      isFalse,
    );
    expect(
      isMathLevelUnlockedByLegacyOrder(
        levelId: 'add_02',
        legacySegments: e1t2.legacySegments,
        isCleared: cleared,
      ),
      isTrue,
    );
  });

  test('진단은 초등을 예전처럼 한 묶음(영역 줄 5개)으로 쓴다', () {
    final lanes = mathDiagnosticLanesFromTree();
    final elementary = [
      for (final lane in lanes)
        if (lane.tab.isElementary) lane,
    ];
    expect(elementary.every((l) => l.tab == elementaryDiagnosticTab), isTrue);
    expect(
      [for (final l in elementary) l.title],
      ['수와 연산', '규칙성', '도형', '식과 방정식 입문', '자료와 가능성'],
    );
    expect(
      {for (final l in elementary) ...l.levelIds},
      previousIds.toSet(),
    );
  });

  test('숙제 학년별: 초등 학년군 갈래와 초N · 학기 단원', () {
    final roots = MathHomeworkCatalog.byGrade();
    final e34 = roots.firstWhere((r) => r.titleKo == '초등 3~4학년');
    expect(e34.children.first.titleKo, '초3 · 1학기');
    final mixed = roots.firstWhere(
      (r) => r.titleKo == MathHomeworkCatalog.elementaryMixedGrade,
    );
    expect(
      [for (final u in mixed.children) u.titleKo],
      containsAll(['초2 · 심화', '초3 · 심화', '초6 · 심화', '초6 · 중학 맛보기']),
    );
  });
}
