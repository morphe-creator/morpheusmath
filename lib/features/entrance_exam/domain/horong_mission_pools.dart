import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/horong_mission/domain/daily_subject_mission_bank.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_math_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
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
    var units = collectEntranceMathUnits(
      tabs: entranceMathTabsFor(grade: step.grade, semester: step.semester),
    );
    if (units.isEmpty) {
      units = collectEntranceMathUnits(
        tabs: entranceMathTabsFor(grade: step.grade),
      );
    }
    math.addAll([
      for (final u in units)
        HorongMissionUnit(
          levelId: u.levelId,
          titleKo: u.titleKo,
          subject: EntranceSubject.math,
        ),
    ]);
  }

  final vocab = <HorongMissionUnit>[];
  final nonfiction = <HorongMissionUnit>[];
  if (diagnosed.contains(EntranceSubject.korean)) {
    final koreanGrade =
        state.statusOf(EntranceSubject.korean).result?.startStep.grade ??
        grade ??
        LearnerGradeChoice.none;
    vocab.addAll(await _vocabUnits(koreanGrade, vocabLoader));
    nonfiction.addAll([
      for (final unit in NonfictionCatalog.missionUnits)
        HorongMissionUnit(
          levelId: unit.id,
          titleKo: unit.displayTitle,
          subject: EntranceSubject.korean,
        ),
    ]);
  }

  return HorongMissionPools(
    math: math,
    vocab: vocab,
    nonfiction: nonfiction,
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

Future<List<HorongMissionUnit>> _vocabUnits(
  LearnerGradeChoice grade,
  EntranceKoreanVocabLoader? vocabLoader,
) async {
  final range = entranceKoreanVocabRangeFor(grade);
  if (range == EntranceKoreanVocabRange.annex12) {
    return [
      for (final level in AnnexGrade12Vocab.levels)
        if (level.inQuestionPool)
          HorongMissionUnit(
            levelId: level.id,
            titleKo: level.title,
            subject: EntranceSubject.korean,
          ),
    ];
  }
  if (range == EntranceKoreanVocabRange.grade34) {
    return [
      for (final level in Grade34Vocab.levels)
        if (level.inQuestionPool)
          HorongMissionUnit(
            levelId: level.id,
            titleKo: level.title,
            subject: EntranceSubject.korean,
          ),
    ];
  }
  final bands = entranceKoreanTrainingBandsFor(grade);
  if (bands.isEmpty) return const [];
  final loader =
      vocabLoader ??
      (bs) async {
        final out = <KoreanVocabularyTrainingEntry>[];
        for (final band in bs) {
          out.addAll(await KoreanVocabularyTrainingRepository.forBand(band));
        }
        return out;
      };
  try {
    final entries = KoreanVocabularyTrainingRepository.uniqueWords(
      await loader(bands),
    );
    return [
      for (final e in entries)
        HorongMissionUnit(
          levelId: e.id,
          titleKo: e.word,
          subject: EntranceSubject.korean,
        ),
    ];
  } catch (_) {
    return const [];
  }
}

bool horongMissionIdIsKnown(String levelId, {HorongMissionPools? pools}) {
  if (levelId.isEmpty) return false;
  if (pools != null) return pools.knownIds.contains(levelId);
  if (NonfictionCatalog.byId(levelId) != null) return true;
  if (AnnexGrade12Vocab.levels.any((l) => l.id == levelId)) return true;
  if (Grade34Vocab.levels.any((l) => l.id == levelId)) return true;
  return false;
}
