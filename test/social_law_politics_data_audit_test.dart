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
  for (final (id, course, qids, keys) in [
    ('LAW-08', '법과 사회', ['L08D1', 'L08F1'], [0, 3]),
    ('POL-07', '정치', ['P07D1', 'P07F1'], [4, 1]),
  ]) {
    test(
      '$id evidence and transfer stay in both classroom and worksheet',
      () async {
        final raw = await rootBundle.loadString(
          'assets/social/electives_2022/$id.practice.txt',
        );
        final bank = parsePracticeTxt(raw, expectedUnit: id);
        final live = await loadSocialElectiveUnit(rootBundle, course, id);
        final items = <WorksheetProblem>[];
        final candidate = electiveSocialExamProblems(bank);
        for (final (i, qid) in qids.indexed) {
          final stage = i == 0
              ? PracticeStage.evidence
              : PracticeStage.practicalTwo;
          final item = live.items(stage).singleWhere((q) => q.id == '$id-$qid');
          expect(item.material, isNotNull);
          expect(item.correctOption, keys[i]);
          final print = candidate.singleWhere((q) => q.dedupeKey == '$id-$qid');
          expect(print.answerIndex, keys[i]);
          expect(
            print.materials.whereType<MaterialTable>().single.rows.length,
            id == 'LAW-08' ? 3 : 4,
          );
          expect(print.choices.toSet(), hasLength(5));
          items.add(print);
        }
        final spec = WorksheetUnitSpec(
          id: id,
          badge: id,
          title: live.plan.title,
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
              problems: items,
            ),
          ],
        );
        for (final format in WorksheetFormat.values) {
          final bytes = await WorksheetExporter.render(
            WorksheetRequest(
              unit: spec,
              format: format,
              composition: WorksheetComposition.problemsOnly,
              counts: const {WorksheetProblemKind.practice: 2},
              includeAnswers: true,
            ),
            problems: items,
            fonts: format == WorksheetFormat.pdf
                ? await WorksheetExportHub.fonts()
                : null,
          );
          expect(bytes.length, greaterThan(1024));
          final tmp = Platform.environment['TEMP']!;
          File('$tmp/$id-new-data.${format.name}').writeAsBytesSync(bytes);
        }
      },
    );
  }
}
