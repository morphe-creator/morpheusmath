import 'dart:math';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_science_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_social_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_social_models.dart';

typedef SubjectMissionQuestion = ({
  String id,
  String prompt,
  String explanation,
  List<String> choices,
  int correct,
  String? passage,
  ElemSciArt? scienceArt,
  ElemSocArt? socialArt,
});

/// Standalone five-question review, not an unlock of the paid full lesson.
class SubjectMissionUnit {
  const SubjectMissionUnit(this.id, this.title, this.subject, this.items);

  static const size = 5;

  final String id;
  final String title;
  final EntranceSubject subject;
  final List<SubjectMissionQuestion> items;

  HorongMissionUnit get descriptor =>
      HorongMissionUnit(levelId: id, titleKo: title, subject: subject);

  List<SubjectMissionQuestion> sample(DateTime day) => ([
    ...items,
  ]..shuffle(Random(horongDailyMissionSeed(day)))).take(size).toList();
}

bool supportsSubjectMission(EntranceSubject subject) =>
    subject == EntranceSubject.science || subject == EntranceSubject.social;

bool supportsLanguageMission(EntranceSubject subject) =>
    subject == EntranceSubject.korean || subject == EntranceSubject.english;

bool _valid(SubjectMissionQuestion q) =>
    q.prompt.trim().isNotEmpty &&
    q.explanation.trim().isNotEmpty &&
    q.choices.length >= 2 &&
    q.correct >= 0 &&
    q.correct < q.choices.length &&
    q.choices.every((x) => x.trim().isNotEmpty) &&
    q.choices.map((x) => x.trim()).toSet().length == q.choices.length;

final _cache =
    <(LearnerGradeChoice, EntranceSubject), List<SubjectMissionUnit>>{};

List<SubjectMissionUnit> subjectMissionUnits(
  LearnerGradeChoice? grade,
  EntranceSubject subject,
) {
  if (grade == null ||
      grade == LearnerGradeChoice.none ||
      !supportsSubjectMission(subject)) {
    return const [];
  }
  return _cache.putIfAbsent((grade, subject), () => _makeUnits(grade, subject));
}

List<SubjectMissionUnit> _makeUnits(
  LearnerGradeChoice grade,
  EntranceSubject subject,
) {
  final byUnit = <String, (String, List<SubjectMissionQuestion>)>{};
  void add(String unit, String title, SubjectMissionQuestion item) {
    if (_valid(item)) byUnit.putIfAbsent(unit, () => (title, [])).$2.add(item);
  }

  if (grade.isElementary) {
    final number = grade.index + 1;
    if (subject == EntranceSubject.science) {
      for (final unit
          in ElemScienceCourses.byGrade(number)?.units ?? const []) {
        for (final q in unit.allProblems) {
          // Preserve the scene and the object being classified.
          add(unit.id, unit.title, (
            id: q.id,
            prompt: q.item == null ? q.prompt : q.prompt + '\n' + q.item!,
            explanation: q.explain,
            choices: q.choices,
            correct: q.answer,
            passage: null,
            scienceArt: q.art,
            socialArt: null,
          ));
        }
      }
    } else {
      for (final unit in ElemSocialCourses.byGrade(number)?.units ?? const []) {
        for (final q in [...unit.ox, ...unit.choice]) {
          if (RegExp(r'그림|지도[를의에]|표를').hasMatch(q.prompt)) continue;
          add(unit.id, unit.title, (
            id: q.id,
            prompt: q.prompt,
            explanation: q.explain,
            choices: q.choices,
            correct: q.answer,
            passage: null,
            scienceArt: null,
            socialArt: q.art,
          ));
        }
      }
    }
  } else {
    // The default is the common curriculum; elective enrollment must not be
    // inferred from a grade alone. Use the existing reviewed standalone bank.
    final pool = subject == EntranceSubject.science
        ? entranceSciencePool(grade)
        : entranceSocialPool(grade);
    for (final (i, q) in pool.indexed) {
      if (q.correctIndex == null) continue;
      add(q.unitOpenId, q.titleKo, (
        id: q.unitOpenId + '-mission-' + i.toString(),
        prompt: q.question,
        explanation: q.explanation,
        choices: q.choices,
        correct: q.correctIndex!,
        passage: q.passage,
        scienceArt: null,
        socialArt: null,
      ));
    }
  }
  return [
    for (final entry in byUnit.entries)
      if (entry.value.$2.map((q) => q.prompt.trim()).toSet().length >=
          SubjectMissionUnit.size)
        SubjectMissionUnit(entry.key, entry.value.$1, subject, [
          ...{for (final q in entry.value.$2) q.prompt.trim(): q}.values,
        ]),
  ];
}
