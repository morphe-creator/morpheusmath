import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/domain/induction_energy_run.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/features/science/presentation/widgets/induction_energy_dialog.dart';

Finder k(String v) => find.byKey(ValueKey(v));

void main() {
  test('open circuit preserves kinetic energy yet induces voltage', () {
    final run = InductionEnergyRun(closed: false, driven: false)..advance(8);
    expect(run.finished, isTrue);
    expect(run.emf, greaterThan(0));
    expect(run.current, 0);
    expect(run.heat, 0);
    expect(run.kinetic, closeTo(InductionEnergyRun.initialK, 1e-8));
  });

  test('closed circuit with and without driving conserves energy', () {
    final coast = InductionEnergyRun(closed: true, driven: false)..advance(8);
    final driven = InductionEnergyRun(closed: true, driven: true)..advance(8);
    expect(coast.finished && driven.finished, isTrue);
    expect(coast.speed, lessThan(driven.speed));
    expect(coast.heat, greaterThan(0));
    expect(
      coast.kinetic + coast.heat,
      closeTo(InductionEnergyRun.initialK, 1e-8),
    );
    expect(coast.work, 0);
    expect(driven.kinetic, closeTo(InductionEnergyRun.initialK, 1e-8));
    expect(driven.heat, closeTo(driven.work, 1e-8));
  });

  testWidgets(
    'direction depends on pole and motion; declared winding only changes terminal sign',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: InductionDirectionPanel()),
          ),
        ),
      );
      final result = k('induction-direction-result');
      String read() => t.widget<Text>(result).data!;
      expect(read(), contains('↺ 반시계'));
      expect(read(), contains('B → A'));
      await t.tap(find.text('반시계 방향으로 감김'));
      await t.pumpAndSettle();
      expect(read(), contains('↺ 반시계'));
      expect(read(), contains('A → B'));
      await t.tap(find.text('멀어짐'));
      await t.pumpAndSettle();
      expect(read(), contains('↻ 시계'));
      await t.tap(find.text('S극'));
      await t.pumpAndSettle();
      expect(read(), contains('↺ 반시계'));
      await t.tap(find.text('두 배 속력'));
      await t.pumpAndSettle();
      await t.tap(find.text('두 배 감은 수'));
      await t.pumpAndSettle();
      expect(read(), contains('기준의 4배'));
      await t.tap(find.text('두 배 자기장'));
      await t.pumpAndSettle();
      expect(read(), contains('기준의 8배'));
    },
  );

  testWidgets('direction comparison can be used in a narrow experiment popup', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(390, 730));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(const MaterialApp(home: InductionEnergyDialog()));
    final scroller = find.byType(Scrollable).first;
    final section = k('induction-direction-expand');
    await t.scrollUntilVisible(section, 210, scrollable: scroller);
    await t.tap(section);
    await t.pumpAndSettle();
    final strength = find.text('두 배 자기장');
    await t.scrollUntilVisible(
      strength.hitTestable(),
      190,
      scrollable: scroller,
    );
    await t.tap(strength);
    await t.pumpAndSettle();
    final readout = k('induction-direction-result');
    await t.scrollUntilVisible(
      readout.hitTestable(),
      170,
      scrollable: scroller,
    );
    expect(t.widget<Text>(readout).data, contains('기준의 2배'));
    expect(t.takeException(), isNull);
  });

  testWidgets('science lesson opens the lab and returns to the same lesson', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(1100, 760));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      const MaterialApp(
        home: Physics22Classroom(electromagnetismPreview: true),
      ),
    );
    await t.runAsync(() async {
      for (
        var i = 0;
        i < 80 && k('eq22-unit-EQ22-01').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump();
      }
    });
    final target = k('eq22-map-EQ22-05-concept');
    await t.scrollUntilVisible(target, 250);
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    final entry = k('eq22-induction-energy-lab');
    await t.runAsync(() async {
      for (var i = 0; i < 80 && entry.evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await t.pump();
      }
    });
    await t.pumpAndSettle();
    final prior = t.state(find.byType(ElemStepConceptView));
    await t.tap(entry);
    await t.pumpAndSettle();
    expect(find.byType(InductionEnergyDialog), findsOneWidget);
    final play = k('induction-energy-play');
    await t.scrollUntilVisible(
      play,
      160,
      scrollable: find
          .descendant(
            of: find.byType(InductionEnergyDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await t.tap(play);
    await t.pump();
    for (var i = 0; i < 105; i++) {
      await t.pump(const Duration(milliseconds: 35));
    }
    final close = k('induction-energy-close');
    final scroller = find
        .descendant(
          of: find.byType(InductionEnergyDialog),
          matching: find.byType(Scrollable),
        )
        .first;
    await t.scrollUntilVisible(close, -190, scrollable: scroller);
    await t.tap(close);
    await t.pumpAndSettle();
    expect(t.state(find.byType(ElemStepConceptView)), same(prior));
    expect(t.takeException(), isNull);
  });
}
