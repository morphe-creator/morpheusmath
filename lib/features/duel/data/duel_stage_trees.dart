import 'package:flutter/foundation.dart';
import 'package:morpheusmath/features/duel/data/duel_math_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'revised_duel_electives.dart';
import 'package:morpheusmath/features/duel/data/duel_word_question_factory.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_legacy_links.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

import 'package:morpheusmath/features/social/domain/homework_models.dart';

import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';

enum DuelMathScope { basic, advanced, mixed }

/// 대결 범위 트리. 숙제 트리를 바탕으로 대결에 쓸 수 없는 칸을 걸러 낸다.
///
/// - 영문법: 문법학습소 맵 탭(문장의 뼈대 / 다양한 수식어구 / 다양한 응용표현)
///   → 그 안의 연습(-P) 단원. 이론(-T) 칸은 숨긴다.
/// - 국어 문법: 원고 대기(자리표시 문항) 별은 숨기고, 같은 주제는 한 칸만.
/// - 과학·역사: 그림 없이 풀 문항이 없는 별은 숨기고, 같은 주제는 한 칸만.
/// - 사회: 통합사회1·통합사회2. 보기가 2개 미만인 단원은 숨긴다.
///   숙제 나무는 통합사회2만 둔다.
class DuelStageTrees {
  DuelStageTrees._();

  /// 대결 생성에서 고를 수 있는 과목.
  static const createSubjects = [
    HomeworkSubject.math,
    HomeworkSubject.korean,
    HomeworkSubject.grammar,
    HomeworkSubject.word,
    HomeworkSubject.koreanVocab,
    HomeworkSubject.science,
    HomeworkSubject.history,
    HomeworkSubject.social,
  ];

  static Future<List<HomeworkTreeNode>> forSubject(
    HomeworkSubject subject, {
    DuelMathScope mathScope = DuelMathScope.basic,
  }) async {
    return switch (subject) {
      HomeworkSubject.math => _mathPickerTree(mathScope),
      HomeworkSubject.grammar => grammarTree(),
      HomeworkSubject.word => wordTree(),
      HomeworkSubject.korean => koreanTree(),
      HomeworkSubject.koreanVocab =>
        HomeworkCurriculumTrees.koreanVocabularyTree(),
      HomeworkSubject.science => scienceTree(),
      HomeworkSubject.history => historyTree(),
      HomeworkSubject.social => socialTree(),
      // 비문학은 숙제 전용(대결 과목 아님).
      HomeworkSubject.nonfiction => const <HomeworkTreeNode>[],
    };
  }

  static Future<Map<DuelMathScope, List<HomeworkTreeNode>>>? _mathTreeLoad;

  static Future<List<HomeworkTreeNode>> _mathPickerTree(
    DuelMathScope scope,
  ) async {
    // Sample all new stage pools off the UI isolate, caching across scope taps.
    final pending = _mathTreeLoad ??= compute(
      _buildMathPickerTrees,
      null,
      debugLabel: 'duel-math-stage-preflight',
    );
    try {
      return (await pending)[scope]!;
    } catch (_) {
      if (identical(_mathTreeLoad, pending)) _mathTreeLoad = null;
      rethrow;
    }
  }

  static Map<DuelMathScope, List<HomeworkTreeNode>> _buildMathPickerTrees(
    Object? _,
  ) => {
    for (final scope in DuelMathScope.values)
      scope: List.unmodifiable(mathTree(scope: scope)),
  };

  /// 지금 생성기로는 대결 문항이 하나도 나오지 않는 레벨(동물 세기·터치 활동 등).
  /// 고르면 빈 대결이 되므로 대결 트리에서만 숨긴다. 레벨·숙제·진도는 그대로다.
  static const noQuestionHoldIds = <String>{
    'add_01',
    'add_02',
    'E-EX-15',
    'E-GEO-02',
    'M-GEO-15',
  };

