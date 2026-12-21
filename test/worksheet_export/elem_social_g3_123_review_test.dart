import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  testWidgets('초3 사회 1~3단원: 실제 학습지 질문과 정답 검증', (tester) async {
    await tester.runAsync(loadAppFonts);
    final adapter = registry.adapters.singleWhere((a) => a.id == 'elem_social');
    final dir = outDir('elem_social_g3_123_review');
    for (final (grade, id) in [
      (3, 'g3-soc-1'),
      (3, 'g3-soc-2'),
      (3, 'g3-soc-3'),
    ]) {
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
        const naturallyFour = {'g3s1-c1', 'g3s1-c4', 'g3s1-c9', 'g3s1-c13'};
        final length = naturallyFour.contains(original.id) ? 4 : 5;
        expect(
          question.choices.toSet(),
          hasLength(length),
          reason: question.stem,
        );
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
      if (id == 'g3-soc-1') {
        expect(bank.ox[13].explain, contains('그 방향을 기준으로'));
      } else if (id == 'g3-soc-2') {
        expect(choice.problemAt(1).stem, contains('골짜기'));
        expect(choice.problemAt(3).choices, contains('오래된 벽돌에 스티커를 붙인다.'));
        expect(choice.problemAt(3).choices, isNot(contains('옛 놀이 노래')));
        expect(choice.problemAt(4).choices, contains('문화유산을 소개하는 안내판을 읽는다.'));
        expect(choice.problemAt(13).stem, contains('마을의 평안을 빌었어요'));
        final rock = choice.problemAt(13);
        expect(rock.choices[rock.answerIndex!], contains('바라는 마음'));
      } else {
        expect(choice.problemAt(12).stem, contains('짐을 많이 나르는'));
      }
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
