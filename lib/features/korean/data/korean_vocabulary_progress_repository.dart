import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class KoreanVocabularyProgress {
  const KoreanVocabularyProgress({
    this.streak = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.mastered = false,
  });

  factory KoreanVocabularyProgress.fromJson(Map<String, dynamic> json) {
    return KoreanVocabularyProgress(
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      wrongCount: (json['wrongCount'] as num?)?.toInt() ?? 0,
      mastered: json['mastered'] == true,
    );
  }

  final int streak;
  final int correctCount;
  final int wrongCount;
  final bool mastered;

  Map<String, dynamic> toJson() => {
        'streak': streak,
        'correctCount': correctCount,
        'wrongCount': wrongCount,
        'mastered': mastered,
      };
}

class KoreanVocabularyProgressRepository {
  KoreanVocabularyProgressRepository(this._prefs);

  static const _storageKey = 'korean_foundation_vocabulary_progress_v1';

  final SharedPreferences _prefs;

  Map<String, KoreanVocabularyProgress> _readAll() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is Map)
            entry.key.toString(): KoreanVocabularyProgress.fromJson(
              Map<String, dynamic>.from(entry.value as Map),
            ),
      };
    } catch (_) {
      return {};
    }
  }

  Map<String, KoreanVocabularyProgress> readAll() => _readAll();

  Future<void> record({required String id, required bool correct}) async {
    final all = _readAll();
    final previous = all[id] ?? const KoreanVocabularyProgress();
    final nextStreak = correct ? previous.streak + 1 : 0;
    all[id] = KoreanVocabularyProgress(
      streak: nextStreak,
      correctCount: previous.correctCount + (correct ? 1 : 0),
      wrongCount: previous.wrongCount + (correct ? 0 : 1),
      mastered: previous.mastered || nextStreak >= 3,
    );
    await _prefs.setString(
      _storageKey,
      jsonEncode(all.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }
}
