import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  testWidgets('초5 사회 조선의 건국과 과학·문화: 실제 학습지 질문과 정답 검증', (tester) async {
    await tester.runAsync(loadAppFonts);
    final adapter = registry.adapters.singleWhere((a) => a.id == 'elem_social');
    final dir = outDir('elem_social_g5_6_review');
    for (final (grade, id) in [(5, 'g5-soc-6')]) {
      final unit = adapter.units.singleWhere((u) => u.id == id);
      final course = ElemSocialCourses.all.singleWhere((c) => c.grade == grade);
      final bank = course.units.singleWhere((u) => u.id == id);
      final choice = unit.sources.singleWhere(
        (s) => s.kind == WorksheetProblemKind.practice,
      );
      final ox = unit.sources.singleWhere(
        (s) => s.kind == WorksheetProblemKind.conceptCheck,
      );
      expect(choice.capacity, 16);
      expect(ox.capacity, 16);
      for (var i = 0; i < 16; i++) {
        final question = choice.problemAt(i);
        final original = bank.choice[i];
        expect(question.dedupeKey, original.id);
        expect(question.choices.toSet(), hasLength(5), reason: question.stem);
        expect(
          question.choices,
          containsAll(original.choices),
          reason: question.stem,
        );
        expect(
          question.choices[question.answerIndex!],
          original.choices[original.answer],
          reason: question.stem,
        );
        final statement = ox.problemAt(i);
        expect(statement.choices, ['O', 'X']);
        expect(statement.answerIndex, bank.ox[i].answer);
      }
      expect(choice.problemAt(0).choices, contains('공민왕'));
      expect(choice.problemAt(10).choices, contains('별무반'));
      for (final format in WorksheetFormat.values) {
        final request = WorksheetRequest(
          unit: unit,
          format: format,
          composition: WorksheetComposition.problemsOnly,
          counts: const {
            WorksheetProblemKind.conceptCheck: 16,
            WorksheetProblemKind.practice: 16,
          },
          examPaper: true,
        );
        final output = await tester.runAsync(
          () => WorksheetExporter.render(
            request,
            fonts: pdfFonts(),
            rasterizer: OffscreenFigureRasterizer(),
          ),
        );
        expect(output, isNotNull);
        expect(output!.length, greaterThan(1000));
        File('${dir.path}/$id.${format.ext}').writeAsBytesSync(output);
      }
    }
  });
}
