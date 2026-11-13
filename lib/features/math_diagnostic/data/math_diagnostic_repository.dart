import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/services/settings_repository.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';

final mathDiagnosticRepositoryProvider =
    Provider<MathDiagnosticRepository>((ref) {
  return MathDiagnosticRepository(ref.watch(sharedPreferencesProvider));
});

class MathDiagnosticRepository {
  MathDiagnosticRepository(this._prefs);

  final SharedPreferences _prefs;

  MathDiagnosticStore load() {
    final raw = _prefs.getString(StorageKeys.mathDiagnostic);
    if (raw == null || raw.isEmpty) return const MathDiagnosticStore();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return _fromStorage(decoded);
      }
      if (decoded is Map) {
        return _fromStorage(decoded.map((k, v) => MapEntry(k.toString(), v)));
      }
    } catch (_) {
      return const MathDiagnosticStore();
    }
    return const MathDiagnosticStore();
  }

  Future<void> save(MathDiagnosticStore store) async {
    await _prefs.setString(
      StorageKeys.mathDiagnostic,
      jsonEncode(_toStorage(store)),
    );
  }

  Future<MathDiagnosticStore> recordRun(MathDiagnosticRun run) async {
    final next = appendDiagnosticRun(load(), run);
    await save(next);
    return next;
  }

  Future<MathDiagnosticStore> savePlan(MathAutoPlanState plan) async {
    final current = load();
    final next = MathDiagnosticStore(
      runs: current.runs,
      plan: plan,
      hasUsedFreeDiagnostic: current.hasUsedFreeDiagnostic,
    );
    await save(next);
    return next;
  }
}

Map<String, dynamic> _toStorage(MathDiagnosticStore store) {
  return {
    'version': 1,
    'results': store.runs.map((e) => e.toJson()).toList(),
    'plan': store.plan.toJson(),
    'hasUsedFreeDiagnostic': store.hasUsedFreeDiagnostic,
  };
}

MathDiagnosticStore _fromStorage(Map<String, dynamic> json) {
  final withAlias = Map<String, dynamic>.from(json);
  if (withAlias['runs'] == null && withAlias['results'] != null) {
    withAlias['runs'] = withAlias['results'];
  }
  return MathDiagnosticStore.fromJson(withAlias);
}
