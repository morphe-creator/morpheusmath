import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_daily.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const field = 'philosophy';

  List<StagedReadingUnit> stageUnits(int stage) => [
        ...StagedReadingCatalog.regularUnits(field, stage),
        ...StagedReadingCatalog.exams(field, stage),
      ];

  bool Function(StagedReadingUnit) clearedSet(Iterable<StagedReadingUnit> units) {
    final ids = {for (final unit in units) unit.id};
    return (unit) => ids.contains(unit.id);
  }

  bool openAll(StagedReadingUnit unit) => true;

  group('placementFromStageDiagnostic', () {
    test('80% 이상이면 다음 단계로 천천히 간다', () {
      final got = StagedReadingAdaptivePlanner.placementFromStageDiagnostic(
        field: field,
        completedStage: 3,
        correct: 8,
        total: 10,
      );
      expect(got.startStage, 4);
      expect(got.pace, StagedReadingPace.steady);
    });

    test('60~80%면 다음 단계 앞부분을 촘촘히 본다', () {
      final got = StagedReadingAdaptivePlanner.placementFromStageDiagnostic(
        field: field,
        completedStage: 3,
        correct: 6,
        total: 10,
      );
      expect(got.startStage, 4);
      expect(got.pace, StagedReadingPace.denseFront);
    });

    test('60% 미만이면 같은 단계를 복습한다', () {
      final got = StagedReadingAdaptivePlanner.placementFromStageDiagnostic(
        field: field,
        completedStage: 3,
        correct: 5,
        total: 10,
      );
      expect(got.startStage, 3);
      expect(got.pace, StagedReadingPace.reviewSame);
      expect(got.studentPaceHint, contains('한 번 더'));
      expect(got.studentPaceHint, isNot(contains('reviewSame')));
    });

    test('마지막 단계에서는 더 올라가지 않는다', () {
      final got = StagedReadingAdaptivePlanner.placementFromStageDiagnostic(
        field: field,
        completedStage: 7,
        correct: 9,
        total: 10,
      );
      expect(got.startStage, 7);
      expect(StagedReadingAdaptivePlanner.nextStage(field, 7), isNull);
    });
  });

  group('stage diagnostic items', () {
    test('이미 쓴 문항은 제외하고 최대 10개를 고른다', () {
      final all = StagedReadingCatalog.diagnosticQuestions(
        field: field,
        stages: {2},
      );
      expect(all, isNotEmpty);
      final used = {all.first.id};
      final picked = StagedReadingAdaptivePlanner.stageDiagnosticItems(
        field: field,
        diagnosticStage: 2,
        usedIds: used,
      );
      expect(picked.length, lessThanOrEqualTo(10));
      expect(picked, isNot(isEmpty));
      expect(picked.map((q) => q.id), isNot(contains(all.first.id)));
      expect(picked.every((q) => q.diagnosticEligible), isTrue);
    });
  });

  group('daily planner', () {
    test('출발점이 없으면 입학시험을 안내한다', () {
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: null,
        isCleared: (_) => false,
        isOpen: openAll,
      );
      expect(pick.kind, StagedReadingDailyKind.needEntrance);
      expect(pick.studentMessage, isNot(contains('SR-')));
    });

    test('단계는 단원 12개와 통합 평가를 모두 마쳐야 끝난다', () {
      final units = stageUnits(2);
      final regular = StagedReadingCatalog.regularUnits(field, 2);
      final exams = StagedReadingCatalog.exams(field, 2);
      expect(regular.length, 12);
      expect(exams, isNotEmpty);
      expect(
        StagedReadingAdaptivePlanner.isStageComplete(
          field: field,
          stage: 2,
          isCleared: clearedSet(regular),
        ),
        isFalse,
      );
      expect(
        StagedReadingAdaptivePlanner.isStageComplete(
          field: field,
          stage: 2,
          isCleared: clearedSet(units),
        ),
        isTrue,
      );
    });

    test('단계를 모두 마치면 다음 단계 진단평가를 제안한다', () {
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 2,
          pace: StagedReadingPace.steady,
        ),
        isCleared: clearedSet(stageUnits(2)),
        isOpen: openAll,
      );
      expect(pick.kind, StagedReadingDailyKind.stageDiagnostic);
      expect(pick.completedStage, 2);
      expect(pick.diagnosticStage, 3);
      expect(pick.studentTitle, '다음 단계 진단평가');
      expect(pick.studentMessage, contains('2단계'));
      expect(pick.studentMessage, isNot(contains('philosophy')));
    });

    test('같은 단계 복습 중에는 진단을 바로 다시 내지 않는다', () {
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 2,
          pace: StagedReadingPace.reviewSame,
        ),
        isCleared: clearedSet(stageUnits(2)),
        isOpen: openAll,
        reviewsSincePlacement: 0,
      );
      expect(pick.kind, StagedReadingDailyKind.units);
      expect(pick.units, isNotEmpty);
      expect(pick.units.length, lessThanOrEqualTo(2));
    });

    test('복습을 두 번 하면 진단을 다시 제안한다', () {
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 2,
          pace: StagedReadingPace.reviewSame,
        ),
        isCleared: clearedSet(stageUnits(2)),
        isOpen: openAll,
        reviewsSincePlacement:
            StagedReadingAdaptive.reviewsBeforeRetryDiagnostic,
      );
      expect(pick.kind, StagedReadingDailyKind.stageDiagnostic);
    });

    test('진행 중이면 하루 1~2개 단원을 순서대로 제안한다', () {
      final regular = StagedReadingCatalog.regularUnits(field, 3);
      expect(regular.length, greaterThanOrEqualTo(3));
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 3,
          pace: StagedReadingPace.steady,
        ),
        isCleared: clearedSet(regular.take(1)),
        isOpen: openAll,
      );
      expect(pick.kind, StagedReadingDailyKind.units);
      expect(pick.units.length, 2);
      expect(pick.units[0].id, regular[1].id);
      expect(pick.units[1].id, regular[2].id);
    });

    test('복습 안내 단원이 있으면 오늘 제안에 먼저 넣는다', () {
      final lower = StagedReadingCatalog.regularUnits(field, 2).first;
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 3,
          pace: StagedReadingPace.steady,
        ),
        isCleared: (_) => false,
        isOpen: openAll,
        pendingCueUnitId: lower.id,
      );
      expect(pick.units.first.id, lower.id);
      expect(pick.units.length, 2);
    });

    test('같은 날 고정한 단원을 그대로 다시 제안한다', () {
      final regular = StagedReadingCatalog.regularUnits(field, 1);
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 1,
          pace: StagedReadingPace.steady,
        ),
        isCleared: (_) => false,
        isOpen: openAll,
        pinnedUnitIds: [regular[3].id],
      );
      expect(pick.units.map((u) => u.id), [regular[3].id]);
    });

    test('마지막 단계를 모두 마치면 다 읽었다는 안내를 한다', () {
      final pick = StagedReadingDailyPlanner.build(
        field: field,
        placement: const StagedReadingPlacement(
          field: field,
          startStage: 7,
          pace: StagedReadingPace.steady,
        ),
        isCleared: clearedSet(stageUnits(7)),
        isOpen: openAll,
      );
      expect(pick.kind, StagedReadingDailyKind.allDone);
    });
  });

  group('daily store', () {
    test('오늘 제안과 복습 횟수를 저장한다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime(2026, 11, 24);
      final placement = const StagedReadingPlacement(
        field: field,
        startStage: 3,
        pace: StagedReadingPace.reviewSame,
      );
      await StagedReadingPlacementStore.savePlacement(prefs, placement);
      expect(StagedReadingPlacementStore.reviewsSincePlacement(prefs), 0);
      await StagedReadingPlacementStore.recordStars(
        prefs,
        field: field,
        unitId: 'unit-a',
        stars: 2,
      );
      await StagedReadingPlacementStore.recordStars(
        prefs,
        field: field,
        unitId: 'unit-b',
        stars: 3,
      );
      expect(StagedReadingPlacementStore.reviewsSincePlacement(prefs), 2);

      await StagedReadingPlacementStore.saveDailyUnitIds(
        prefs,
        field: field,
        today: today,
        unitIds: const ['a', 'b'],
      );
      expect(
        StagedReadingPlacementStore.loadDailyUnitIds(
          prefs,
          field: field,
          today: today,
        ),
        ['a', 'b'],
      );
      expect(
        StagedReadingPlacementStore.loadDailyUnitIds(
          prefs,
          field: field,
          today: DateTime(2026, 11, 25),
        ),
        isEmpty,
      );
    });
  });
}
