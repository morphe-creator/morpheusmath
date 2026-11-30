import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

/// 숙제 보내기 · 수학 진도 고르기 방식.
enum MathHomeworkMode { byGrade, byConcept }

extension MathHomeworkModeX on MathHomeworkMode {
  String get labelKo => switch (this) {
    MathHomeworkMode.byGrade => '학년별',
    MathHomeworkMode.byConcept => '개념별',
  };
}

/// 수학 숙제 진도 카탈로그.
///
/// - 학년별: 학년(과목) → 교과서 단원(교과 순서) → 세부 레벨
/// - 개념별: 개념 영역(스킬 트리 탭) → 범주 → 세부 레벨
///
/// 레벨 ID는 그대로 쓰고, 학년·순서는 [CurriculumProgressTree] 와
/// [curriculumPlacementFor] 에 이미 있는 정보만 사용한다.
class MathHomeworkCatalog {
  MathHomeworkCatalog._();

  static const elementaryMixedGrade = '초등 학년 통합·심화';
  static const otherUnitTitle = '기타';

  /// 학년(과목) 표시 순서. 데이터에 있는 것만 나타난다.
  static const gradeOrder = <String>[
    '초등 1~2학년',
    '초등 3~4학년',
    '초등 5~6학년',
    elementaryMixedGrade,
    '중1',
    '중2',
    '중3',
    '중학 기타',
    '공통수학1',
    '공통수학2',
    '대수',
    '미적분Ⅰ',
    '확률과 통계',
    '미적분Ⅱ',
    '기하',
    '고등 기타',
  ];

  static const conceptOrder = <(MathSkillTab, String)>[
    (MathSkillTab.numbersAndExpressions, '수와 연산 · 식'),
    (MathSkillTab.equations, '방정식 · 부등식'),
    (MathSkillTab.functions, '함수'),
    (MathSkillTab.geometry, '도형'),
    (MathSkillTab.probability, '확률 · 통계'),
    (MathSkillTab.sets, '집합과 명제'),
    (MathSkillTab.matrices, '행렬'),
    (MathSkillTab.sequences, '수열'),
    (MathSkillTab.calculus, '미적분'),
  ];

  static String? _elementaryGrade(CurriculumPlacement? p) {
    final course = p?.course;
    if (course == null || !course.startsWith('초등')) return null;
    final m = RegExp(r'(\d)~(\d)학년').firstMatch(course);
    if (m == null) return elementaryMixedGrade;
    final key = '초등 ${m.group(1)}~${m.group(2)}학년';
    return gradeOrder.contains(key) ? key : elementaryMixedGrade;
  }

  static String _tabGrade(CurriculumProgressTab tab) => switch (tab) {
    CurriculumProgressTab.middle1Term1 ||
    CurriculumProgressTab.middle1Term2 => '중1',
    CurriculumProgressTab.middle2Term1 ||
    CurriculumProgressTab.middle2Term2 => '중2',
    CurriculumProgressTab.middle3Term1 ||
    CurriculumProgressTab.middle3Term2 => '중3',
    _ => tab.labelKo,
  };

  static const _elementaryExtraLaneTitles = {'심화', '중학 맛보기'};

  static String _elementaryTabGrade(CurriculumProgressTab tab, String laneTitle) {
    if (_elementaryExtraLaneTitles.contains(laneTitle)) {
      return elementaryMixedGrade;
    }
    return switch (tab.elementaryGrade) {
      1 || 2 => '초등 1~2학년',
      3 || 4 => '초등 3~4학년',
      5 || 6 => '초등 5~6학년',
      _ => elementaryMixedGrade,
    };
  }

  static String? _termPrefix(CurriculumProgressTab tab) => switch (tab) {
    CurriculumProgressTab.middle1Term1 ||
    CurriculumProgressTab.middle2Term1 ||
    CurriculumProgressTab.middle3Term1 => '1학기',
    CurriculumProgressTab.middle1Term2 ||
    CurriculumProgressTab.middle2Term2 ||
    CurriculumProgressTab.middle3Term2 => '2학기',
    _ => null,
  };

  /// 진도 트리에 없는 레벨: 배치 정보가 있으면 그 학년, 없으면 학교급 기타.
  static String _fallbackGrade(SkillLevelDefinition l) {
    final p = curriculumPlacementFor(l.id);
    final elem = _elementaryGrade(p);
    if (elem != null) return elem;
    final course = p?.course ?? '';
    for (final g in const ['중1', '중2', '중3']) {
      if (course == '$g 수학') return g;
    }
    for (final g in const [
      '공통수학1',
      '공통수학2',
      '대수',
      '미적분Ⅰ',
      '확률과 통계',
      '미적분Ⅱ',
      '기하',
    ]) {
      if (course == g) return g;
    }
    return switch (l.gradeBand) {
      GradeBand.elementary => elementaryMixedGrade,
      GradeBand.middle => '중학 기타',
      GradeBand.high => '고등 기타',
    };
  }

  static bool _usable(SkillLevelDefinition l) => l.implemented;

  /// 진도 트리에는 없지만 내용상 중3 「제곱근과 실수」에 속하는 무리수 연산.
  /// (M-ADD/SUB/MUL/DIV-07~11, 레벨 ID는 그대로)
  static const irrationalUnitGrade = '중3';
  static const irrationalUnitTitle = '1학기 · 제곱근과 실수';
  static final _irrationalOps = RegExp(r'^M-(ADD|SUB|MUL|DIV)-(0[7-9]|1[01])$');

