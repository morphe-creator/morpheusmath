/// 시험 범위 고르기 시트 (T-231): 학년(과목) 탭 → 대단원 체크(기본) → 펼쳐서 소단원 · 소개념 체크 → 난이도.
/// 고른 뒤 기존 설정 시트(문서 종류 · 구성 · 문항 수 · 형식)로 넘어간다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_colors.dart';

import '../model/worksheet_model.dart';
import '../range/worksheet_range.dart';

/// 탭 하나 (예: 중1 · 사회①)
class WorksheetRangeGroup {
  const WorksheetRangeGroup(this.label, this.units);
  final String label;
  final List<WorksheetUnitSpec> units;
}

enum WorksheetRangeOutput { both, documentOnly, examOnly }

/// 범위 시트 결과: 범위 · 난이도 + 문항 수 + 받는 방법
class WorksheetRangeChoice {
  const WorksheetRangeChoice(this.selection, this.total, {required this.inApp});
  final WorksheetRangeSelection selection;
  final int total;

  /// true = 앱에서 시험 보기, false = Word로 받기
  final bool inApp;
}

Future<WorksheetRangeChoice?> showWorksheetRangeSheet(
  BuildContext context, {
  required List<WorksheetRangeGroup> groups,
  int initialGroup = 0,
  Color accent = const Color(0xFF2563EB),
  String title = '모의시험 보기',
  bool centered = false,
  WorksheetRangeOutput output = WorksheetRangeOutput.both,
}) {
  if (centered) {
    return showDialog<WorksheetRangeChoice>(
      context: context,
      builder: (ctx) => Dialog(
        key: const ValueKey('rangeCenteredDialog'),
        backgroundColor: StudyColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: StudyColors.line),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        constraints: const BoxConstraints(minWidth: 0, maxWidth: 720),
        child: WorksheetRangeSheet(
          groups: groups,
          initialGroup: initialGroup,
          accent: accent,
          title: title,
          scrollAll: true,
          output: output,
          onSubmit: (s) => Navigator.of(ctx).pop(s),
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
  }
  return showModalBottomSheet<WorksheetRangeChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * .92,
      ),
      child: WorksheetRangeSheet(
        groups: groups,
        initialGroup: initialGroup,
        accent: accent,
        title: title,
        output: output,
        onSubmit: (s) => Navigator.of(ctx).pop(s),
        onCancel: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}

class WorksheetRangeSheet extends StatefulWidget {
  const WorksheetRangeSheet({
    super.key,
    required this.groups,
    required this.onSubmit,
    this.onCancel,
    this.scrollAll = false,
    this.initialGroup = 0,
    this.accent = const Color(0xFF2563EB),
    this.title = '모의시험 보기',
    this.output = WorksheetRangeOutput.both,
  });

  final List<WorksheetRangeGroup> groups;
  final ValueChanged<WorksheetRangeChoice> onSubmit;
  final VoidCallback? onCancel;
  final bool scrollAll;
  final int initialGroup;
  final Color accent;
  final String title;
  final WorksheetRangeOutput output;

  @override
  State<WorksheetRangeSheet> createState() => _WorksheetRangeSheetState();
}

class _WorksheetRangeSheetState extends State<WorksheetRangeSheet> {
  static const _ink = Color(0xFF1A2332);
  static const _muted = Color(0xFF4B5563);
  static const _line = Color(0xFFE2E8F0);

  late int group = widget.initialGroup.clamp(
    0,
    widget.groups.isEmpty ? 0 : widget.groups.length - 1,
  );
  final Set<String> picked = {};
  final Map<String, Set<String>> topics = {};
  final Set<String> open = {};
  WorksheetDifficultyMode mode = WorksheetDifficultyMode.mixed;
  int total = 20;
  static const _totals = [10, 20, 30, 50];

  WorksheetRangeSelection get _selection => WorksheetRangeSelection(
    pickedInOrder,
    topics: {
      for (final e in topics.entries) e.key: {...e.value},
    },
    mode: mode,
  );

  Color get theme => studyContrast(widget.accent, StudyColors.paper) >= 4.5
      ? widget.accent
      : StudyColors.ink;
  List<WorksheetUnitSpec> get units =>
      widget.groups.isEmpty ? const [] : widget.groups[group].units;
  List<WorksheetUnitSpec> get pickedInOrder => [
    for (final g in widget.groups)
      for (final u in g.units)
        if (picked.contains(u.id)) u,
  ];

  void toggleUnit(WorksheetUnitSpec u) => setState(() {
    if (picked.remove(u.id)) {
      topics.remove(u.id);
    } else {
      picked.add(u.id);
      topics.remove(u.id);
    }
  });

  void toggleTopic(WorksheetUnitSpec u, String t) => setState(() {
    final on = picked.contains(u.id);
    final cur = on ? (topics[u.id] ?? u.topics.toSet()) : <String>{};
    final next = {...cur};
    if (!next.remove(t)) next.add(t);
    if (next.isEmpty) {
      picked.remove(u.id);
      topics.remove(u.id);
    } else {
      picked.add(u.id);
      if (next.length == u.topics.length) {
        topics.remove(u.id);
      } else {
        topics[u.id] = next;
      }
    }
  });

  bool get allInTab =>
      units.isNotEmpty &&
      units.every((u) => picked.contains(u.id) && !topics.containsKey(u.id));

  void toggleAllInTab() => setState(() {
    final all = allInTab;
    for (final u in units) {
      topics.remove(u.id);
      if (all) {
        picked.remove(u.id);
      } else {
        picked.add(u.id);
      }
    }
  });

  Widget _chip(String label, bool selected, VoidCallback onTap, {Key? key}) =>
      ChoiceChip(
        key: key,
        label: Text(
          label,
          style: TextStyle(
            color: selected ? studyOnFill(theme) : _ink,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        selected: selected,
        showCheckmark: false,
        backgroundColor: Colors.white,
        selectedColor: theme,
        side: BorderSide(color: selected ? theme : _line, width: 1.4),
        onSelected: (_) => onTap(),
      );

  String _hint(WorksheetDifficultyMode m) => switch (m) {
    WorksheetDifficultyMode.easy => '개념 확인 · O/X 위주',
    WorksheetDifficultyMode.normal => '실전 객관식 위주',
    WorksheetDifficultyMode.hard => '서술형 · 심화 위주 (학습 자유이용권 단원)',
    WorksheetDifficultyMode.mixed => '쉬움 · 보통 · 어려움을 고르게 (심화는 학습 자유이용권 단원)',
  };

  @override
  Widget build(BuildContext context) {
    final sel = pickedInOrder;
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: _ink,
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.close_rounded, color: _muted),
          ),
        ],
      ),
    );
    final controls = <Widget>[
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Text(
          '시험 범위로 넣을 대단원을 고르세요. 여러 학년 · 여러 단원을 한 시험지로 묶을 수 있어요. ▸ 를 눌러 소단원만 고를 수도 있어요.',
          style: TextStyle(fontSize: 13.5, color: _muted, height: 1.4),
        ),
      ),
      if (widget.groups.length > 1)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (var i = 0; i < widget.groups.length; i++) ...[
                _chip(
                  '${widget.groups[i].label}${_countIn(i) > 0 ? ' · ${_countIn(i)}' : ''}',
                  i == group,
                  () => setState(() => group = i),
                  key: ValueKey('rangeTab$i'),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
        child: Row(
          children: [
            Checkbox(
              key: const ValueKey('rangeAll'),
              value: allInTab,
              activeColor: theme,
              onChanged: units.isEmpty ? null : (_) => toggleAllInTab(),
            ),
            Expanded(
              child: Text(
                '이 탭 대단원 전체',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${sel.length}개 단원 선택',
                textAlign: TextAlign.end,
                style: TextStyle(fontWeight: FontWeight.w800, color: theme),
              ),
            ),
          ],
        ),
      ),
      const Divider(height: 1, color: _line),
      if (widget.scrollAll) ...[
        if (units.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              '아직 시험지로 만들 수 있는 단원이 없어요.',
              style: TextStyle(color: _muted),
            ),
          ),
        for (final u in units) ..._unitRows(u),
      ] else
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: [
              if (units.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    '아직 시험지로 만들 수 있는 단원이 없어요.',
                    style: TextStyle(color: _muted),
                  ),
                ),
              for (final u in units) ..._unitRows(u),
            ],
          ),
        ),
      const Divider(height: 1, color: _line),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
        child: Row(
          children: [
            const Text(
              '난이도',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: _ink,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final m in WorksheetDifficultyMode.values)
                    _chip(
                      m.label,
                      m == mode,
                      () => setState(() => mode = m),
                      key: ValueKey('rangeDiff${m.name}'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
        child: Text(
          _hint(mode),
          style: const TextStyle(fontSize: 12.5, color: _muted),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
        child: Row(
          children: [
            const Text(
              '문항 수',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: _ink,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final n in _totals)
                    _chip(
                      n == 50 ? '최대 50' : '$n문항',
                      n == total,
                      () => setState(() => total = n),
                      key: ValueKey('rangeTotal$n'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final word = OutlinedButton.icon(
              key: const ValueKey('rangeWord'),
              onPressed: sel.isEmpty
                  ? null
                  : () => widget.onSubmit(
                      WorksheetRangeChoice(_selection, total, inApp: false),
                    ),
              icon: const Icon(Icons.description_outlined),
              label: Text(
                widget.output == WorksheetRangeOutput.documentOnly
                    ? '학습지 설정'
                    : 'Word로 받기',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: sel.isEmpty ? _line : theme,
                  width: 1.6,
                ),
                minimumSize: const Size.fromHeight(48),
              ),
            );
            final app = FilledButton.icon(
              key: const ValueKey('rangeApp'),
              onPressed: sel.isEmpty
                  ? null
                  : () => widget.onSubmit(
                      WorksheetRangeChoice(_selection, total, inApp: true),
                    ),
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text(
                '앱에서 시험 보기',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: theme,
                foregroundColor: studyOnFill(theme),
                disabledBackgroundColor: const Color(0xFFF1F5F9),
                disabledForegroundColor: _muted,
                minimumSize: const Size.fromHeight(48),
              ),
            );
            if (widget.output == WorksheetRangeOutput.documentOnly) return word;
            if (widget.output == WorksheetRangeOutput.examOnly) return app;
            if (widget.scrollAll && bounds.maxWidth < 420) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [word, const SizedBox(height: 8), app],
              );
            }
            return Row(
              children: [
                Expanded(child: word),
                const SizedBox(width: 10),
                Expanded(child: app),
              ],
            );
          },
        ),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (widget.scrollAll)
          Flexible(
            child: SingleChildScrollView(
              key: const ValueKey('rangeDialogScroll'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: controls,
              ),
            ),
          )
        else
          ...controls,
      ],
    );
  }

  int _countIn(int i) =>
      widget.groups[i].units.where((u) => picked.contains(u.id)).length;

  List<Widget> _unitRows(WorksheetUnitSpec u) {
    final on = picked.contains(u.id);
    final partial = on && topics.containsKey(u.id);
    final expanded = open.contains(u.id);
    return [
      InkWell(
        key: ValueKey('rangeUnit-${u.id}'),
        onTap: () => toggleUnit(u),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 4, 2),
          child: Row(
            children: [
              Checkbox(
                value: partial ? null : on,
                tristate: true,
                activeColor: theme,
                onChanged: (_) => toggleUnit(u),
              ),
              Text(
                u.badge,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: theme,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  u.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
              if (u.topics.isNotEmpty)
                IconButton(
                  key: ValueKey('rangeOpen-${u.id}'),
                  tooltip: '소단원 고르기',
                  onPressed: () => setState(
                    () => expanded ? open.remove(u.id) : open.add(u.id),
                  ),
                  icon: Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: _muted,
                  ),
                ),
            ],
          ),
        ),
      ),
      if (expanded)
        for (final t in u.topics)
          InkWell(
            key: ValueKey('rangeTopic-${u.id}-$t'),
            onTap: () => toggleTopic(u, t),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(44, 0, 16, 0),
              child: Row(
                children: [
                  Checkbox(
                    value: on && (topics[u.id]?.contains(t) ?? true),
                    activeColor: theme,
                    onChanged: (_) => toggleTopic(u, t),
                  ),
                  Expanded(
                    child: Text(
                      t,
                      style: const TextStyle(fontSize: 14, color: _ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
    ];
  }
}
