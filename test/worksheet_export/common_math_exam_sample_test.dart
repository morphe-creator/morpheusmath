import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_prop.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';

import 'package:morpheusmath/features/worksheet_export/src/markup/elem_exam_markup.dart';

import 'support.dart';

typedef Slot = (ElemUnit, int, int, String);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('공통수학2: 명제부터 무리함수까지 앱 문항 20개를 동일하게 Word와 PDF에 출제', () async {
    final plan = <Slot>[
      (unitH1Prop, 0, 1, '명제 · 진리집합'),
      (unitH1Prop, 1, 1, '명제 · 반례'),
      (unitH1Prop, 2, 1, '명제 · 역과 대우'),
      (unitH1Prop, 3, 1, '명제 · 필요조건과 충분조건'),
      (unitH1Prop, 4, 2, '명제 · 절대부등식'),
      (unitH1Fn, 0, 1, '함수 · 정의와 대응'),
      (unitH1Fn, 0, 2, '함수 · 일대일대응'),
      (unitH1Fn, 1, 1, '합성함수 · 함숫값'),
      (unitH1Fn, 1, 2, '합성함수 · 식과 계수'),
      (unitH1Fn, 2, 1, '역함수 · 값과 성질'),
      (unitH1Fn, 2, 2, '역함수 · 식'),
      (unitH1Fn, 3, 1, '유리식 · 약분 또는 통분'),
      (unitH1Fn, 4, 2, '유리함수 · 기본형 응용'),
      (unitH1Fn, 5, 1, '유리함수 · 평행이동'),
      (unitH1Fn, 6, 1, '유리함수 · 일반형의 점근선'),
      (unitH1Fn, 7, 2, '유리함수 · 직선과의 위치 관계'),
      (unitH1Fn, 8, 1, '무리식 · 정의 조건 또는 유리화'),
      (unitH1Fn, 9, 2, '무리함수 · 기본형 응용'),
      (unitH1Fn, 10, 1, '무리함수 · 시작점과 평행이동'),
      (unitH1Fn, 11, 2, '무리함수 · 역함수 또는 직선과의 교점'),
    ];
    final rng = Random(82480);
    final seen = <String>{};
    final drawn = <WorksheetProblem>[];
    for (var i = 0; i < plan.length; i++) {
      final (unit, tree, stage, topic) = plan[i];
      final generator = unit.trees[tree].stages[stage].gen;
      ElemProblem? selected;
      final offsets = List<int>.generate(10, (j) => j)..shuffle(rng);
      for (var n = 0; n < 80; n++) {
        final p = generator(rng, offsets[n % offsets.length]);
        if (p.ox ||
            p.figure != null ||
            p.choiceFigures != null ||
            p.answer.trim().isEmpty ||
            p.explanation.trim().isEmpty ||
            p.prompt.contains('아래 그림') ||
            p.prompt.contains('위 그림') ||
            seen.contains(p.prompt))
          continue;
        final choices = p.choices;
        if (choices != null &&
            (!choices.contains(p.answer) ||
                choices.toSet().length != choices.length)) {
          continue;
        }
        selected = p;
        break;
      }
      expect(selected, isNotNull, reason: topic);
      final q = selected!;
      seen.add(q.prompt);
      final options = q.choices?.toList() ?? <String>[];
      options.shuffle(rng);
      drawn.add(
        WorksheetProblem(
          kind: options.isEmpty
              ? WorksheetProblemKind.essay
              : WorksheetProblemKind.practice,
          stem: elemExamMarkup(q.prompt),
          choices: options.map(elemExamMarkup).toList(),
          answerIndex: options.isEmpty ? null : options.indexOf(q.answer),
          answerText: options.isEmpty ? elemExamMarkup(q.answer) : null,
          explanation: [elemExamMarkup(q.explanation)],
          sourceLabel: '',
          topic: topic,
        ),
      );
    }
    final questions = [
      ...drawn.where((q) => q.isChoice),
      ...drawn.where((q) => !q.isChoice),
    ];
    expect(questions, hasLength(20));
    expect(questions.map((q) => q.dedupeKey).toSet(), hasLength(20));
    final unit = WorksheetUnitSpec(
      id: 'preview-commonmath2-proposition-to-radical',
      badge: '고1',
      title: '명제부터 무리함수까지',
      subtitle: '40분 · 객관식은 답을 고르고, 나머지는 풀이와 답을 쓰시오.',
      course: const WorksheetCourse(
        id: 'math/commonMath2',
        label: '공통수학 2 모의시험',
        gradeLabel: '고1',
        themeColor: 0xff263c64,
      ),
      summary: const [],
      explanation: const [],
      sources: const [],
    );
    final folder = outDir('design_math_dec11');
    final fonts = pdfFonts();
    MaterialImage? banner;
    final original = Platform.environment['WORKSHEET_BANNER_FILE'];
    if (original != null) {
      final bytes = await File(original).readAsBytes();
      final image = await ui.instantiateImageCodec(bytes);
      final frame = await image.getNextFrame();
      expect(frame.image.width, 1984);
      expect(frame.image.height, 793);
      banner = MaterialImage(bytes, frame.image.width, frame.image.height);
      frame.image.dispose();
      image.dispose();
    }
    final write = Platform.environment['WORKSHEET_DESIGN_PREVIEW'] == '1';
    for (final format in WorksheetFormat.values) {
      final out = await WorksheetExporter.render(
        WorksheetRequest(
          unit: unit,
          composition: WorksheetComposition.problemsOnly,
          format: format,
          includeAnswers: false,
          examPaper: true,
          counts: {
            WorksheetProblemKind.practice: questions
                .where((q) => q.isChoice)
                .length,
            WorksheetProblemKind.essay: questions
                .where((q) => !q.isChoice)
                .length,
          },
        ),
        fonts: fonts,
        problems: questions,
        closingBanner: banner,
      );
      if (format == WorksheetFormat.docx) {
        final zip = ZipDecoder().decodeBytes(out);
        final xml = utf8.decode(
          zip.findFile('word/document.xml')!.content as List<int>,
        );
        expect(xml, contains('명제부터 무리함수까지'));
        expect(xml, isNot(contains('빠른 정답표')));
        expect(xml.contains('<m:oMath'), isTrue, reason: 'stacked fractions and radicals must be real Word equations');
      } else {
        expect(ascii.decode(out.sublist(0, 5)), '%PDF-');
      }
      if (write) {
        final label = banner == null ? '배너_미포함_시안' : 'QR_포함';
        final f = await File(
          '${folder.path}/모페스쿨_고1_공통수학2_명제부터_무리함수_모의시험_$label.${format.ext}',
        ).writeAsBytes(out);
        print('MATH_OUTPUT ${f.path}');
      }
    }
    if (write) {
      final manifest = File('${folder.path}/검토용_문항목록.json');
      await manifest.writeAsString(
        const JsonEncoder.withIndent(' ').convert([
          for (final q in questions)
            {
              'topic': q.topic,
              'stem': q.stem,
              'options': q.choices,
              'answer': q.isChoice ? q.choices[q.answerIndex!] : q.answerText,
              'reason': q.explanation,
            },
        ]),
      );
      print('MATH_MANIFEST ${manifest.path}');
    }
  });
}
