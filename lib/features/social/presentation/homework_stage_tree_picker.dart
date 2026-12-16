import 'package:flutter/material.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/integration/mid_sci_v2_duel_bank.dart';
import 'package:morpheusmath/features/social/integration/revised_social_3f.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';

/// 숙제 트리 노드. [children]이 비면 리프(멀티선택 대상).
class HomeworkTreeNode {
  const HomeworkTreeNode({
    required this.id,
    required this.titleKo,
    this.children = const [],
    this.detailKo,
  });

  final String id;
  final String titleKo;
  final List<HomeworkTreeNode> children;

  /// 목록에서 제목 아래에 보조로 보여 줄 한 줄 설명(없으면 null).
  final String? detailKo;

  bool get isLeaf => children.isEmpty;

  /// 이 노드 아래에서 숙제로 실제 선택할 수 있는 세부 진도 ID.
  /// 상위 노드를 선택해도 서버에는 기존처럼 세부 레벨별 숙제로 저장한다.
  List<String> get leafIds {
    if (isLeaf) return [id];
    return [for (final child in children) ...child.leafIds];
  }
}

/// 과목 → (학년/구역) → (범주) → 스테이지. 최상위에 전체 리프를 두지 않음.
class HomeworkCurriculumTrees {
  HomeworkCurriculumTrees._();

  static String _bandKo(GradeBand b) => switch (b) {
    GradeBand.elementary => '초등',
    GradeBand.middle => '중등',
    GradeBand.high => '고등',
  };

  static String _categoryKo(OperationCategory c) => categoryLabelKo(c);

