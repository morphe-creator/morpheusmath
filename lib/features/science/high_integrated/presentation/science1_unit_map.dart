import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_subunit_chain.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

import '../../presentation/science_classroom_palette.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'science_assessment_menu.dart';

/// Shared math map nodes, with the Science 1 course's own sections and stages.
class Science1UnitMap extends StatefulWidget {
  const Science1UnitMap({
    super.key,
    required this.plans,
    required this.assessmentOf,
    required this.hasSummary,
    required this.openUnit,
    required this.openConcept,
    required this.openAssessment,
    this.openAssessmentForUnit,
    required this.openSummary,
  });

  final List<ElemLessonPlan> plans;
  final ScienceUnitAssessment? Function(String id) assessmentOf;
  final bool Function(String id) hasSummary;
  final ValueChanged<ElemLessonPlan> openUnit;
  final ValueChanged<ElemLessonPlan> openConcept;
  final void Function(ScienceUnitAssessment assessment, AssessmentMode mode)
  openAssessment;
  final void Function(
    ElemLessonPlan plan,
    ScienceUnitAssessment assessment,
    AssessmentMode mode,
  )?
  openAssessmentForUnit;
  final ValueChanged<ElemLessonPlan> openSummary;

  @override
  State<Science1UnitMap> createState() => _Science1UnitMapState();
}

class _Science1UnitMapState extends State<Science1UnitMap> {
  static const _stages = [
    AssessmentMode.ox,
    AssessmentMode.practice1,
    AssessmentMode.practice2,
  ];

  static const _canvasWidth =
      16 +
      ElemUnitMapNode.width +
      5 * (ElemChainLink.width + ElemSubunitNode.width);
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  int _number(String id) => int.parse(id.substring(5));

  String _section(int number) => switch (number) {
    <= 4 => 'Ⅰ. 과학의 기초',
    <= 16 => 'Ⅱ. 물질과 규칙성',
    _ => 'Ⅲ. 시스템과 상호작용',
  };

  @override
  Widget build(BuildContext context) {
    final plans = [...widget.plans]
      ..sort((a, b) => _number(a.unitId).compareTo(_number(b.unitId)));
    final rows = <Object>[];
    String? previous;
    for (final plan in plans) {
      final section = _section(_number(plan.unitId));
      if (section != previous) rows.add(section);
      previous = section;
      rows.add(plan);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _canvasWidth;
        final rowsView = SizedBox(
          width: math.max(_canvasWidth, constraints.maxWidth),
          height: constraints.maxHeight,
          child: ListView.builder(
            key: const ValueKey('science-txt-list-1'),
            controller: _vertical,
            primary: false,
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: rows.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  child: Text(
                    narrow
                        ? '옆으로 밀어 나머지 학습 단계를 보세요.'
                        : '개념부터 차례로 보거나 필요한 단계로 바로 갈 수 있어요.',
                    style: const TextStyle(color: EyChrome.inkSoft),
                  ),
                );
              }
              final row = rows[index - 1];
              if (row is String) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ElemPaneLabel(row),
                  ),
                );
              }
              return _row(row as ElemLessonPlan);
            },
          ),
        );
        return ColoredBox(
          color: ScienceClassroomPalette.background,
          child: Scrollbar(
            controller: _vertical,
            thumbVisibility: true,
            notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
            child: narrow
                ? Scrollbar(
                    controller: _horizontal,
                    thumbVisibility: true,
                    notificationPredicate: (n) =>
                        n.metrics.axis == Axis.horizontal,
                    child: SingleChildScrollView(
                      key: const ValueKey('science1-unit-map-horizontal'),
                      controller: _horizontal,
                      scrollDirection: Axis.horizontal,
                      child: rowsView,
                    ),
                  )
                : rowsView,
          ),
        );
      },
    );
  }

  Widget _row(ElemLessonPlan plan) {
    final id = plan.unitId;
    final bank = widget.assessmentOf(id);
    final summary = widget.hasSummary(id);
    return Padding(
      key: ValueKey('science1-map-row-$id'),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElemUnitMapNode(
            keyPrefix: 'science-txt',
            id: id,
            title: plan.title,
            index: _number(id),
            showStars: false,
            stars: null,
            onTap: () => widget.openUnit(plan),
          ),
          const ElemChainLink(),
          _stage(
            'science1-map-$id-concept',
            '1',
            '개념 대화',
            '호롱이와 학습',
            () => widget.openConcept(plan),
          ),
          for (final mode in _stages) ...[
            const ElemChainLink(),
            _stage(
              'science1-map-$id-${mode.name}',
              '${_stages.indexOf(mode) + 2}',
              mode.title,
              bank?.ready(mode) == true
                  ? '${bank!.sessionSize(mode)}문항'
                  : '준비 중',
              () {
                if (bank == null) return;
                final scoped = widget.openAssessmentForUnit;
                if (scoped != null) {
                  scoped(plan, bank, mode);
                } else {
                  widget.openAssessment(bank, mode);
                }
              },
              available: bank?.ready(mode) == true,
            ),
          ],
          const ElemChainLink(),
          _stage(
            'science-summary-open-$id',
            '5',
            '핵심정리',
            summary ? '정리 자료' : '준비 중',
            () => widget.openSummary(plan),
            available: summary,
          ),
        ],
      ),
    );
  }

  Widget _stage(
    String id,
    String number,
    String title,
    String status,
    VoidCallback onTap, {
    bool available = true,
  }) => ElemSubunitNode(
    nodeKey: ValueKey(id),
    label: number,
    title: title,
    passed: 0,
    total: 0,
    finalState: ElemFinalState.none,
    statusText: status,
    available: available,
    onTap: onTap,
  );
}
