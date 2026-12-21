/// 공용 단원 선택 템플릿 — 시안 B 「2단 스플릿 워크북형」(2026-12-17 장휘님 확정).
///
/// 위: 과정·학년 세그먼트(왼쪽) + 공용 액션 슬롯(오른쪽: 오답노트, 과목별 시험 보기·학습지 만들기).
/// 넓은 화면: 왼쪽 단원 목록(번호 배지 · 제목 · 단계 진도 도트) | 오른쪽 선택 단원 워크북
///            (제목 · 한 줄 요약 · 진행 막대 + 2열 학습 단계 카드).
/// 좁은 화면(< [UnitSelectSplitView.narrowBreakpoint]): 단원 목록 → 단원을 누르면 상세,
///            상세의 「단원 목록」 또는 기기 뒤로가기로 목록에 돌아온다.
///
/// 과목 화면은 [accentColor], 단원 목록([UnitSelectUnit]), 상단 액션 위젯만 넘기면 된다.
/// 진도 저장·읽기는 과목 쪽(예: classroomResult / classroomStatus)에서 하고 결과만 넘긴다.
library;

import 'package:flutter/material.dart';

abstract final class UnitSelectPalette {
  static const paper = Color(0xFFF6F1E7);
  static const card = Color(0xFFFFFBF4);
  static const line = Color(0xFFD4C4A8);
  static const divider = Color(0xFFE7DCC8);
  static const badge = Color(0xFFF1E9DA);
  static const segment = Color(0xFFEFE7D8);
  static const ink = Color(0xFF2A241C);
  static const inkSoft = Color(0xFF6E6254);
  static const inkMuted = Color(0xFF5A4E40);
  static const legend = Color(0xFF8A7C6A);
  static const doneBg = Color(0xFFE5F4EC);
  static const doneInk = Color(0xFF1B5E20);
  static const todoBg = Color(0xFFF4EEE2);
}

/// 단계 상태 칩 모양.
enum UnitSelectChipTone {
  /// 개념·기억 카드처럼 끝내면 「✓ 학습 완료」.
  done,

  /// 문제를 풀어 기록이 있음(「최고 90점」 등).
  score,

  /// 아직 기록 없음(「풀이 가능」 등).
  todo,
}

class UnitSelectSegment {
  const UnitSelectSegment({required this.id, required this.label});
  final Object id;
  final String label;
}

class UnitSelectStage {
  const UnitSelectStage({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.completed,
    required this.statusLabel,
    required this.tone,
    required this.onOpen,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;

  /// 왼쪽 진도 도트를 채울지.
  final bool completed;
  final String statusLabel;
  final UnitSelectChipTone tone;

  /// 단계 화면을 연다. 끝나면 템플릿이 다시 그린다.
  final Future<void> Function(BuildContext context) onOpen;
}

class UnitSelectUnit {
  const UnitSelectUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.stages,
    this.eyebrow,
    this.summary,
  });

  final String id;
  final int number;
  final String title;

  /// 상세 카드 위 작은 글(예: 「중학교 기술·가정 · 3차시」).
  final String? eyebrow;
  final String? summary;
  final List<UnitSelectStage> stages;

  int get completedStages => stages.where((s) => s.completed).length;
}

class UnitSelectSplitView extends StatefulWidget {
  const UnitSelectSplitView({
    super.key,
    required this.accentColor,
    required this.units,
    this.segments = const [],
    this.selectedSegment,
    this.onSegmentChanged,
    this.actions = const [],
    this.listTitle,
    this.listMeta,
    this.legend,
    this.selectedUnitId,
    this.onUnitSelected,
    this.onRefresh,
    this.narrowBreakpoint = 760,
  });

  final Color accentColor;

  /// 지금 보이는 과정의 단원 목록.
  final List<UnitSelectUnit> units;
  final List<UnitSelectSegment> segments;
  final Object? selectedSegment;
  final ValueChanged<Object>? onSegmentChanged;

  /// 상단 오른쪽 공용 액션. 연결된 것만 넘긴다(빈 가짜 버튼 금지).
  final List<Widget> actions;
  final String? listTitle;
  final String? listMeta;
  final String? legend;

  /// 처음 선택할 단원(없으면 첫 단원).
  final String? selectedUnitId;
  final ValueChanged<String>? onUnitSelected;

  /// 단계 화면에서 돌아온 뒤 진도를 다시 읽어야 할 때.
  final VoidCallback? onRefresh;
  final double narrowBreakpoint;

  @override
  State<UnitSelectSplitView> createState() => _UnitSelectSplitViewState();
}

