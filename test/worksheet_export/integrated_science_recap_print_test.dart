import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  testWidgets('integrated science summary prints its real infographic', (tester) async {
    await tester.runAsync(() async {
      await loadAppFonts();
      const id = 'SCI2-14';
      final catalog = await loadScienceTxtCatalog(rootBundle);
      final plan = catalog.plans.singleWhere((p) => p.unitId == id);
      final infographic = finalScienceInfographicPath(id);
      final recap = await rootBundle.loadString(finalScienceSummaryPath(id));
      final unit = integratedScienceWorksheet(
        plan, grade: 2, recap: recap, infographic: infographic, pools: [],
      );
      final figure = unit.summary.whereType<ConceptFigure>().single.figure as MaterialFigure;
      expect(figure.key, '$kAssetFigurePrefix$infographic');
      expect(figure.altText, contains(plan.title));
      expect(figure.aspect, 1);
      final rasterizer = OffscreenFigureRasterizer();
      final result = await rasterizer.rasterize(figure);
      final codec = await ui.instantiateImageCodec(result.png);
      final decoded = (await codec.getNextFrame()).image;
      final rgba = (await decoded.toByteData())!.buffer.asUint8List();
      var dark = 0;
      for (var i = 0; i < rgba.length; i += 4) {
        if (rgba[i + 3] > 200 && rgba[i] + rgba[i + 1] + rgba[i + 2] < 550) dark++;
      }
      expect(dark, greaterThan(100));
      decoded.dispose();
      codec.dispose();
      final request = WorksheetRequest(
        unit: unit, format: WorksheetFormat.pdf,
        composition: WorksheetComposition.conceptOnly, includeAnswers: false,
      );
      final pdf = await WorksheetExporter.render(
        request, fonts: pdfFonts(), problems: [], rasterizer: rasterizer,
      );
      expect(pdf.length, greaterThan(100000));
    });
  });
}