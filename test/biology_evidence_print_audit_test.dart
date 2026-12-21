import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/biology_v7/biology_v7_classroom.dart';
import 'package:morpheusmath/features/worksheet_export/live_assessment_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('actual biology evidence survives PDF and Word export', () async {
    final bank = await loadBiologyIndex(rootBundle);
    var materialCount = 0;
    var tableCount = 0;
    for (final entry in bank.entries) {
      final unit = entry.value;
      final spec = worksheetUnitFromAssessmentItems(
        course: const WorksheetCourse(
          id: 'biology-v7',
          label: '생명과학',
          gradeLabel: '고등',
          themeColor: 0xFF36766E,
        ),
        id: entry.key,
        title: unit['title'] as String,
        items: {
          WorksheetDifficulty.normal: biologyAssessment(
            unit,
            AssessmentMode.practice1,
          ),
          WorksheetDifficulty.hard: biologyAssessment(
            unit,
            AssessmentMode.practice2,
          ),
        },
        printMaterials: (item) => biologyPrintMaterial(unit, item.id),
      );
      final items = spec.sources
          .whereType<FixedProblemSource>()
          .single
          .problems
          .where((item) => item.materials.isNotEmpty)
          .toList();
      materialCount += items.length;
      expect(
        items.expand((item) => item.materials).whereType<MaterialFigure>(),
        isEmpty,
      );
      tableCount += items
          .expand((item) => item.materials)
          .whereType<MaterialTable>()
          .length;
      if (entry.key != 'BIO-11') continue;
      expect(items.map((q) => q.answerIndex).toList(), [2, 0, 1, 3]);
      final table = items.first.materials.whereType<MaterialTable>().single;
      expect(table.rows[1], ['해 뜬 직후', '18', '3']);
      for (final format in WorksheetFormat.values) {
        final bytes = await WorksheetExporter.render(
          WorksheetRequest(
            unit: spec,
            format: format,
            composition: WorksheetComposition.problemsOnly,
            counts: const {WorksheetProblemKind.practice: 4},
            includeAnswers: true,
          ),
          problems: items,
          fonts: format == WorksheetFormat.pdf
              ? await WorksheetExportHub.fonts()
              : null,
        );
        expect(bytes.length, greaterThan(1024));
        final dir = Platform.environment['TEMP']!;
        File(
          '$dir/BIO-11-evidence-audit.${format.name}',
        ).writeAsBytesSync(bytes);
      }
    }
    expect(materialCount, 8);
    expect(tableCount, 3);
  });
}
