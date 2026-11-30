import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/lesson_completion_bus.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/entrance_exam/data/entrance_exam_repository.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_daily_mission_box.dart';
import 'package:morpheusmath/features/entrance_exam/domain/horong_mission_pools.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';

final horongDailyMissionRepositoryProvider =
    Provider<HorongDailyMissionRepository>((ref) {
  return HorongDailyMissionRepository(ref.watch(sharedPreferencesProvider));
});

class HorongDailyMissionRepository {
  HorongDailyMissionRepository(this._prefs);

  final SharedPreferences _prefs;

  HorongDailyMissionBox load({bool Function(String levelId)? isKnown}) {
    final raw = _prefs.getString(StorageKeys.horongDailyMissions);
    if (raw == null || raw.isEmpty) {
      return const HorongDailyMissionBox(dateKey: '');
    }
    try {
      return HorongDailyMissionBox.fromMap(
        jsonDecode(raw),
        isKnown: isKnown,
      );
    } on FormatException {
      return const HorongDailyMissionBox(dateKey: '');
    }
  }

  Future<void> save(HorongDailyMissionBox box) {
    return _prefs.setString(
      StorageKeys.horongDailyMissions,
      jsonEncode(box.toMap()),
    );
  }
}

class HorongDailyMissionController extends Notifier<HorongDailyMissionBox> {
  var _listening = false;

  @override
  HorongDailyMissionBox build() {
    if (!_listening) {
      _listening = true;
      LessonCompletionBus.addListener(_onLevelCompleted);
      ref.onDispose(() {
        LessonCompletionBus.removeListener(_onLevelCompleted);
        _listening = false;
      });
    }
    final saved = ref.watch(horongDailyMissionRepositoryProvider).load();
    // 첫 구독 때 오늘 판을 맞춘다. 풀 로딩은 비동기.
    Future<void>.microtask(refreshToday);
    return saved;
  }

  void _onLevelCompleted(String levelId) {
    markLevelDone(levelId);
  }

  Future<void> _persist(HorongDailyMissionBox next) async {
    if (next == state) return;
    state = next;
    await ref.read(horongDailyMissionRepositoryProvider).save(next);
  }

  Future<HorongDailyMissionBox> refreshToday({DateTime? now}) async {
    final day = now ?? DateTime.now();
    final entrance = ref.read(entranceExamControllerProvider);
    final grade = ref.read(learnerGradeRepositoryProvider).load();
    final pools = await loadHorongMissionPools(state: entrance, grade: grade);
    final known = _knownChecker(pools);
    final saved = ref.read(horongDailyMissionRepositoryProvider).load(
          isKnown: known,
        );
    final generated = generateHorongDailyMissionBox(
      state: entrance,
      day: day,
      pools: pools,
      knownIds: pools.knownIds,
      orbCount: saved.orbCount,
      orbAwardedOn: saved.orbAwardedOn,
      band: entranceBandFor(grade),
    );
    var next = mergeHorongDailyMissionBox(generated: generated, saved: saved);
    next = _reconcileMath(next, day);
    await _persist(next);
    return next;
  }

  bool Function(String levelId) _knownChecker(HorongMissionPools pools) {
    return (id) {
      if (id.isEmpty) return false;
      if (pools.knownIds.contains(id)) return true;
      if (findSkillLevel(id) != null) return true;
      return horongMissionIdIsKnown(id, pools: pools);
    };
  }

  HorongDailyMissionBox _reconcileMath(
    HorongDailyMissionBox box,
    DateTime day,
  ) {
    final scores = ref.read(trainingScoreRepositoryProvider);
    return reconcileHorongDailyMissions(
      box: box,
      day: day,
      playedAtOf: (id) => scores.getBestRecord(id)?.playedAt,
    );
  }

  Future<void> markSlotDone(HorongMissionKind kind) async {
    final next = state.markDone(kind.id);
    await _persist(next);
  }

  Future<void> markLevelDone(String levelId) async {
    if (levelId.isEmpty) return;
    if (state.dateKey != horongMissionDateKey(DateTime.now())) {
      await refreshToday();
    }
    var next = state;
    for (final slot in next.slots) {
      if (slot.levelId == levelId && !slot.done) {
        next = next.markDone(slot.id);
      }
    }
    await _persist(next);
  }
}

final horongDailyMissionControllerProvider =
    NotifierProvider<HorongDailyMissionController, HorongDailyMissionBox>(
  HorongDailyMissionController.new,
);

int horongMemoryOrbCountFromPrefs(SharedPreferences prefs) {
  return HorongDailyMissionRepository(prefs).load().orbCount;
}
