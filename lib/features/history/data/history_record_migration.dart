import 'dart:convert';

import 'package:morpheusmath/features/social/data/school_record_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 중등 611 범위 개편(2026-10)에 맞춘 한 번만 도는 기록 정리.
///
/// 611-02·611-03은 주제가 바뀌었다(동학·대한 제국 → 양요·강화도 조약).
/// 그래서 두 차시의 학습 기록만 지운다. 단원 별(`HST2-u101`)은 611 세 차시가
/// 함께 쓰는 값이라 그대로 둔다.
class HistoryRecordMigration {
  HistoryRecordMigration._();

  static const doneKey = 'history_h2_611_rescope_v1';

  static const clearedStageIds = {
    'HST2-611-02',
    'HST2-611-02-T',
    'HST2-611-02-P',
    'HST2-611-03',
    'HST2-611-03-T',
    'HST2-611-03-P',
  };

  static Future<void> runIfNeeded(SharedPreferences prefs) async {
    if (prefs.getBool(doneKey) ?? false) return;
    final raw = prefs.getString(SchoolRecordRepository.storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw);
        if (data is Map && data['history'] is Map) {
          final history = Map<String, dynamic>.from(data['history'] as Map)
            ..removeWhere((key, _) => clearedStageIds.contains(key));
          final next = Map<String, dynamic>.from(data)..['history'] = history;
          await prefs.setString(
            SchoolRecordRepository.storageKey,
            jsonEncode(next),
          );
        }
      } catch (_) {
        // 깨진 기록은 건드리지 않는다.
      }
    }
    await prefs.setBool(doneKey, true);
  }
}