class _UnitSelectSplitViewState extends State<UnitSelectSplitView> {
  String? _selectedId;
  bool _narrowDetail = false;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.selectedUnitId;
  }

  @override
  void didUpdateWidget(UnitSelectSplitView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedUnitId != null &&
        widget.selectedUnitId != oldWidget.selectedUnitId) {
      _selectedId = widget.selectedUnitId;
    }
    if (widget.selectedSegment != oldWidget.selectedSegment) {
      _narrowDetail = false;
      if (widget.selectedUnitId == null) _selectedId = null;
    }
  }

  UnitSelectUnit? get _selected {
    if (widget.units.isEmpty) return null;
    for (final unit in widget.units) {
      if (unit.id == _selectedId) return unit;
    }
    return widget.units.first;
  }

  void _select(UnitSelectUnit unit, bool narrow) {
    setState(() {
      _selectedId = unit.id;
      if (narrow) _narrowDetail = true;
    });
    widget.onUnitSelected?.call(unit.id);
  }

  Future<void> _openStage(UnitSelectStage stage) async {
    await stage.onOpen(context);
    if (!mounted) return;
    widget.onRefresh?.call();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < widget.narrowBreakpoint;
        final selected = _selected;
        final showDetailOnly = narrow && _narrowDetail && selected != null;
        return PopScope(
          canPop: !showDetailOnly,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && showDetailOnly) {
              setState(() => _narrowDetail = false);
            }
          },
          child: ColoredBox(
            color: UnitSelectPalette.paper,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  accent: widget.accentColor,
                  segments: widget.segments,
                  selectedSegment: widget.selectedSegment,
                  onSegmentChanged: widget.onSegmentChanged,
                  actions: widget.actions,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: narrow
                        ? (showDetailOnly
                              ? _detail(selected, narrow: true)
                              : _list(narrow: true, selected: selected))
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                width: (constraints.maxWidth * 0.39)
                                    .clamp(300.0, 500.0)
                                    .toDouble(),
                                child: _list(narrow: false, selected: selected),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: selected == null
                                    ? const SizedBox.shrink()
                                    : _detail(selected, narrow: false),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _list({required bool narrow, required UnitSelectUnit? selected}) {
    final accent = widget.accentColor;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.listTitle != null || widget.listMeta != null)
            Container(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 10),
              margin: const EdgeInsets.only(bottom: 6),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: UnitSelectPalette.divider),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.listTitle ?? '',
                      style: const TextStyle(
                        color: UnitSelectPalette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (widget.listMeta != null)
                    Text(
                      widget.listMeta!,
                      style: const TextStyle(
                        color: UnitSelectPalette.inkSoft,
                        fontSize: 12.5,
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              key: PageStorageKey('unitSelectList_${widget.selectedSegment}'),
              padding: EdgeInsets.zero,
              itemCount: widget.units.length,
              itemBuilder: (context, index) {
                final unit = widget.units[index];
                // 좁은 화면 목록에서는 선택 강조를 하지 않는다(아직 고르기 전).
                final isSelected = !narrow && selected?.id == unit.id;
                return _UnitRow(
                  key: ValueKey(unit.id),
                  unit: unit,
                  accent: accent,
                  selected: isSelected,
                  narrow: narrow,
                  onTap: () => _select(unit, narrow),
                );
              },
            ),
          ),
          if (widget.legend != null)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: UnitSelectPalette.divider),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.legend!,
                      style: const TextStyle(
                        color: UnitSelectPalette.legend,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _detail(UnitSelectUnit unit, {required bool narrow}) {
    final accent = widget.accentColor;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 400;
        final cardWidth = twoColumns
            ? (constraints.maxWidth - 10) / 2
            : constraints.maxWidth;
        final compact = cardWidth < 360;
        return SingleChildScrollView(
          key: ValueKey('unitSelectDetail_${unit.id}'),
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (narrow)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('unitSelectBackToList'),
                    onPressed: () => setState(() => _narrowDetail = false),
                    icon: Icon(Icons.arrow_back, size: 18, color: accent),
                    label: Text(
                      '단원 목록',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              _Hero(unit: unit, accent: accent),
              const SizedBox(height: 10),
              for (var i = 0; i < unit.stages.length; i += twoColumns ? 2 : 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: twoColumns
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _StageCard(
                                  index: i,
                                  stage: unit.stages[i],
                                  accent: accent,
                                  compact: compact,
                                  onTap: () => _openStage(unit.stages[i]),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: i + 1 < unit.stages.length
                                    ? _StageCard(
                                        index: i + 1,
                                        stage: unit.stages[i + 1],
                                        accent: accent,
                                        compact: compact,
                                        onTap: () =>
                                            _openStage(unit.stages[i + 1]),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        )
                      : _StageCard(
                          index: i,
                          stage: unit.stages[i],
                          accent: accent,
                          compact: compact,
                          onTap: () => _openStage(unit.stages[i]),
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.accent,
    required this.segments,
    required this.selectedSegment,
    required this.onSegmentChanged,
    required this.actions,
  });

  final Color accent;
  final List<UnitSelectSegment> segments;
  final Object? selectedSegment;
  final ValueChanged<Object>? onSegmentChanged;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty && actions.isEmpty) {
      return const SizedBox(height: 8);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          if (segments.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: UnitSelectPalette.segment,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: UnitSelectPalette.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final segment in segments)
                    _SegmentButton(
                      key: UnitSelectSegmentKey(segment.id),
                      label: segment.label,
                      accent: accent,
                      selected: segment.id == selectedSegment,
                      onTap: () => onSegmentChanged?.call(segment.id),
                    ),
                ],
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 세그먼트 키. 과목이 넘긴 id 의 원래 타입과 상관없이 값으로 비교하므로,
/// 예전 ChoiceChip 처럼 [ValueKey] 에 enum 을 직접 넣은 테스트 키와도 같다.
class UnitSelectSegmentKey extends LocalKey {
  const UnitSelectSegmentKey(this.id);
  final Object id;

  @override
  bool operator ==(Object other) =>
      (other is UnitSelectSegmentKey && other.id == id) ||
      (other is ValueKey<Object?> && other.value == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => '[UnitSelectSegmentKey $id]';
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    super.key,
    required this.label,
    required this.accent,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : UnitSelectPalette.inkSoft,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding, this.accentBar});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? accentBar;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: UnitSelectPalette.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: UnitSelectPalette.line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A2A241C),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Stack(
      children: [
        Padding(
          padding: padding ?? const EdgeInsets.fromLTRB(12, 14, 12, 8),
          child: child,
        ),
        if (accentBar != null)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: accentBar!),
          ),
      ],
    ),
  );
}

