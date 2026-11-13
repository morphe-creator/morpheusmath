import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class KoreanElementaryTopicProgress {
  const KoreanElementaryTopicProgress({
    this.conceptStep = 0,
    this.practiceStep = 0,
    this.conceptCompleted = false,
    this.practiceCompleted = false,
  });

  final int conceptStep;
  final int practiceStep;
  final bool conceptCompleted;
  final bool practiceCompleted;

  factory KoreanElementaryTopicProgress.fromJson(Map<String, dynamic> json) {
    return KoreanElementaryTopicProgress(
      conceptStep: (json['conceptStep'] as num?)?.toInt() ?? 0,
      practiceStep: (json['practiceStep'] as num?)?.toInt() ?? 0,
      conceptCompleted: json['conceptCompleted'] == true,
      practiceCompleted: json['practiceCompleted'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'conceptStep': conceptStep,
    'practiceStep': practiceStep,
    'conceptCompleted': conceptCompleted,
    'practiceCompleted': practiceCompleted,
  };
}

class KoreanElementaryProgressRepository {
  KoreanElementaryProgressRepository(this._prefs);

  static const _key = 'korean_elementary_topic_progress';
  final SharedPreferences _prefs;

  Map<String, dynamic> _read() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  KoreanElementaryTopicProgress read({
    required String ageId,
    required String topicId,
  }) {
    final value = _read()['$ageId:$topicId'];
    return value is Map<String, dynamic>
        ? KoreanElementaryTopicProgress.fromJson(value)
        : const KoreanElementaryTopicProgress();
  }

  Future<void> save({
    required String ageId,
    required String topicId,
    required KoreanElementaryTopicProgress progress,
  }) async {
    final all = _read();
    all['$ageId:$topicId'] = progress.toJson();
    await _prefs.setString(_key, jsonEncode(all));
  }
}