  /// 숙제 트리는 범주 enum별로 폴더를 나누어, 표시 이름이 같은 칸이
  /// 두 번 나온다(유리식·유리함수, 곱셈공식&인수분해 등). 대결은 이름 기준으로 합친다.
  static List<HomeworkTreeNode> mathTree({
    DuelMathScope scope = DuelMathScope.basic,
  }) {
    final levels = allSkillLevels
        .where(
          (level) =>
              level.implemented &&
              !highRationalDuelHoldIds.contains(level.id) &&
              !noQuestionHoldIds.contains(level.id) &&
              switch (scope) {
                DuelMathScope.basic => !level.isAdvanced,
                DuelMathScope.advanced => level.isAdvanced,
                DuelMathScope.mixed => true,
              },
        )
        .toList();
    final byBand = <GradeBand, List<SkillLevelDefinition>>{};
    for (final l in levels) {
      byBand.putIfAbsent(l.gradeBand, () => []).add(l);
    }
    final roots = <HomeworkTreeNode>[];
    for (final band in [
      GradeBand.elementary,
      GradeBand.middle,
      GradeBand.high,
    ]) {
      final bandLevels = byBand[band];
      if (bandLevels == null || bandLevels.isEmpty) continue;
      final byLabel = <String, List<SkillLevelDefinition>>{};
      for (final l in bandLevels) {
        byLabel.putIfAbsent(categoryLabelKo(l.category), () => []).add(l);
      }
      roots.add(
        HomeworkTreeNode(
          id: 'math:${band.name}',
          titleKo: switch (band) {
            GradeBand.elementary => '초등',
            GradeBand.middle => '중등',
            GradeBand.high => '고등',
          },
          children: [
            for (final e in byLabel.entries)
              HomeworkTreeNode(
                id: 'math:${band.name}:${e.key}',
                titleKo: e.key,
                children: _mathLeaves(e.value),
              ),
          ],
        ),
      );
    }
    return [...elemLabMathTree(scope: scope), ...roots];
  }

  /// 기존 연산 레벨이 없는 새 학습소 트리. 구 연산학습소 항목은 그대로 뒤에 둔다.
  /// 대결의 기본/심화 범위는 학습소의 기초 순환과 응용·심화 순환에 맞춘다.
  static List<HomeworkTreeNode> elemLabMathTree({
    DuelMathScope scope = DuelMathScope.mixed,
  }) {
    final grades = <int, Map<String, List<HomeworkTreeNode>>>{};
    final unitOrder = <int, List<String>>{};
    for (final row in ElemHomework.unlinkedTrees()) {
      final advanced = row.tree.cycle == ElemCycle.applied;
      final include = switch (scope) {
        DuelMathScope.basic => !advanced,
        DuelMathScope.advanced => advanced,
        DuelMathScope.mixed => true,
      };
      if (!include) continue;
      final unitTitle =
          '${row.unit.term}학기 · ${plainMathTitle(row.unit.title)}';
      final units = grades.putIfAbsent(row.grade, () => {});
      final order = unitOrder.putIfAbsent(row.grade, () => []);
      if (!units.containsKey(unitTitle)) {
        units[unitTitle] = [];
        order.add(unitTitle);
      }
      units[unitTitle]!.add(
        HomeworkTreeNode(
          id: ElemHomework.stageIdOf(row.tree.id),
          titleKo: plainMathTitle(row.tree.title),
        ),
      );
    }
    const bands = <({String title, List<int> grades})>[
      (title: '초등 학습소', grades: [1, 2, 3, 4, 5, 6]),
      (title: '중등 수학학습소', grades: [7, 8, 9]),
    ];
    return [
      ..._highLabMathTree(scope),
      ..._auditedLowerAdvancedTree(scope),
      for (final band in bands)
        if (band.grades.any(grades.containsKey))
          HomeworkTreeNode(
            id: 'duel-elem:${band.title}',
            titleKo: band.title,
            children: [
              for (final g in band.grades)
                if (grades[g] != null)
                  HomeworkTreeNode(
                    id: 'duel-elem-grade:$g',
                    titleKo: elemCourseTitle(g),
                    children: [
                      for (final unit in unitOrder[g]!)
                        HomeworkTreeNode(
                          id: 'duel-elem-unit:$g:$unit',
                          titleKo: unit,
                          children: grades[g]![unit]!,
                        ),
                    ],
                  ),
            ],
          ),
    ];
  }