  static List<HomeworkTreeNode> mathTree() {
    final levels = allSkillLevels.where((l) => l.implemented).toList();
    final byBand = <GradeBand, List<dynamic>>{};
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
      final byCat = <OperationCategory, List<dynamic>>{};
      for (final l in bandLevels) {
        byCat.putIfAbsent(l.category as OperationCategory, () => []).add(l);
      }
      roots.add(
        HomeworkTreeNode(
          id: 'math:${band.name}',
          titleKo: _bandKo(band),
          children: [
            for (final e in byCat.entries)
              HomeworkTreeNode(
                id: 'math:${band.name}:${e.key.name}',
                titleKo: _categoryKo(e.key),
                children: [
                  for (final l in e.value)
                    HomeworkTreeNode(
                      id: l.id as String,
                      titleKo: l.titleKo as String,
                    ),
                ],
              ),
          ],
        ),
      );
    }
    return roots;
  }

  static Future<List<HomeworkTreeNode>> wordTree() async {
    final themes = await wordRepository.loadThemes();
    final usable = themes.where((t) => t.words.isNotEmpty).toList();
    final byBand = <GradeBand, List<dynamic>>{};
    for (final t in usable) {
      byBand.putIfAbsent(t.gradeBand, () => []).add(t);
    }
    final roots = <HomeworkTreeNode>[];
    for (final band in [
      GradeBand.elementary,
      GradeBand.middle,
      GradeBand.high,
    ]) {
      final list = byBand[band];
      if (list == null || list.isEmpty) continue;
      roots.add(
        HomeworkTreeNode(
          id: 'word:${band.name}',
          titleKo: _bandKo(band),
          children: [
            for (final t in list)
              HomeworkTreeNode(id: t.id as String, titleKo: t.nameKo as String),
          ],
        ),
      );
    }
    if (roots.isEmpty && usable.isNotEmpty) {
      return [
        HomeworkTreeNode(
          id: 'word:all',
          titleKo: '테마',
          children: [
            for (final t in usable)
              HomeworkTreeNode(id: t.id, titleKo: t.nameKo),
          ],
        ),
      ];
    }
    return roots;
  }

  static List<HomeworkTreeNode> grammarTree() =>
      grammarTreeFor(grammarBasicUnit1Levels);

  /// 'NN 제목'/'NNB 제목' → '제목'. 번호만 있으면 빈 문자열.
  static String _grammarTitleBody(String title) =>
      title.trim().replaceFirst(RegExp(r'^\d+[A-Za-z]?(?=\s|$)\s*'), '').trim();

  static bool _isGenericPracticeTitle(String body) =>
      body.isEmpty || body == '연습문제';

  static String _ellipsize(String s, int max) {
    final chars = s.runes.toList();
    if (chars.length <= max) return s;
    return '${String.fromCharCodes(chars.take(max - 1)).trimRight()}…';
  }

  /// 단원(같은 번호) 안 레슨들의 주제 요약. 이론 제목(번호 뺀 것)을 ', '로 잇고
  /// 길면 말줄임. 이론이 없으면 연습 제목/부제로 대신한다.
  static String grammarUnitTopic(List<GrammarLevel> levels, {int max = 30}) {
    final topics = <String>[];
    void add(String s) {
      final v = s.trim();
      if (v.isNotEmpty && !topics.contains(v)) topics.add(v);
    }

    for (final l in levels.where((l) => l.isTheory)) {
      add(_grammarTitleBody(l.titleKo));
    }
    if (topics.isEmpty) {
      for (final l in levels) {
        final body = _grammarTitleBody(l.titleKo);
        add(_isGenericPracticeTitle(body) ? l.subtitleKo : body);
      }
    }
    return _ellipsize(topics.join(', '), max);
  }

  /// 단원 아래 보조 한 줄: 이론 부제(없으면 연습 부제)를 ' / '로 잇고 말줄임.
  static String grammarUnitDetail(List<GrammarLevel> levels, {int max = 48}) {
    final subs = <String>[];
    void add(String s) {
      final v = s.trim();
      if (v.isNotEmpty && !subs.contains(v)) subs.add(v);
    }

    for (final l in levels.where((l) => l.isTheory)) {
      add(l.subtitleKo);
    }
    if (subs.isEmpty) {
      for (final l in levels) {
        add(l.subtitleKo);
      }
    }
    return _ellipsize(subs.join(' / '), max);
  }

  /// 단원 번호 + 주제. 예: `14단원 · 시제 · 현재`.
  static String grammarUnitLabel(String number, List<GrammarLevel> levels) {
    final topic = grammarUnitTopic(levels);
    return topic.isEmpty ? '$number단원' : '$number단원 · $topic';
  }

  /// 세부 레슨 라벨. 연습 칸 제목은 전부 'NN 연습문제'라 짝 이론 주제를 붙인다.
  static String grammarLessonLabel(GrammarLevel l, List<GrammarLevel> all) {
    final title = l.titleKo.trim();
    final body = _grammarTitleBody(title);
    if (!l.isPractice || !_isGenericPracticeTitle(body)) return title;
    var topic = '';
    final theoryId = '${l.familyId}-T';
    for (final o in all) {
      if (o.id == theoryId) {
        topic = _grammarTitleBody(o.titleKo);
        break;
      }
    }
    if (topic.isEmpty) topic = l.subtitleKo.trim();
    if (topic.isEmpty) return title;
    return '$title · ${_ellipsize(topic, 24)}';
  }

  static List<HomeworkTreeNode> grammarTreeFor(List<GrammarLevel> all) {
    final groups = <String, List<GrammarLevel>>{};
    for (final l in all) {
      final m = RegExp(r'^(\d+)').firstMatch(l.titleKo.trim());
      final key = m != null ? m.group(1)!.padLeft(2, '0') : '기타';
      groups.putIfAbsent(key, () => []).add(l);
    }
    final keys = groups.keys.toList()
      ..sort((a, b) {
        if (a == '기타') return 1;
        if (b == '기타') return -1;
        return a.compareTo(b);
      });
    return [
      for (final k in keys)
        HomeworkTreeNode(
          id: 'grammar:$k',
          titleKo: k == '기타' ? '기타' : grammarUnitLabel(k, groups[k]!),
          detailKo: grammarUnitDetail(groups[k]!).isEmpty
              ? null
              : grammarUnitDetail(groups[k]!),
          children: [
            for (final s in groups[k]!)
              HomeworkTreeNode(id: s.id, titleKo: grammarLessonLabel(s, all)),
          ],
        ),
    ];
  }

  static List<HomeworkTreeNode> _zoneForest({
    required String prefix,
    required Iterable<dynamic> zones,
    required bool Function(dynamic level) keep,
  }) {
    final roots = <HomeworkTreeNode>[];
    for (final z in zones) {
      final levels = (z.levels as List).where(keep).toList();
      if (levels.isEmpty) continue;
      roots.add(
        HomeworkTreeNode(
          id: '$prefix:${z.id}',
          titleKo: z.titleKo as String,
          children: [
            for (final l in levels)
              HomeworkTreeNode(
                id: l.id as String,
                titleKo: '${l.kindLabelKo} · ${l.titleKo}',
              ),
          ],
        ),
      );
    }
    return roots;
  }

  static List<HomeworkTreeNode> scienceTree() => [
    ...MidSciV2DuelBank.zones(),
    for (final course in RevisedScience3F.courses)
      HomeworkTreeNode(
        id: 'revised-science:$course',
        titleKo: course,
        detailKo: '개정 과학 학습소',
        children: [
          for (final id in RevisedScience3F.unitsFor(course))
            HomeworkTreeNode(id: id, titleKo: RevisedScience3F.titleFor(id)!),
        ],
      ),
  ];

  static Future<List<HomeworkTreeNode>> koreanVocabularyTree() async {
    final nodes = await KoreanVocabularyHomework.nodes();
    return _vocabNodes(nodes);
  }

  static List<HomeworkTreeNode> _vocabNodes(
    List<KoreanVocabularyHomeworkNode> nodes,
  ) {
    return [
      for (final node in nodes)
        HomeworkTreeNode(
          id: node.id,
          titleKo: node.title,
          children: _vocabNodes(node.children),
        ),
    ];
  }

  static List<HomeworkTreeNode> koreanTree() => _zoneForest(
    prefix: 'kor',
    zones: KoreanGrammarForest.zones,
    keep: (l) => l.playable == true,
  );

  static List<HomeworkTreeNode> historyTree() => _zoneForest(
    prefix: 'hist',
    zones: HistoryForest.zones,
    keep: (l) => l.playable == true,
  );

  static List<HomeworkTreeNode> socialTree() => RevisedSocial3F.zones();

  static Future<List<HomeworkTreeNode>> forSubject(
    HomeworkSubject subject,
  ) async {
    return switch (subject) {
      HomeworkSubject.math => mathTree(),
      HomeworkSubject.word => await wordTree(),
      HomeworkSubject.grammar => grammarTree(),
      HomeworkSubject.science => scienceTree(),
      HomeworkSubject.korean => koreanTree(),
      HomeworkSubject.koreanVocab => await koreanVocabularyTree(),
      HomeworkSubject.history => historyTree(),
      HomeworkSubject.social => socialTree(),
      HomeworkSubject.nonfiction => nonfictionTree(),
    };
  }

  /// 비문학 훈련소: 철학 계보 → 시대 → 단원(PH-*). 단원 id가 숙제 stageId.
  static List<HomeworkTreeNode> nonfictionTree() => [
    for (final tradition in NonfictionTradition.values)
      if (NonfictionCatalog.unitsFor(tradition).isNotEmpty)
        HomeworkTreeNode(
          id: 'nonfiction:${tradition.name}',
          titleKo: tradition.labelKo,
          children: [
            for (final era in NonfictionEra.values)
              if (NonfictionCatalog.unitsIn(
                era,
                tradition: tradition,
              ).isNotEmpty)
                HomeworkTreeNode(
                  id: 'nonfiction:${tradition.name}:${era.name}',
                  titleKo: era.labelKo,
                  children: [
                    for (final unit in NonfictionCatalog.unitsIn(
                      era,
                      tradition: tradition,
                    ))
                      HomeworkTreeNode(id: unit.id, titleKo: unit.title),
                  ],
                ),
          ],
        ),
  ];

  static Map<String, String> leafTitles(List<HomeworkTreeNode> roots) {
    final map = <String, String>{};
    void walk(HomeworkTreeNode n) {
      if (n.isLeaf) {
        map[n.id] = n.titleKo;
      } else {
        for (final c in n.children) {
          walk(c);
        }
      }
    }

    for (final r in roots) {
      walk(r);
    }
    return map;
  }
}

