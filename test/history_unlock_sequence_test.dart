import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const first = 'HST2-322-01-T';
  const firstPractice = 'HST2-322-01-P';
  const second = 'HST2-322-02-T';
  const secondPractice = 'HST2-322-02-P';
  const third = 'HST2-322-03-T';

  test('같은 주제의 개념·연습만 별 기록 키를 공유하고 다음 주제와는 나눈다', () {
    expect(
      HistoryForest.byId(first)?.unitIndex,
      HistoryForest.byId(second)?.unitIndex,
    );
    expect(
      lessonChapterKey(LessonTrack.history, first),
      lessonChapterKey(LessonTrack.history, firstPractice),
    );
    expect(
      lessonChapterKey(LessonTrack.history, first),
      isNot(lessonChapterKey(LessonTrack.history, second)),
    );
    expect(lessonChapterKey(LessonTrack.history, first), 'HST2-322-01');
    expect(lessonChapterKey(LessonTrack.history, second), 'HST2-322-02');
  });

  test('한 주제의 개념·연습을 끝내도 같은 대단원의 다음 주제는 열리지 않는다', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final store = LessonMasteryStore(prefs);

    await store.recordBest(
      track: LessonTrack.history,
      chapterKey: lessonChapterKey(LessonTrack.history, first),
      stage: LessonStage.concept,
      stars: 3,
    );
    await store.recordBest(
      track: LessonTrack.history,
      chapterKey: lessonChapterKey(LessonTrack.history, firstPractice),
      stage: LessonStage.practice,
      stars: 3,
    );

    final zone = HistoryForest.zones.firstWhere(
      (item) => item.levels.any((level) => level.id == first),
    );
    final levels = [
      for (final level in zone.levels)
        if (level.id.startsWith('HST2-322-')) level,
    ];
    expect(levels.map((level) => level.id), containsAll(<String>[
      first,
      firstPractice,
      second,
      secondPractice,
      third,
    ]));

    bool isCleared(int index) {
      final level = levels[index];
      final stars = store.bestStars(
        LessonTrack.history,
        lessonChapterKey(LessonTrack.history, level.id),
        level.isPractice ? LessonStage.practice : LessonStage.concept,
      );
      return stars != null && stars >= 2;
    }

    bool isUnlocked(String id) {
      final index = levels.indexWhere((level) => level.id == id);
      if (index <= 0) return index == 0;
      return ContentProgression.isUnlockedSkippingInactive(
        index: index,
        length: levels.length,
        unlockAll: false,
        isActive: (i) => levels[i].playable,
        isCleared: isCleared,
      );
    }

    expect(isCleared(levels.indexWhere((level) => level.id == first)), isTrue);
    expect(
      isCleared(levels.indexWhere((level) => level.id == firstPractice)),
      isTrue,
    );
    expect(isCleared(levels.indexWhere((level) => level.id == second)), isFalse);
    expect(
      isCleared(levels.indexWhere((level) => level.id == secondPractice)),
      isFalse,
    );
    // 다음 주제의 개념만 순차로 열리고, 그 주제까지 끝난 것처럼 열리거나 클리어되면 안 된다.
    expect(isUnlocked(first), isTrue);
    expect(isUnlocked(firstPractice), isTrue);
    expect(isUnlocked(second), isTrue);
    expect(isUnlocked(secondPractice), isFalse);
    expect(isUnlocked(third), isFalse);
  });
}