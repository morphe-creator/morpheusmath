import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/core/pdf/quick_ai_pdf_kit.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_postprocess.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_docx_builder.dart';
import 'package:path_provider/path_provider.dart';

/// 빠른 분석소 PDF (영어 · 비문학 공용).
///
/// Word([QuickEnglishAiDocxBuilder])와 같은 순서·같은 문구([QuickAiLabels])·같은 마무리 상자.
/// 태블릿 필기용으로 한글 글꼴(GothicA1)을 PDF 안에 심는다.
class QuickAiPdfBuilder {
  QuickAiPdfBuilder._(this.result, ByteData regular, ByteData bold)
      : theme = QuickAiPdfColors.hex(result.level.themeHex),
        tint = QuickAiPdfColors.hex(switch (result.level) {
          QuickAiLevel.low => 'E8F5EE',
          QuickAiLevel.mid => 'E6F1F3',
          QuickAiLevel.high => 'F0E9F8',
        }) {
    pdf = QuickAiPdf(
      regularFont: regular,
      boldFont: bold,
      theme: theme,
      tint: tint,
      title: result.title,
      footerLabel: '${result.title}  ·  ${result.level.badgeKo}  ·  ${result.labels.studioName}',
    );
  }

  final QuickAiResult result;
  final int theme;
  final int tint;
  late final QuickAiPdf pdf;

  static const fontRegularAsset = 'assets/fonts/worksheet/GothicA1-Regular.ttf';
  static const fontBoldAsset = 'assets/fonts/worksheet/GothicA1-Bold.ttf';

  static const _ink = QuickAiPdfColors.ink;
  static const _muted = QuickAiPdfColors.muted;
  static const _gold = QuickAiPdfColors.gold;
  static const _purple = QuickAiPdfColors.purple;

  /// 결과 → PDF 바이트. 글꼴 바이트는 [rootBundle] 또는 테스트에서 넘긴다.
  static Future<Uint8List> build(
    QuickAiResult result, {
    required ByteData regularFont,
    required ByteData boldFont,
  }) async {
    final b = QuickAiPdfBuilder._(result, regularFont, boldFont);
    if (result.type == QuickAiOutputType.problemSet) {
      b._problemSet();
    } else {
      b._workbook();
    }
    return b.pdf.finish(closing: MorpheClosingNotice(path: result.labels.appPath));
  }

  static String fileNameFor(QuickAiResult r) =>
      QuickEnglishAiDocxBuilder.fileNameFor(r, ext: 'pdf');

  static Future<File> save(QuickAiResult result, {Directory? directory}) async {
    final regular = await rootBundle.load(fontRegularAsset);
    final bold = await rootBundle.load(fontBoldAsset);
    final bytes = await build(result, regularFont: regular, boldFont: bold);
    final dir = directory ?? await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}${fileNameFor(result)}');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  // ───────────── 문제세트 ─────────────