/// 브레드크럼 드릴다운 + 상위 범위/리프 멀티체크.
class HomeworkStageTreePicker extends StatefulWidget {
  const HomeworkStageTreePicker({
    super.key,
    required this.roots,
    required this.selectedIds,
    required this.onChanged,
    this.accentColor,
    this.rootLabel = '단원 목록',
    this.showUnitSelectAll = false,
  });

  final List<HomeworkTreeNode> roots;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;

  /// 브레드크럼·선택 개수 글자색. 비우면 기존 숙제 시트 색(0xFF214D46).
  final Color? accentColor;

  /// 브레드크럼 첫 칸 글자.
  final String rootLabel;

  /// 마지막 단계(세부 레벨 목록)에서 '이 단원 전체 선택' 줄을 보인다.
  final bool showUnitSelectAll;

  @override
  State<HomeworkStageTreePicker> createState() =>
      _HomeworkStageTreePickerState();
}

class _HomeworkStageTreePickerState extends State<HomeworkStageTreePicker> {
  final List<HomeworkTreeNode> _stack = [];

  List<HomeworkTreeNode> get _current =>
      _stack.isEmpty ? widget.roots : _stack.last.children;

  bool get _atLeaves => _current.isNotEmpty && _current.every((n) => n.isLeaf);

