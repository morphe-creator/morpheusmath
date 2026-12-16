import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/src/adapters/self_contained.dart';

import 'support.dart';

void main() {
  test('자기완결 문항: 방위표와 외부의 위 표를 구분한다', () {
    expect(kExternalRefPattern.hasMatch('방위표가 없는 지도에서 보통 어느 쪽을 북쪽으로 보나요?'), isFalse);
    expect(kExternalRefPattern.hasMatch('다음 물음에 답하세요. 위 표를 보고 알 수 있는 것은?'), isTrue);
    expect(kExternalRefPattern.hasMatch('위표를 보고 알 수 있는 것은?'), isTrue);
  });

  testWidgets('초3 가족·초4 지도: 실제 학습지 질문과 정답 검증', (tester) async {
    await tester.runAsync(loadAppFonts);
    final adapter = registry.adapters.singleWhere((a) => a.id == 'elem_social');
    final dir = outDir('elem_social_g3g4_review');
    for (final (grade, id) in [(3, 'g3-soc-6'), (4, 'g4-soc-1')]) {
      final unit = adapter.units.singleWhere((u) => u.id == id);
      final course = ElemSocialCourses.all.singleWhere((c) => c.grade == grade);
      final bank = course.units.singleWhere((u) => u.id == id);
      final choice = unit.sources.singleWhere((s) => s.kind == WorksheetProblemKind.practice);
      final ox = unit.sources.singleWhere((s) => s.kind == WorksheetProblemKind.conceptCheck);
      expect(choice.capacity, 16);
      expect(ox.capacity, 16);
      for (var i = 0; i < 16; i++) {
        final question = choice.problemAt(i);
        final original = bank.choice[i];
        expect(question.dedupeKey, original.id);
        expect(question.choices.toSet(), hasLength(5), reason: question.stem);
        expect(question.choices, containsAll(original.choices), reason: question.stem);
        expect(question.choices[question.answerIndex!], original.choices[original.answer], reason: question.stem);
        final statement = ox.problemAt(i);
        expect(statement.choices, ['O', 'X']);
        expect(statement.answerIndex, bank.ox[i].answer);
      }
      if (grade == 3) {
        expect(choice.problemAt(0).stem, contains('부모와 자녀만'));
        expect(choice.problemAt(1).stem, contains('부모 없이'));
        expect(choice.problemAt(12).choices[choice.problemAt(12).answerIndex!], contains('더해 조부모'));
      } else {
        expect(choice.problemAt(8).stem, contains('안쪽으로 갈수록 커져요'));
        expect(choice.problemAt(12).choices, allOf(contains('범례'), isNot(contains('도로'))));
        expect(choice.problemAt(14).stem, contains('종이 크기가 같은'));
      }
      for (final format in WorksheetFormat.values) {
        final request = WorksheetRequest(
          unit: unit,
          format: format,
          composition: WorksheetComposition.problemsOnly,
          counts: const {WorksheetProblemKind.conceptCheck: 16, WorksheetProblemKind.practice: 16},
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