import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/science_neutralization.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_home_screen.dart';
import 'high_int_science_test_utils.dart';

void main() {
  test('the particle model conserves charge for all slider combinations', () {
    for (var acid = 0; acid <= 8; acid++) {
      for (var base = 0; base <= 8; base++) {
        final r = neutralize(acid, base);
        expect(r.hydrogen + r.sodium, r.hydroxide + r.chloride);
        expect(r.hydrogen + r.water, acid);
        expect(r.hydroxide + r.water, base);
      }
    }
    final r = neutralize(4, 3);
    expect(
      [r.hydrogen, r.hydroxide, r.sodium, r.chloride, r.water],
      [1, 0, 3, 4, 3],
    );
  });

  for (final size in [const Size(915, 540), const Size(430, 690)]) {
    testWidgets('science home opens actual bundled SCI2-08 lab at $size', (
      tester,
    ) async {
      addTearDown(() => resetView(tester));
      final env = await HighIntSciTestEnv.create();
      final scale = fixedScaleModel();
      addTearDown(scale.dispose);
      await env.pump(
        tester,
        HighIntScienceHomeScreen(initialGrade: 2, textScaleModel: scale),
        size: size,
      );
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('science-txt-entry')));
        await tester.pump(const Duration(milliseconds: 450));
        for (
          var i = 0;
          i < 50 &&
              find
                  .byKey(const ValueKey('science-txt-list-2'))
                  .evaluate()
                  .isEmpty;
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      final map = find.byKey(const ValueKey('science-txt-list-2'));
      expect(map, findsOneWidget);
      final unit = find.byKey(const ValueKey('science2-map-SCI2-08-concept'));
      for (var i = 0; i < 18 && unit.evaluate().isEmpty; i++) {
        await tester.dragFrom(
          Offset(105, size.height * 0.66),
          const Offset(0, -145),
        );
        await tester.pumpAndSettle();
      }
      expect(unit, findsOneWidget);
      await tester.ensureVisible(unit);
      await tester.pumpAndSettle();
      await tester.tap(unit);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('elem-step-picker')));
      await tester.pumpAndSettle();
      final item = find.text('실험실 · 중화 반응');
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(find.text('중화 실험실'), findsOneWidget);
      final mix = find.byKey(const ValueKey('science-mix'));
      await tester.ensureVisible(mix);
      await tester.tap(mix);
      await tester.pumpAndSettle();
      expect(find.text('섞은 뒤 · 산성 · 남은 이온 4N'), findsOneWidget);
      expect(find.text('새 물 1.5N'), findsOneWidget);
      final slider = find.byKey(const ValueKey('science-base-slider'));
      await tester.ensureVisible(slider);
      tester.widget<Slider>(slider).onChanged!(4);
      await tester.pumpAndSettle();
      await tester.ensureVisible(mix);
      await tester.tap(mix);
      await tester.pumpAndSettle();
      expect(find.text('섞은 뒤 · 중성 · 남은 이온 4N'), findsOneWidget);

      final titration = find.byKey(const ValueKey('science-open-titration'));
      await tester.ensureVisible(titration);
      await tester.tap(titration);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('실험 · 중화 적정'), findsOneWidget);
      expect(find.text('비커 농도'), findsOneWidget);

      await tester.tap(find.byTooltip('수업으로 돌아가기'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('실험 · 중화 적정'), findsNothing);
      expect(find.text('섞은 뒤 · 중성 · 남은 이온 4N'), findsOneWidget);
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(find.byType(ElemStepConceptView))).pop();
      await tester.pumpAndSettle();
      expect(find.text('통합과학 · 새 대화 수업'), findsOneWidget);
    });
  }
}