  void _enter(HomeworkTreeNode node) {
    if (node.isLeaf) return;
    setState(() => _stack.add(node));
  }

  void _goTo(int depth) {
    setState(() {
      if (depth <= 0) {
        _stack.clear();
      } else if (depth < _stack.length) {
        _stack.removeRange(depth, _stack.length);
      }
    });
  }

  void _toggle(String id) {
    final next = {...widget.selectedIds};
    if (!next.remove(id)) next.add(id);
    widget.onChanged(next);
  }

  void _toggleNode(HomeworkTreeNode node) {
    final ids = node.leafIds;
    final next = {...widget.selectedIds};
    final allSelected = ids.every(next.contains);
    if (allSelected) {
      next.removeAll(ids);
    } else {
      next.addAll(ids);
    }
    widget.onChanged(next);
  }

  bool _allSelected(HomeworkTreeNode node) =>
      node.leafIds.every(widget.selectedIds.contains);

  bool _someSelected(HomeworkTreeNode node) =>
      node.leafIds.any(widget.selectedIds.contains);

  int _countLeaves(HomeworkTreeNode node) {
    if (node.isLeaf) return 1;
    var n = 0;
    for (final c in node.children) {
      n += _countLeaves(c);
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? const Color(0xFF214D46);
    final crumbs = <(String, int)>[(widget.rootLabel, 0)];
    for (var i = 0; i < _stack.length; i++) {
      crumbs.add((_stack[i].titleKo, i + 1));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < crumbs.length; i++) ...[
                if (i > 0) const Icon(Icons.chevron_right, size: 16),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => _goTo(crumbs[i].$2),
                  child: Text(
                    crumbs[i].$1,
                    style: TextStyle(
                      fontWeight: i == crumbs.length - 1
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (widget.selectedIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '세부 진도 ${widget.selectedIds.length}개 선택됨',
              style: TextStyle(fontWeight: FontWeight.w600, color: accent),
            ),
          ),
        if (widget.showUnitSelectAll && _stack.isNotEmpty && _atLeaves)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: accent.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: accent.withValues(alpha: 0.4)),
              ),
              child: CheckboxListTile(
                value: _allSelected(_stack.last)
                    ? true
                    : _someSelected(_stack.last)
                    ? null
                    : false,
                tristate: true,
                onChanged: (_) => _toggleNode(_stack.last),
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                title: Text(
                  '이 단원 전체 선택 (${_countLeaves(_stack.last)}개)',
                  style: TextStyle(fontWeight: FontWeight.w700, color: accent),
                ),
              ),
            ),
          ),
        Expanded(
          child: widget.roots.isEmpty
              ? const Center(child: Text('선택 가능한 단원이 없어요.'))
              : ListView.separated(
                  itemCount: _current.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final node = _current[i];
                    if (node.isLeaf && _atLeaves) {
                      return CheckboxListTile(
                        value: widget.selectedIds.contains(node.id),
                        onChanged: (_) => _toggle(node.id),
                        title: Text(
                          node.titleKo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                      );
                    }
                    return ListTile(
                      leading: Checkbox(
                        value: _allSelected(node)
                            ? true
                            : _someSelected(node)
                            ? null
                            : false,
                        tristate: true,
                        onChanged: (_) => _toggleNode(node),
                        visualDensity: VisualDensity.compact,
                      ),
                      isThreeLine: node.detailKo != null,
                      title: Text(
                        node.titleKo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        [
                          if (node.detailKo != null) node.detailKo!,
                          '하위 ${_countLeaves(node)}개 · 체크하면 전체 진도 선택',
                        ].join('\n'),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.folder_open_outlined),
                      onTap: () => _enter(node),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
