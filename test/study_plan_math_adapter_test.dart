import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/data/math_study_plan_adapter.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_recommender.dart';

void main() {
  test('수학 자동추천은 구현·해금된 단원만 고르고, 진도 없으면 앞쪽 단원부터 담는다', () {
    const adapter = MathStudyPlanAdapter();
    final catalog = adapter.catalog(
      gradeBand: GradeBand.middle,
      clearedUnitIds: const {},
    );
    expect(catalog, isNotEmpty);
    final first = catalog.firstWhere((u) => u.implemented && !u.isAdvanced);
    expect(first.unlocked, isTrue);

    final recommended = recommendStudyPlanUnits(catalog: catalog);
    expect(recommended, isNotEmpty);
    final byId = {for (final unit in catalog) unit.unitId: unit};
    for (final id in recommended) {
      final unit = byId[id]!;
      expect(unit.implemented, isTrue);
      expect(unit.unlocked, isTrue);
      expect(unit.isAdvanced, isFalse);
    }
  });
}