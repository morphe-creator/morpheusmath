import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('all bundled physics lessons offer four assessment stages', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    final ids = [
      for (var i = 0; i < physics22Titles.length; i++)
        if (assets.contains('$physics22Assets${physics22Id(i)}.txt'))
          physics22Id(i),
    ];
    expect(ids, List.generate(18, physics22Id));
    var count = 0;
    for (final id in ids) {
      final unit = await loadPhysics22Unit(rootBundle, id, assets);
      expect(unit.plan.unitId, id);
      count += unit.bank.statements.length + unit.bank.questions.length;
      expect(unit.plan.steps.length, greaterThanOrEqualTo(5));
      expect(unit.images, hasLength(1));
      final ox = unit.items(PracticeStage.ox);
      expect(ox, hasLength(10));
      expect(ox.where((e) => e.isTrue), hasLength(5));
      expect(ox.where((e) => !e.isTrue && e.correction != null), hasLength(5));
      for (final stage in PracticeStage.values.skip(1)) {
        final items = unit.items(stage);
        expect(items.length, greaterThanOrEqualTo(4));
        for (final item in items) {
          expect(item.material, isNotNull);
          expect(item.options, hasLength(5));
          expect(item.correctOption, inInclusiveRange(0, 4));
        }
      }
    }
    expect(count, 482);
  });

  testWidgets('new unit opens the shared assessment from the chapter menu', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: Physics22Classroom()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('physics22-unit-PHY22-01')));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('physics22-concept')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('physics22-stage-evidence')));
    await tester.pumpAndSettle();
    expect(find.byType(AssessmentScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('last unit opens and renders the chapter-specific evidence', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: Physics22Classroom()));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.pumpAndSettle();
    final last = find.byKey(const ValueKey('physics22-unit-PHY22-18'));
    await tester.scrollUntilVisible(last, 420);
    expect(tester.widget<InkWell>(last).onTap, isNotNull);
    await tester.tap(last);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 160)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('physics22-concept')), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('physics22-stage-practicalTwo')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AssessmentScreen), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.contains('PHY22-18_R1_'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
