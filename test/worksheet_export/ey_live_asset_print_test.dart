import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_live_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  testWidgets('EY-14 puts the actual figure pixels in the printed worksheet', (tester) async {
    await tester.runAsync(() async {
      await loadAppFonts();
      final unit = buildEyLiveWorksheetUnits().singleWhere((u) => u.id == 'P-EY-14');
      final problems = [
        for (final source in unit.sources)
          for (var i = 0; i < source.capacity; i++)
            source.problemAt(i),
      ].where((p) => p.hasFigure).toList();
      expect(problems, hasLength(4));

      final rasterizer = OffscreenFigureRasterizer();
      final figures = problems.expand((p) => p.materials.whereType<MaterialFigure>());
      for (final figure in figures) {
        expect(figure.key, startsWith('${kAssetFigurePrefix}assets/science/img/P-EY-14/'));
        final raster = await rasterizer.rasterize(figure);
        final codec = await ui.instantiateImageCodec(raster.png);
        final decoded = (await codec.getNextFrame()).image;
        final pixels = (await decoded.toByteData())!.buffer.asUint8List();
        var dark = 0;
        for (var i = 0; i < pixels.length; i += 4) {
          if (pixels[i + 3] > 200 && pixels[i] + pixels[i + 1] + pixels[i + 2] < 550) dark++;
        }
        expect(dark, greaterThan(100), reason: figure.key);
        decoded.dispose();
        codec.dispose();
      }

      final request = WorksheetRequest(
        unit: unit,
        format: WorksheetFormat.pdf,
        composition: WorksheetComposition.problemsOnly,
        examPaper: true,
        includeAnswers: false,
      );
      final data = await WorksheetExporter.render(
        request,
        fonts: pdfFonts(),
        problems: problems,
        rasterizer: rasterizer,
      );
      expect(data.length, greaterThan(100000));
      if (Platform.environment['PRINT_AUDIT'] case final directory?) {
        await File('$directory/EY14-live-final.pdf').writeAsBytes(data);
      }
    });
  });
}