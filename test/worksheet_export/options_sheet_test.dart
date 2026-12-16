// 설정 시트: 5 해상도 × 글자 100 % · 130 % 넘침 없음 + 동작 + 미리보기 PNG
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

const sizes = [Size(320, 568), Size(360, 740), Size(390, 844), Size(768, 1024), Size(1280, 800)];

Widget host(WorksheetUnitSpec u, double scale, {ValueChanged<WorksheetRequest>? onSubmit, GlobalKey? boundary}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'K', useMaterial3: true),
      home: Builder(
        builder: (c) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            backgroundColor: const Color(0xFF94A3B8),
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(c).height * .92),
                child: RepaintBoundary(
                  key: boundary,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: WorksheetExportOptionsSheet(unit: u, onSubmit: onSubmit ?? (_) {}, onCancel: () {}),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  for (final id in ['통사1-08', '역학-02', '중사1-01']) {
    for (final s in sizes) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('$id ${s.width.toInt()}×${s.height.toInt()} 글자 ${(scale * 100).round()}%', (tester) async {
          tester.view.physicalSize = s;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(host(registry.unitById(id)!, scale));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // 아래로 끝까지 밀어도 넘침 없음
          await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -2000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byKey(const ValueKey('ws-submit')), findsOneWidget);
        });
      }
    }
  }

  testWidgets('동작: 최대치 · 프리셋 · 유형별 조절 · 구성 · 형식 → 요청', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final u = registry.unitById('중사1-01')!;
    final cap = WorksheetCapacity.of(u);
    WorksheetRequest? got;
    await tester.pumpWidget(host(u, 1, onSubmit: (r) => got = r));
    await tester.pumpAndSettle();
    expect(find.text('6 / ${cap.maxTotal}'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('ws-preset-${cap.maxTotal}')));
    await tester.pump();
    expect(find.text('${cap.maxTotal} / ${cap.maxTotal}'), findsOneWidget);
    // 최대에서는 + 가 막힌다
    final plus = tester.widget<IconButton>(find.byKey(const ValueKey('ws-plus-practice')));
    expect(plus.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('ws-minus-essay')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ws-composition-problemsOnly')));
    await tester.tap(find.byKey(const ValueKey('ws-doctype-explanation')));
    await tester.ensureVisible(find.byKey(const ValueKey('ws-format-pdf')));
    await tester.tap(find.byKey(const ValueKey('ws-format-pdf')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ws-submit')));
    expect(got, isNotNull);
    expect(got!.total, cap.maxTotal - 1);
    expect(got!.composition, WorksheetComposition.problemsOnly);
    expect(got!.docType, WorksheetDocType.explanation);
    expect(got!.format, WorksheetFormat.pdf);
    expect(got!.counts[WorksheetProblemKind.essay], cap.split(cap.maxTotal)[WorksheetProblemKind.essay]! - 1);
  });

  testWidgets('개념만이면 문항 수 칸이 사라진다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(registry.unitById('통사1-08')!, 1));
    await tester.tap(find.byKey(const ValueKey('ws-composition-conceptOnly')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ws-slider')), findsNothing);
  });

  testWidgets('미리보기 PNG (임시 폴더 options_sheet_preview_*.png)', (tester) async {
    await tester.runAsync(loadAppFonts);
    for (final (id, s, scale) in [('통사1-08', const Size(390, 844), 1.0), ('역학-02', const Size(360, 740), 1.3)]) {
      tester.view.physicalSize = s;
      tester.view.devicePixelRatio = 1;
      final key = GlobalKey();
      await tester.pumpWidget(host(registry.unitById(id)!, scale, boundary: key));
      await tester.pumpAndSettle();
      final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final img = await ro.toImage(pixelRatio: 2);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        return b!.buffer.asUint8List();
      });
      File('${outDir('options').path}/options_sheet_preview_${id}_${(scale * 100).round()}.png').writeAsBytesSync(png!);
    }
    tester.view.reset();
  });
}
