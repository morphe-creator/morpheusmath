import 'dart:convert';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 입학시험 국어 비문학(초등·중등)에 나온 단계별 훈련 문항 ID.
/// 본 학습 퀴즈에서 같은 문항이 다시 나오지 않게 한다.
abstract final class StagedReadingDiagnosticHistory {
  static Set<String> load(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.stagedReadingDiagnosticUsedV1);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return {
        for (final item in decoded)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      };
    } catch (_) {
      return <String>{};
    }
  }

  static Future<void> record(
    SharedPreferences prefs,
    Iterable<String> ids,
  ) async {
    final all = load(prefs);
    var changed = false;
    for (final id in ids) {
      final trimmed = id.trim();
      if (trimmed.startsWith('SR-') && all.add(trimmed)) changed = true;
    }
    if (!changed) return;
    final saved = all.toList()..sort();
    await prefs.setString(
      StorageKeys.stagedReadingDiagnosticUsedV1,
      jsonEncode(saved),
    );
  }

  static bool isUsed(SharedPreferences prefs, String questionId) =>
      load(prefs).contains(questionId);
}
