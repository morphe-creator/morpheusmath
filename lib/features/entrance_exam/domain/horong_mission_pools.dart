import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_bank.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_new_lab_math_adapter.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';

/// 런타임 트리·은행에서 오늘 풀을 모은다. 없는 ID는 넣지 않는다.
Future<HorongMissionPools> loadHorongMissionPools({
  required EntranceExamState state,
  LearnerGradeChoice? grade,
  EntranceKoreanVocabLoader? vocabLoader,
}) async {
  final diagnosed = state.unlockedDailySubjects.toSet();
  final math = <HorongMissionUnit>[];
  if (diagnosed.contains(EntranceSubject.math)) {
    final step =
        state.statusOf(EntranceSubject.math).result?.startStep ??
        EntranceStartStep(grade: grade ?? LearnerGradeChoice.none);
    final result = state.statusOf(EntranceSubject.math).result;
    final scope = [
      if (result?.firstMissionLevelId case final id?) id,
      for (final item in result?.itemScores ?? const <EntranceMathItemScore>[])
        item.levelId,
    ].map(entranceHighMathSubjectOfLevel).whereType<ElemHighSubject>().where((s) => s.grade == entranceNewLabGradeOf(step.grade)).firstOrNull;
    final g = entranceNewLabGradeOf(step.grade);
    if (g == 12 && scope == null) {
      math.add(const HorongMissionUnit(
        levelId: 'mission-highMathScope', titleKo: '고3 선택과목 선택',
        subject: EntranceSubject.math,
      ));
    } else if (g != null) {
      final units = entranceNewLabUnitsFor(
        grade: step.grade, semester: step.semester, subject: scope,
      );
      math.addAll([
        for (final u in units)
          HorongMissionUnit(
            levelId: entranceNewLabLevelId(g, u.id),
            titleKo: u.title,
            subject: EntranceSubject.math,
          ),
      ]);
    }
  }
  final hasGrade = grade != null && grade != LearnerGradeChoice.none;
  final korean = hasGrade && diagnosed.contains(EntranceSubject.korean);
  final vocab = <HorongMissionUnit>[
    if (korean) const HorongMissionUnit(levelId: 'mission-koreanVocab', titleKo: '학년별 어휘', subject: EntranceSubject.korean),
  ];
  final nonfiction = <HorongMissionUnit>[
    if (korean) const HorongMissionUnit(levelId: 'mission-koreanNonfiction', titleKo: '학년별 비문학', subject: EntranceSubject.korean),
  ];
  return HorongMissionPools(
    math: math,
    vocab: vocab,
    nonfiction: nonfiction,
    english: diagnosed.contains(EntranceSubject.english) && hasGrade
        ? [const HorongMissionUnit(levelId: 'mission-englishVocab', titleKo: '영어 어휘', subject: EntranceSubject.english), if (grade!.isElementary) const HorongMissionUnit(levelId: 'mission-englishReading', titleKo: '학년별 영어 독해', subject: EntranceSubject.english)]
        : const [],
    science: [
      for (final u in subjectMissionUnits(grade, EntranceSubject.science))
        u.descriptor,
    ],
    social: [
      for (final u in subjectMissionUnits(grade, EntranceSubject.social))
        u.descriptor,
    ],
  );
}

bool horongMissionIdIsKnown(String levelId, {HorongMissionPools? pools}) {
  if (levelId.isEmpty) return false;
  if (pools != null) return pools.knownIds.contains(levelId);
  if (NonfictionCatalog.byId(levelId) != null) return true;
  if (AnnexGrade12Vocab.levels.any((l) => l.id == levelId)) return true;
  if (Grade34Vocab.levels.any((l) => l.id == levelId)) return true;
  return false;
}
