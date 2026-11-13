import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 예전 대단원 키(HST2-u62)에 쌓인 별 기록을 주제 id 키로 한 번만 옮긴다.
///
/// 한 u키는 그 대단원에서 새 키가 아직 없는 첫 주제에만 대응한다.
/// 원래 u키 기록은 지우지 않는다.
class HistoryUnlockKeyMigration {
  HistoryUnlockKeyMigration._();

  static const doneKey = StorageKeys.historyUnlockTopicKeyMigrated;

  static final _oldPattern = RegExp(
    r'^(history)\|(HST[12])-u(\d+)\|(concept|practice)$',
  );

  static Future<void> runIfNeeded(SharedPreferences prefs) async {
    if (prefs.getBool(doneKey) ?? false) return;
    await migrate(LessonMasteryStore(prefs));
    await prefs.setBool(doneKey, true);
  }

  static Future<void> migrate(LessonMasteryStore store) async {
    final scores = store.snapshot();
    final jobs = <_Job>[];
    for (final entry in scores.entries) {
      final match = _oldPattern.firstMatch(entry.key);
      if (match == null) continue;
      final tree = match.group(2)!;
      final unit = int.parse(match.group(3)!);
      final stage = match.group(4) == 'practice'
          ? LessonStage.practice
          : LessonStage.concept;
      jobs.add(
        _Job(
          tree: tree,
          unit: unit,
          stage: stage,
          stars: entry.value,
        ),
      );
    }
    for (final job in jobs) {
      final topicId = firstUnmigratedTopic(
        tree: job.tree,
        unit: job.unit,
        stage: job.stage,
        store: store,
      );
      if (topicId == null) continue;
      await store.recordBest(
        track: LessonTrack.history,
        chapterKey: topicId,
        stage: job.stage,
        stars: job.stars,
      );
    }
  }

  /// 그 대단원의 첫 주제에만 대응한다. 이미 새 키가 있으면 뒤 주제로 옮기지 않는다.
  static String? firstUnmigratedTopic({
    required String tree,
    required int unit,
    required LessonStage stage,
    required LessonMasteryStore store,
  }) {
    final topics = topicIdsInUnit(tree, unit);
    if (topics.isEmpty) return null;
    final first = topics.first;
    if (store.bestStars(LessonTrack.history, first, stage) != null) {
      return null;
    }
    return first;
  }

  static List<String> topicIdsInUnit(String tree, int unit) {
    final prefix = '$tree-';
    final out = <String>[];
    for (final level in HistoryForest.allLevels) {
      if (!level.id.startsWith(prefix)) continue;
      if (level.unitIndex != unit) continue;
      final topicId = HistoryForest.topicIdOf(level.id);
      if (topicId.isEmpty || out.contains(topicId)) continue;
      out.add(topicId);
    }
    return out;
  }
}

class _Job {
  const _Job({
    required this.tree,
    required this.unit,
    required this.stage,
    required this.stars,
  });

  final String tree;
  final int unit;
  final LessonStage stage;
  final int stars;
}