  void _problemSet() {
    final r = result;
    final lb = r.labels;
    final lvl = r.level;
    pdf.place(pdf.cover(
      title: r.title,
      subtitle: '문제세트 · ${lb.style(lvl)}',
      badge: lvl.badgeKo,
      studio: lb.studioName,
    ));
    pdf.space(6);
    pdf.place(pdf.text(lb.detail(lvl), size: 9, color: _muted, after: 6));

    // Part 1
    final lead = <QMake>[pdf.banner(lb.part1)];
    if (lvl == QuickAiLevel.low) {
      if (r.topic.isNotEmpty) {
        pdf.placeGroup([...lead, pdf.keyBox('이 글은 무엇에 관한 글일까요?', r.topic)], after: 6);
      } else {
        pdf.placeGroup(lead);
      }
    } else {
      final ls = <String>[
        if (r.topic.isNotEmpty) '주제: ${r.topic}',
        if (r.gist.isNotEmpty) '요지: ${r.gist}',
        if (r.suggestedTitle.isNotEmpty) '제목: ${r.suggestedTitle}',
      ];
      pdf.placeGroup([...lead, if (ls.isNotEmpty) pdf.keyBox('글의 핵심 요약', ls.join('\n'))], after: 6);
      if (r.flow.isNotEmpty) {
        pdf.placeTable(pdf.table(
          widths: const [1800, 8306],
          header: lb.flowHeader,
          headerFill: theme,
          rows: [for (final f in r.flow) [f.key, f.value]],
        ));
      }
    }
    if (r.vocab.isNotEmpty) {
      final lead2 = [pdf.subTitle(lvl == QuickAiLevel.low ? lb.vocabTitleLow : lb.vocabTitleMid)];
      if (lvl == QuickAiLevel.low) {
        pdf.placeTable(
          pdf.table(
            widths: const [1700, 1300, 1500, 1800, 3806],
            header: lb.vocabHeadLow,
            headerFill: theme,
            boldFirst: true,
            rows: [
              for (final v in r.vocab)
                [
                  v.word,
                  v.pron,
                  v.pos,
                  v.meaning,
                  [v.tip, v.example].where((e) => e.isNotEmpty).join('\n'),
                ],
            ],
          ),
          lead: lead2,
        );
      } else {
        pdf.placeTable(
          pdf.table(
            widths: const [2000, 1100, 2700, 2300, 2006],
            header: lb.vocabHeadMid,
            headerFill: theme,
            boldFirst: true,
            rows: [
              for (final v in r.vocab) [v.word, v.pos, v.meaning, v.synonyms, v.antonyms],
            ],
          ),
          lead: lead2,
        );
      }
    }

    // Part 2 (새 쪽)
    pdf.section(1, nextPage: true);
    pdf.place(pdf.banner(lb.part2));
    _sentenceTable(withTip: true);
    if (r.grammarPoints.isNotEmpty) {
      pdf.place(
        pdf.keyBox(
          lvl == QuickAiLevel.high ? lb.pointsHigh : lb.pointsMid,
          r.grammarPoints.map((g) => '• $g').join('\n'),
        ),
        after: 6,
      );
    }

    // Part 3
    _sheet(
      title: lvl == QuickAiLevel.low ? lb.sheetLow : lb.sheetMid,
      questions: r.questions,
    );
    _answers(title: '빠른 정답표 & 상세 해설', questions: r.questions);

    if (r.hasAdvanced) {
      pdf.section(1, nextPage: true);
      pdf.place(pdf.banner(lb.part4, color: _purple, fill: QuickAiPdfColors.purpleTint));
      if (r.lexicon.isNotEmpty) {
        pdf.placeTable(
          pdf.table(
            widths: const [1800, 2300, 1800, 4206],
            header: lb.lexiconHead,
            headerFill: _purple,
            boldFirst: true,
            rows: [
              for (final l in r.lexicon) [l.word, l.synonyms, l.antonyms, l.paraphrase],
            ],
          ),
          lead: [pdf.subTitle(lb.lexiconTitle, color: _purple)],
        );
      }
      if (r.traps.isNotEmpty) {
        pdf.placeTable(
          pdf.table(
            widths: const [600, 2800, 3400, 3306],
            header: lb.trapsHead,
            headerFill: _purple,
            rows: [
              for (final t in r.traps) ['☐', t.point, t.trap, t.tip],
            ],
          ),
          lead: [pdf.subTitle(lb.trapsTitle, color: _purple)],
        );
      }
      _sheet(
        title: '심화 변형 문제지',
        questions: r.advancedQuestions,
        color: _purple,
        nextPage: false,
      );
      _answers(
        title: '심화 빠른 정답표 & 상세 해설',
        questions: r.advancedQuestions,
        color: _purple,
      );
    }
  }

  /// 문제지: (1단) 제목·반·번호·이름 → (2단) 이어지는 번호 문항.
  void _sheet({
    required String title,
    required List<QaQuestion> questions,
    int? color,
    bool nextPage = true,
  }) {
    final c = color ?? theme;
    pdf.section(1, nextPage: nextPage);
    if (!nextPage) pdf.space(10);
    final nb = pdf.nameBox();
    pdf.placeGroup([
      pdf.text(title, size: 15, bold: true, color: c, align: 'center', after: 2),
      pdf.text('${result.title}  ·  ${result.level.badgeKo}', size: 9, color: _muted, align: 'center', after: 5),
      nb.rows.first,
      pdf.gapBox(3),
      pdf.text('※ 각 문항의 정답을 쓰세요. 객관식은 ①~⑤ 중 하나를 고르세요.', size: 8.5, color: _muted, after: 3),
    ], after: 4);
    pdf.section(2);
    String? lastSection;
    for (final q in questions) {
      if (q.section != lastSection) {
        lastSection = q.section;
        pdf.placeGroup([pdf.text('■ ${q.section}', size: 9.5, bold: true, color: c, before: 5, after: 2), _questionBlock(q)]);
      } else {
        pdf.place(_questionBlock(q));
      }
    }
    pdf.section(1);
  }

