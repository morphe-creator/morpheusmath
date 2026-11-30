import 'package:morpheusmath/features/staged_reading/data/staged_reading_adaptive.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

enum StagedReadingDailyKind {
  /// 국어 입학시험 결과가 아직 없어 출발 등급이 없다.
  needEntrance,

  /// 오늘 볼 단계별 훈련 단원 1~2개.
  units,

  /// 현재 단계를 모두 마치어 다음 단계 진단평가를 낸다.
  stageDiagnostic,

  /// 마지막 단계까지 마쳤다.
  allDone,
}

class StagedReadingDailyPick {
  const StagedReadingDailyPick({
    required this.kind,
    required this.field,
    required this.studentTitle,
    required this.studentMessage,
    this.units = const [],
    this.completedStage,
    this.diagnosticStage,
  });

  final StagedReadingDailyKind kind;
  final String field;
  final String studentTitle;
  final String studentMessage;
  final List<StagedReadingUnit> units;
  final int? completedStage;
  final int? diagnosticStage;

  bool get offersDiagnostic => kind == StagedReadingDailyKind.stageDiagnostic;
}

/// 저장된 출발 등급과 진도로 오늘의 단계별 훈련 제안(하루 1~2단원)을 고른다.
abstract final class StagedReadingDailyPlanner {
  static StagedReadingDailyPick build({
    required String field,
    required StagedReadingPlacement? placement,
    required bool Function(StagedReadingUnit unit) isCleared,
    required bool Function(StagedReadingUnit unit) isOpen,
    String? pendingCueUnitId,
    int reviewsSincePlacement = 0,
    List<String> pinnedUnitIds = const [],
  }) {
    if (placement == null || placement.field != field) {
      return StagedReadingDailyPick(
        kind: StagedReadingDailyKind.needEntrance,
        field: field,
        studentTitle: '오늘의 이야기',
        studentMessage: '국어 입학시험을 보면 오늘 볼 이야기가 열려요.',
      );
    }

    final complete = StagedReadingAdaptivePlanner.isStageComplete(
      field: field,
      stage: placement.startStage,
      isCleared: isCleared,
    );
    final next = StagedReadingAdaptivePlanner.nextStage(
      field,
      placement.startStage,
    );
    final reviewing = placement.pace == StagedReadingPace.reviewSame &&
        reviewsSincePlacement <
            StagedReadingAdaptive.reviewsBeforeRetryDiagnostic;

    if (complete && next == null && !reviewing) {
      return StagedReadingDailyPick(
        kind: StagedReadingDailyKind.allDone,
        field: field,
        studentTitle: '이야기를 다 읽었어요',
        studentMessage: '이 분야의 단계를 모두 마쳤어요.',
        completedStage: placement.startStage,
      );
    }

    if (complete && next != null && !reviewing) {
      return StagedReadingDailyPick(
        kind: StagedReadingDailyKind.stageDiagnostic,
        field: field,
        studentTitle: '다음 단계 진단평가',
        studentMessage:
            '${placement.startStage}단계를 다 읽었어요. 다음 등급을 정하는 짧은 평가예요.',
        completedStage: placement.startStage,
        diagnosticStage: next,
      );
    }

    var units = _resolvePinned(
      field: field,
      pinnedUnitIds: pinnedUnitIds,
      isCleared: isCleared,
      allowCleared: reviewing,
    );
    if (units.isEmpty) {
      units = _pickUnits(
        placement: placement,
        isCleared: isCleared,
        isOpen: isOpen,
        pendingCueUnitId: pendingCueUnitId,
        reviewing: reviewing,
      );
    }
    if (units.isEmpty && complete && next == null) {
      return StagedReadingDailyPick(
        kind: StagedReadingDailyKind.allDone,
        field: field,
        studentTitle: '이야기를 다 읽었어요',
        studentMessage: '이 분야의 단계를 모두 마쳤어요.',
        completedStage: placement.startStage,
      );
    }
    return StagedReadingDailyPick(
      kind: StagedReadingDailyKind.units,
      field: field,
      studentTitle: '오늘의 이야기',
      studentMessage: reviewing
          ? placement.studentPaceHint
          : '오늘 ${units.length}개의 이야기를 이어서 봐요.',
      units: units,
    );
  }

  static List<StagedReadingUnit> _resolvePinned({
    required String field,
    required List<String> pinnedUnitIds,
    required bool Function(StagedReadingUnit unit) isCleared,
    required bool allowCleared,
  }) {
    if (pinnedUnitIds.isEmpty) return const [];
    final units = <StagedReadingUnit>[];
    for (final id in pinnedUnitIds) {
      final unit = StagedReadingCatalog.byId(id);
      if (unit == null || unit.field != field) continue;
      if (!allowCleared && isCleared(unit)) continue;
      units.add(unit);
      if (units.length >= StagedReadingAdaptive.dailyUnitCount) break;
    }
    return units;
  }

  static List<StagedReadingUnit> _pickUnits({
    required StagedReadingPlacement placement,
    required bool Function(StagedReadingUnit unit) isCleared,
    required bool Function(StagedReadingUnit unit) isOpen,
    required String? pendingCueUnitId,
    required bool reviewing,
  }) {
    final picks = <StagedReadingUnit>[];
    final pending = pendingCueUnitId == null
        ? null
        : StagedReadingCatalog.byId(pendingCueUnitId);
    void add(StagedReadingUnit? unit) {
      if (unit == null || unit.field != placement.field) return;
      if (picks.any((item) => item.id == unit.id)) return;
      if (picks.length >= StagedReadingAdaptive.dailyUnitCount) return;
      picks.add(unit);
    }

    if (pending != null) add(pending);
    if (reviewing) {
      for (final unit in StagedReadingCatalog.regularUnits(
        placement.field,
        placement.startStage,
      )) {
        add(unit);
      }
      return picks;
    }

    for (final unit in _remaining(placement, isCleared)) {
      if (!isOpen(unit) && pending?.id != unit.id) {
        if (picks.isEmpty) add(unit);
        break;
      }
      add(unit);
    }
    return picks;
  }

  static List<StagedReadingUnit> _remaining(
    StagedReadingPlacement placement,
    bool Function(StagedReadingUnit unit) isCleared,
  ) {
    final regular = StagedReadingCatalog.regularUnits(
      placement.field,
      placement.startStage,
    );
    final exams = StagedReadingCatalog.exams(
      placement.field,
      placement.startStage,
    );
    var front = regular
        .where((unit) => unit.number >= placement.startUnitNumber)
        .toList();
    if (placement.pace == StagedReadingPace.denseFront) {
      final dense = front
          .where(
            (unit) =>
                unit.number <= StagedReadingAdaptive.denseFrontUnitCount &&
                !isCleared(unit),
          )
          .toList();
      final rest = front
          .where(
            (unit) =>
                unit.number > StagedReadingAdaptive.denseFrontUnitCount ||
                isCleared(unit),
          )
          .toList();
      front = [...dense, ...rest];
    }
    return [
      for (final unit in [...front, ...exams])
        if (!isCleared(unit)) unit,
    ];
  }
}
