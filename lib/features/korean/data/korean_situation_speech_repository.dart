import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_situation_speech.dart';
import 'package:shared_preferences/shared_preferences.dart';

final koreanSituationSpeechRepositoryProvider =
    Provider<KoreanSituationSpeechRepository>((ref) {
  return KoreanSituationSpeechRepository(ref.watch(sharedPreferencesProvider));
});

/// 기본 대본과 부모가 수정한 대본을 분리해 저장한다.
class KoreanSituationSpeechRepository {
  KoreanSituationSpeechRepository(this._prefs);

  final SharedPreferences _prefs;

  Map<String, KoreanSituationSpeechQuestion> loadOverrides() {
    final raw = _prefs.getString(StorageKeys.koreanSituationSpeechOverrides);
    if (raw == null || raw.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final result = <String, KoreanSituationSpeechQuestion>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map) {
          final question = KoreanSituationSpeechQuestion.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
          if (question.id.isNotEmpty) result[entry.key.toString()] = question;
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveOverride(KoreanSituationSpeechQuestion question) async {
    final values = loadOverrides();
    values[question.id] = question;
    await _prefs.setString(
      StorageKeys.koreanSituationSpeechOverrides,
      jsonEncode(values.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }

  Future<void> removeOverride(String id) async {
    final values = loadOverrides()..remove(id);
    if (values.isEmpty) {
      await _prefs.remove(StorageKeys.koreanSituationSpeechOverrides);
    } else {
      await _prefs.setString(
        StorageKeys.koreanSituationSpeechOverrides,
        jsonEncode(values.map((key, value) => MapEntry(key, value.toJson()))),
      );
    }
  }
}
