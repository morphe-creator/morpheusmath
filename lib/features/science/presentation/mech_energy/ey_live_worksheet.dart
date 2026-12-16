import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_plain_text.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

final eyLearningPassSubject = LearningPassSubject(
  id: 'science_live.ey',
  title: '역학과 에너지',
  tier: LearningPassTier.high,
  unitIds: MechEnergyCatalog.zoneIds,
  unitTitles: {
    for (final group in MechEnergyCatalog.groups)
      group.zoneId: '${group.roman} ${group.subtitle}',
  },
  supportsWorksheet: true,
  ledgerCategory: StarLedgerCategory.scienceLesson,
);

String? eyWorksheetPassUnitId(String topicId) {
  for (final group in MechEnergyCatalog.groups) {
    if (group.units.any((unit) => unit.topicId == topicId)) return group.zoneId;
  }
  return null;
}

List<WorksheetUnitSpec> buildEyLiveWorksheetUnits() => [
  for (final group in MechEnergyCatalog.groups)
    for (final (index, unit) in group.units.indexed)
      _worksheetUnit(group, index, unit),
];

WorksheetUnitSpec _worksheetUnit(EyGroup group, int index, EyUnit unit) {
  final summary = <ConceptBlock>[];
  final explanation = <ConceptBlock>[];
  final text = EyPlainText.of;

  MaterialFigure figure(EyFigure f, {bool forQuestion = false}) =>
      MaterialFigure(
        '$kAssetFigurePrefix${f.asset}',
        () => Image.asset(f.asset, fit: BoxFit.contain),
        caption: forQuestion ? null : text(f.caption),
        altText: forQuestion ? null : text(f.caption),
      );

  for (final section in unit.sections) {
    summary.add(ConceptHeading(section.title));
    explanation.add(ConceptHeading(section.title));
    for (final point in section.points) {
      final box = ConceptKeyBox(
        point.lines.map(text).toList(),
        title: point.title,
      );
      summary.add(box);
      explanation.add(box);
    }
    final turns = <(DialogueSpeaker, String)>[];
    void flush() {
      if (turns.isEmpty) return;
      explanation.add(ConceptDialogue(List.of(turns)));
      turns.clear();
    }

    for (final turn in section.turns) {
      switch (turn.kind) {
        case EyTurnKind.figure:
          flush();
          final image = unit.figures[turn.figureId];
          if (image != null) explanation.add(ConceptFigure(figure(image)));
        case EyTurnKind.summary:
          flush();
          final box = ConceptKeyBox(
            turn.lines.map(text).toList(),
            title: text(turn.text),
          );
          if (turn.lines.isNotEmpty) {
            summary.add(box);
            explanation.add(box);
          }
        case EyTurnKind.student:
        case EyTurnKind.teacher:
          turns.add((
            turn.kind == EyTurnKind.student
                ? DialogueSpeaker.student
                : DialogueSpeaker.horong,
            text(turn.text),
          ));
      }
    }
    flush();
    final formula = section.formula;
    if (formula != null) {
      final box = ConceptKeyBox(
        formula.lines.map(text).toList(),
        title: formula.title,
      );
      summary.add(box);
      explanation.add(box);
    }
  }

  FixedProblemSource source(
    List<EyItem> items,
    WorksheetProblemKind kind,
    String label,
    WorksheetDifficulty difficulty,
  ) => FixedProblemSource(
    kind: kind,
    label: label,
    problems: [
      for (final item in items)
        WorksheetProblem(
          kind: kind,
          stem: text(item.stem),
          materials: [
            if (unit.figures[item.figureId] case final EyFigure f)
              figure(f, forQuestion: true),
            for (final (i, id) in item.choiceFigureIds.indexed)
              if (unit.figures[id] case final EyFigure f)
                MaterialFigure(
                  '$kAssetFigurePrefix${f.asset}',
                  () => Image.asset(f.asset, fit: BoxFit.contain),
                  caption: '${i + 1}번 보기',
                  altText: '${i + 1}번 보기',
                ),
          ],
          choices: item.choices.map(text).toList(),
          answerIndex: item.correctIndex,
          explanation: [
            text(item.solution),
            if (item.note.isNotEmpty) text(item.note),
            for (final (i, reason) in item.wrongReasons.indexed)
              if (reason != null && reason.isNotEmpty)
                '${i + 1}번: ${text(reason)}',
          ],
          dedupeKey: '${unit.topicId}/${item.id}',
          sourceLabel: label,
          difficulty: difficulty,
        ),
    ],
  );

  return WorksheetUnitSpec(
    id: unit.topicId,
    badge: '${group.roman}-${index + 1}',
    title: unit.title,
    subtitle: group.subtitle,
    course: const WorksheetCourse(
      id: 'live-science-ey',
      label: '역학과 에너지',
      gradeLabel: '고등',
      themeColor: MechEnergyCatalog.zoneAccent,
    ),
    summary: summary,
    explanation: explanation,
    sources: [
      source(
        unit.conceptItems,
        WorksheetProblemKind.conceptCheck,
        '개념 확인',
        WorksheetDifficulty.easy,
      ),
      source(
        unit.basicItems,
        WorksheetProblemKind.practice,
        '기본 연습',
        WorksheetDifficulty.normal,
      ),
      source(
        unit.typeItems,
        WorksheetProblemKind.practice,
        '유형 연습',
        WorksheetDifficulty.hard,
      ),
    ],
  );
}
