import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/data/duel_word_question_factory.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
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
      HomeworkSubject.math => mathTree(scope: mathScope),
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
    return roots;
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
    return [
      for (final l in levels)
        HomeworkTreeNode(
          id: l.id,
          titleKo: dup.contains(titleOf(l))
              ? '${_mathFamily(l.id)} · ${titleOf(l)}'
              : titleOf(l),
        ),
    ];
  }

  static String _mathFamily(String id) {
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
      _ => id,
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

  /// 대결에서 고르는 통합사회. 학습소와 같이 1·2를 두고, 숙제 나무와는 따로 간다.
  static List<HomeworkTreeNode> socialTree() {
    final books = <HomeworkTreeNode>[
      _socialBook('int1', '통합사회1', socialIntegrated1Areas),
      _socialBook('int2', '통합사회2', socialIntegrated2Areas),
    ];
    return [
      for (final book in books)
        if (book.children.isNotEmpty) book,
    ];
  }

  static HomeworkTreeNode _socialBook(
    String id,
    String title,
    List<SocialIntegratedArea> areas,
  ) {
    final areaNodes = <HomeworkTreeNode>[];
    for (final area in areas) {
      final units = <HomeworkTreeNode>[
        for (final unit in area.units)
          if (_socialUnitUsable(unit.id))
            HomeworkTreeNode(
              id: unit.id,
              titleKo: '${unit.number}단원 · ${unit.title}',
            ),
      ];
      if (units.isEmpty) continue;
      areaNodes.add(
        HomeworkTreeNode(
          id: 'social:${area.id}',
          titleKo: area.title,
          children: units,
        ),
      );
    }
    return HomeworkTreeNode(
      id: 'social:$id',
      titleKo: title,
      children: areaNodes,
    );
  }

  static bool _socialUnitUsable(String id) {
    for (final item in DuelQuestionFactory.socialItemsFor(id)) {
      if (item.choices.length >= 2 &&
          item.answerIndex >= 0 &&
          item.answerIndex < item.choices.length) {
        return true;
      }
    }
    return false;
  }

  static List<HomeworkTreeNode> scienceTree() => _filterByTopic(
    HomeworkCurriculumTrees.scienceTree(),
    topicOf: (id) {
      final topic = PhysicsForest.topicIdOf(id);
      return id.endsWith('-A') ? '$topic-A' : topic;
    },
    usable: (id) => DuelQuestionFactory.scienceItemsFor(id).isNotEmpty,
  );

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
