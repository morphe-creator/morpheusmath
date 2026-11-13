import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  int cost({required bool teacher, required bool opened}) =>
      LessonStarPolicy.entryCost(
        chapterNumber: 5,
        stage: LessonStage.concept,
        stageBestStars: 1,
        treeUnlocked: false,
        alreadyOpened: opened,
        teacherTools: teacher,
      );

  test('구독 선생님이 이미 연 단원을 다시 열면 무료', () {
    expect(cost(teacher: true, opened: true), 0);
  });

  test('구독 선생님도 처음 여는 단원은 요금', () {
    expect(
      cost(teacher: true, opened: false),
      StarEconomy.blueConceptEntryCost,
    );
  });

  test('구독이 없으면 다시 열어도 요금 그대로', () {
    expect(
      cost(teacher: false, opened: true),
      StarEconomy.blueConceptEntryCost,
    );
  });

  Future<int> planCost(
    Map<String, Object> prefsInit, {
    required bool opened,
  }) async {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(prefsInit);
    final store = LessonMasteryStore(await SharedPreferences.getInstance());
    const id = 'INT1-10'; // 10단원(유료 구간)
    if (opened) {
      await store.recordBest(
        track: LessonTrack.socialInt1,
        chapterKey: lessonChapterKey(LessonTrack.socialInt1, id),
        stage: LessonStage.practice,
        stars: 0,
      );
    }
    return lessonEntryPlan(
      store: store,
      track: LessonTrack.socialInt1,
      levelId: id,
      stage: LessonStage.practice,
    ).cost;
  }

  test('lessonEntryPlan: 구독 선생님은 연 적 있는 단계만 무료', () async {
    final sub = {StorageKeys.teacherSubActive: true};
    expect(await planCost(sub, opened: true), 0);
    expect(
      await planCost(sub, opened: false),
      StarEconomy.bluePracticeEntryCost,
    );
    expect(await planCost({}, opened: true), StarEconomy.bluePracticeEntryCost);
  });
}
