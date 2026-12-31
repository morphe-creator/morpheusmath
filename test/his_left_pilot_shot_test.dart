
// Temporary screenshot harness for the integrated-science left-figure pilot. Delete after use.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart'
    show registerSocialConceptFigures;

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      loader.addFont(rootBundle.load(p));
    }
    await loader.load();
  }
  await load('ElemKoK', [
    'assets/fonts/worksheet/GothicA1-Regular.ttf',
    'assets/fonts/elem_ko/GothicA1-Medium.ttf',
    'assets/fonts/worksheet/GothicA1-Bold.ttf',
    'assets/fonts/elem_ko/GothicA1-ExtraBold.ttf',
  ]);
  final win = File(r'C:\Windows\Fonts\malgun.ttf');
  if (win.existsSync()) {
    final bytes = win.readAsBytesSync();
    for (final fam in ['Roboto', 'Ahem']) {
      final l = FontLoader(fam)..addFont(Future.value(ByteData.view(bytes.buffer)));
      await l.load();
    }
  }
}

void main() {
  testWidgets('pilot shots', (t) async {
    t.view.physicalSize = const Size(2340, 1080);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.runAsync(_loadFonts);
    final catalog = await t.runAsync(() => loadScienceTxtCatalog(rootBundle));
    // ignore: avoid_print
    print('invalidLessons=${catalog!.invalidLessons}');
    final outDir = Directory(r'C:\Users\janghwi\StudioProjects\morpheusmath\_backup\his_left_pilot_20261226\shots');
    outDir.createSync(recursive: true);

    for (final id in ['SCI1-01', 'SCI1-02']) {
      final plan = catalog.plans.singleWhere((p) => p.unitId == id);
      final figs = plan.steps
          .expand((s) => s.beats)
          .where((b) => b.figure != null)
          .length;
      // ignore: avoid_print
      print('$id beats with figure: $figs');
      registerSocialConceptFigures();
      final key = GlobalKey();
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: ElemStepConceptView(
            key: ValueKey('shot-$id'),
            title: plan.title,
            plan: plan,
            accumulateDialogue: true,
            wrapChoices: true,
            stepPicker: true,
            showRightScale: true,
            onFinish: () {},
          ),
        ),
      ));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await t.pumpAndSettle();

      Future<void> shot(String name) async {
        await t.runAsync(() async {
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await boundary.toImage(pixelRatio: 1.5);
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          File(outDir.path + Platform.pathSeparator + name + '.png').writeAsBytesSync(data!.buffer.asUint8List());
        });
      }

      final steps = plan.steps.where((s) => !s.isIntro).toList();
      for (var s = 0; s < steps.length; s++) {
        final chip = find.byKey(ValueKey('elem-step-chip-${s + 1}'));
        if (chip.evaluate().isEmpty) {
          final picker = find.byKey(const ValueKey('elem-step-picker'));
          if (picker.evaluate().isNotEmpty) {
            await t.tap(picker);
            await t.pumpAndSettle();
          }
        }
        if (chip.evaluate().isNotEmpty) {
          await t.tap(chip);
          await t.pumpAndSettle();
        }
        // advance a few beats so the step's figure is on the left board
        for (var b = 0; b < 3; b++) {
          final next = find.byKey(const ValueKey('elem-concept-next'));
          if (next.evaluate().isEmpty) break;
          if (find.byKey(const ValueKey('elem-concept-progress-blocked')).evaluate().isNotEmpty) break;
          await t.tap(next);
          await t.pumpAndSettle();
        }
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        await t.pumpAndSettle();
        await shot('${id}_step${s + 1}');
      }
    }
    expect(t.takeException(), isNull);
  });
}
