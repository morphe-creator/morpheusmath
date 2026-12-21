import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/chemistry22/chemistry22_classroom.dart';
import 'package:morpheusmath/features/worksheet_export/live_practice_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('actual chemistry limiting-reactant graph and key export', () async {
    const id = 'CHEM22-03';
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final actual = await loadChemistry22Unit(
      rootBundle,
      id,
      manifest.listAssets().toSet(),
    );
    final spec = await worksheetUnitFromPracticeBank(
      bundle: rootBundle,
      id: id,
      title: chemistry22Themes[2],
      course: const WorksheetCourse(
        id: 'live-chem',
        label: '화학',
        gradeLabel: '고등',
        themeColor: 0xFF245BA0,
      ),
      summary: const [],
      explanation: const [],
      bank: actual.bank,
    );
    final item = spec.sources
        .whereType<FixedProblemSource>()
        .expand((s) => s.problems)
        .singleWhere((q) => q.dedupeKey == '$id:R05');
    expect(item.answerIndex, 2, reason: 'The 4 mol CO is exhausted');
    expect(actual.bank.sources['R3']?.image, endsWith('CHEM22-03-R3.webp'));
    final figures = item.materials.whereType<MaterialImage>().toList();
    expect(figures, hasLength(1));
    expect(figures.single.pxWidth, 960);
    expect(figures.single.pxHeight, greaterThan(500));
    final dir = Platform.environment['MOPHE_CHEM_PRINT_DIR'];
    for (final format in WorksheetFormat.values) {
      final bytes = await WorksheetExporter.render(
        WorksheetRequest(
          unit: spec,
          format: format,
          composition: WorksheetComposition.problemsOnly,
          counts: const {WorksheetProblemKind.practice: 1},
          includeAnswers: true,
        ),
        problems: [item],
        fonts: format == WorksheetFormat.pdf
            ? await WorksheetExportHub.fonts()
            : null,
      );
      expect(bytes.length, greaterThan(1024));
      if (format == WorksheetFormat.pdf) {
        final matrices = <double>[];
        for (final chunk in RegExp(
          r'stream\r?\n(.*?)\r?\nendstream',
          dotAll: true,
        ).allMatches(latin1.decode(bytes))) {
          final String content;
          try {
            content = latin1.decode(
              zlib.decode(latin1.encode(chunk.group(1)!)),
            );
          } on FormatException {
            continue;
          }
          for (final match in RegExp(
            r'([0-9.]+) 0 0 ([0-9.]+) ([0-9.]+) (-?[0-9.]+) cm\s*/\w+ Do',
          ).allMatches(content)) {
            matrices.add(double.parse(match.group(3)!));
          }
        }
        expect(matrices, hasLength(1));
        expect(
          matrices.single,
          lessThan(100),
          reason: 'The only question starts in the left column.',
        );
      }
      if (dir != null)
        File('$dir/CHEM22-03-R05-audit.${format.name}').writeAsBytesSync(bytes);
    }
  });
}
