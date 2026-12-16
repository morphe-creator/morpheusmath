import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/presentation/reviewed_social_worksheet.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'support.dart';

void main() {
  testWidgets('live social A4 export samples', (tester) async {
    await tester.runAsync(() async {
      await loadAppFonts();
      final outputPath = Platform.environment['SOCIAL_PRINT_AUDIT'];
      final dir = outputPath == null ? null : Directory(outputPath);
      await dir?.create(recursive: true);
      final rasterizer = OffscreenFigureRasterizer();
      const targets = <String,List<String>>{
        'KGT-02':['GEO02D','GEO02F'],
        'UFT-02':['CITY02D','CITY02F'],
        'THT-02':['F11'],
      };
      for (final e in targets.entries) {
        final id = e.key;
        final bank = parsePracticeTxt(await File('assets/social/electives_2022/$id.practice.txt').readAsString(), expectedUnit: id, unitPattern: RegExp(r'^[A-Z]{3}-\d{2}$'));
        final all = electiveSocialExamProblems(bank);
        final problems = [for (final q in e.value) all.singleWhere((p) => p.dedupeKey == '$id-$q')];
        expect(problems.every((p) => p.materials.any((m) => id == 'THT-02' ? m is MaterialFigure : m is MaterialTable)), isTrue);
        if (id == 'THT-02') {
          final bogi = all.firstWhere((p) => p.materials.any((m) => m is MaterialBogi));
          problems.add(bogi);
          print(bogi.dedupeKey);
        }
        final unit = WorksheetUnitSpec(
          id: id, badge: id, title: id,
          course: const WorksheetCourse(id:'social/audit',label:'Social',gradeLabel:'High',themeColor:0xff285d58),
          summary: const [], explanation: const [],
          sources: [FixedProblemSource(kind: WorksheetProblemKind.practice,label:'Practice',problems:problems)],
        );
        final rq = WorksheetRequest(unit: unit, format: WorksheetFormat.pdf, composition: WorksheetComposition.problemsOnly, examPaper: true, includeAnswers: false);
        final (resolvedRequest,resolvedProblems) = await WorksheetFigureResolver.resolve(rq,problems,rasterizer);
        if (id == 'THT-02') {
          final venn = resolvedProblems.first.materials.whereType<MaterialImage>().single;
          print('${venn.pxWidth} x ${venn.pxHeight}');
          expect(venn.png,isNotEmpty);
        }
        final bytes = await WorksheetExporter.render(resolvedRequest,fonts:pdfFonts(),problems:resolvedProblems);
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        if (dir != null) await File('${dir.path}/$id.pdf').writeAsBytes(bytes);
      }
    });
  });
}

