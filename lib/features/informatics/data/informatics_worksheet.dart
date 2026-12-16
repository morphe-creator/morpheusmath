import 'package:morpheusmath/features/informatics/data/informatics_catalog.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_practice_screen.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

WorksheetUnitSpec informaticsWorksheet(InformaticsCatalogEntry entry) {
  final steps = entry.concept.lesson.plan!.steps;
  final recap = steps
      .where((s) => s.title.contains('최종정리') || s.title.contains('마지막 정리'))
      .lastOrNull;
  final bank = entry.practice;
  return WorksheetUnitSpec(
    id: entry.id,
    badge: entry.id,
    title: entry.title,
    course: WorksheetCourse(
      id: entry.course.worksheetId,
      label: entry.course.label,
      gradeLabel: entry.course.gradeLabel,
      themeColor: 0xFF78522D,
    ),
    summary: [
      if (recap != null)
        ConceptBullets([
          for (final b in recap.beats)
            if (!b.student && b.speech.isNotEmpty) b.speech,
        ]),
      if (recap == null)
        for (final s in steps)
          if (s.beats.where((b) => !b.student && b.speech.isNotEmpty).lastOrNull
              case final beat?)
            ConceptKeyBox([beat.speech], title: s.title),
    ],
    explanation: [
      for (final s in steps) ...[
        ConceptHeading(s.title),
        ConceptDialogue([
          for (final b in s.beats)
            if (b.speech.isNotEmpty)
              (
                b.student ? DialogueSpeaker.student : DialogueSpeaker.horong,
                b.speech,
              ),
        ]),
      ],
    ],
    sources: [
      if (bank != null)
        for (final stage in InformaticsPracticeStage.values)
          FixedProblemSource(
            kind: _kind(stage),
            label: stage.label,
            problems: [
              for (final q in bank.pool(stage))
                _problem(entry.id, q, bank.sources[q.sourceId]),
            ],
          ),
    ],
  );
}

WorksheetProblemKind _kind(InformaticsPracticeStage s) =>
    s == InformaticsPracticeStage.ox
    ? WorksheetProblemKind.conceptCheck
    : WorksheetProblemKind.practice;

WorksheetProblem _problem(
  String unit,
  InformaticsQuestion q,
  InformaticsSource? source,
) {
  final ox = q.stage == InformaticsPracticeStage.ox;
  return WorksheetProblem(
    kind: _kind(q.stage),
    stem: ox ? '${q.prompt}\nX라면 틀린 구절에 밑줄을 그으세요.' : q.prompt,
    materials: [
      if (source != null)
        if (source.image != null || source.graph != null)
          MaterialFigure(
            '$unit/${source.id}',
            () => InformaticsSourceCard(source: source),
            caption: source.title,
          )
        else ...[
          MaterialPassage([
            for (final line in source.body) ('', line),
          ], title: source.title),
          if (source.rows.isNotEmpty) MaterialTable(source.rows),
        ],
    ],
    choices: ox ? const ['O', 'X'] : q.options,
    answerIndex: ox ? (q.answer == 'O' ? 0 : 1) : int.parse(q.answer) - 1,
    explanation: [
      if (q.errorClause case final number?)
        '틀린 구절: ${q.options[number - 1]} → ${q.correction}',
      q.explanation,
    ],
    sourceLabel: q.stage.label,
    dedupeKey: '$unit/${q.id}',
  );
}
