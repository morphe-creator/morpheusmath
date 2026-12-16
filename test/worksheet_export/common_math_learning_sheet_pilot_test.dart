import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/worksheet_export/src/markup/elem_exam_markup.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('공용 학습지 PDF 견본: 공통수학2 유리함수·무리함수', () async {
    const plan = [
      (6, 1, '일반형의 점근선', r'\frac'),
      (7, 2, '유리함수와 직선의 교점', r'\frac'),
      (8, 1, '무리식의 계산과 조건', r'\sqrt'),
      (10, 1, '무리함수의 평행이동', r'\sqrt'),
      (11, 2, '무리함수의 응용', r'\sqrt'),
    ];
    final rng = Random(20261213);
    final seen = <String>{};
    final questions = <WorksheetProblem>[];
    for (final (tree, stage, title, mathToken) in plan) {
      final gen = unitH1Fn.trees[tree].stages[stage].gen;
      ElemProblem? selected;
      for (var i = 0; i < 200; i++) {
        final q = gen(rng, i % 10);
        final stem = elemExamMarkup(q.prompt);
        final choices = q.choices;
        if (q.ox ||
            q.figure != null ||
            q.choiceFigures != null ||
            q.answer.trim().isEmpty ||
            q.explanation.trim().isEmpty ||
            !stem.contains(mathToken) ||
            seen.contains(stem) ||
            ['아래 그림', '위 그림', '다음 그림'].any(q.prompt.contains) ||
            (choices != null &&
                (!choices.contains(q.answer) ||
                    choices.toSet().length != choices.length))) {
          continue;
        }
        selected = q;
        break;
      }
      expect(selected, isNotNull, reason: title);
      final q = selected!;
      final stem = elemExamMarkup(q.prompt);
      seen.add(stem);
      final options = [...?q.choices]..shuffle(rng);
      questions.add(
        WorksheetProblem(
          kind: options.isEmpty
              ? WorksheetProblemKind.essay
              : WorksheetProblemKind.practice,
          stem: stem,
          choices: options.map(elemExamMarkup).toList(),
          answerIndex: options.isEmpty ? null : options.indexOf(q.answer),
          answerText: options.isEmpty ? elemExamMarkup(q.answer) : null,
          explanation: [elemExamMarkup(q.explanation)],
          topic: title,
          sourceLabel: title,
        ),
      );
    }

    final orderedQuestions = [
      ...questions.where((q) => q.isChoice),
      ...questions.where((q) => !q.isChoice),
    ];
    final unit = WorksheetUnitSpec(
      id: 'preview-commonmath2-rational-radical',
      badge: '고1',
      title: '유리함수와 무리함수',
      subtitle: '점근선과 시작점을 먼저 찾고, 교점의 후보가 원래 식을 만족하는지 확인해요.',
      course: const WorksheetCourse(
        id: 'math/commonMath2',
        label: '공통수학 2',
        gradeLabel: '고1',
        themeColor: 0xff263c64,
      ),
      summary: const [
        ConceptHeading('유리함수: 점근선부터'),
        ConceptParagraph(
          r'$y=\frac{ax+b}{cx+d}$에서 $c\ne0$이고 $ad\ne bc$라면, 분모가 0이 되는 $x=-\frac{d}{c}$와 일차항 계수의 비 $y=\frac{a}{c}$가 두 점근선이에요. 분자와 분모가 함께 0이 되는 경우는 먼저 약분 여부를 확인해요.',
        ),
        ConceptKeyBox([
          r'$y=\frac{2x+3}{x-1}$은 $x=1$, $y=2$가 점근선이에요. $x=0$을 넣으면 $y=-3$이므로 그래프가 지나는 점 $(0,-3)$을 찍어 어느 쪽 가지인지 확인할 수 있어요.',
          '직선과의 교점은 두 식을 같게 놓고 구해요. 분모가 0인 값은 원래 식에 넣을 수 없으니 후보에서 제외해요.',
        ], title: '유형 길잡이 · 빠른 그래프 확인'),
        ConceptHeading('무리함수: 근호 안이 0인 곳부터'),
        ConceptParagraph(
          r'$y=\sqrt{a(x-p)}+q$에서 $a\ne0$이면 시작점은 $(p,q)$예요. 그래프가 어느 쪽으로 뻗는지는 $a(x-p)\ge0$에서 결정해요.',
        ),
        ConceptKeyBox([
          r'$y=\sqrt{2-x}+1$의 시작점은 $(2,1)$이에요. $2-x\ge0$이므로 왼쪽으로 뻗어요.',
          '직선과의 교점을 찾을 때 근호를 한쪽에 두고, 맞은편이 0 이상인지 확인한 뒤 제곱해요. 구한 후보는 제곱하기 전 식에 다시 넣어 확인해요.',
        ], title: '유형 길잡이 · 제곱하기 전 조건'),
      ],
      explanation: const [],
      sources: const [],
    );
    expect(questions, hasLength(5));
    expect(questions.map((q) => q.dedupeKey).toSet(), hasLength(5));
    WorksheetRequest req(WorksheetFormat format) => WorksheetRequest(
      unit: unit,
      docType: WorksheetDocType.summary,
      composition: WorksheetComposition.conceptAndProblems,
      format: format,
      includeAnswers: true,
      counts: {
        WorksheetProblemKind.practice: questions
            .where((q) => q.isChoice)
            .length,
        WorksheetProblemKind.essay: questions.where((q) => !q.isChoice).length,
      },
    );

    final bytes = await WorksheetExporter.render(
      req(WorksheetFormat.pdf),
      fonts: pdfFonts(),
      problems: orderedQuestions,
    );
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    final docx = await WorksheetExporter.render(
      req(WorksheetFormat.docx),
      problems: orderedQuestions,
    );
    final xml = utf8.decode(
      ZipDecoder().decodeBytes(docx).findFile('word/document.xml')!.content
          as List<int>,
    );
    expect(xml, contains('유형 길잡이'));
    expect(xml, contains('<m:f>'));
    expect(xml, contains('<m:rad>'));
    expect(xml, contains('정답'));
    if (Platform.environment['WORKSHEET_DESIGN_PREVIEW'] == '1') {
      final dir = await Directory(
        '${Directory.systemTemp.path}/morpheus_worksheet_pilot_20261213',
      ).create(recursive: true);
      final file = await File(
        '${dir.path}/모페스쿨_수학_공용양식_견본.pdf',
      ).writeAsBytes(bytes, flush: true);
      print('MATH_PILOT ${file.path}');
    }
  });
}
