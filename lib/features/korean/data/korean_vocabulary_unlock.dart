import 'dart:convert';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_cloud_progress.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_stars.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 국어 어휘학습소 학년별 트리 이용권 가격(만능별)과 저장 키.
extension KoreanVocabularyBandPass on KoreanVocabularyTrainingBand {
  int get treePassRedCost => switch (this) {
    KoreanVocabularyTrainingBand.elementary5to6 =>
      StarEconomy.koreanVocabularyElementaryTreeRedCost,
    KoreanVocabularyTrainingBand.middle1 =>
      StarEconomy.koreanVocabularyMiddle1TreeRedCost,
    KoreanVocabularyTrainingBand.middle2 =>
      StarEconomy.koreanVocabularyMiddle2TreeRedCost,
    KoreanVocabularyTrainingBand.middle3 =>
      StarEconomy.koreanVocabularyMiddle3TreeRedCost,
    KoreanVocabularyTrainingBand.high1 =>
      StarEconomy.koreanVocabularyHigh1TreeRedCost,
    KoreanVocabularyTrainingBand.high2 =>
      StarEconomy.koreanVocabularyHigh2TreeRedCost,
    KoreanVocabularyTrainingBand.high3 =>
      StarEconomy.koreanVocabularyHigh3TreeRedCost,
  };

  String get treePassStorageKey => switch (this) {
    KoreanVocabularyTrainingBand.elementary5to6 =>
      StorageKeys.koreanVocabTreeElementaryOwned,
    KoreanVocabularyTrainingBand.middle1 =>
      StorageKeys.koreanVocabTreeMiddle1Owned,
    KoreanVocabularyTrainingBand.middle2 =>
      StorageKeys.koreanVocabTreeMiddle2Owned,
    KoreanVocabularyTrainingBand.middle3 =>
      StorageKeys.koreanVocabTreeMiddle3Owned,
    KoreanVocabularyTrainingBand.high1 => StorageKeys.koreanVocabTreeHigh1Owned,
    KoreanVocabularyTrainingBand.high2 => StorageKeys.koreanVocabTreeHigh2Owned,
    KoreanVocabularyTrainingBand.high3 => StorageKeys.koreanVocabTreeHigh3Owned,
  };
}

/// 국어 어휘 묶음의 순차 해금.
///
/// 각 초성이 한 가지다. 가지마다 처음 [StarEconomy.freeLessonChapterCount]개 묶음은
/// 처음부터 열려 있고(파란별도 들지 않는다), 그다음 묶음은 바로 앞 묶음에서
/// 별 2개 이상을 얻어야 열린다(다른 트리 학습과 같은 기준,
/// [LessonStarPolicy.canEnterNextConcept]).
/// 이미 푼 묶음, 만능별로 직접 연 묶음, 숙제로 온 묶음, 관리자는 늘 열려 있다.
abstract final class KoreanVocabularyUnlock {
  KoreanVocabularyUnlock._();

  static int get openUnitCount => StarEconomy.freeLessonChapterCount;

  /// 앞 묶음을 풀지 않아도 처음부터 열려 있는 번호인지.
  static bool isFreeUnit(KoreanVocabularyTreeUnit unit) =>
      unit.index <= openUnitCount;

  static String _stageId(
    KoreanVocabularyTrainingBand band,
    String initial,
    int index,
  ) => '${KoreanVocabularyHomework.prefix}:${band.name}:$initial:$index';

  /// 별 기록이 있으면(0별 포함) 풀어 본 묶음이다. 이미 공부한 묶음은 계속 열어 둔다.
  static bool isCleared(Map<String, int> stars, String stageId) =>
      stars.containsKey(stageId);

  /// 다음 묶음이 열리는 기준: 이 묶음에서 별 2개 이상.
  static bool isPassed(Map<String, int> stars, String stageId) {
    final earned = stars[stageId];
    return earned != null && LessonStarPolicy.canEnterNextConcept(earned);
  }

  static bool isUnitOpen({
    required KoreanVocabularyTrainingBand band,
    required KoreanVocabularyTreeUnit unit,
    required Map<String, int> stars,
    required Set<String> directUnlocks,
    bool unlockAll = false,
    bool passOwned = false,
  }) {
    if (unlockAll) return true;
    // 학년 트리 이용권(통합사회와 같은 구조): 이 학년의 모든 묶음이 순서 없이 열린다.
    if (passOwned) return true;
    if (isFreeUnit(unit)) return true;
    final id = _stageId(band, unit.initial, unit.index);
    if (directUnlocks.contains(id)) return true;
    if (isCleared(stars, id)) return true;
    if (ContentProgression.homeworkAllows(id)) return true;
    return isPassed(stars, _stageId(band, unit.initial, unit.index - 1));
  }