  QMake _questionBlock(QaQuestion q) {
    final items = <QMake>[
      pdf.spans(
        [('${q.number}. ', true, _ink), (q.stem, false, _ink)],
        size: 10,
        before: 3,
        after: 3,
      ),
    ];
    // 모의고사형: 주어진 문장·글 상자 → 지문(밑줄 ①~⑤ 는 진짜 밑줄) → 요약문 상자.
    if (q.given.isNotEmpty) {
      items.add(pdf.box(pdf.lines(q.given, size: 9, after: 1), border: 0xFF333333, pad: 4, borderW: 1));
      items.add(pdf.gapBox(3));
    }
    if (q.passage.isNotEmpty) {
      items.add(pdf.box(
        pdf.lines(q.passage, size: 9, after: 1),
        border: 0xFF888888,
        pad: 4,
      ));
      items.add(pdf.gapBox(3));
    }
    if (q.after.isNotEmpty) {
      items.add(pdf.text('↓', size: 9.5, bold: true, align: 'center', after: 1));
      items.add(pdf.box(pdf.lines(q.after, size: 9, after: 1), border: 0xFF333333, pad: 4, borderW: 1));
      items.add(pdf.gapBox(3));
    }
    if (q.isMc) {
      if (QuickEnglishAiPostProcessor.isMarkerOnly(q.options)) {
        items.add(pdf.text(QaQuestion.markers.join('   '), size: 9.5, left: 14));
      } else {
        for (var i = 0; i < q.options.length; i++) {
          items.add(pdf.text('${QaQuestion.markers[i]} ${q.options[i]}', size: 9.5, left: 14, after: 1));
        }
      }
    } else if (q.kind == 'ox') {
      items.add(pdf.text('( O  /  X )', size: 9.5, bold: true, align: 'right'));
    } else {
      final n = switch (q.kind) {
        'writing' => 3,
        'order' => 2,
        _ => 1,
      };
      for (var i = 0; i < n; i++) {
        items.add(pdf.answerLine());
      }
    }
    return pdf.keepBlock(items);
  }

  void _answers({
    required String title,
    required List<QaQuestion> questions,
    int? color,
  }) {
    final c = color ?? theme;
    pdf.section(1, nextPage: true);
    pdf.place(pdf.banner(title, color: c, fill: c == _purple ? QuickAiPdfColors.purpleTint : tint));
    if (questions.isEmpty) return;
    for (var s = 0; s < questions.length; s += 10) {
      final chunk = questions.sublist(s, (s + 10).clamp(0, questions.length));
      pdf.placeTable(
        pdf.table(
          widths: [for (final _ in chunk) 1000],
          header: [for (final q in chunk) '${q.number}'],
          headerFill: c,
          center: true,
          rows: [
            [for (final q in chunk) q.isMc ? q.answerLabel : (q.kind == 'ox' ? q.answer : '서술')],
          ],
        ),
        after: 3,
      );
    }
    pdf.placeTable(
      pdf.table(
        widths: const [800, 3000, 6306],
        header: const ['번호', '정답', '해설'],
        headerFill: c,
        boldFirst: true,
        rows: [
          for (final q in questions) ['${q.number}', q.answerLabel, q.explanation.isEmpty ? '-' : q.explanation],
        ],
      ),
      lead: [pdf.subTitle('상세 해설', color: c)],
    );
  }

  // ───────────── 학원형 워크북 ─────────────

  void _workbook() {
    final r = result;
    final lb = r.labels;
    pdf.place(pdf.cover(
      title: r.title,
      subtitle: '학원형 워크북 · ${r.level.styleKo(r.type)}',
      badge: r.level.badgeKo,
      studio: lb.studioName,
    ));
    pdf.space(4);
    pdf.place(pdf.nameBox(withDate: true).rows.first, after: 4);
    pdf.place(pdf.text(r.level.detailKo(r.type), size: 8.5, color: _muted, after: 6));

    for (final step in r.workbookSteps) {
      final head = _stepBanner(step);
      switch (step.step) {
        case 1:
          pdf.placeGroup([head]);
          _sentenceTable(withTip: false);
        case 2:
          _vocabTest(step, head);
        default:
          for (var i = 0; i < step.items.length; i++) {
            final item = _workbookItem(step, step.items[i]);
            if (i == 0) {
              pdf.placeGroup([head, item]);
            } else {
              pdf.place(item);
            }
          }
      }
    }

    pdf.section(1, nextPage: true);
    pdf.place(pdf.banner('워크북 빠른 정답지'));
    for (final step in r.workbookSteps) {
      if (step.step == 1 || step.items.isEmpty) continue;
      final lead = [pdf.subTitle('STEP ${step.step}. ${step.title}')];
      if (step.step == 2) {
        pdf.placeTable(
          pdf.table(
            widths: const [700, 3000, 6406],
            header: const ['번호', '단어·숙어', '뜻'],
            headerFill: theme,
            rows: [
              for (final i in step.items) ['${i.number}', i.prompt, i.answer],
            ],
          ),
          lead: lead,
        );
        continue;
      }
      final hasExplain = step.items.any((i) => i.explanation.isNotEmpty);
      pdf.placeTable(
        pdf.table(
          widths: hasExplain ? const [700, 4600, 4806] : const [700, 9406],
          header: hasExplain ? const ['번호', '정답', '해설'] : const ['번호', '정답'],
          headerFill: theme,
          rows: [
            for (final i in step.items) ['${i.number}', i.answer, if (hasExplain) i.explanation],
          ],
        ),
        lead: lead,
      );
    }
  }

