import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_subject.dart';

/// 일정 진도 계획이 다루는 기존 과정. 통합사회 외에 다른 사회 과목은 아직 없다.
enum SteadyPlanClassroom { history, social }

class SteadyPlanCourse implements StudyPlanSubjectAdapter {
  const SteadyPlanCourse({
    required this.subjectId,
    required this.titleKo,
    required this.subtitleKo,
    required this.classroom,
    required this.gradeBand,
    required this.unitSource,
  });

  @override
  final String subjectId;
  @override
  final String titleKo;
  final String subtitleKo;
  final SteadyPlanClassroom classroom;
  final GradeBand gradeBand;
  final List<StudyPlanCatalogUnit> Function() unitSource;

  List<StudyPlanCatalogUnit> get unitsInMapOrder => unitSource();

  @override
  List<StudyPlanCatalogUnit> catalog({
    required GradeBand gradeBand,
    required Set<String> clearedUnitIds,
    bool unlockAll = false,
  }) {
    return [
      for (final unit in unitsInMapOrder)
        StudyPlanCatalogUnit(
          subjectId: unit.subjectId,
          unitId: unit.unitId,
          title: unit.title,
          groupId: unit.groupId,
          groupTitle: unit.groupTitle,
          implemented: unit.implemented,
          unlocked: unlockAll || unit.unlocked,
          cleared: clearedUnitIds.contains(unit.unitId),
          isAdvanced: unit.isAdvanced,
        ),
    ];
  }
}

StudyPlanCatalogUnit _unit({
  required String subjectId,
  required String unitId,
  required String title,
  required String groupId,
  required String groupTitle,
}) {
  return StudyPlanCatalogUnit(
    subjectId: subjectId,
    unitId: unitId,
    title: title,
    groupId: groupId,
    groupTitle: groupTitle,
    implemented: true,
    unlocked: true,
    cleared: false,
    isAdvanced: false,
  );
}

List<StudyPlanCatalogUnit> _fromSocialUnits({
  required String subjectId,
  required List<SocialIntegratedArea> areas,
}) {
  return [
    for (final area in areas)
      for (final unit in area.units)
        _unit(
          subjectId: subjectId,
          unitId: unit.id,
          title: unit.title,
          groupId: area.id,
          groupTitle: area.title,
        ),
  ];
}

const kHistoryFoundationSubjectId = 'history.foundation';
const kHistoryStandardSubjectId = 'history.standard';
const kHistoryWorldSubjectId = 'history.world';
const kSocialIntegrated1SubjectId = 'social.integrated1';
const kSocialIntegrated2SubjectId = 'social.integrated2';

final List<SteadyPlanCourse> kSteadyPlanCourses = [
  SteadyPlanCourse(
    subjectId: kHistoryWorldSubjectId,
    titleKo: historyWorldLabelKo,
    subtitleKo: historyWorldMapSubtitle,
    classroom: SteadyPlanClassroom.history,
    gradeBand: GradeBand.middle,
    unitSource: () => _fromSocialUnits(
      subjectId: kHistoryWorldSubjectId,
      areas: historyWorldAreas,
    ),
  ),
  SteadyPlanCourse(
    subjectId: kHistoryFoundationSubjectId,
    titleKo: HistoryTree.foundation.titleKo,
    subtitleKo: '중3 한국사 · 맵 순서',
    classroom: SteadyPlanClassroom.history,
    gradeBand: GradeBand.middle,
    unitSource: () => [
      for (final zone in HistoryExam.zonesOf(HistoryTree.foundation))
        _unit(
          subjectId: kHistoryFoundationSubjectId,
          unitId: zone.id,
          title: zone.titleKo,
          groupId: zone.id,
          groupTitle: zone.subtitleKo,
        ),
    ],
  ),
  SteadyPlanCourse(
    subjectId: kHistoryStandardSubjectId,
    titleKo: HistoryTree.standard.titleKo,
    subtitleKo: '고1 한국사 · 맵 순서',
    classroom: SteadyPlanClassroom.history,
    gradeBand: GradeBand.high,
    unitSource: () => [
      for (final zone in HistoryExam.zonesOf(HistoryTree.standard))
        _unit(
          subjectId: kHistoryStandardSubjectId,
          unitId: zone.id,
          title: zone.titleKo,
          groupId: zone.id,
          groupTitle: zone.subtitleKo,
        ),
    ],
  ),
  SteadyPlanCourse(
    subjectId: kSocialIntegrated1SubjectId,
    titleKo: '통합사회1',
    subtitleKo: '2022 개정 통합사회 1권 · 맵 순서',
    classroom: SteadyPlanClassroom.social,
    gradeBand: GradeBand.high,
    unitSource: () => _fromSocialUnits(
      subjectId: kSocialIntegrated1SubjectId,
      areas: socialIntegrated1Areas,
    ),
  ),
  SteadyPlanCourse(
    subjectId: kSocialIntegrated2SubjectId,
    titleKo: '통합사회2',
    subtitleKo: '2022 개정 통합사회 2권 · 맵 순서',
    classroom: SteadyPlanClassroom.social,
    gradeBand: GradeBand.high,
    unitSource: () => _fromSocialUnits(
      subjectId: kSocialIntegrated2SubjectId,
      areas: socialIntegrated2Areas,
    ),
  ),
];

SteadyPlanCourse? steadyPlanCourseById(String subjectId) {
  for (final course in kSteadyPlanCourses) {
    if (course.subjectId == subjectId) return course;
  }
  return null;
}

List<SteadyPlanCourse> steadyPlanCoursesFor(SteadyPlanClassroom classroom) {
  return [
    for (final course in kSteadyPlanCourses)
      if (course.classroom == classroom) course,
  ];
}

String steadyPlanUnitTitle(String subjectId, String unitId) {
  final course = steadyPlanCourseById(subjectId);
  if (course == null) return unitId;
  for (final unit in course.unitsInMapOrder) {
    if (unit.unitId == unitId) return unit.title;
  }
  return unitId;
}

HistoryTree? historyTreeForSubject(String subjectId) {
  return switch (subjectId) {
    kHistoryFoundationSubjectId => HistoryTree.foundation,
    kHistoryStandardSubjectId => HistoryTree.standard,
    _ => null,
  };
}
