import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/study_pen_menu.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink_pages.dart';
import 'package:morpheusmath/templates/node_v2/shell_tools.dart';

Future<void> selectPen(WidgetTester t, String menu, StudyPen pen) async {
  await t.tap(find.byKey(ValueKey(menu)));
  await t.pumpAndSettle();
  final choice = find.byKey(ValueKey('study-pen-${pen.name}'));
  await t.ensureVisible(choice);
  await t.tap(choice);
  await t.pumpAndSettle();
}

Widget phone(Widget child) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.8)),
    child: child!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  for (final size in [const Size(320, 568), const Size(568, 320)]) {
    testWidgets(
      'paged shared ink colors, eraser and undo fit in a narrow pane: $size',
      (t) async {
        await t.binding.setSurfaceSize(size);
        addTearDown(() => t.binding.setSurfaceSize(null));
        final pages = ElemInkPages();
        addTearDown(pages.dispose);
        await t.pumpWidget(
          phone(
            SizedBox(
              width: 151,
              height: 260,
              child: ElemPagedScratchPad(pages: pages),
            ),
          ),
        );
        final ink = pages.current;
        final canvas = find.byKey(const ValueKey('elem-pad-ink'));
        for (final pen in [StudyPen.red, StudyPen.yellow, StudyPen.blue]) {
          await selectPen(t, 'elem-scratch-pen', pen);
          await t.drag(canvas, const Offset(32, 5));
          await t.pump();
        }
        expect(ink.strokes.map((s) => s.pen), [
          StudyPen.red,
          StudyPen.yellow,
          StudyPen.blue,
        ]);
        await t.tap(find.byKey(const ValueKey('elem-scratch-eraser')));
        await t.drag(canvas, const Offset(26, 4));
        await t.pump();
        expect(ink.strokes.last.eraser, isTrue);
        ink.undo();
        expect(ink.strokes.last.pen, StudyPen.blue);
        ink.redo();
        expect(ink.strokes.last.eraser, isTrue);
        expect(ink.strokes.first.pen, StudyPen.red);
        await selectPen(t, 'elem-scratch-pen', StudyPen.yellow);
        expect(ink.eraser, isFalse);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'node template paints each selected color and fits a 126px panel',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final boundary = GlobalKey();
      await t.pumpWidget(
        phone(
          SizedBox(
            width: 126,
            height: 184,
            child: RepaintBoundary(
              key: boundary,
              child: const ScratchScope(initiallyOn: true, child: ScratchPad()),
            ),
          ),
        ),
      );
      final canvas = find.byKey(const ValueKey('scratchCanvas'));
      final origin = t.getTopLeft(canvas);
      final points = [
        const Offset(20, 30),
        const Offset(44, 50),
        const Offset(68, 70),
      ];
      final pens = [StudyPen.red, StudyPen.yellow, StudyPen.blue];
      for (var i = 0; i < pens.length; i++) {
        await selectPen(t, 'scratchPen', pens[i]);
        await t.tapAt(origin + points[i]);
        await t.pumpAndSettle();
      }
      final box =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await box.toImage();
        try {
          final rgba = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          for (var i = 0; i < pens.length; i++) {
            final pixel = box.globalToLocal(origin + points[i]);
            final at = (pixel.dy.toInt() * image.width + pixel.dx.toInt()) * 4;
            expect(
              rgba.getUint32(at),
              ((pens[i].ink.toARGB32() << 8) & 0xFFFFFFFF) | 0xFF,
            );
          }
        } finally {
          image.dispose();
        }
      });
      expect(
        find.byKey(const ValueKey('scratchClear')).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('scratchBack')).hitTestable(),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
}
