import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

import 'science_classroom_palette.dart';

class ScienceMathMapUnit {
  const ScienceMathMapUnit({
    required this.id,
    required this.title,
    required this.number,
    required this.onTap,
    required this.stages,
    this.section,
    this.extra,
    this.key,
  });
  final String id, title;
  final int number;
  final VoidCallback onTap;
  final List<ScienceMathMapStage> stages;
  final String? section;
  final Widget? extra;
  final Key? key;
}

class ScienceMathMapStage {
  const ScienceMathMapStage(
    this.id,
    this.title,
    this.status,
    this.onTap, {
    this.available = true,
    this.reviewDraft = false,
  });
  final String id, title, status;
  final VoidCallback onTap;
  final bool available, reviewDraft;
}

/// Uses the same unit circles, stage circles, links and heading chips as math.
class ScienceMathUnitMap extends StatefulWidget {
  const ScienceMathUnitMap({
    super.key,
    required this.id,
    required this.units,
    this.unitKeyPrefix = 'science-txt',
    this.after,
  });
  final String id, unitKeyPrefix;
  final List<ScienceMathMapUnit> units;
  final Widget? after;

  @override
  State<ScienceMathUnitMap> createState() => _ScienceMathUnitMapState();
}

class _ScienceMathUnitMapState extends State<ScienceMathUnitMap> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Object>[];
    String? section;
    var stageCount = 0;
    for (final unit in widget.units) {
      if (unit.section != section && unit.section != null) {
        rows.add(unit.section!);
      }
      section = unit.section;
      stageCount = math.max(stageCount, unit.stages.length);
      rows.add(unit);
    }
    if (widget.after != null) rows.add(widget.after!);
    final canvas =
        16 +
        ElemUnitMapNode.width +
        stageCount * (ElemChainLink.width + ElemSubunitNode.width) +
        48;
    return Material(
      color: ScienceClassroomPalette.background,
      child: LayoutBuilder(
        builder: (context, size) {
          final narrow = size.maxWidth < canvas;
          final listed = SizedBox(
            width: math.max(canvas, size.maxWidth),
            height: narrow
                ? math.max(0.0, size.maxHeight - 32)
                : size.maxHeight,
            child: ListView.builder(
              key: ValueKey(widget.id),
              controller: _vertical,
              primary: false,
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 22),
              itemCount: rows.length,
              itemBuilder: (context, index) => switch (rows[index]) {
                final String title => Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                    child: ElemPaneLabel(title),
                  ),
                ),
                final ScienceMathMapUnit unit => _row(unit),
                final Widget child => child,
                _ => const SizedBox.shrink(),
              },
            ),
          );
          final scrollable = Scrollbar(
            controller: _vertical,
            thumbVisibility: true,
            notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
            child: size.maxWidth >= canvas
                ? listed
                : Scrollbar(
                    controller: _horizontal,
                    thumbVisibility: true,
                    notificationPredicate: (n) =>
                        n.metrics.axis == Axis.horizontal,
                    child: SingleChildScrollView(
                      key: ValueKey('${widget.id}-horizontal'),
                      controller: _horizontal,
                      scrollDirection: Axis.horizontal,
                      child: listed,
                    ),
                  ),
          );
          if (!narrow) return scrollable;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(
                height: 32,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '옆으로 밀어 나머지 학습 단계를 보세요.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: EyChrome.inkSoft),
                    ),
                  ),
                ),
              ),
              Expanded(child: scrollable),
            ],
          );
        },
      ),
    );
  }

  Widget _row(ScienceMathMapUnit unit) => Padding(
    key: ValueKey('${widget.id}-row-${unit.id}'),
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElemUnitMapNode(
          key: unit.key,
          keyPrefix: widget.unitKeyPrefix,
          id: unit.id,
          title: unit.title,
          index: unit.number,
          showStars: false,
          stars: null,
          onTap: unit.onTap,
        ),
        for (final (i, stage) in unit.stages.indexed) ...[
          const ElemChainLink(),
          ElemSubunitNode(
            nodeKey: ValueKey(stage.id),
            label: '${i + 1}',
            title: stage.title,
            passed: 0,
            total: 0,
            finalState: ElemFinalState.none,
            statusText: stage.status,
            available: stage.available,
            circleAccent: stage.reviewDraft ? const Color(0xffad2938) : null,
            onTap: stage.onTap,
          ),
        ],
        if (unit.extra != null) unit.extra!,
      ],
    ),
  );
}
