import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_unit_diagnostic_fee.dart';
import 'package:shared_preferences/shared_preferences.dart';

final studyPlanUnitDiagnosticFeeRepositoryProvider =
    Provider<StudyPlanUnitDiagnosticFeeRepository>(
      (ref) => StudyPlanUnitDiagnosticFeeRepository(
        ref.watch(sharedPreferencesProvider),
      ),
    );

/// 과목별 단원 진단 무료 사용 여부.
/// [StorageKeys.studyPlanUnitDiagnosticFreeUsed]에 JSON 맵으로 저장하며
/// 계정 진도와 같은 [ProgressOwnership.progressKeys]로 격리한다.
class StudyPlanUnitDiagnosticFeeRepository implements StudyPlanUnitDiagnosticFeeStore {
  StudyPlanUnitDiagnosticFeeRepository(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool hasUsedFree(String subjectId) {
    if (subjectId.isEmpty) return false;
    return _load()[subjectId] == true;
  }

  @override
  Future<void> markFreeUsed(String subjectId) async {
    if (subjectId.isEmpty) return;
    final map = _load();
    if (map[subjectId] == true) return;
    map[subjectId] = true;
    await _prefs.setString(
      StorageKeys.studyPlanUnitDiagnosticFreeUsed,
      jsonEncode(map),
    );
  }

  Map<String, bool> _load() {
    final raw = _prefs.getString(StorageKeys.studyPlanUnitDiagnosticFreeUsed);
    if (raw == null || raw.isEmpty) return <String, bool>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, bool>{};
      final out = <String, bool>{};
      for (final entry in decoded.entries) {
        final key = entry.key.toString();
        if (key.isEmpty) continue;
        final value = entry.value;
        final used = value == true || value == 'true' || value == 1;
        if (used) out[key] = true;
      }
      return out;
    } catch (_) {
      return <String, bool>{};
    }
  }
}
