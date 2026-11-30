import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/study_plan/data/math_study_plan_adapter.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

final studyPlanRepositoryProvider = Provider<StudyPlanRepository>(
  (ref) => StudyPlanRepository(ref.watch(sharedPreferencesProvider)),
);

final studyPlanRefreshProvider =
    NotifierProvider<StudyPlanRefreshNotifier, int>(
      StudyPlanRefreshNotifier.new,
    );

class StudyPlanRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

class StudyPlanRepository {
  StudyPlanRepository(this._prefs);

  final SharedPreferences _prefs;

  /// 레거시 단일 문서 또는 과목 맵의 수학 계획. 기존 게이트/홈을 깨지 않는다.
  StudyPlanDocument? load() {
    final loaded = loadFor(MathStudyPlanAdapter.subject) ?? _loadLegacy();
    return loaded == null ? null : sanitizeStudyPlan(loaded);
  }

  StudyPlanDocument? loadFor(String subjectId) {
    final fromMap = _loadMap()[subjectId];
    if (fromMap != null) return sanitizeStudyPlan(fromMap);
    if (subjectId == MathStudyPlanAdapter.subject) {
      final legacy = _loadLegacy();
      return legacy == null ? null : sanitizeStudyPlan(legacy);
    }
    return null;
  }

  List<StudyPlanDocument> loadAll() {
    final map = _loadMap();
    final legacy = _loadLegacy();
    if (legacy != null && !map.containsKey(legacy.subjectId)) {
      map[legacy.subjectId] = legacy;
    }
    return [for (final plan in map.values) sanitizeStudyPlan(plan)];
  }

  Future<void> save(StudyPlanDocument plan) async {
    plan = sanitizeStudyPlan(plan);
    final map = _loadMap();
    map[plan.subjectId] = plan;
    final encoded = <String, dynamic>{
      for (final entry in map.entries) entry.key: entry.value.toJson(),
    };
    await _prefs.setString(
      StorageKeys.studyPlansBySubject,
      jsonEncode(encoded),
    );
    if (plan.subjectId == MathStudyPlanAdapter.subject) {
      await _prefs.setString(StorageKeys.studyPlan, jsonEncode(plan.toJson()));
    }
  }

  StudyPlanDocument? _loadLegacy() {
    final raw = _prefs.getString(StorageKeys.studyPlan);
    return _decodePlan(raw);
  }

  Map<String, StudyPlanDocument> _loadMap() {
    final raw = _prefs.getString(StorageKeys.studyPlansBySubject);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, StudyPlanDocument>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! Map) continue;
        final plan = StudyPlanDocument.fromJson(
          Map<String, dynamic>.from(value),
        );
        out[entry.key.toString()] = plan;
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  StudyPlanDocument? _decodePlan(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return StudyPlanDocument.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }
}
