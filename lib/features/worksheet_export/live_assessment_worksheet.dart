import 'package:flutter/widgets.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'unified_worksheet_exporter.dart';

/// Projection of independently solvable items from the live assessment UI.
WorksheetUnitSpec worksheetUnitFromAssessmentItems({
  required WorksheetCourse course,
  required String id,
  required String title,
  required Map<WorksheetDifficulty, List<AssessmentItem>> items,
  List<ProblemMaterial>? Function(AssessmentItem)? printMaterials,
  List<ConceptBlock> summary = const [],
  List<ConceptBlock> explanation = const [],
}) {
  final seen = <String>{};
  final problems = <WorksheetProblem>[];
  for (final pool in items.entries) {
    for (final item in pool.value) {
      final options = item.wholeStatementOx && item.options.isEmpty
          ? const ['맞다', '틀리다']
          : item.options;
      final answer = item.wholeStatementOx && item.options.isEmpty
          ? (item.isTrue ? 0 : 1)
          : item.correctOption;
      if (answer == null ||
          answer < 0 ||
          answer >= options.length ||
          options.length < 2 ||
          !seen.add(item.id))
        continue;
      final card = item.material;
      problems.add(
        WorksheetProblem(
          kind: WorksheetProblemKind.practice,
          stem: item.prompt,
          materials:
              printMaterials?.call(item) ??
              [
                if (card != null)
                  MaterialFigure(
                    '$id:${item.id}:자료',
                    () => Builder(builder: card),
                    aspect: item.wideMaterial ? 1.6 : 1.05,
                  ),
              ],
          choices: options,
          answerIndex: answer,
          explanation: [
            item.explanation,
            if (item.correction case final c?) '바른 설명: $c',
          ],
          difficulty: pool.key,
          sourceLabel: pool.key.label,
          dedupeKey: '$id:${item.id}',
        ),
      );
    }
  }
  return WorksheetUnitSpec(
    id: id,
    badge: id,
    title: title,
    course: course,
    summary: summary,
    explanation: explanation,
    sources: [
      if (problems.isNotEmpty)
        FixedProblemSource(
          kind: WorksheetProblemKind.practice,
          label: '개정 과정 문제은행',
          problems: problems,
        ),
    ],
  );
}