class _UnitRow extends StatelessWidget {
  const _UnitRow({
    super.key,
    required this.unit,
    required this.accent,
    required this.selected,
    required this.narrow,
    required this.onTap,
  });
  final UnitSelectUnit unit;
  final Color accent;
  final bool selected;
  final bool narrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nextIndex = unit.stages.indexWhere((s) => !s.completed);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected
            ? Color.alphaBlend(accent.withValues(alpha: 0.10), Colors.white)
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? accent : Colors.transparent),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? accent : UnitSelectPalette.badge,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${unit.number}',
                    style: TextStyle(
                      color: selected ? Colors.white : UnitSelectPalette.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    unit.title,
                    style: TextStyle(
                      color: selected
                          ? Color.lerp(accent, Colors.black, 0.25)
                          : UnitSelectPalette.ink,
                      fontSize: 15.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, stage) in unit.stages.indexed)
                      Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: stage.completed
                                ? accent
                                : UnitSelectPalette.divider,
                            border:
                                i == nextIndex &&
                                    unit.completedStages > 0 &&
                                    !stage.completed
                                ? Border.all(color: accent, width: 1.5)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
                if (narrow)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: UnitSelectPalette.inkSoft,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.unit, required this.accent});
  final UnitSelectUnit unit;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final total = unit.stages.length;
    final done = unit.completedStages;
    return _Card(
      accentBar: accent,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (unit.eyebrow != null)
            Text(
              unit.eyebrow!,
              style: TextStyle(
                color: accent,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            unit.title,
            style: const TextStyle(
              color: UnitSelectPalette.ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (unit.summary != null) ...[
            const SizedBox(height: 6),
            Text(
              unit.summary!,
              style: const TextStyle(
                color: UnitSelectPalette.inkMuted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '진행 $done / $total단계',
                style: const TextStyle(
                  color: UnitSelectPalette.inkSoft,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 7,
                    backgroundColor: UnitSelectPalette.divider,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.index,
    required this.stage,
    required this.accent,
    required this.compact,
    required this.onTap,
  });
  final int index;
  final UnitSelectStage stage;
  final Color accent;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (stage.tone) {
      UnitSelectChipTone.done => (
        UnitSelectPalette.doneBg,
        UnitSelectPalette.doneInk,
      ),
      UnitSelectChipTone.score => (
        Color.alphaBlend(accent.withValues(alpha: 0.08), Colors.white),
        accent,
      ),
      UnitSelectChipTone.todo => (
        UnitSelectPalette.todoBg,
        UnitSelectPalette.legend,
      ),
    };
    return _Card(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('unitSelectStage_${stage.id}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
            child: Builder(
              builder: (context) {
                final chip = Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        stage.tone == UnitSelectChipTone.done
                            ? '✓ ${stage.statusLabel}'
                            : stage.statusLabel,
                        style: TextStyle(
                          color: fg,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                );
                return Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(stage.icon, size: 19, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}단계',
                            style: TextStyle(
                              color: accent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            stage.title,
                            style: const TextStyle(
                              color: UnitSelectPalette.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            stage.description,
                            style: const TextStyle(
                              color: UnitSelectPalette.inkSoft,
                              fontSize: 12.5,
                            ),
                          ),
                          if (compact) ...[const SizedBox(height: 6), chip],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!compact) chip,
                    Icon(Icons.chevron_right, color: accent, size: 22),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
