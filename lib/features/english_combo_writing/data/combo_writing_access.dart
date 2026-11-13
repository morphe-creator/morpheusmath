import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_store.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';

/// 선수 연습 한 칸의 상태.
class ComboPrereqStatus {
  const ComboPrereqStatus({
    required this.levelId,
    required this.titleKo,
    required this.stars,
  });

  final String levelId;

  /// 예: 「31 조동사1」
  final String titleKo;
  final int stars;

  bool get met => stars >= 1;
}

/// 단계 하나를 열 때 필요한 것.
class ComboEntryPlan {
  const ComboEntryPlan({
    required this.prereqs,
    required this.cost,
    required this.bestStars,
    required this.bypassPrereq,
  });

  final List<ComboPrereqStatus> prereqs;

  /// 하늘(파란)별 입장료. 0이면 무료.
  final int cost;
  final int? bestStars;

  /// 선생님 도구·관리자 전체 해금이면 선수 잠금을 넘는다.
  final bool bypassPrereq;

  bool get unlocked => bypassPrereq || prereqs.every((p) => p.met);

  List<ComboPrereqStatus> get missing =>
      prereqs.where((p) => !p.met).toList(growable: false);
}

/// 입장료(W5): 1·2단계 무료, 이후 연습과 같이 하늘별 3([LessonStarPolicy]).
/// 그 단계 최고 별 3이면 재입장 무료. 선생님 도구가 이미 연 단계는 무료.
/// v1은 전용 이용권이 없다(W8).
int comboEntryCost({
  required ComboWritingLevel level,
  required int? bestStars,
  required bool teacherTools,
}) {
  return LessonStarPolicy.entryCost(
    chapterNumber: level.number,
    stage: LessonStage.practice,
    stageBestStars: bestStars ?? 0,
    treeUnlocked: false,
    alreadyOpened: bestStars != null,
    teacherTools: teacherTools,
  );
}

/// 영문법훈련소 연습(-P) 노드의 최고 별.
/// 본관 별 기록([LessonMasteryStore])을 먼저 보고, 별 기록 이전에 푼 사람은
/// 문법 점수 기록의 정답 수로 같은 공식을 적용한다.
int grammarPracticeStars({
  required String practiceLevelId,
  required LessonMasteryStore mastery,
  required GrammarScoreRepository scores,
}) {
  final fromMastery =
      mastery.bestStars(
        LessonTrack.enGrammar,
        lessonChapterKey(LessonTrack.enGrammar, practiceLevelId),
        LessonStage.practice,
      ) ??
      0;
  final record = scores.getAllBestRecords()[practiceLevelId];
  final fromScore = record == null
      ? 0
      : LessonStarPolicy.starsFromAccuracy(
          correct: record.correct,
          total: record.total,
        );
  return fromMastery > fromScore ? fromMastery : fromScore;
}

String grammarLevelTitle(String levelId) {
  for (final level in grammarBasicUnit1Levels) {
    if (level.id != levelId) continue;
    // 연습 노드 제목은 「31 연습문제」라 같은 단원의 개념 제목을 쓴다.
    final theoryId = levelId.endsWith('-P')
        ? '${levelId.substring(0, levelId.length - 2)}-T'
        : levelId;
    for (final t in grammarBasicUnit1Levels) {
      if (t.id == theoryId) return t.titleKo;
    }
    return level.titleKo;
  }
  return levelId;
}

ComboEntryPlan comboEntryPlan({
  required ComboWritingLevel level,
  required ComboWritingStore store,
  required LessonMasteryStore mastery,
  required GrammarScoreRepository scores,
}) {
  final best = store.bestStars(level.id);
  final teacher = mastery.teacherToolsActive;
  return ComboEntryPlan(
    prereqs: [
      for (final id in level.prereqLevelIds)
        ComboPrereqStatus(
          levelId: id,
          titleKo: grammarLevelTitle(id),
          stars: grammarPracticeStars(
            practiceLevelId: id,
            mastery: mastery,
            scores: scores,
          ),
        ),
    ],
    cost: comboEntryCost(level: level, bestStars: best, teacherTools: teacher),
    bestStars: best,
    bypassPrereq: teacher || scores.unlockAll,
  );
}
