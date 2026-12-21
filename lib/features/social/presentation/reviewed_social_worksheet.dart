import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/source_blocks/source_blocks.dart';

LearningPassSubject reviewedSocialPass({
  required String courseId,
  required String title,
  required Map<String, String> titles,
  String? legacyFullPassStorageKey,
}) => LearningPassSubject(
  id: courseId,
  title: title,
  tier: LearningPassTier.high,
  unitIds: titles.keys.toList(growable: false),
  unitTitles: Map.unmodifiable(titles),
  supportsWorksheet: true,
  ledgerCategory: StarLedgerCategory.socialLesson,
  legacyFullPassStorageKey: legacyFullPassStorageKey,
);

MaterialFigure _assetFigure(String path) =>
    MaterialFigure(path, () => Image.asset(path, fit: BoxFit.contain));

WorksheetUnitSpec reviewedSocialWorksheet({
  required LearningPassSubject subject,
  required ElemLessonPlan plan,
  required Color accent,
  required List<WorksheetProblem> problems,
}) {
  final summary = <ConceptBlock>[
    for (final step in plan.steps)
      for (final beat in step.beats) ...[
        if (beat.boardRule.isNotEmpty) ConceptParagraph(beat.boardRule),
        if (beat.figure case ElemTableFigure(
          :final header,
          :final rows,
          :final caption,
        ))
          ConceptTable([header, ...rows], caption: caption),
      ],
  ];
  final explanation = <ConceptBlock>[
    for (final step in plan.steps) ...[
      ConceptHeading(step.title),
      for (final beat in step.beats) ...[
        if (beat.speech.isNotEmpty)
          ConceptDialogue([
            (
              beat.student ? DialogueSpeaker.student : DialogueSpeaker.horong,
              elemStripEmphasis(beat.speech),
            ),
          ]),
        if (beat.figure case ElemTableFigure(
          :final header,
          :final rows,
          :final caption,
        ))
          ConceptTable([header, ...rows], caption: caption),
        if (beat.prompt case final prompt?)
          ConceptQuestion(
            prompt.question,
            choices: prompt.choices,
            answerText: prompt.answer,
            reaction: [if (prompt.reveal.isNotEmpty) prompt.reveal],
          ),
      ],
    ],
  ];
  return WorksheetUnitSpec(
    id: plan.unitId,
    badge: plan.unitId,
    title: subject.unitTitles[plan.unitId] ?? plan.title,
    course: WorksheetCourse(
      id: subject.id,
      label: subject.title,
      gradeLabel: '고등',
      themeColor: accent.toARGB32(),
    ),
    summary: summary.isEmpty ? explanation : summary,
    explanation: explanation,
    sources: [
      for (final kind in WorksheetProblemKind.values)
        if (problems.any((p) => p.kind == kind))
          FixedProblemSource(
            kind: kind,
            label: kind.label,
            problems: problems.where((p) => p.kind == kind).toList(),
          ),
    ],
  );
}

WorksheetProblem reviewedSocialExamProblem(
  SciencePredictItem item,
  WorksheetDifficulty difficulty,
) => WorksheetProblem(
  kind: WorksheetProblemKind.practice,
  difficulty: difficulty,
  sourceLabel: item.id,
  dedupeKey: item.id,
  stem: item.question,
  choices: item.choices,
  answerIndex: item.correctIndex,
  explanation: [item.why],
  materials: [
    for (final table in item.tables)
      MaterialTable([table.headers, ...table.rows]),
    if (item.imageAsset case final image?) _assetFigure(image),
  ],
);

List<WorksheetProblem> electiveSocialExamProblems(PracticeBank bank) {
  List<ProblemMaterial> materials(String? id) {
    final source = bank.sources[id];
    if (source == null) return const [];
    return [
      if (source.body.isNotEmpty || source.dialogue.isNotEmpty)
        MaterialPassage([
          for (final line in source.body) (source.speaker ?? '', line),
          ...source.dialogue,
        ], title: source.title),
      if (source.rows.isNotEmpty)
        MaterialTable(source.rows, caption: source.title),
      if (source.image case final image?) _assetFigure(image),
      if (source.graph != null || source.venn != null)
        MaterialFigure(
          '${bank.unitId}-${source.id}',
          () => PracticeSourceView(source: source),
        ),
    ];
  }

  WorksheetDifficulty band(PracticeStage stage) => switch (stage) {
    PracticeStage.ox || PracticeStage.evidence => WorksheetDifficulty.easy,
    PracticeStage.practicalOne => WorksheetDifficulty.normal,
    PracticeStage.practicalTwo => WorksheetDifficulty.hard,
  };
  final embedded = {
    for (final question in bank.questions)
      for (final (_, id) in question.bogi) id,
  };
  return [
    for (final q in bank.statements.values)
      if (!embedded.contains(q.id) ||
          q.stage == PracticeStage.ox ||
          q.stage == PracticeStage.evidence)
        WorksheetProblem(
          kind: q.stage == PracticeStage.ox
              ? WorksheetProblemKind.conceptCheck
              : WorksheetProblemKind.practice,
          difficulty: band(q.stage),
          sourceLabel: '${bank.unitId}-${q.id}',
          dedupeKey: '${bank.unitId}-${q.id}',
          stem: q.text,
          choices: const ['O', 'X'],
          answerIndex: q.truth ? 0 : 1,
          explanation: [q.explanation],
          materials: materials(q.sourceId),
        ),
    for (final q in bank.questions)
      WorksheetProblem(
        kind: q.stage == PracticeStage.ox
            ? WorksheetProblemKind.conceptCheck
            : WorksheetProblemKind.practice,
        difficulty: band(q.stage),
        sourceLabel: '${bank.unitId}-${q.id}',
        dedupeKey: '${bank.unitId}-${q.id}',
        stem: q.prompt,
        choices: q.answerIndex == null ? const ['O', 'X'] : q.options,
        answerIndex: q.answerIndex ?? (q.answer == 'O' ? 0 : 1),
        explanation: [q.explanation],
        materials: [
          ...materials(q.sourceId),
          if (q.bogi.isNotEmpty)
            MaterialBogi(
              [for (final (_, id) in q.bogi) bank.statements[id]!.text],
              labels: [for (final (label, _) in q.bogi) label],
            ),
        ],
      ),
  ];
}
