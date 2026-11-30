import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';

/// 입장 요금과 그 챕터 키.
class LessonEntryPlan {
  const LessonEntryPlan({
    required this.chapterNumber,
    required this.chapterKey,
    required this.cost,
  });

  /// 1부터. 1과 2는 무료.
  final int chapterNumber;

  /// 같은 챕터의 개념·연습이 면제를 공유하는 키.
  final String chapterKey;
  final int cost;
}

LessonEntryPlan lessonEntryPlan({
  required LessonMasteryStore store,
  required LessonTrack track,
  required String levelId,
  required LessonStage stage,
}) {
  final chapterNumber = lessonChapterNumber(track, levelId);
  final chapterKey = lessonChapterKey(track, levelId);
  final recorded = store.bestStars(track, chapterKey, stage);
  final best = recorded ?? 0;
  return LessonEntryPlan(
    chapterNumber: chapterNumber,
    chapterKey: chapterKey,
    cost: LessonStarPolicy.entryCost(
      chapterNumber: chapterNumber,
      stage: stage,
      stageBestStars: best,
      treeUnlocked: track == LessonTrack.enGrammar
          ? store.ownsEnglishTree(_englishTreeForLevel(levelId))
          : store.ownsSocialTree(track, levelId: levelId),
      alreadyOpened: recorded != null,
      teacherTools: store.teacherToolsActive,
    ),
  );
}

GrammarMapTab _englishTreeForLevel(String levelId) {
  for (final tab in GrammarMapTab.values) {
    final end = tab.endLevelId;
    if (end.isEmpty) return tab;
    final all = grammarBasicUnit1Levels;
    final start = tab.startIndex(all);
    final finish = tab.endIndexInclusive(all);
    final index = all.indexWhere((level) => level.id == levelId);
    if (index >= start && index <= finish) return tab;
  }
  return GrammarMapTab.sentenceCore;
}

int lessonChapterNumber(LessonTrack track, String levelId) {
  return switch (track) {
    LessonTrack.socialInt1 => socialIntegrated1ById(levelId)?.number ?? 1,
    LessonTrack.socialInt2 => socialIntegrated2ById(levelId)?.number ?? 1,
    LessonTrack.enGrammar => _englishChapter(levelId),
    LessonTrack.history => _historyChapter(levelId),
    LessonTrack.koreanGrammar => _koreanChapter(levelId),
    LessonTrack.historyWorld => historyWorldById(levelId)?.number ?? 1,
    LessonTrack.nonfiction => NonfictionCatalog.chapterNumber(levelId),
    LessonTrack.stagedReading => StagedReadingCatalog.chapterNumberForId(
      levelId,
    ),
  };
}

String lessonChapterKey(LessonTrack track, String levelId) {
  return switch (track) {
    LessonTrack.socialInt1 ||
    LessonTrack.socialInt2 ||
    LessonTrack.historyWorld ||
    LessonTrack.nonfiction => levelId,
    LessonTrack.stagedReading => StagedReadingCatalog.chapterKeyForId(levelId),
    LessonTrack.enGrammar => 'u${_englishUnitIndex(levelId) ?? 0}',
    LessonTrack.history => _historyChapterKey(levelId),
    LessonTrack.koreanGrammar => 'u${_koreanChapter(levelId)}',
  };
}

/// 요금이 0이면 바로 통과. 하늘 별이 모자라면 false.
Future<bool> chargeLessonEntry({
  required LessonMasteryStore store,
  required GamificationRepository wallet,
  required LessonTrack track,
  required String levelId,
  required LessonStage stage,
  required StarLedgerCategory category,
  required String labelKo,
  int? costOverride,
}) async {
  final plan = lessonEntryPlan(
    store: store,
    track: track,
    levelId: levelId,
    stage: stage,
  );
  final cost = costOverride ?? plan.cost;
  if (cost <= 0) return true;
  return wallet.spendStars(
    StarKind.blue,
    cost,
    category: category,
    labelKo: labelKo,
    contentId: levelId,
  );
}

int? _englishUnitIndex(String levelId) {
  for (final level in grammarBasicUnit1Levels) {
    if (level.id == levelId) return level.unitIndex;
  }
  return null;
}

int _englishChapter(String levelId) {
  final unit = _englishUnitIndex(levelId);
  if (unit == null) return 1;
  final all = grammarBasicUnit1Levels;
  final tree = _englishTreeForLevel(levelId);
  final units = <int>[];
  for (final level in tree.slice(all)) {
    if (!units.contains(level.unitIndex)) units.add(level.unitIndex);
  }
  final local = units.indexOf(unit);
  return local < 0 ? 1 : local + 1;
}

int _koreanChapter(String levelId) {
  final unit = KoreanGrammarForest.byId(levelId)?.unitIndex ?? 1;
  if (unit < 1) return 1;
  return unit;
}

String _historyTree(String levelId) {
  if (levelId.startsWith('HST1-')) return 'HST1';
  if (levelId.startsWith('HST2-')) return 'HST2';
  return '';
}

final Map<String, Map<int, int>> _historyChapterByTree = () {
  final trees = <String, Map<int, int>>{};
  for (final level in HistoryForest.allLevels) {
    final tree = _historyTree(level.id);
    final chapters = trees.putIfAbsent(tree, () => {});
    chapters.putIfAbsent(level.unitIndex, () => chapters.length + 1);
  }
  return trees;
}();

int _historyChapter(String levelId) {
  final level = HistoryForest.byId(levelId);
  if (level == null) return 1;
  final chapters = _historyChapterByTree[_historyTree(levelId)];
  return chapters?[level.unitIndex] ?? 1;
}

String _historyChapterKey(String levelId) {
  // 같은 주제의 개념(-T)·연습(-P)만 기록을 공유한다.
  // 예전에는 대단원(unitIndex) 키를 써서, 한 주제를 끝내면
  // 같은 대단원의 다른 노드까지 클리어·해금으로 보였습니다.
  return HistoryForest.topicIdOf(levelId);
}
