import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_cloud_progress.dart';

/// 국어 어휘 묶음의 최고 성취 별.
///
/// 문법·사회 학습소와 같은 3·2·1·0 기준을 쓰되, 하늘 별 지갑과 입장 요금과는
/// 키를 나누어 둔다. 기록이 없으면 null이고, 0은 풀어 보고 별을 못 딴 상태다.
class KoreanVocabularyStars {
  static Future<Map<String, int>> readAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return decode(prefs.getString(StorageKeys.koreanVocabStars));
    } catch (error, stackTrace) {
      debugPrint('KoreanVocabularyStars: $error\n$stackTrace');
      return {};
    }
  }

  static Map<String, int> decode(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, int>{};
      for (final entry in decoded.entries) {
        final stars = (entry.value as num?)?.toInt();
        if (stars == null) continue;
        out[entry.key.toString()] = stars.clamp(0, 3);
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  /// 연습 정답률로 별을 매긴다. 나중에 덜 맞아도 더 높은 기록은 남긴다.
  static Future<int> recordPractice({
    required String stageId,
    required int correct,
    required int total,
  }) async {
    final stars = LessonStarPolicy.starsFromAccuracy(
      correct: correct,
      total: total,
    );
    if (stageId.isEmpty) return stars;
    try {
      final prefs = await SharedPreferences.getInstance();
      final all = decode(prefs.getString(StorageKeys.koreanVocabStars));
      final previous = all[stageId];
      if (previous == null || stars > previous) {
        all[stageId] = stars;
        await prefs.setString(StorageKeys.koreanVocabStars, jsonEncode(all));
        KoreanVocabularyCloudProgress.notifyChanged();
      }
    } catch (error, stackTrace) {
      debugPrint('KoreanVocabularyStars: $error\n$stackTrace');
    }
    return stars;
  }
}