  /// 잠긴 묶음을 만능별로 바로 여는 값. 학년 트리 이용권 가격을 기준으로 한다.
  static int directUnlockCost(
    KoreanVocabularyTrainingBand band,
    int unitCountInBand,
  ) => ContentProgression.directUnlockCost(
    wholeTreeCost: band.treePassRedCost,
    activeContentCount: unitCountInBand,
  );

  /// 화면을 열 때 한 번 부르는 정리 작업. 되풀이해도 결과가 같다.
  ///
  /// 1. 마지막 칸이 앞 칸에 합쳐진 초성은, 없어진 칸의 별·직접 해금 기록을 앞 칸으로 옮긴다.
  /// 2. 순차 해금을 넣기 전에 공부한 사용자는 가지마다 가장 뒤에 공부한 묶음까지
  ///    직접 해금 목록에 넣어 열어 둔다. 이 작업은 한 번만 한다.
  static Future<void> migrate(
    SharedPreferences prefs,
    Iterable<KoreanVocabularyTrainingEntry> entries,
  ) async {
    final list = entries.toList(growable: false);
    if (list.isEmpty) return;
    await _moveMergedTailProgress(prefs, list);
    await _openStudiedUnits(prefs, list);
  }

  static Future<void> _moveMergedTailProgress(
    SharedPreferences prefs,
    List<KoreanVocabularyTrainingEntry> list,
  ) async {
    final stars = KoreanVocabularyStars.decode(
      prefs.getString(StorageKeys.koreanVocabStars),
    );
    final direct = ContentProgression.directUnlockIds(prefs);
    var starsChanged = false;
    var directChanged = false;
    for (final band in KoreanVocabularyTrainingBand.values) {
      final tails = KoreanVocabularyTrainingRepository.mergedTails(
        list.where((entry) => entry.band == band),
      );
      for (final tail in tails) {
        final oldId = _stageId(band, tail.initial, tail.removedIndex);
        final newId = _stageId(band, tail.initial, tail.targetIndex);
        final oldStars = stars.remove(oldId);
        if (oldStars != null) {
          starsChanged = true;
          final previous = stars[newId];
          if (previous == null || oldStars > previous) stars[newId] = oldStars;
        }
        if (direct.remove(oldId)) {
          directChanged = true;
          direct.add(newId);
        }
      }
    }
    if (starsChanged) {
      await prefs.setString(StorageKeys.koreanVocabStars, jsonEncode(stars));
      KoreanVocabularyCloudProgress.notifyChanged();
    }
    if (directChanged) {
      await prefs.setStringList(
        StorageKeys.directContentUnlocksV1,
        direct.toList(growable: false),
      );
    }
  }

  static Future<void> _openStudiedUnits(
    SharedPreferences prefs,
    List<KoreanVocabularyTrainingEntry> list,
  ) async {
    if (prefs.getBool(StorageKeys.koreanVocabSequentialMigratedV1) ?? false) {
      return;
    }
    final stars = KoreanVocabularyStars.decode(
      prefs.getString(StorageKeys.koreanVocabStars),
    );
    final learned = KoreanVocabularyStudyRecord(prefs).learnedIds().toSet();
    final toOpen = <String>[];
    for (final band in KoreanVocabularyTrainingBand.values) {
      final units = KoreanVocabularyTrainingRepository.treeUnits(
        list.where((entry) => entry.band == band),
      );
      final byInitial = <String, List<KoreanVocabularyTreeUnit>>{};
      for (final unit in units) {
        byInitial.putIfAbsent(unit.initial, () => []).add(unit);
      }
      for (final branch in byInitial.values) {
        var furthest = 0;
        for (final unit in branch) {
          final id = _stageId(band, unit.initial, unit.index);
          final studied =
              stars.containsKey(id) ||
              unit.entries.any((entry) => learned.contains(entry.id));
          if (studied && unit.index > furthest) furthest = unit.index;
        }
        for (final unit in branch) {
          if (unit.index <= furthest && !isFreeUnit(unit)) {
            toOpen.add(_stageId(band, unit.initial, unit.index));
          }
        }
      }
    }
    if (toOpen.isNotEmpty) {
      await ContentProgression.addDirectUnlocks(prefs, toOpen);
    }
    await prefs.setBool(StorageKeys.koreanVocabSequentialMigratedV1, true);
  }
}
