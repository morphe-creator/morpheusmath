import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  test('객관식과 서술형 혼합 시험의 문항 번호와 정답 순서를 일치시킨다', () async {
    final unit = WorksheetUnitSpec(
      id: 'mixed-order',
      badge: '공용 출력',
      title: '혼합 문항 검증',
      course: WorksheetCourse(
        id: 'math/mixed-order',
        label: '수학',
        gradeLabel: '고1',
        themeColor: 0xff263c64,
      ),
      summary: [],
      explanation: [],
      sources: [],
    );
    const essay = WorksheetProblem(
      kind: WorksheetProblemKind.essay,
      stem: '서술검증문제',
      answerText: '서술검증답',
      explanation: ['서술검증해설'],
      sourceLabel: '검증',
    );
    const choice = WorksheetProblem(
      kind: WorksheetProblemKind.practice,
      stem: '객관검증문제',
      choices: ['객관검증답', '객관검증오답'],
      answerIndex: 0,
      explanation: ['객관검증해설'],
      sourceLabel: '검증',
    );
    WorksheetRequest request(WorksheetFormat format) => WorksheetRequest(
      unit: unit,
      composition: WorksheetComposition.problemsOnly,
      format: format,
      includeAnswers: true,
    );
    final docx = await WorksheetExporter.render(
      request(WorksheetFormat.docx),
      problems: [essay, choice],
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(docx).findFile('word/document.xml')!.content
          as List<int>,
    );
    expect(xml.indexOf('객관검증문제'), lessThan(xml.indexOf('서술검증문제')));
    expect(xml.indexOf('객관검증해설'), greaterThan(0));
    expect(xml.indexOf('객관검증해설'), lessThan(xml.indexOf('서술검증해설')));
    final pdf = await WorksheetExporter.render(
      request(WorksheetFormat.pdf),
      problems: [essay, choice],
      fonts: pdfFonts(),
    );
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    if (Platform.environment['WORKSHEET_DESIGN_PREVIEW'] == '1') {
      File(
        '${outDir("mixed-order").path}/mixed-order-verification.pdf',
      ).writeAsBytesSync(pdf);
    }
  });
}
