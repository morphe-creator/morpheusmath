import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  testWidgets('초3 사회 4·5단원 전체 객관식: 실제 학습지와 정답 검증', (tester) async {
    await tester.runAsync(loadAppFonts);
    final adapter = registry.adapters.singleWhere((a) => a.id == 'elem_social');
    final dir = outDir('elem_social_g3_45_review');
    final course = ElemSocialCourses.all.singleWhere((c) => c.grade == 3);
    for (final id in ['g3-soc-4', 'g3-soc-5']) {
      final unit = adapter.units.singleWhere((u) => u.id == id);
      final bank = course.units.singleWhere((u) => u.id == id);
      final src = unit.sources.singleWhere((s) => s.kind == WorksheetProblemKind.practice);
      expect(src.capacity, 16);
      for (var i = 0; i < src.capacity; i++) {
        final source = bank.choice[i];
        final p = src.problemAt(i);
        expect(p.dedupeKey, source.id);
        expect(p.choices.toSet(), hasLength(5), reason: p.stem);
        expect(p.choices[p.answerIndex!], source.choices[source.answer], reason: p.stem);
        expect(p.choices, containsAll(source.choices), reason: p.stem);
      }
      if (id == 'g3-soc-4') {
        final nature = src.problemAt(0);
        expect(nature.choices, isNot(contains('해안')));
        expect(nature.choices, contains('제방'));
        final travel = src.problemAt(15);
        expect(travel.choices, isNot(contains('바다가 가깝기 때문이다.')));
      }
      for (final format in WorksheetFormat.values) {
        final request = WorksheetRequest(
          unit: unit,
          format: format,
          composition: WorksheetComposition.problemsOnly,
          counts: const {WorksheetProblemKind.practice: 16},
          examPaper: true,
        );
        final output = await tester.runAsync(() => WorksheetExporter.render(
          request, fonts: pdfFonts(), rasterizer: OffscreenFigureRasterizer(),
        ));
        expect(output, isNotNull);
        expect(output!.length, greaterThan(1000));
        File('${dir.path}/$id.${format.ext}').writeAsBytesSync(output);
      }
    }
  });
}