import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/subject_lab_entry_screen.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

Finder k(String id) => find.byKey(ValueKey(id));

Future<void> tapAndWait(WidgetTester t, Finder from, Finder target) async {
  await Scrollable.ensureVisible(t.element(from), alignment: .5);
  await t.pumpAndSettle();
  await t.tap(from);
  await t.runAsync(() async {
    for (var i = 0; i < 100 && target.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await t.pump();
    }
  });
  await t.pumpAndSettle();
  expect(target, findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (var n = 4; n <= 17; n++) {
    final id = 'EQ22-${n.toString().padLeft(2, '0')}';
    test(
      '$id loads concept, balanced OX, all assessment stages and original figures',
      () async {
        final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
        final assets = manifest.listAssets().toSet();
        final lesson = await loadPhysics22Unit(rootBundle, id, assets);
        expect(lesson.plan.unitId, id);
        expect(lesson.plan.steps.length, greaterThanOrEqualTo(4));
        final checks = lesson.plan.steps
            .expand((step) => step.beats)
            .where((beat) => beat.prompt != null);
        expect(checks.length, greaterThanOrEqualTo(2));
        expect(
          checks.every((beat) => beat.prompt!.reactions.length == 3),
          isTrue,
        );
        for (final stage in PracticeStage.values) {
          final items = lesson.items(stage, round: 9);
          if (stage == PracticeStage.ox) {
            expect(items, hasLength(10));
            expect(items.where((q) => q.isTrue), hasLength(5));
          } else {
            final expected = switch (n) {
              5 => [6, 4, 7][stage.index - 1],
              11 => [3, 4, 5][stage.index - 1],
              _ => null,
            };
            expect(items.length, expected ?? greaterThanOrEqualTo(2));
            expect(
              items.every((q) => q.options.length == 5 && q.material != null),
              isTrue,
            );
          }
        }
        final pictures = assets.where(
          (a) =>
              a.startsWith(
                '$eq22PreviewAssets$id'
                '_C',
              ) &&
              a.endsWith('.webp'),
        );
        if (n <= 7) expect(pictures, isNotEmpty);
        for (final picture in pictures) {
          final bytes = await rootBundle.load(picture);
          final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          final frame = await codec.getNextFrame();
          expect(frame.image.width, greaterThan(400));
          frame.image.dispose();
          codec.dispose();
        }
      },
    );
  }

  testWidgets(
    'opens the final lesson assessment from the actual science unit map',
    (t) async {
      await t.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SubjectLabEntryScreen(kind: SubjectLabKind.science),
          ),
        ),
      );
      final course = k('subject-lab-science-전자기와 양자');
      await t.scrollUntilVisible(
        course,
        220,
        scrollable: find
            .descendant(
              of: k('subject-lab-scroll-science'),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tapAndWait(t, course, k('eq22-unit-EQ22-01'));
      final target = k('eq22-map-EQ22-17-practicalTwo');
      await t.scrollUntilVisible(target, 270);
      final testScreen = find.byType(AssessmentScreen);
      await tapAndWait(t, target, testScreen);
      expect(
        t.widget<AssessmentScreen>(testScreen).items.length,
        greaterThanOrEqualTo(2),
      );
      expect(t.takeException(), isNull);
    },
  );
}
