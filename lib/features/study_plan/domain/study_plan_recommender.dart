import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';

/// 진도에 맞춰 범위를 자동으로 고른다. 잠기거나 미구현·심화 칸은 넣지 않는다.
List<String> recommendStudyPlanUnits({
  required List<StudyPlanCatalogUnit> catalog,
  int maxCount = 12,
  int perGroupNew = 2,
  int perGroupReview = 2,
}) {
  if (maxCount <= 0) return const [];
  final groups = <String, List<StudyPlanCatalogUnit>>{};
  final groupOrder = <String>[];
  for (final unit in catalog) {
    if (!unit.implemented || !unit.unlocked || unit.isAdvanced) continue;
    final list = groups.putIfAbsent(unit.groupId, () {
      groupOrder.add(unit.groupId);
      return <StudyPlanCatalogUnit>[];
    });
    list.add(unit);
  }

  final picked = <String>[];
  final seen = <String>{};

  void addUnit(StudyPlanCatalogUnit unit) {
    if (picked.length >= maxCount) return;
    if (seen.add(unit.unitId)) picked.add(unit.unitId);
  }

  // 진도가 있는 그룹을 먼저, 그다음 아직 시작 전인 그룹, 마지막에 모두 끝낸 그룹.
  final started = <String>[];
  final fresh = <String>[];
  final done = <String>[];
  for (final id in groupOrder) {
    final units = groups[id]!;
    final anyCleared = units.any((u) => u.cleared);
    final allCleared = units.every((u) => u.cleared);
    if (allCleared) {
      done.add(id);
    } else if (anyCleared) {
      started.add(id);
    } else {
      fresh.add(id);
    }
  }

  for (final id in [...started, ...fresh, ...done]) {
    if (picked.length >= maxCount) break;
    final units = groups[id]!;
    final cleared = units.where((u) => u.cleared).toList();
    final open = units.where((u) => !u.cleared).toList();
    if (cleared.isNotEmpty && open.isNotEmpty) {
      final review = cleared.length <= perGroupReview
          ? cleared
          : cleared.sublist(cleared.length - perGroupReview);
      final next = open.take(perGroupNew);
      for (final unit in [...review, ...next]) {
        addUnit(unit);
      }
    } else if (open.isNotEmpty) {
      for (final unit in open.take(perGroupNew)) {
        addUnit(unit);
      }
    } else {
      final review = cleared.length <= perGroupReview
          ? cleared
          : cleared.sublist(cleared.length - perGroupReview);
      for (final unit in review) {
        addUnit(unit);
      }
    }
  }

  return picked;
}

/// 직접 추가할 수 있는 단원(구현됨·해금됨). 이미 고른 것은 제외.
List<StudyPlanCatalogUnit> selectableStudyPlanUnits({
  required List<StudyPlanCatalogUnit> catalog,
  required Set<String> alreadySelected,
  bool includeAdvanced = true,
}) {
  return catalog
      .where(
        (u) =>
            u.implemented &&
            u.unlocked &&
            !alreadySelected.contains(u.unitId) &&
            (includeAdvanced || !u.isAdvanced),
      )
      .toList();
}