  static final _modernAvailability = <String, bool>{};

  static bool _hasModernDuel(String stageId) => _modernAvailability.putIfAbsent(
    stageId,
    () => DuelMathQuestionFactory.canOfferModernStage(
      stageId,
      minimum: DuelRepository.minQuestionCount,
    ),
  );

  static List<HomeworkTreeNode> _highLabMathTree(DuelMathScope scope) {
    final groups = <HomeworkTreeNode>[];
    for (final grade in ElemCourses.highGrades) {
      final units = ElemCourses.forGrade(grade)!.units;
      final projected = ElemHighSubject.values.where((s) => s.grade == grade);
      final projectedIds = {for (final s in projected) ...s.unitIds};
      void addGroup(String key, String title, Iterable<ElemUnit> group) {
        final children = [
          for (final unit in group)
            ?_modernUnitNode(unit, scope, auditedOnly: false),
        ];
        if (children.isEmpty) return;
        groups.add(
          HomeworkTreeNode(
            id: 'duel-elem-high:$key',
            titleKo: title,
            children: children,
          ),
        );
      }

      addGroup(
        'grade-$grade',
        '고${grade - 9} · 공통/기타 단원',
        units.where(
          (unit) =>
              !projectedIds.contains(unit.id) && !unit.id.startsWith('h3-ai'),
        ),
      );
      for (final subject in projected) {
        addGroup(
          subject.name,
          subject.label,
          units.where((unit) => subject.unitIds.contains(unit.id)),
        );
      }
    }
    if (groups.isEmpty) return const [];
    return [
      HomeworkTreeNode(
        id: 'duel-elem:high',
        titleKo: '고등 수학학습소',
        children: groups,
      ),
    ];
  }

  static List<HomeworkTreeNode> _auditedLowerAdvancedTree(DuelMathScope scope) {
    if (scope == DuelMathScope.basic) return const [];
    final grades = <HomeworkTreeNode>[];
    for (final grade in ElemLegacyLinks.grades) {
      final course = ElemCourses.forGrade(grade);
      if (course == null) continue;
      final units = [
        for (final unit in course.units)
          ?_modernUnitNode(unit, scope, auditedOnly: true),
      ];
      if (units.isEmpty) continue;
      grades.add(
        HomeworkTreeNode(
          id: 'duel-elem-advanced-grade:$grade',
          titleKo: elemCourseTitle(grade),
          children: units,
        ),
      );
    }
    if (grades.isEmpty) return const [];
    return [
      HomeworkTreeNode(
        id: 'duel-elem:advanced-audited',
        titleKo: '초·중등 유형별 응용·심화',
        children: grades,
      ),
    ];
  }

  static HomeworkTreeNode? _modernUnitNode(
    ElemUnit unit,
    DuelMathScope scope, {
    required bool auditedOnly,
  }) {
    final leaves = <HomeworkTreeNode>[];
    void add(String treeId, String title) {
      final stageId = ElemHomework.stageIdOf(treeId);
      if (!_hasModernDuel(stageId)) return;
      leaves.add(HomeworkTreeNode(id: stageId, titleKo: title));
    }

    if (!auditedOnly) {
      for (final tree in unit.allTrees) {
        final advanced = tree.cycle == ElemCycle.applied;
        if (scope == DuelMathScope.basic && advanced) continue;
        if (scope == DuelMathScope.advanced && !advanced) continue;
        add(tree.id, plainMathTitle(tree.title));
      }
    }
    if (scope != DuelMathScope.basic) {
      final ladder = ElemAdvancedRegistry.forUnit(unit.id);
      if (ladder != null) {
        for (final step in ladder.steps) {
          if (auditedOnly &&
              ElemAdvancedStudyCatalog.plans(ladder.unitId, step) == null) {
            continue;
          }
          add(
            ElemAdvanced.stageId(ladder.treeId, step.level.number),
            '유형별 ${step.level.labelForGrade(unit.grade)}',
          );
        }
      }
    }
    if (leaves.isEmpty) return null;
    return HomeworkTreeNode(
      id: 'duel-elem-modern-unit:${unit.id}',
      titleKo: plainMathTitle(unit.title),
      children: leaves,
    );
  }

