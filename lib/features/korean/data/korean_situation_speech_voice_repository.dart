import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final koreanSituationSpeechVoiceRepositoryProvider =
    Provider<KoreanSituationSpeechVoiceRepository>((ref) {
  return KoreanSituationSpeechVoiceRepository(ref.watch(sharedPreferencesProvider));
});

class KoreanSituationSpeechVoiceRepository {
  KoreanSituationSpeechVoiceRepository(this._prefs);

  final SharedPreferences _prefs;

  Map<String, String> loadAll() {
    final raw = _prefs.getString(StorageKeys.koreanSituationSpeechVoicePaths);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return decoded.map<String, String>(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
    } catch (_) {
      return {};
    }
  }

  String? pathFor(String questionId, {String kind = 'prompt'}) =>
      loadAll()['$questionId:$kind'];

  Future<void> save(String questionId, String path, {String kind = 'prompt'}) async {
    final values = loadAll()..['$questionId:$kind'] = path;
    await _prefs.setString(
      StorageKeys.koreanSituationSpeechVoicePaths,
      jsonEncode(values),
    );
  }

  Future<void> remove(String questionId, {String kind = 'prompt'}) async {
    final values = loadAll()..remove('$questionId:$kind');
    if (values.isEmpty) {
      await _prefs.remove(StorageKeys.koreanSituationSpeechVoicePaths);
    } else {
      await _prefs.setString(
        StorageKeys.koreanSituationSpeechVoicePaths,
        jsonEncode(values),
      );
    }
  }
}
