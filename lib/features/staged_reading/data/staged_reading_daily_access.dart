import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 화면에서 오늘의 단계별 훈련 제안을 읽는다.
StagedReadingDailyPick stagedReadingDailyPickFor({
  required String field,
  required SharedPreferences prefs,
  required LessonMasteryStore store,
  DateTime? today,
  bool usePinned = false,
}) {
  final now = today ?? DateTime.now();
  final placement = StagedReadingPlacementStore.loadPlacement(
    prefs,
    field: field,
  );
  final cueId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
  final startId = placement?.startUnit()?.id;
  final pinned = usePinned
      ? StagedReadingPlacementStore.loadDailyUnitIds(
          prefs,
          field: field,
          today: now,
        )
      : const <String>[];
  return StagedReadingDailyPlanner.build(
    field: field,
    placement: placement,
    isCleared: (unit) => StagedReadingProgress.isCleared(store, unit),
    isOpen: (unit) => StagedReadingProgress.unitUnlocked(
      store,
      unit,
      adaptiveCueUnitId: cueId,
      placementStartUnitId: startId,
    ),
    pendingCueUnitId: cueId,
    reviewsSincePlacement:
        StagedReadingPlacementStore.reviewsSincePlacement(prefs),
    pinnedUnitIds: pinned,
  );
}

Future<StagedReadingDailyPick> stagedReadingDailyPickAndPin({
  required String field,
  required SharedPreferences prefs,
  required LessonMasteryStore store,
  DateTime? today,
}) async {
  final now = today ?? DateTime.now();
  final pick = stagedReadingDailyPickFor(
    field: field,
    prefs: prefs,
    store: store,
    today: now,
    usePinned: true,
  );
  if (pick.kind == StagedReadingDailyKind.units) {
    await StagedReadingPlacementStore.saveDailyUnitIds(
      prefs,
      field: field,
      today: now,
      unitIds: [for (final unit in pick.units) unit.id],
    );
  }
  return pick;
}
