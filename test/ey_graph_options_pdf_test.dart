import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_live_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/src/figure_rasterizer.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (unitId, itemId) in [("P-EY-08B", "T-16"), ("P-EY-09", "T-20")]) {
    test(
      'A4 keeps all six graphs inside the page for $unitId/$itemId',
      () async {
        final destPath = Platform.environment['MOPHE_EY_QA_DIR'];
        final unit = buildEyLiveWorksheetUnits().singleWhere(
          (u) => u.id == unitId,
        );
        final item = unit.sources
            .whereType<FixedProblemSource>()
            .expand((s) => s.problems)
            .singleWhere((p) => p.dedupeKey == '$unitId/$itemId');
        expect(item.materials.length, 6);
        ByteData font(String weight) => ByteData.sublistView(
          File('assets/fonts/worksheet/GothicA1-$weight.ttf').readAsBytesSync(),
        );
        final pdf = await WorksheetExporter.render(
          WorksheetRequest(
            unit: unit,
            format: WorksheetFormat.pdf,
            composition: WorksheetComposition.problemsOnly,
            counts: const {WorksheetProblemKind.practice: 1},
            includeAnswers: false,
          ),
          problems: [item],
          fonts: WorksheetFonts(regular: font('Regular'), bold: font('Bold')),
          rasterizer: OffscreenFigureRasterizer(),
        );
        if (destPath != null)
          File(
            '$destPath/$unitId-graph-choices-fixed.pdf',
          ).writeAsBytesSync(pdf);
        final binary = latin1.decode(pdf);
        final images = <(double, double)>[];
        for (final match in RegExp(
          r'stream\r?\n(.*?)\r?\nendstream',
          dotAll: true,
        ).allMatches(binary)) {
          final List<int> data;
          try {
            data = zlib.decode(latin1.encode(match.group(1)!));
          } on FormatException {
            continue;
          }
          final commands = latin1.decode(data);
          for (final draw in RegExp(
            r'([0-9.]+) 0 0 ([0-9.]+) ([0-9.]+) (-?[0-9.]+) cm\s*/\w+ Do',
          ).allMatches(commands)) {
            images.add((
              double.parse(draw.group(4)!),
              double.parse(draw.group(2)!),
            ));
          }
        }
        expect(images, hasLength(6));
        for (final (bottom, height) in images) {
          expect(
            bottom,
            greaterThanOrEqualTo(51.99),
            reason: 'diagram crosses footer',
          );
          expect(
            bottom + height,
            lessThanOrEqualTo(805.08),
            reason: 'diagram crosses page top',
          );
        }
      },
    );
  }
}
