import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

void main() {
  test('Word emits explicit, skipped and implicit bogi labels only once', () async {
    const explicit = MaterialBogi(['FIRST', 'SKIPPED'], labels: ['ㄱ', 'ㄷ']);
    const sequential = MaterialBogi(['SEQUENTIAL', 'SECOND'], labels: ['ㄱ', 'ㄴ']);
    const legacy = MaterialBogi(['LEGACY', 'DEFAULT']);
    expect([explicit.labelAt(0), explicit.labelAt(1)], ['ㄱ', 'ㄷ']);
    expect(legacy.labelAt(1), 'ㄴ');

    const problem = WorksheetProblem(
      kind: WorksheetProblemKind.practice,
      stem: 'Test',
      choices: ['Yes', 'No'],
      answerIndex: 0,
      materials: [explicit, sequential, legacy],
    );
    final unit = WorksheetUnitSpec(
      id: 'labels',
      badge: '',
      title: 'Labels',
      course: const WorksheetCourse(
        id: 'labels', label: 'Labels', gradeLabel: 'High', themeColor: 0xff285d58,
      ),
      summary: const [],
      explanation: const [],
      sources: const [],
    );
    final bytes = await WorksheetExporter.render(
      WorksheetRequest(
        unit: unit,
        format: WorksheetFormat.docx,
        composition: WorksheetComposition.problemsOnly,
        examPaper: true,
        includeAnswers: false,
      ),
      problems: const [problem],
    );
    final doc = ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!;
    final plain = utf8.decode(doc.content).replaceAll(RegExp('<[^>]+>'), '');
    expect(plain, contains('ㄱ. FIRSTㄷ. SKIPPED'));
    expect(plain, contains('ㄱ. SEQUENTIALㄴ. SECOND'));
    expect(plain, contains('ㄱ. LEGACYㄴ. DEFAULT'));
    expect(plain, isNot(matches(RegExp(r'[ㄱ-ㅎ]\.\s*[ㄱ-ㅎ]\.'))));
  });
}
