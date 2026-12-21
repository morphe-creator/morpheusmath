import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  test('학습지 공용 문구는 현재 출시된 스토어만 안내한다', () {
    for (final text in [MorpheClosingNotice.storeLine, MorpheClosingNotice.promoLine]) {
      expect(text, contains('Google Play'));
      expect(text, isNot(contains('앱스토어')));
      expect(text, isNot(contains('App Store')));
    }
  });


  testWidgets('초4 생산과 소비: 실제 학습지 질문과 정답 검증', (tester) async {
    await tester.runAsync(loadAppFonts);
    final adapter = registry.adapters.singleWhere((a) => a.id == 'elem_social');
    final dir = outDir('elem_social_g4_5_review');
    for (final (grade, id) in [(4, 'g4-soc-5')]) {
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
      expect(choice.problemAt(2).stem, contains('5천 원'));
      expect(choice.problemAt(2).choices, contains('분업'));
      expect(choice.problemAt(10).stem, contains('직접'));
      expect(choice.problemAt(10).choices, contains('사과를 팔고 현금을 받았다.'));
      expect(choice.problemAt(12).stem, contains('앞바다'));
      expect(choice.problemAt(15).choices, contains('할인하는 물건부터 고르고 꼭 필요한 것은 나중에 산다.'));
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