  static List<HomeworkTreeNode> _mathLeaves(List<SkillLevelDefinition> levels) {
    String titleOf(SkillLevelDefinition l) =>
        l.titleKo.replaceAll('\n', ' ').trim();
    final seen = <String>{};
    final dup = <String>{};
    for (final l in levels) {
      final t = titleOf(l);
      if (!seen.add(t)) dup.add(t);
    }
    final unnamed = <String, int>{};
    String dupTitle(SkillLevelDefinition l) {
      final t = titleOf(l);
      final family = _mathFamily(l.id);
      if (family != null) return '$family · $t';
      // 이름 붙일 계열이 없으면 내부 ID 대신 차례 번호를 붙인다.
      final n = (unnamed[t] ?? 0) + 1;
      unnamed[t] = n;
      return '$t ($n)';
    }

    return [
      for (final l in levels)
        HomeworkTreeNode(
          id: l.id,
          titleKo: dup.contains(titleOf(l)) ? dupTitle(l) : titleOf(l),
        ),
    ];
  }

  /// 같은 이름 칸 앞에 붙일 계열 이름. 학생에게 보이므로 내부 ID는 쓰지 않는다.
  static String? _mathFamily(String id) {
    final head = id.split('-').take(2).join('-');
    return switch (head) {
      'E-QUAD' => '사각형',
      'E-TRM' => '삼각형',
      'E-CIR' => '원',
      'E-SOL' => '입체',
      'E-GEO' => '도형',
      'E-SYM' => '대칭',
      'E-SHP' => '모양',
      'E-CMP' => '비교',
      'E-TIME' => '시각',
      'E-UNIT' => '단위',
      'M-ADD' => '덧셈',
      'M-SUB' => '뺄셈',
      'M-MUL' => '곱셈',
      'M-DIV' => '나눗셈',
      _ => null,
    };
  }

  /// 단어장 테마. 뜻과 영어가 있는 단어가 하나라도 있는 테마만 연다.
  static Future<List<HomeworkTreeNode>> wordTree() async {
    final themes = await wordRepository.loadThemes();
    final usable = <String>{
      for (final theme in themes)
        if (DuelWordQuestionFactory.usable(theme)) theme.id,
    };
    final roots = await HomeworkCurriculumTrees.wordTree();
    final out = <HomeworkTreeNode>[];
    for (final zone in roots) {
      final titles = <String>{};
      final leaves = <HomeworkTreeNode>[];
      for (final leaf in zone.children) {
        if (!leaf.isLeaf || !usable.contains(leaf.id)) continue;
        var title = leaf.titleKo;
        if (!titles.add(title)) {
          title = '$title · ${leaf.id}';
          titles.add(title);
        }
        leaves.add(HomeworkTreeNode(id: leaf.id, titleKo: title));
      }
      if (leaves.isEmpty) continue;
      out.add(
        HomeworkTreeNode(id: zone.id, titleKo: zone.titleKo, children: leaves),
      );
    }
    return out;
  }

  static List<HomeworkTreeNode> grammarTree() {
    final all = grammarBasicUnit1Levels;
    final roots = <HomeworkTreeNode>[];
    final used = <String>{};
    for (final tab in GrammarMapTab.values) {
      final leaves = <HomeworkTreeNode>[];
      for (final level in tab.slice(all)) {
        if (!level.isPractice || !used.add(level.id)) continue;
        if (DuelQuestionFactory.grammarBankFor(level.id).isEmpty) continue;
        leaves.add(
          HomeworkTreeNode(
            id: level.id,
            titleKo: _grammarPracticeTitle(level, all),
          ),
        );
      }
      if (leaves.isEmpty) continue;
      roots.add(
        HomeworkTreeNode(
          id: 'duel-grammar:${tab.name}',
          titleKo: tab.labelKo,
          children: leaves,
        ),
      );
    }
    return roots;
  }

  static List<HomeworkTreeNode> koreanTree() => _filterByTopic(
    HomeworkCurriculumTrees.koreanTree(),
    topicOf: KoreanGrammarForest.topicIdOf,
    usable: (id) => DuelQuestionFactory.koreanItemsFor(id).isNotEmpty,
  );

