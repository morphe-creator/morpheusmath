import 'package:morpheusmath/core/constants/star_economy.dart';

/// 개념 정리 · 연습 · 실전 중 어디를 여는지.
enum LessonStage { concept, practice, exam }

/// 하늘 별이 빠지는 학습 트랙.
/// [historyWorld]는 중등 세계사(HST3-) 트리. [stagedReading]는 비문학 훈련소 단계별 훈련.
/// 새 값은 항상 맨 끝에 붙인다.
enum LessonTrack {
  socialInt2,
  socialInt1,
  enGrammar,
  history,
  koreanGrammar,
  historyWorld,
  nonfiction,
  stagedReading,
}

/// 성취 별과 입장 요금. 화면과 저장소를 타지 않는다.
abstract final class LessonStarPolicy {
  /// 개념문제·실전문제. 만점 3, 오답 1개마다 1개씩 줄어 0에서 멈춘다.
  static int starsFromWrongs(int wrongs) {
    if (wrongs <= 0) return 3;
    if (wrongs >= 3) return 0;
    return 3 - wrongs;
  }

  /// 연습문제. 100%는 3, 90% 이상은 2, 80% 이상은 1, 그 미만은 0.
  static int starsFromAccuracy({required int correct, required int total}) {
    if (total <= 0 || correct <= 0) return 0;
    if (correct >= total) return 3;
    final scaled = correct * 100;
    if (scaled >= total * 90) return 2;
    if (scaled >= total * 80) return 1;
    return 0;
  }

  /// 연습문제로 가려면 개념문제 별 2개 이상.
  static bool canEnterPractice(int conceptStars) => conceptStars >= 2;

  /// 실전문제로 가려면 연습 별 2개 이상(정답률 90% 이상).
  static bool canEnterExam(int practiceStars) => practiceStars >= 2;

  /// 다음 개념으로 가려면 실전 별 2개 이상.
  static bool canEnterNextConcept(int examStars) => examStars >= 2;

  /// 1·2챕터는 0. 실전은 0. 그 단계의 최고 별이 3이면 다시 열 때도 0.
  /// 트리를 샀으면 0. 선생님 구독(관리자 포함)이 이미 열어 본 단계를 다시 열면 0.
  /// 그 외 개념 정리는 하늘 별 9, 연습은 하늘 별 3.
  static int entryCost({
    required int chapterNumber,
    required LessonStage stage,
    required int stageBestStars,
    required bool treeUnlocked,
    bool alreadyOpened = false,
    bool teacherTools = false,
  }) {
    if (treeUnlocked) return 0;
    if (teacherTools && alreadyOpened) return 0;
    if (chapterNumber <= StarEconomy.freeLessonChapterCount) return 0;
    if (stageBestStars >= 3) return 0;
    return switch (stage) {
      LessonStage.concept => StarEconomy.blueConceptEntryCost,
      LessonStage.practice => StarEconomy.bluePracticeEntryCost,
      LessonStage.exam => 0,
    };
  }
}
