import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_unlock_key_migration.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String first;
  late String second;
  late int unit;

  setUp(() {
    first = 'HST2-322-01';
    second = 'HST2-322-02';
    unit = HistoryForest.byId('HST2-322-01-T')!.unitIndex;
  });

  Future<(LessonMasteryStore, SharedPreferences)> storeWithOld() async {
    final oldConcept = LessonMasteryStore.key(
      LessonTrack.history,
      'HST2-u$unit',
      LessonStage.concept,
    );
    final oldPractice = LessonMasteryStore.key(
      LessonTrack.history,
      'HST2-u$unit',
      LessonStage.practice,
    );
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.lessonBestStarsV1: jsonEncode(<String, int>{
        oldConcept: 3,
        oldPractice: 2,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    return (LessonMasteryStore(prefs), prefs);
  }

  test('옛 u키는 그 대단원의 첫 주제에만 옮겨지고 원래 기록은 남는다', () async {
    expect(
      HistoryUnlockKeyMigration.topicIdsInUnit('HST2', unit).take(2).toList(),
      [first, second],
    );
    final (store, prefs) = await storeWithOld();
    await HistoryUnlockKeyMigration.runIfNeeded(prefs);

    expect(store.bestStars(LessonTrack.history, first, LessonStage.concept), 3);
    expect(store.bestStars(LessonTrack.history, first, LessonStage.practice), 2);
    expect(store.bestStars(LessonTrack.history, second, LessonStage.concept), isNull);
    expect(store.bestStars(LessonTrack.history, second, LessonStage.practice), isNull);
    expect(
      store.bestStars(LessonTrack.history, 'HST2-u$unit', LessonStage.concept),
      3,
    );
    expect(
      store.bestStars(LessonTrack.history, 'HST2-u$unit', LessonStage.practice),
      2,
    );
    expect(prefs.getBool(StorageKeys.historyUnlockTopicKeyMigrated), isTrue);
  });

  test('이미 새 키가 있는 첫 주제에는 뒤 주제로 별을 옮기지 않고, 두 번 실행해도 같다', () async {
    final (store, prefs) = await storeWithOld();
    await store.recordBest(
      track: LessonTrack.history,
      chapterKey: first,
      stage: LessonStage.concept,
      stars: 1,
    );
    await store.recordBest(
      track: LessonTrack.history,
      chapterKey: first,
      stage: LessonStage.practice,
      stars: 1,
    );
    await HistoryUnlockKeyMigration.runIfNeeded(prefs);
    expect(store.bestStars(LessonTrack.history, first, LessonStage.concept), 1);
    expect(store.bestStars(LessonTrack.history, second, LessonStage.concept), isNull);

    await HistoryUnlockKeyMigration.runIfNeeded(prefs);
    expect(store.bestStars(LessonTrack.history, second, LessonStage.concept), isNull);
    expect(store.bestStars(LessonTrack.history, first, LessonStage.concept), 1);
  });
}