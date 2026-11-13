import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kCounselMaxMemories = 12;
const kCounselMaxPersistedTurns = 40;

final counselMemoryRepositoryProvider = Provider<CounselMemoryRepository>(
  (ref) => CounselMemoryRepository(ref.watch(sharedPreferencesProvider)),
);

/// 캐릭터별 기억 불릿 + 최근 대화. 사용자 삭제는 즉시 저장되고 다음 프롬프트에서 빠진다.
class CounselMemoryRepository {
  CounselMemoryRepository(this._prefs);

  final SharedPreferences _prefs;

  String _memKey(CounselCharacterId id) =>
      '${StorageKeys.counselMemoriesPrefix}${id.wireId}';

  String _chatKey(CounselCharacterId id) =>
      '${StorageKeys.counselChatPrefix}${id.wireId}';

  List<String> loadMemories(CounselCharacterId id) {
    final raw = _prefs.getString(_memKey(id));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<String>()
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveMemories(
    CounselCharacterId id,
    List<String> memories,
  ) async {
    final cleaned = memories
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(kCounselMaxMemories)
        .toList();
    await _prefs.setString(_memKey(id), jsonEncode(cleaned));
  }

  /// 삭제는 persist. 다음 generate는 이 목록만 본다.
  Future<List<String>> deleteMemoryAt(
    CounselCharacterId id,
    int index,
  ) async {
    final list = List<String>.from(loadMemories(id));
    if (index < 0 || index >= list.length) return list;
    list.removeAt(index);
    await saveMemories(id, list);
    return list;
  }

  Future<List<String>> addMemories(
    CounselCharacterId id,
    List<String> toAdd,
  ) async {
    final list = List<String>.from(loadMemories(id));
    final existing = list.map((s) => s.trim()).toSet();
    for (final raw in toAdd) {
      final line = raw.trim();
      if (line.isEmpty || existing.contains(line)) continue;
      list.add(line);
      existing.add(line);
    }
    while (list.length > kCounselMaxMemories) {
      list.removeAt(0);
    }
    await saveMemories(id, list);
    return list;
  }

  List<CounselChatTurn> loadTurns(CounselCharacterId id) {
    final raw = _prefs.getString(_chatKey(id));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => CounselChatTurn.fromJson(Map<String, dynamic>.from(m)))
          .whereType<CounselChatTurn>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveTurns(
    CounselCharacterId id,
    List<CounselChatTurn> turns,
  ) async {
    final capped = turns.length <= kCounselMaxPersistedTurns
        ? turns
        : turns.sublist(turns.length - kCounselMaxPersistedTurns);
    await _prefs.setString(
      _chatKey(id),
      jsonEncode(capped.map((t) => t.toJson()).toList()),
    );
  }

  Future<List<CounselChatTurn>> appendTurns(
    CounselCharacterId id,
    List<CounselChatTurn> extra,
  ) async {
    final next = [...loadTurns(id), ...extra];
    await saveTurns(id, next);
    return loadTurns(id);
  }
}
