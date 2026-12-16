import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_wrong_note_button.dart';

import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/self_contained.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';

/// Common header for a live curriculum: pass, mock exam, and worksheet.
class LearningTreeActions extends ConsumerStatefulWidget {
  const LearningTreeActions({
    super.key,
    required this.subject,
    required this.loadUnits,
    required this.accent,
    this.onPassChanged,
    this.passUnitIdOf,
    this.onMockExam,
    this.mockKey,
    this.unitStarted,
  });

  final LearningPassSubject subject;
  final Future<List<WorksheetUnitSpec>> Function(BuildContext context)
  loadUnits;
  final Color accent;
  final VoidCallback? onPassChanged;
  final String? Function(String worksheetUnitId)? passUnitIdOf;
  final VoidCallback? onMockExam;
  final Key? mockKey;
  final bool Function(BuildContext context, String unitId)? unitStarted;

  @override
  ConsumerState<LearningTreeActions> createState() =>
      _LearningTreeActionsState();
}

class _LearningTreeActionsState extends ConsumerState<LearningTreeActions> {
  bool _opening = false;

  Future<void> _open(bool worksheet) async {
    if (_opening) return;
    _opening = true;
    final subject = widget.subject;
    final accent = widget.accent;
    try {
      final specs = await widget.loadUnits(context);
      if (!mounted || subject.id != widget.subject.id) return;
      final groups = learningTreeWorksheetGroups(
        subject,
        specs,
        passUnitIdOf: widget.passUnitIdOf,
      );
      if (groups.isEmpty) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('이 과목에서 만들 수 있는 자료가 없어요.')),
        );
        return;
      }
      await openWorksheetRangeExport(
        context,
        ref,
        adapterId: 'live-${subject.id}',
        accent: accent,
        worksheet: worksheet,
        groupsOverride: groups,
        passGate: learningTreeWorksheetGate(
          subject,
          widget.onPassChanged,
          passUnitIdOf: widget.passUnitIdOf,
          unitStarted: widget.unitStarted,
        ),
        centered: true,
        wrongNoteSubject: subject.id,
        output: worksheet
            ? WorksheetRangeOutput.documentOnly
            : WorksheetRangeOutput.examOnly,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('자료를 불러오지 못했어요. 다시 시도해 주세요.')),
        );
      }
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final id = 'live-${subject.id}';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        StudyWrongNoteButton(subject: subject.id, title: subject.title, accent: widget.accent),
        LearningPassChip(
          subject: subject,
          accent: widget.accent,
          compact: true,
          onChanged: widget.onPassChanged,
        ),
        WorksheetRangeButton(
          key: widget.mockKey,
          adapterId: id,
          accent: widget.accent,
          compact: true,
          onOpen: widget.onMockExam ?? () => _open(false),
        ),
        WorksheetRangeButton(
          adapterId: id,
          accent: widget.accent,
          compact: true,
          worksheet: true,
          onOpen: () => _open(true),
        ),
      ],
    );
  }
}

/// Use only the current tree's canonical IDs, in curriculum order. Never allow
/// a duplicate ID to overwrite a worksheet candidate for the same unit.
List<WorksheetRangeGroup> learningTreeWorksheetGroups(
  LearningPassSubject subject,
  List<WorksheetUnitSpec> specs, {
  String? Function(String worksheetUnitId)? passUnitIdOf,
}) {
  final byId = <String, WorksheetUnitSpec>{};
  for (final spec in specs) {
    final passId = passUnitIdOf == null ? spec.id : passUnitIdOf(spec.id);
    if (passId != null && subject.containsUnit(passId)) {
      if (byId.containsKey(spec.id)) {
        throw StateError('Duplicate worksheet unit: ${spec.id}');
      }
      byId[spec.id] = filterSelfContained(spec);
    }
  }
  final inOrder = passUnitIdOf == null
      ? [
          for (final id in subject.unitIds)
            if (byId[id] case final spec?) spec,
        ]
      : byId.values.toList(growable: false);
  return inOrder.isEmpty
      ? const []
      : [WorksheetRangeGroup(subject.title, inOrder)];
}

/// Same as middle-school science: entry to advanced problems is checked at
/// confirmation; no paid entitlement is read from an old or unrelated tree.
WorksheetPassGate learningTreeWorksheetGate(
  LearningPassSubject subject,
  VoidCallback? onChanged, {
  String? Function(String worksheetUnitId)? passUnitIdOf,
  bool Function(BuildContext context, String unitId)? unitStarted,
}) => WorksheetPassGate(
  lockedUnits: (context, selection) async {
    final locked = <WorksheetUnitSpec>[];
    for (final unit in selection.units) {
      final passId = passUnitIdOf == null ? unit.id : passUnitIdOf(unit.id);
      if (!context.mounted || passId == null || !subject.containsUnit(passId)) {
        locked.add(unit);
        continue;
      }
      final access = await learningPassAccessOf(
        context,
        subject: subject,
        unitId: passId,
        started: unitStarted?.call(context, unit.id) ?? false,
      );
      if (!access.canOpen) locked.add(unit);
    }
    return locked;
  },
  openPass: (context, unit, accent) async {
    final passId = passUnitIdOf == null ? unit.id : passUnitIdOf(unit.id);
    if (passId == null || !subject.containsUnit(passId)) return;
    final changed = await showLearningPassSheet(
      context,
      subject: subject,
      focusUnitId: passId,
      accent: accent,
    );
    if (changed && context.mounted) onChanged?.call();
  },
);
