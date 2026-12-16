import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import '../model/worksheet_model.dart';
import 'self_contained.dart';

/// Export only independently answerable O/X and choice items. Sorting rounds
/// and artwork-dependent items stay in the interactive lesson.
List<WorksheetUnitSpec> elementaryScienceWorksheetUnits(
  ElemScienceCourse course,
) {
  return [
    for (final unit in course.units)
      if (_unit(course, unit) case final spec?) spec,
  ];
}

WorksheetUnitSpec? _unit(ElemScienceCourse course, ElemScienceUnit unit) {
  final seen = <String>{};
  final ox = <WorksheetProblem>[];
  final choice = <WorksheetProblem>[];
  for (final p in unit.allProblems) {
    final stem = _printText(p.prompt);
    final choices = p.choices.map(_printText).toList(growable: false);
    if (p.kind == ElemSciKind.sort ||
        p.item != null ||
        stem.isEmpty ||
        p.choices.length < 2 ||
        p.answer < 0 ||
        p.answer >= p.choices.length ||
        choices.any((text) => text.isEmpty) ||
        choices.toSet().length != choices.length) {
      continue;
    }
    final problem = WorksheetProblem(
      kind: p.isOx
          ? WorksheetProblemKind.conceptCheck
          : WorksheetProblemKind.practice,
      stem: stem,
      choices: choices,
      answerIndex: p.answer,
      explanation: [_printText(p.explain)],
      sourceLabel: p.isOx ? '개념 확인 O/X' : '선택형',
      dedupeKey: p.id,
    );
    // Some items include illustrative backgrounds even with a complete stem.
    // Omit anything pointing to a visual that cannot accompany the worksheet.
    if (needsMissingMaterial(problem) ||
        RegExp(r'그림|사진|실루엣|화면|이 장면|이 모습').hasMatch(p.prompt) ||
        !seen.add(stem)) {
      continue;
    }
    (p.isOx ? ox : choice).add(problem);
  }
  if (ox.isEmpty && choice.isEmpty) return null;
  final summary = [
    ConceptHeading(unit.title),
    for (final step in unit.steps) ...[
      ConceptHeading(step.title, level: 2),
      ConceptParagraph(step.point),
    ],
  ];
  return WorksheetUnitSpec(
    id: unit.id,
    badge: '${course.gradeLabel}-${unit.number}',
    title: unit.title,
    subtitle: unit.subtitle,
    course: WorksheetCourse(
      id: 'elem_science/g${course.grade}',
      label: course.title,
      gradeLabel: course.gradeLabel,
      themeColor: unit.accent,
    ),
    summary: summary,
    explanation: summary,
    sources: [
      if (ox.isNotEmpty)
        FixedProblemSource(
          kind: WorksheetProblemKind.conceptCheck,
          label: '개념 확인 O/X',
          problems: ox,
        ),
      if (choice.isNotEmpty)
        FixedProblemSource(
          kind: WorksheetProblemKind.practice,
          label: '선택형',
          problems: choice,
        ),
    ],
  );
}

/// App-only pictograms become missing-glyph question marks in worksheet fonts.
final _appPictograms = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}\u{20E3}]',
  unicode: true,
);

String _printText(String text) => text.replaceAll(_appPictograms, '').trim();
