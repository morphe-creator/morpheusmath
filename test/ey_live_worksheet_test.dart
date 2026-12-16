import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_live_worksheet.dart';

void main() {
  test(
    'uses the live mechanics tree and keeps answer order and practice data',
    () {
      final specs = buildEyLiveWorksheetUnits();
      expect(
        specs.map((s) => s.id),
        MechEnergyCatalog.units.map((u) => u.topicId),
      );
      expect(eyLearningPassSubject.unitIds, MechEnergyCatalog.zoneIds);
      for (final spec in specs) {
        final unit = MechEnergyCatalog.units.singleWhere(
          (u) => u.topicId == spec.id,
        );
        expect(eyWorksheetPassUnitId(spec.id), isNotNull);
        expect(spec.summary, isNotEmpty);
        expect(spec.explanation, isNotEmpty);
        final items = [
          ...unit.conceptItems,
          ...unit.basicItems,
          ...unit.typeItems,
        ];
        final problems = [
          for (final s in spec.sources)
            for (var i = 0; i < s.capacity; i++) s.problemAt(i),
        ];
        expect(
          problems.map((p) => p.answerIndex),
          items.map((q) => q.correctIndex),
        );
        for (var i = 0; i < items.length; i++) {
          expect(
            problems[i].materials.length,
            (unit.figures.containsKey(items[i].figureId) ? 1 : 0) +
                items[i].choiceFigureIds.where(unit.figures.containsKey).length,
          );
        }
      }
    },
  );
}
