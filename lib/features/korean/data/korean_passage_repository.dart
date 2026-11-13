import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final koreanPassageRepositoryProvider = Provider<KoreanPassageRepository>(
  (ref) => KoreanPassageRepository(ref.watch(sharedPreferencesProvider)),
);

class KoreanPassageRepository {
  KoreanPassageRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _maxSaved = 30;

  List<KoreanPassage> loadSaved() {
    final raw = _prefs.getString(StorageKeys.koreanSavedPassages);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list
          .map((e) => _fromJson(e as Map<String, dynamic>))
          .whereType<KoreanPassage>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<KoreanPassage> savePassage({
    required String text,
    required KoreanPassageKind passageKind,
    String? title,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) throw Exception('지문 내용이 비어 있습니다.');

    final id = 'ko_${DateTime.now().millisecondsSinceEpoch}';
    final autoTitle = title ??
        (trimmed.length > 28 ? '${trimmed.substring(0, 25)}...' : trimmed);

    final passage = KoreanPassage(
      id: id,
      title: autoTitle,
      text: trimmed,
      passageKind: passageKind,
    );

    final current = loadSaved();
    final dup = current.cast<KoreanPassage?>().firstWhere(
          (p) => p!.text.trim() == trimmed && p.passageKind == passageKind,
          orElse: () => null,
        );
    if (dup != null) {
      if (title != null && title.isNotEmpty && dup.title != title) {
        final updated = dup.copyWith(title: title);
        await updatePassage(updated);
        return updated;
      }
      return dup;
    }

    final next = [passage, ...current];
    if (next.length > _maxSaved) next.removeRange(_maxSaved, next.length);
    await _saveAll(next);
    return passage;
  }

  Future<void> updatePassage(KoreanPassage updated) async {
    final current = loadSaved();
    final idx = current.indexWhere((p) => p.id == updated.id);
    if (idx >= 0) {
      current[idx] = updated;
      await _saveAll(current);
    } else {
      await savePassage(
        text: updated.text,
        passageKind: updated.passageKind,
        title: updated.title,
      );
    }
  }

  Future<void> deletePassage(String id) async {
    final current = loadSaved();
    current.removeWhere((p) => p.id == id);
    await _saveAll(current);
  }

  Future<void> _saveAll(List<KoreanPassage> items) async {
    await _prefs.setString(
      StorageKeys.koreanSavedPassages,
      jsonEncode(items.map(_toJson).toList()),
    );
  }

  Map<String, dynamic> _toJson(KoreanPassage p) => {
        'id': p.id,
        'title': p.title,
        'text': p.text,
        'passageKind': p.passageKind.storageValue,
        'level': p.level,
        'aiProblemBanks': p.aiProblemBanks,
      };

  KoreanPassage? _fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final title = json['title'] as String?;
    final text = json['text'] as String?;
    if (id == null || title == null || text == null) return null;
    final banks = json['aiProblemBanks'];
    return KoreanPassage(
      id: id,
      title: title,
      text: text,
      passageKind: KoreanPassageKind.fromStorage(json['passageKind'] as String?),
      level: json['level'] as String? ?? 'user',
      aiProblemBanks: banks is Map ? Map<String, dynamic>.from(banks) : null,
    );
  }
}