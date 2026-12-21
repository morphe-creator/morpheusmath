import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('history primary evidence survives real worksheet output', () async {
    for (final (id, course, keyIndex) in [
      ('WHI-08', '세계사', 2),
      ('EAH-03', '동아시아 역사 기행', 0),
    ]) {
      final raw = await rootBundle.loadString(
        'assets/social/electives_2022/$id.practice.txt',
      );
      final bank = parsePracticeTxt(raw, expectedUnit: id);
      final actual = await loadSocialElectiveUnit(rootBundle, course, id);
      final ui = actual
          .items(PracticeStage.practicalTwo)
          .singleWhere((i) => i.id == '$id-R10');
      expect(ui.material, isNotNull);
      expect(ui.correctOption, keyIndex);
      final item = electiveSocialExamProblems(
        bank,
      ).singleWhere((i) => i.dedupeKey == '$id-R10');
      expect(item.answerIndex, keyIndex);
      expect(item.materials.single, isA<MaterialPassage>());
      final spec = WorksheetUnitSpec(
        id: id,
        title: actual.plan.title,
        badge: id,
        course: WorksheetCourse(
          id: id,
          label: course,
          gradeLabel: '고등',
          themeColor: 0xFF546E7A,
        ),
        summary: const [],
        explanation: const [],
        sources: [
          FixedProblemSource(
            kind: WorksheetProblemKind.practice,
            label: course,
            problems: [item],
          ),
        ],
      );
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
        final dir = Platform.environment['TEMP']!;
        File('$dir/$id-R10-audit.${format.name}').writeAsBytesSync(bytes);
      }
    }
  });
}