  static List<HomeworkTreeNode> socialTree() => [
    ...HomeworkCurriculumTrees.socialTree(),
    ..._reviewedElectiveZones(HomeworkSubject.social),
  ];

  /// 새 과제와 대결은 기존 개정 과학 단원 ID를 같이 사용한다.
  /// 선택 고교 과목은 개인/친구 대결에만 추가하고 숙제 범위는 유지한다.
  static List<HomeworkTreeNode> scienceTree() => [
    ..._filterByTopic(
      HomeworkCurriculumTrees.scienceTree(),
      topicOf: (id) => id,
      usable: (id) => DuelQuestionFactory.scienceItemsFor(id).isNotEmpty,
    ),
    ..._reviewedElectiveZones(HomeworkSubject.science),
  ];

  static List<HomeworkTreeNode> _reviewedElectiveZones(
    HomeworkSubject subject,
  ) => [
    for (final course in RevisedDuelElectives.coursesFor(subject).entries)
      HomeworkTreeNode(
        id: 'duel-elective:${subject.name}:${course.key}',
        titleKo: course.key,
        detailKo: '개정 선택 과목',
        children: [
          for (final (id, title) in course.value)
            HomeworkTreeNode(id: id, titleKo: title),
        ],
      ),
  ];

  static List<HomeworkTreeNode> historyTree() => _filterByTopic(
    HomeworkCurriculumTrees.historyTree(),
    topicOf: HistoryForest.topicIdOf,
    usable: (id) => DuelQuestionFactory.historyItemsFor(id).isNotEmpty,
  );

  static List<HomeworkTreeNode> _filterByTopic(
    List<HomeworkTreeNode> roots, {
    required String Function(String levelId) topicOf,
    required bool Function(String levelId) usable,
  }) {
    final seenTopics = <String>{};
    final out = <HomeworkTreeNode>[];
    for (final zone in roots) {
      final leaves = <HomeworkTreeNode>[];
      for (final leaf in zone.children) {
        if (!leaf.isLeaf) continue;
        String topic;
        try {
          topic = topicOf(leaf.id);
        } catch (_) {
          topic = leaf.id;
        }
        if (seenTopics.contains(topic)) continue;
        bool ok;
        try {
          ok = usable(leaf.id);
        } catch (_) {
          ok = false;
        }
        if (!ok) continue;
        seenTopics.add(topic);
        var title = _plainTitle(leaf, topic);
        if (leaves.any((l) => l.titleKo == title)) {
          title = '$title · ${leaf.id}';
        }
        leaves.add(HomeworkTreeNode(id: leaf.id, titleKo: title));
      }
      if (leaves.isEmpty) continue;
      out.add(
        HomeworkTreeNode(id: zone.id, titleKo: zone.titleKo, children: leaves),
      );
    }
    return out;
  }

  /// '개념 · 제목' → '제목' (심화는 표시 유지).
  static String _plainTitle(HomeworkTreeNode leaf, String topic) {
    final title = leaf.titleKo;
    final i = title.indexOf(' · ');
    final plain = i >= 0 ? title.substring(i + 3) : title;
    return topic.endsWith('-A') && !plain.contains('심화')
        ? '$plain (심화)'
        : plain;
  }

  /// 연습 칸 제목은 전부 'NN 연습문제'라 대결 목록에서 구분이 안 된다.
  /// 짝 이론 제목(00 문법이란)을 쓰고, 없으면 번호+부제를 붙인다.
  static String _grammarPracticeTitle(
    GrammarLevel practice,
    List<GrammarLevel> all,
  ) {
    final theoryId = '${practice.familyId}-T';
    for (final l in all) {
      if (l.id == theoryId) return l.titleKo;
    }
    final t = practice.titleKo.trim();
    if (t.endsWith('연습문제')) {
      final num = t.substring(0, t.length - '연습문제'.length).trim();
      final sub = practice.subtitleKo.trim();
      if (sub.isNotEmpty) {
        return num.isEmpty ? sub : '$num $sub';
      }
    }
    return t;
  }
}