  static bool isIrrationalOpsLevel(String id) => _irrationalOps.hasMatch(id);

  /// 학년 → 단원(순서 유지) → 레벨 목록.
  static Map<String, Map<String, List<SkillLevelDefinition>>> _gradeGroups() {
    final grades = <String, Map<String, List<SkillLevelDefinition>>>{};
    final seen = <String>{};
    for (final tab in CurriculumProgressTab.values) {
      final term = _termPrefix(tab);
      for (final lane in CurriculumProgressTree.lanesFor(tab)) {
        final unit = tab.isElementary
            ? '${tab.labelKo} · ${lane.title}'
            : term == null
            ? lane.title
            : '$term · ${lane.title}';
        for (final l in lane.levels) {
          if (!_usable(l) || !seen.add(l.id)) continue;
          var grade = _tabGrade(tab);
          if (tab.isElementary) {
            // 초1~초6 탭 → 학년군 갈래. 교육과정 밖 줄(심화·중학 맛보기)은 통합·심화.
            grade = _elementaryTabGrade(tab, lane.title);
          } else if (tab.gradeBand == GradeBand.high &&
              curriculumPlacementFor(l.id)?.course == '미적분Ⅱ') {
            grade = '미적분Ⅱ';
          }
          grades
              .putIfAbsent(grade, () => {})
              .putIfAbsent(unit, () => [])
              .add(l);
        }
      }
    }
    for (final l in unplacedLevels()) {
      if (isIrrationalOpsLevel(l.id)) {
        grades
            .putIfAbsent(irrationalUnitGrade, () => {})
            .putIfAbsent(irrationalUnitTitle, () => [])
            .add(l);
        continue;
      }
      grades
          .putIfAbsent(_fallbackGrade(l), () => {})
          .putIfAbsent(otherUnitTitle, () => [])
          .add(l);
    }
    return grades;
  }

  /// 교과 진도 트리(단원)에 들어 있지 않은 구현 레벨.
  static List<SkillLevelDefinition> unplacedLevels() {
    final placed = <String>{
      for (final tab in CurriculumProgressTab.values)
        for (final lane in CurriculumProgressTree.lanesFor(tab))
          ...lane.levelIds,
    };
    return [
      for (final l in allSkillLevels)
        if (_usable(l) && !placed.contains(l.id)) l,
    ];
  }

  static List<HomeworkTreeNode> byGrade() {
    final groups = _gradeGroups();
    final keys = [
      for (final g in gradeOrder)
        if (groups.containsKey(g)) g,
      for (final g in groups.keys)
        if (!gradeOrder.contains(g)) g,
    ];
    return [
      for (var gi = 0; gi < keys.length; gi++)
        HomeworkTreeNode(
          id: 'mathg:${keys[gi]}',
          titleKo: keys[gi],
          children: [
            for (final unit in _otherLast(groups[keys[gi]]!.keys))
              HomeworkTreeNode(
                id: 'mathg:${keys[gi]}:$unit',
                titleKo: unit,
                children: [
                  for (final l in groups[keys[gi]]![unit]!)
                    HomeworkTreeNode(id: l.id, titleKo: l.titleKo),
                ],
              ),
          ],
        ),
    ];
  }

  static List<String> _otherLast(Iterable<String> units) => [
    for (final u in units)
      if (u != otherUnitTitle) u,
    if (units.contains(otherUnitTitle)) otherUnitTitle,
  ];

  /// 개념 영역 → 범주 → 레벨. 순서는 학년별 순서(교과 순서)를 따른다.
  static List<HomeworkTreeNode> byConcept() {
    final ordered = <SkillLevelDefinition>[
      for (final grade in byGrade())
        for (final unit in grade.children)
          for (final leaf in unit.children)
            if (findSkillLevel(leaf.id) != null) findSkillLevel(leaf.id)!,
    ];
    final areas = <MathSkillTab, Map<OperationCategory, List<SkillLevelDefinition>>>{};
    for (final l in ordered) {
      areas.putIfAbsent(l.tab, () => {}).putIfAbsent(l.category, () => []).add(l);
    }
    final labels = {for (final e in conceptOrder) e.$1: e.$2};
    final tabs = [
      for (final e in conceptOrder)
        if (areas.containsKey(e.$1)) e.$1,
      for (final t in areas.keys)
        if (!labels.containsKey(t)) t,
    ];
    return [
      for (final tab in tabs)
        HomeworkTreeNode(
          id: 'mathc:${tab.name}',
          titleKo: labels[tab] ?? tab.name,
          children: [
            for (final e in areas[tab]!.entries)
              HomeworkTreeNode(
                id: 'mathc:${tab.name}:${e.key.name}',
                titleKo: categoryLabelKo(e.key),
                children: [
                  for (final l in e.value)
                    HomeworkTreeNode(id: l.id, titleKo: l.titleKo),
                ],
              ),
          ],
        ),
    ];
  }

  static List<HomeworkTreeNode> rootsFor(MathHomeworkMode mode) =>
      switch (mode) {
        MathHomeworkMode.byGrade => byGrade(),
        MathHomeworkMode.byConcept => byConcept(),
      };
}
