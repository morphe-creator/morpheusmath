import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryEpisodeProgress {
  const MemoryEpisodeProgress({
    this.opened = false,
    this.completed = false,
    this.beatIndex,
  });

  final bool opened;
  final bool completed;
  final int? beatIndex;

  MemoryEpisodeProgress copyWith({
    bool? opened,
    bool? completed,
    int? beatIndex,
  }) {
    return MemoryEpisodeProgress(
      opened: opened ?? this.opened,
      completed: completed ?? this.completed,
      beatIndex: beatIndex ?? this.beatIndex,
    );
  }

  Map<String, Object?> toJson() => {
    'opened': opened,
    'completed': completed,
    if (beatIndex != null) 'beatIndex': beatIndex,
  };

  static MemoryEpisodeProgress fromJson(Map<String, Object?> raw) {
    return MemoryEpisodeProgress(
      opened: raw['opened'] == true,
      completed: raw['completed'] == true,
      beatIndex: raw['beatIndex'] is int ? raw['beatIndex'] as int : null,
    );
  }
}

class MemoryProgressStore {
  MemoryProgressStore(this._prefs);

  final SharedPreferences _prefs;

  Map<String, MemoryEpisodeProgress> load() {
    final raw = _prefs.getString(StorageKeys.memoryArchiveProgressV1);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, MemoryEpisodeProgress>{};
      for (final e in decoded.entries) {
        final value = e.value;
        if (value is Map) {
          out[e.key.toString()] = MemoryEpisodeProgress.fromJson(
            value.map((k, v) => MapEntry(k.toString(), v)),
          );
        }
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  MemoryEpisodeProgress of(String episodeId) =>
      load()[episodeId] ?? const MemoryEpisodeProgress();

  Future<void> save(Map<String, MemoryEpisodeProgress> all) async {
    await _prefs.setString(
      StorageKeys.memoryArchiveProgressV1,
      jsonEncode({
        for (final e in all.entries) e.key: e.value.toJson(),
      }),
    );
  }

  Future<void> markOpened(String episodeId) async {
    final all = load();
    final prev = all[episodeId] ?? const MemoryEpisodeProgress();
    all[episodeId] = prev.copyWith(opened: true);
    await save(all);
  }

  Future<void> markCompleted(String episodeId, {int? beatIndex}) async {
    final all = load();
    final prev = all[episodeId] ?? const MemoryEpisodeProgress();
    all[episodeId] = prev.copyWith(
      opened: true,
      completed: true,
      beatIndex: beatIndex,
    );
    await save(all);
  }
}