  QMake _stepBanner(QaWorkbookStep step) => pdf.box(
        pdf.stack([
          pdf.spans(
            [
              ('  STEP ${step.step}  ', true, theme),
              ('   ${step.title}', true, _ink),
            ],
            size: 11,
            after: 2,
          ),
          pdf.text(step.instruction, size: 8.5, color: _muted),
        ]),
        fill: tint,
        border: theme,
        borderW: 1,
      );

  void _vocabTest(QaWorkbookStep step, QMake head) {
    final items = step.items;
    final n = items.length;
    if (n == 0) {
      pdf.placeGroup([head]);
      return;
    }
    final rows = <List<Object>>[];
    for (var i = 0; i < n; i++) {
      final other = items[(i + n ~/ 2) % n];
      rows.add(['${i + 1}', items[i].prompt, '', '${i + 1}', other.answer, '']);
    }
    pdf.placeTable(
      pdf.table(
        widths: const [500, 2100, 2453, 500, 2100, 2453],
        header: const ['No', '영어', '뜻 쓰기 (영→한)', 'No', '우리말', '영어 쓰기 (한→영)'],
        headerFill: theme,
        minH: 23,
        rows: rows,
      ),
      lead: [head],
    );
  }

  QMake _workbookItem(QaWorkbookStep step, QaWorkbookItem item) {
    final lvl = result.level;
    final items = <QMake>[
      pdf.spans(
        [('${item.number}. ', true, theme), (item.prompt, false, _ink)],
        size: 10,
        before: 3,
        after: 2,
      ),
    ];
    switch (step.step) {
      case 3:
        if (lvl == QuickAiLevel.high) items.add(pdf.answerLine());
      case 5:
        if (lvl == QuickAiLevel.low) {
          items.add(pdf.text('( O  /  X )', size: 9.5, bold: true, align: 'right'));
        } else {
          items.add(pdf.text(
            '틀린 부분: ____________________   →   고친 표현: ____________________',
            size: 9,
            color: _muted,
            left: 15,
            before: 4,
          ));
        }
      case 6:
        if (item.chunks.isNotEmpty) {
          items.add(pdf.box(
            pdf.text(item.chunks.join('   /   '), size: 9.5, bold: true, color: _ink, align: 'center'),
            fill: tint,
            border: theme,
            pad: 4,
          ));
        }
        if (item.sub.isNotEmpty) {
          items.add(pdf.text('조건: ${item.sub}', size: 8.5, color: _muted, left: 15, before: 2));
        }
        items.add(pdf.answerLine());
        if (lvl == QuickAiLevel.high) items.add(pdf.answerLine());
      case 7:
        if (item.sub.isNotEmpty) {
          items.add(pdf.text('힌트: ${item.sub}', size: 8.5, color: _muted, left: 15));
        }
        items.add(pdf.answerLine());
        items.add(pdf.answerLine());
    }
    return pdf.keepBlock(items);
  }

  // ───────────── 공통 ─────────────

  void _sentenceTable({required bool withTip}) {
    final lb = result.labels;
    final rows = <List<Object>>[];
    for (final s in result.sentences) {
      final cell = <QMake>[
        pdf.text(s.chunked, size: 9.5, bold: true, color: _ink, after: 2),
        if (s.direct.isNotEmpty)
          pdf.spans([('${lb.rowDirect}  ', true, theme), (s.direct, false, _ink)], size: 8.5, after: 1),
        if (s.ko.isNotEmpty)
          pdf.spans([('${lb.rowKo}  ', true, theme), (s.ko, false, _ink)], size: 8.5, after: 1),
        if (withTip && s.tip.isNotEmpty)
          pdf.spans([('${lb.rowTip}  ', true, _gold), (s.tip, false, _muted)], size: 8.5, after: 1),
      ];
      rows.add([
        pdf.cell('${s.no}', size: 9.5, bold: true, color: theme, align: 'center'),
        pdf.stack(cell),
      ]);
    }
    pdf.placeTable(
      pdf.table(
        widths: const [700, 9406],
        header: [lb.analysisHeadNo, lb.analysisHead],
        headerFill: theme,
        rows: rows,
      ),
    );
  }
}
