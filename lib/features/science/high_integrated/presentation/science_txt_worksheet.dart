import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/worksheet_export/src/figure_rasterizer.dart' show kAssetFigurePrefix;
import 'package:morpheusmath/features/worksheet_export/src/model/worksheet_model.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

/// Revised fine-grained lessons share the established commercial unit of
/// their corresponding legacy theme. This preserves prior purchases/prices.
String? integratedSciencePassUnitOf(String id) {
  final match = RegExp(r'^SCI([12])-(\d{2})$').firstMatch(id);
  if (match == null) return null;
  final grade = int.parse(match[1]!);
  final n = int.parse(match[2]!);
  if (n < 1 || n > (grade == 1 ? 25 : 19)) return null;
  final coarse = grade == 1
      ? switch (n) {
          <= 4 => 1, // 과학의 기초
          <= 13 => 2, // 빅뱅·원소·물질의 규칙성과 결합
          <= 16 => 3, // 자연의 구성 물질과 성질
          <= 19 => 5, // 지구 시스템 (legacy order differs)
          <= 21 => 4, // 역학적 시스템
          _ => 6, // 생명 시스템
        }
      : switch (n) {
          <= 3 => 2, // 지질 시대·생물 다양성
          <= 9 => 1, // 화학 변화
          <= 12 => 3, // 생태계·기후
          <= 15 => 4, // 발전과 에너지
          _ => 5, // 과학과 미래사회
        };
  return 'high_is_c${grade}_u0$coarse';
}

WorksheetUnitSpec integratedScienceWorksheet(
  ElemLessonPlan plan, {
  required int grade,
  required String recap,
  required String? infographic,
  required List<(WorksheetDifficulty, String, List<AssessmentItem>)> pools,
}) {
  const kind = WorksheetProblemKind.practice;
  final shortRecap = recap.trim();
  final explanations = <ConceptBlock>[
    for (final step in plan.steps)
      if (step.beats.any((b) => b.speech.trim().isNotEmpty)) ...[
        ConceptHeading(step.title, level: 2),
        ConceptDialogue([
          for (final beat in step.beats)
            if (beat.speech.trim().isNotEmpty)
              (
                beat.student ? DialogueSpeaker.student : DialogueSpeaker.horong,
                beat.speech.trim(),
              ),
        ]),
      ],
  ];
  return WorksheetUnitSpec(
    id: plan.unitId,
    badge: plan.unitId,
    title: plan.title,
    course: WorksheetCourse(
      id: 'integrated-science-$grade',
      label: '통합과학$grade',
      gradeLabel: '고1',
      themeColor: 0xFF30659B,
    ),
    summary: [
      if (shortRecap.isNotEmpty) ...[
        for (final paragraph in shortRecap.split(RegExp(r'\r?\n\s*\r?\n')))
          if (paragraph.trim().isNotEmpty) ConceptParagraph(paragraph.trim()),
      ],
      if (infographic != null)
        ConceptFigure(
          MaterialFigure(
            '$kAssetFigurePrefix$infographic',
            () => Image.asset(infographic, fit: BoxFit.contain),
            aspect: 1,
            altText: '핵심정리 · ${plan.title}',
          ),
        ),
      if (shortRecap.isEmpty && infographic == null) ...explanations,
    ],
    explanation: explanations,
    sources: [
      for (final (difficulty, label, items) in pools)
        FixedProblemSource(
          kind: kind,
          label: label,
          problems: [
            for (final item in items)
              if (item.options.length == 5 &&
                  item.correctOption != null &&
                  item.correctOption! >= 0 &&
                  item.correctOption! < item.options.length)
                WorksheetProblem(
                  kind: kind,
                  stem: item.prompt,
                  choices: item.options,
                  answerIndex: item.correctOption,
                  explanation: [item.explanation],
                  sourceLabel: label,
                  dedupeKey: item.id,
                  difficulty: difficulty,
                  materials: [
                    if (item.material case final material?)
                      MaterialFigure(
                        item.id,
                        () => Builder(builder: material),
                        aspect: 5 / 4,
                      ),
                  ],
                ),
          ],
        ),
    ],
  );
}
