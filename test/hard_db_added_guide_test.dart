import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';

void main() {
  test('h1-set, h1-prop, h1-fn added types have guides and keep coaching', () {
    for (final unit in ['h1-set', 'h1-prop', 'h1-fn']) {
      final ladder = ElemAdvancedRegistry.forUnit(unit)!;
      for (final step in ladder.steps) {
        final plans = ElemAdvancedStudyCatalog.plans(unit, step);
        if (plans == null) continue;
        expect(plans.length, step.typeTitles.length, reason: unit);
        expect(plans.every((p) => p.guide.isNotEmpty), isTrue, reason: unit + ' lv ' + step.level.number.toString());
        for (final p in plans.skip(unit == 'h1-prop' ? 3 : 3)) {
          if (p.slots.first >= 3) {
            expect(p.coaching, isNotNull, reason: unit);
          }
        }
      }
    }
  });
}
