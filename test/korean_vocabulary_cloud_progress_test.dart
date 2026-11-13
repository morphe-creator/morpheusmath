import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_cloud_progress.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('별·학습·오답·즐겨찾기를 계정 전용 문서 형식으로 내보낸다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabStars: jsonEncode({'bundle-a': 3}),
      StorageKeys.koreanVocabLearned: jsonEncode(['word-a']),
      StorageKeys.koreanVocabWrong: jsonEncode([
        {'id': 'word-b', 'streak': 1},
      ]),
      StorageKeys.koreanVocabFavorites: jsonEncode(['word-c']),
      StorageKeys.koreanVocabWrongUpdatedAt: '2026-11-05T01:00:00Z',
      StorageKeys.koreanVocabFavoritesUpdatedAt: '2026-11-05T02:00:00Z',
    });
    final prefs = await SharedPreferences.getInstance();

    final data = KoreanVocabularyCloudProgress.export(prefs);

    expect(data['stars'], {'bundle-a': 3});
    expect(data['learnedIds'], ['word-a']);
    expect(data['wrongItems'], [
      {'id': 'word-b', 'streak': 1},
    ]);
    expect(data['favoriteIds'], ['word-c']);
    expect(data['wrongUpdatedAt'], '2026-11-05T01:00:00Z');
  });

  test('별은 높은 기록, 학습한 낱말은 합집합으로 복원한다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabStars: jsonEncode({'a': 3, 'b': 1}),
      StorageKeys.koreanVocabLearned: jsonEncode(['local']),
    });
    final prefs = await SharedPreferences.getInstance();

    await KoreanVocabularyCloudProgress.mergeRemote(prefs, {
      'stars': {'a': 1, 'b': 2, 'c': 3},
      'learnedIds': ['remote'],
    });

    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabStars)!), {
      'a': 3,
      'b': 2,
      'c': 3,
    });
    expect(
      jsonDecode(prefs.getString(StorageKeys.koreanVocabLearned)!),
      containsAll(['local', 'remote']),
    );
  });

  test('서버 오답·즐겨찾기가 더 최신이면 삭제를 포함해 서버 상태를 쓴다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabWrong: jsonEncode([
        {'id': 'old-wrong', 'streak': 0},
      ]),
      StorageKeys.koreanVocabFavorites: jsonEncode(['old-favorite']),
      StorageKeys.koreanVocabWrongUpdatedAt: '2026-11-05T01:00:00Z',
      StorageKeys.koreanVocabFavoritesUpdatedAt: '2026-11-05T01:00:00Z',
    });
    final prefs = await SharedPreferences.getInstance();

    await KoreanVocabularyCloudProgress.mergeRemote(prefs, {
      'wrongItems': <Object>[],
      'favoriteIds': ['new-favorite'],
      'wrongUpdatedAt': '2026-11-05T02:00:00Z',
      'favoritesUpdatedAt': '2026-11-05T02:00:00Z',
    });

    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabWrong)!), isEmpty);
    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabFavorites)!), [
      'new-favorite',
    ]);
  });

  test('기기 오답·즐겨찾기가 더 최신이면 오래된 서버 상태를 되살리지 않는다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabWrong: jsonEncode([
        {'id': 'local', 'streak': 2},
      ]),
      StorageKeys.koreanVocabFavorites: jsonEncode(['local']),
      StorageKeys.koreanVocabWrongUpdatedAt: '2026-11-05T03:00:00Z',
      StorageKeys.koreanVocabFavoritesUpdatedAt: '2026-11-05T03:00:00Z',
    });
    final prefs = await SharedPreferences.getInstance();

    await KoreanVocabularyCloudProgress.mergeRemote(prefs, {
      'wrongItems': [
        {'id': 'remote-old', 'streak': 0},
      ],
      'favoriteIds': ['remote-old'],
      'wrongUpdatedAt': '2026-11-05T02:00:00Z',
      'favoritesUpdatedAt': '2026-11-05T02:00:00Z',
    });

    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabWrong)!), [
      {'id': 'local', 'streak': 2},
    ]);
    expect(jsonDecode(prefs.getString(StorageKeys.koreanVocabFavorites)!), [
      'local',
    ]);
  });

  test('별 기록을 공개 진도 요약으로 변환한다', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.koreanVocabStars: jsonEncode({'a': 3, 'b': 2, 'c': 0}),
    });
    final prefs = await SharedPreferences.getInstance();

    final summary = KoreanVocabularyCloudProgress.summary(prefs);

    expect(summary.levelsCompleted, 3);
    expect(summary.bestAvgScore, 56);
    expect(summary.recentLevels.first, isA<RecentLevelEntry>());
    expect(summary.recentLevels.first.levelId, 'a');
    expect(summary.recentLevels.first.score, 100);
  });
}
