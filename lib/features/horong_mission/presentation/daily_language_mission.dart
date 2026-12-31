import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_english_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

const reviewedEnglishMissionAsset = 'assets/english_reading/elementary_reading_e1_e6_reviewed.json';

Set<int> missionReadingStages(LearnerGradeChoice grade) => switch (grade) {
  LearnerGradeChoice.h1 => const {8},
  LearnerGradeChoice.h2 => const {9},
  LearnerGradeChoice.h3 => const {10},
  _ => StagedReadingGrade.recommendedStages(grade),
};

bool _usable(String prompt, List<String> choices, int answer, String explanation) =>
    prompt.trim().isNotEmpty && explanation.trim().isNotEmpty &&
    choices.length >= 2 && answer >= 0 && answer < choices.length &&
    choices.every((s) => s.trim().isNotEmpty) &&
    choices.map((s) => s.trim()).toSet().length == choices.length;

List<AssessmentItem> _sample(List<AssessmentItem> items, Random random) {
  final unique = <String, AssessmentItem>{};
  for (final item in items) {
    unique.putIfAbsent(item.id, () => item);
  }
  final ordered = unique.values.toList()..shuffle(random);
  return ordered.take(5).toList();
}

/// The passage is the source text only. Glossary/front hints/translation/feedback
/// are intentionally excluded until AssessmentScreen displays the explanation.
List<AssessmentItem> currentKoreanReadingMission({
  required LearnerGradeChoice grade,
  required DateTime day,
}) {
  final stages = missionReadingStages(grade);
  final items = <AssessmentItem>[];
  for (final unit in StagedReadingCatalog.allUnits) {
    if (!stages.contains(unit.stage)) continue;
    for (final q in unit.questions) {
      final passage = unit.passageFor(q).where((p) => p.trim().isNotEmpty).join('\n\n');
      if (passage.isEmpty || !_usable(q.prompt, q.choices, q.answerIndex, q.learnerExplanation)) continue;
      items.add(AssessmentItem(
        id: q.id,
        prompt: q.prompt,
        explanation: q.learnerExplanation,
        options: q.choices,
        correctOption: q.answerIndex,
        material: (_) => Text(passage),
      ));
    }
  }
  return _sample(items, Random(horongDailyMissionSeed(day)));
}

/// Only the published 160-lesson/400-question reviewed catalog is eligible.
Future<List<AssessmentItem>> currentElementaryEnglishReadingMission({
  required AssetBundle bundle,
  required LearnerGradeChoice grade,
  required DateTime day,
}) async {
  if (!grade.isElementary) return const [];
  final raw = jsonDecode(await bundle.loadString(reviewedEnglishMissionAsset)) as Map<String, dynamic>;
  final lessons = [
    for (final row in raw['lessons'] as List)
      ElementaryEnglishLesson.fromJson(row as Map<String, dynamic>),
  ];
  if (lessons.length != 160 ||
      lessons.fold<int>(0, (n, l) => n + l.questions.length) != 400 ||
      lessons.any((l) => !l.isExpanded) ||
      lessons.map((l) => l.id).toSet().length != 160) {
    throw const FormatException('Invalid reviewed English reading catalog');
  }
  final items = <AssessmentItem>[];
  for (final lesson in lessons.where((l) => l.grade == grade.index + 1)) {
    final passage = lesson.audioLines.join('\n');
    if (passage.trim().isEmpty) continue;
    for (final (i, q) in lesson.questions.indexed) {
      if (!_usable(q.prompt, q.choices, q.answerIndex, q.feedback)) continue;
      items.add(AssessmentItem(
        id: '${lesson.id}-Q${i + 1}',
        prompt: q.prompt,
        explanation: q.feedback,
        options: q.choices,
        correctOption: q.answerIndex,
        material: (_) => Text(passage),
      ));
    }
  }
  return _sample(items, Random(horongDailyMissionSeed(day)));
}

Future<List<AssessmentItem>> currentLanguageMission({
  required AssetBundle bundle,
  required LearnerGradeChoice grade,
  required EntranceArea area,
  required DateTime day,
}) async {
  if (grade == LearnerGradeChoice.none) return const [];
  if (area == EntranceArea.koreanNonfiction) {
    return currentKoreanReadingMission(grade: grade, day: day);
  }
  if (area == EntranceArea.englishReading) {
    return currentElementaryEnglishReadingMission(bundle: bundle, grade: grade, day: day);
  }
  if (area != EntranceArea.koreanVocab && area != EntranceArea.englishVocab) return const [];
  final seed = Random(horongDailyMissionSeed(day));
  final selected = area == EntranceArea.koreanVocab
      ? await selectEntranceKoreanItems(grade: grade, questionCount: 10, areaCounts: {area: 10}, random: seed)
      : await selectEntranceEnglishItems(grade: grade, questionCount: 10, areaCounts: {area: 10}, random: seed);
  final seen = <String>{};
  return [
    for (final (i, q) in selected.indexed)
      if (q.area == area && q.correctIndex != null &&
          _usable(q.question, q.choices, q.correctIndex!, q.explanation) &&
          seen.add(q.question + '\n' + (q.passage ?? '')))
        AssessmentItem(
          id: q.levelId + '-mission-' + i.toString(),
          prompt: q.question,
          explanation: q.explanation,
          options: q.choices,
          correctOption: q.correctIndex!,
          material: q.passage == null ? null : (_) => Text(q.passage!),
        ),
  ].take(5).toList();
}
