import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_postprocess.dart';
import 'package:path_provider/path_provider.dart';

/// 빠른 AI 분석소 프리미엄 Word(.docx).
///
/// 기존 영어 Word 규칙(맑은 고딕, 순수 Dart ZIP + OOXML, 문항 갈라짐 방지
/// keepNext·keepLines·cantSplit, 배점 미표기, 문서 맨 끝 모페스쿨 안내 상자)을 따른다.
/// 구역(1단/2단)을 몇 번이든 바꿀 수 있게 따로 만든다(기존 빌더는 건드리지 않는다).
class QuickEnglishAiDocxBuilder {
  QuickEnglishAiDocxBuilder._(this.result)
      : theme = result.level.themeHex,
        tint = switch (result.level) {
          QuickAiLevel.low => 'E8F5EE',
          QuickAiLevel.mid => 'E6F1F3',
          QuickAiLevel.high => 'F0E9F8',
        };

  final QuickAiResult result;
  final String theme;
  final String tint;

  static const ink = '1B3A4B';
  static const gold = 'C4A35A';
  static const soft = 'F3F6F7';
  static const hairline = 'D0D7DA';
  static const muted = '5A6A72';
  static const purple = '6B3FA0';
  static const purpleTint = 'F0E9F8';
  static const font = 'Malgun Gothic';

  static const _pageW = 11906;
  static const _pageH = 16838;
  static const _margin = 900;
  static const _colGap = 360;
  static const _fullW = _pageW - _margin * 2;

  final StringBuffer _body = StringBuffer();
  int _cols = 1;
  String? _startType;

  static MorpheClosingNotice get closingNotice =>
      const MorpheClosingNotice(path: QuickEnglishAiConfig.appPath);

  /// 결과 → .docx 바이트.
  static List<int> build(QuickAiResult result) {
    final b = QuickEnglishAiDocxBuilder._(result);
    if (result.type == QuickAiOutputType.problemSet) {
      b._writeProblemSet();
    } else {
      b._writeWorkbook();
    }
    b._closing();
    return b._zip();
  }

  static String fileNameFor(QuickAiResult r, {String ext = 'docx'}) {
    final base = r.title.length > 40 ? r.title.substring(0, 40) : r.title;
    final kind = r.type == QuickAiOutputType.problemSet ? '문제세트' : '워크북';
    return '${base}_${r.labels.fileTag}_${kind}_${r.level.labelKo}.$ext'
        .replaceAll(RegExp(r'[\\/:*?"<>|\n\r]'), '_');
  }

  static Future<File> save(QuickAiResult result, {Directory? directory}) async {
    final dir = directory ?? await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}${fileNameFor(result)}');
    await file.writeAsBytes(build(result));
    return file;
  }

  // ───────────── 문제세트 ─────────────

  void _writeProblemSet() {
    final r = result;
    final lvl = r.level;
    _cover(
      title: r.title,
      subtitle: '문제세트 · ${r.labels.style(lvl)}',
      badge: lvl.badgeKo,
    );
    _p([_r(r.labels.detail(lvl), size: 18, color: muted)], after: 120);

    // Part 1 핵심 정리
    _banner(r.labels.part1);
    if (lvl == QuickAiLevel.low) {
      if (r.topic.isNotEmpty) _keyBox('이 글은 무엇에 관한 글일까요?', r.topic);
    } else {
      final lines = <String>[
        if (r.topic.isNotEmpty) '주제: ${r.topic}',
        if (r.gist.isNotEmpty) '요지: ${r.gist}',
        if (r.suggestedTitle.isNotEmpty) '제목: ${r.suggestedTitle}',
      ];
      if (lines.isNotEmpty) _keyBox('글의 핵심 요약', lines.join('\n'));
      if (r.flow.isNotEmpty) {
        _table(
          widths: const [1800, 8306],
          header: r.labels.flowHeader,
          rows: [for (final f in r.flow) [f.key, f.value]],
        );
      }
    }
    if (r.vocab.isNotEmpty) {
      _subTitle(lvl == QuickAiLevel.low ? r.labels.vocabTitleLow : r.labels.vocabTitleMid);
      if (lvl == QuickAiLevel.low) {
        _table(
          widths: const [1700, 1300, 1500, 1800, 3806],
          header: r.labels.vocabHeadLow,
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
          boldFirst: true,
        );
      } else {
        _table(
          widths: const [2000, 1100, 2700, 2300, 2006],
          header: r.labels.vocabHeadMid,
          rows: [
            for (final v in r.vocab)
              [v.word, v.pos, v.meaning, v.synonyms, v.antonyms],
          ],
          boldFirst: true,
        );
      }
    }

    // Part 2 구문 직독직해 (새 쪽)
    _section(columns: 1, nextPage: true);
    _banner(r.labels.part2);
    _sentenceTable(withTip: true);
    if (r.grammarPoints.isNotEmpty) {
      _keyBox(
        lvl == QuickAiLevel.high ? r.labels.pointsHigh : r.labels.pointsMid,
        r.grammarPoints.map((g) => '• $g').join('\n'),
      );
    }

    // Part 3 문제지
    _sheet(
      title: lvl == QuickAiLevel.low ? r.labels.sheetLow : r.labels.sheetMid,
      questions: r.questions,
    );
    _answers(title: '빠른 정답표 & 상세 해설', questions: r.questions);

    if (r.hasAdvanced) {
      _section(columns: 1, nextPage: true);
      _banner(r.labels.part4, color: purple, fill: purpleTint);
      if (r.lexicon.isNotEmpty) {
        _subTitle(r.labels.lexiconTitle, color: purple);
        _table(
          widths: const [1800, 2300, 1800, 4206],
          header: r.labels.lexiconHead,
          rows: [
            for (final l in r.lexicon)
              [l.word, l.synonyms, l.antonyms, l.paraphrase],
          ],
          headerFill: purple,
          boldFirst: true,
        );
      }
      if (r.traps.isNotEmpty) {
        _subTitle(r.labels.trapsTitle, color: purple);
        _table(
          widths: const [600, 2800, 3400, 3306],
          header: r.labels.trapsHead,
          rows: [
            for (final t in r.traps) ['☐', t.point, t.trap, t.tip],
          ],
          headerFill: purple,
        );
      }
      _sheet(
        title: '심화 변형 문제지',
        questions: r.advancedQuestions,
        color: purple,
        nextPage: false,
      );
      _answers(
        title: '심화 빠른 정답표 & 상세 해설',
        questions: r.advancedQuestions,
        color: purple,
      );
    }
  }

  /// 문제지: (1단) 제목·반·번호·이름 → (2단) 이어지는 번호 문항.
  void _sheet({
    required String title,
    required List<QaQuestion> questions,
    String? color,
    bool nextPage = true,
  }) {
    final c = color ?? theme;
    _section(columns: 1, nextPage: nextPage);
    _p(
      [_r(title, bold: true, size: 30, color: c)],
      align: 'center',
      before: nextPage ? 0 : 240,
      after: 40,
      keepNext: true,
    );
    _p(
      [
        _r('${result.title}  ·  ${result.level.badgeKo}', size: 18, color: muted),
      ],
      align: 'center',
      after: 100,
      keepNext: true,
    );
    _nameBox();
    _p(
      [_r('※ 각 문항의 정답을 쓰세요. 객관식은 ①~⑤ 중 하나를 고르세요.', size: 17, color: muted)],
      after: 80,
      bottomBorder: '000000',
    );
    _section(columns: 2);
    String? lastSection;
    for (final q in questions) {
      if (q.section != lastSection) {
        lastSection = q.section;
        _p(
          [_r('■ ${q.section}', bold: true, size: 19, color: c)],
          before: 120,
          after: 40,
          keepNext: true,
        );
      }
      _questionBlock(q);
    }
  }

  void _questionBlock(QaQuestion q) {
    final inner = StringBuffer()
      ..write(_pXml(
        [_r('${q.number}. ', bold: true, size: 20), ..._markup(q.stem, size: 20)],
        keepNext: true,
        before: 60,
        after: 60,
        hanging: 300,
      ));
    void boxed(String text, {String border = '888888', bool bold = false}) {
      final box = StringBuffer();
      for (final line in text.split('\n')) {
        if (line.trim().isEmpty) continue;
        box.write(_pXml(
          bold ? [_r(line, bold: true, size: 18)] : _markup(line, size: 18),
          keepNext: true,
          after: 20,
          line: 264,
        ));
      }
      inner.write(_tableXml(
        widths: const [4800],
        rows: [
          [box.toString()],
        ],
        border: border,
        cantSplit: true,
        rawCells: true,
      ));
      inner.write(_pXml(const [], after: 20));
    }

    // 모의고사형: 주어진 문장·글 상자 → 지문 → 요약문 상자.
    if (q.given.isNotEmpty) boxed(q.given, border: '333333');
    if (q.passage.isNotEmpty) boxed(q.passage);
    if (q.after.isNotEmpty) {
      inner.write(_pXml([_r('↓', bold: true, size: 20)], align: 'center', keepNext: true, after: 20));
      boxed(q.after, border: '333333');
    }
    if (q.isMc) {
      if (QuickEnglishAiPostProcessor.isMarkerOnly(q.options)) {
        inner.write(_pXml([_r(QaQuestion.markers.join('   '), size: 19)], left: 280));
      } else {
        for (var i = 0; i < q.options.length; i++) {
          inner.write(_pXml(
            [_r('${QaQuestion.markers[i]} ', size: 19), ..._markup(q.options[i], size: 19)],
            keepNext: i < q.options.length - 1,
            left: 280,
            hanging: 280,
            after: 20,
          ));
        }
      }
    } else if (q.kind == 'ox') {
      inner.write(_pXml([_r('( O  /  X )', bold: true, size: 19)], align: 'right'));
    } else {
      final lines = switch (q.kind) {
        'writing' => 3,
        'order' => 2,
        _ => 1,
      };
      for (var i = 0; i < lines; i++) {
        inner.write(_lineXml(keepNext: i < lines - 1));
      }
    }
    _keepBlock(inner.toString());
  }

  void _answers({
    required String title,
    required List<QaQuestion> questions,
    String? color,
  }) {
    final c = color ?? theme;
    _section(columns: 1, nextPage: true);
    _banner(title, color: c, fill: c == purple ? purpleTint : tint);
    if (questions.isEmpty) return;
    // 빠른 정답표: 10문항씩 번호/정답 두 줄.
    for (var s = 0; s < questions.length; s += 10) {
      final chunk = questions.sublist(s, (s + 10).clamp(0, questions.length));
      final w = (_fullW / chunk.length).floor();
      _table(
        widths: [for (final _ in chunk) w],
        header: [for (final q in chunk) '${q.number}'],
        rows: [
          [for (final q in chunk) q.isMc ? q.answerLabel : (q.kind == 'ox' ? q.answer : '서술')],
        ],
        headerFill: c,
        center: true,
      );
    }
    _subTitle('상세 해설', color: c);
    _table(
      widths: const [800, 3000, 6306],
      header: const ['번호', '정답', '해설'],
      rows: [
        for (final q in questions)
          ['${q.number}', q.answerLabel, q.explanation.isEmpty ? '-' : q.explanation],
      ],
      headerFill: c,
      boldFirst: true,
    );
  }

  // ───────────── 학원형 워크북 ─────────────

  void _writeWorkbook() {
    final r = result;
    _cover(
      title: r.title,
      subtitle: '학원형 워크북 · ${r.level.styleKo(r.type)}',
      badge: r.level.badgeKo,
    );
    _nameBox(withDate: true);
    _p([_r(r.level.detailKo(r.type), size: 17, color: muted)], after: 120);

    for (final step in r.workbookSteps) {
      _stepBanner(step);
      switch (step.step) {
        case 1:
          _sentenceTable(withTip: false);
        case 2:
          _vocabTest(step);
        default:
          for (final item in step.items) {
            _workbookItem(step, item);
          }
      }
    }

    // 정답지
    _section(columns: 1, nextPage: true);
    _banner('워크북 빠른 정답지');
    for (final step in r.workbookSteps) {
      if (step.step == 1 || step.items.isEmpty) continue;
      _subTitle('STEP ${step.step}. ${step.title}');
      if (step.step == 2) {
        _table(
          widths: const [700, 3000, 6406],
          header: const ['번호', '단어·숙어', '뜻'],
          rows: [
            for (final i in step.items) ['${i.number}', i.prompt, i.answer],
          ],
          headerFill: theme,
        );
        continue;
      }
      final hasExplain = step.items.any((i) => i.explanation.isNotEmpty);
      _table(
        widths: hasExplain ? const [700, 4600, 4806] : const [700, 9406],
        header: hasExplain ? const ['번호', '정답', '해설'] : const ['번호', '정답'],
        rows: [
          for (final i in step.items)
            [
              '${i.number}',
              i.answer,
              if (hasExplain) i.explanation,
            ],
        ],
        headerFill: theme,
      );
    }
  }

  /// STEP 배너: 같은 테두리·음영 두 문단(제목 / 안내)이 한 상자로 이어진다.
  /// 표 대신 문단으로 써서 다음 문항과 keepNext로 붙는다(쪽 끝에 배너만 남지 않게).
  void _stepBanner(QaWorkbookStep step) {
    final bdr = '<w:pBdr>'
        '<w:top w:val="single" w:sz="8" w:space="4" w:color="$theme"/>'
        '<w:left w:val="single" w:sz="8" w:space="4" w:color="$theme"/>'
        '<w:bottom w:val="single" w:sz="8" w:space="4" w:color="$theme"/>'
        '<w:right w:val="single" w:sz="8" w:space="4" w:color="$theme"/>'
        '</w:pBdr><w:shd w:val="clear" w:color="auto" w:fill="$tint"/>';
    _body.write(
      '<w:p><w:pPr><w:keepNext/><w:keepLines/>$bdr'
      '<w:spacing w:before="280" w:after="0"/><w:ind w:left="100" w:right="100"/></w:pPr>'
      '${_r('  STEP ${step.step}  ', bold: true, size: 22, color: 'FFFFFF', shade: theme)}'
      '${_r('   ${step.title}', bold: true, size: 22, color: ink)}</w:p>'
      '<w:p><w:pPr><w:keepNext/><w:keepLines/>$bdr'
      '<w:spacing w:before="0" w:after="120"/><w:ind w:left="100" w:right="100"/></w:pPr>'
      '${_r(step.instruction, size: 17, color: muted)}</w:p>',
    );
  }

  void _vocabTest(QaWorkbookStep step) {
    final items = step.items;
    final n = items.length;
    if (n == 0) return;
    final rows = <List<String>>[];
    for (var i = 0; i < n; i++) {
      final other = items[(i + n ~/ 2) % n];
      rows.add(['${i + 1}', items[i].prompt, '', '${i + 1}', other.answer, '']);
    }
    _table(
      widths: const [500, 2100, 2453, 500, 2100, 2453],
      header: const ['No', '영어', '뜻 쓰기 (영→한)', 'No', '우리말', '영어 쓰기 (한→영)'],
      rows: rows,
      headerFill: theme,
      rowHeight: 460,
    );
  }

  void _workbookItem(QaWorkbookStep step, QaWorkbookItem item) {
    final lvl = result.level;
    final inner = StringBuffer();
    inner.write(_pXml(
      [_r('${item.number}. ', bold: true, size: 20, color: theme), ..._markup(item.prompt, size: 20)],
      keepNext: true,
      before: 60,
      after: 40,
      hanging: 300,
    ));
    switch (step.step) {
      case 3:
        if (lvl == QuickAiLevel.high) inner.write(_lineXml());
      case 4:
        break;
      case 5:
        if (lvl == QuickAiLevel.low) {
          inner.write(_pXml([_r('( O  /  X )', bold: true, size: 19)], align: 'right'));
        } else {
          inner.write(_pXml(
            [_r('틀린 부분: ____________________   →   고친 표현: ____________________', size: 18, color: muted)],
            left: 300,
            before: 80,
          ));
        }
      case 6:
        if (item.chunks.isNotEmpty) {
          final box = _pXml([_r(item.chunks.join('   /   '), bold: true, size: 19, color: ink)], align: 'center', before: 40, after: 40);
          inner.write(_tableXml(
            widths: const [10106],
            rows: [
              [box],
            ],
            fills: [tint],
            border: theme,
            rawCells: true,
            cantSplit: true,
          ));
        }
        if (item.sub.isNotEmpty) {
          inner.write(_pXml([_r('조건: ${item.sub}', size: 17, color: muted)], left: 300, before: 40));
        }
        inner.write(_lineXml(keepNext: lvl == QuickAiLevel.high));
        if (lvl == QuickAiLevel.high) inner.write(_lineXml());
      case 7:
        if (item.sub.isNotEmpty) {
          inner.write(_pXml([_r('힌트: ${item.sub}', size: 17, color: muted)], left: 300, keepNext: true));
        }
        inner.write(_lineXml(keepNext: true));
        inner.write(_lineXml());
    }
    _keepBlock(inner.toString());
  }

  // ───────────── 공통 블록 ─────────────

  void _sentenceTable({required bool withTip}) {
    final rows = <List<String>>[];
    for (final s in result.sentences) {
      final cell = StringBuffer()
        ..write(_pXml([_r(s.chunked, bold: true, size: 19, color: ink)], after: 30, line: 264));
      if (s.direct.isNotEmpty) {
        cell.write(_pXml([_r('${result.labels.rowDirect}  ', bold: true, size: 17, color: theme), _r(s.direct, size: 17)], after: 20));
      }
      if (s.ko.isNotEmpty) {
        cell.write(_pXml([_r('${result.labels.rowKo}  ', bold: true, size: 17, color: theme), _r(s.ko, size: 17)], after: 20));
      }
      if (withTip && s.tip.isNotEmpty) {
        cell.write(_pXml([_r('${result.labels.rowTip}  ', bold: true, size: 17, color: gold), _r(s.tip, size: 17, color: muted)], after: 20));
      }
      rows.add([
        _pXml([_r('${s.no}', bold: true, size: 19, color: theme)], align: 'center'),
        cell.toString(),
      ]);
    }
    _body.write(_tableXml(
      widths: const [700, 9406],
      header: [result.labels.analysisHeadNo, result.labels.analysisHead],
      rows: rows,
      headerFill: theme,
      rawCells: true,
      cantSplit: true,
      border: hairline,
    ));
    _p(const [], after: 60);
  }

  void _cover({required String title, required String subtitle, required String badge}) {
    final left = _pXml([_r(badge, bold: true, size: 24, color: 'FFFFFF')], align: 'center', before: 80, after: 80);
    final right = _pXml([_r(title, bold: true, size: 34, color: 'FFFFFF')], before: 60, after: 30) +
        _pXml([_r(subtitle, size: 19, color: 'E4EEF0')], after: 10) +
        _pXml([_r(result.labels.studioName, size: 16, color: 'C9D6DA')], after: 50);
    _body.write(_tableXml(
      widths: const [1900, 8206],
      rows: [
        [left, right],
      ],
      fills: [theme, ink],
      border: ink,
      rawCells: true,
      cantSplit: true,
    ));
    _p(const [], after: 80);
  }

  void _nameBox({bool withDate = false}) {
    String head(String t) => _pXml([_r(t, bold: true, size: 19)], align: 'center', before: 40, after: 40);
    final blank = _pXml([_r(' ', size: 19)], before: 40, after: 40);
    final cells = <String>[head('반'), blank, head('번호'), blank, head('이름'), blank];
    final widths = withDate
        ? const [800, 1300, 800, 1300, 800, 2600, 800, 1706]
        : const [900, 1700, 900, 1700, 900, 4006];
    if (withDate) cells.addAll([head('날짜'), blank]);
    _body.write(_tableXml(
      widths: widths,
      rows: [cells],
      fills: [
        for (var i = 0; i < cells.length; i++) i.isEven ? 'EDEDED' : 'FFFFFF',
      ],
      border: '000000',
      rawCells: true,
      cantSplit: true,
    ));
    _p(const [], after: 40);
  }

  /// 큰 구역 제목: 왼쪽 굵은 색띠 + 연한 음영 문단(keepNext).
  void _banner(String text, {String? color, String? fill}) {
    final c = color ?? theme;
    _body.write(
      '<w:p><w:pPr><w:keepNext/><w:keepLines/><w:pBdr>'
      '<w:left w:val="single" w:sz="36" w:space="6" w:color="$c"/>'
      '<w:bottom w:val="single" w:sz="4" w:space="2" w:color="$hairline"/>'
      '</w:pBdr><w:shd w:val="clear" w:color="auto" w:fill="${fill ?? tint}"/>'
      '<w:spacing w:before="200" w:after="120"/><w:ind w:left="160"/></w:pPr>'
      '${_r(text, bold: true, size: 26, color: c == purple ? purple : ink)}</w:p>',
    );
  }

  void _subTitle(String text, {String? color}) {
    _p([_r('▶ $text', bold: true, size: 21, color: color ?? theme)], before: 160, after: 60, keepNext: true);
  }

  void _keyBox(String label, String text) {
    final inner = StringBuffer()
      ..write(_pXml([_r(label, bold: true, size: 18, color: theme)], before: 20, after: 20));
    for (final line in text.split('\n')) {
      inner.write(_pXml([_r(line, size: 19, color: ink)], after: 30, line: 276));
    }
    _body.write(_tableXml(
      widths: const [10106],
      rows: [
        [inner.toString()],
      ],
      fills: [tint],
      border: theme,
      rawCells: true,
      cantSplit: true,
    ));
    _p(const [], after: 80);
  }

  void _keepBlock(String innerXml) {
    _body.write(
      '<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="nil"/>'
      '<w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>'
      '<w:tblCellMar><w:left w:w="0" w:type="dxa"/><w:right w:w="0" w:type="dxa"/></w:tblCellMar>'
      '</w:tblPr><w:tblGrid><w:gridCol w:w="5000"/></w:tblGrid>'
      '<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="5000" w:type="pct"/></w:tcPr>'
      '$innerXml${_pXml(const [], after: 60)}</w:tc></w:tr></w:tbl>',
    );
    _gap();
  }

  /// 표와 표 사이 아주 작은 빈 문단. 없으면 Word·LibreOffice가 붙은 표를 하나로 합친다.
  void _gap() => _body.write(
        '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="120" w:lineRule="exact"/></w:pPr></w:p>',
      );

  void _closing() {
    if (_cols != 1) _section(columns: 1);
    _p(const [], after: 120);
    final lines = MorpheClosingNotice(path: result.labels.appPath).lines;
    final inner = StringBuffer();
    for (var i = 0; i < lines.length; i++) {
      inner.write(_pXml(
        [_r(lines[i], bold: i == 0, size: i == 0 ? 20 : 17, color: i == 0 ? ink : muted)],
        align: 'center',
        before: i == 0 ? 80 : 0,
        after: i == lines.length - 1 ? 80 : 20,
        keepNext: i < lines.length - 1,
      ));
    }
    _body.write(_tableXml(
      widths: const [10106],
      rows: [
        [inner.toString()],
      ],
      fills: [soft],
      border: gold,
      borderSize: 12,
      rawCells: true,
      cantSplit: true,
    ));
    _gap();
  }

  // ───────────── 저수준 XML ─────────────

  void _section({required int columns, bool nextPage = false}) {
    if (columns == 1 && _cols == 1) {
      // 1단 → 1단은 구역을 나누지 않고 쪽 나눔만 쓴다.
      if (nextPage) _body.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
      return;
    }
    _body.write('<w:p><w:pPr>${_sectPr(_cols, _startType)}</w:pPr></w:p>');
    _cols = columns;
    _startType = nextPage ? 'nextPage' : 'continuous';
  }

  String _sectPr(int columns, String? type) {
    final t = type == null ? '' : '<w:type w:val="$type"/>';
    final cols = columns == 2
        ? '<w:cols w:num="2" w:space="$_colGap" w:sep="1"/>'
        : '<w:cols w:num="1"/>';
    return '<w:sectPr><w:headerReference w:type="default" r:id="rIdHeader"/>'
        '<w:footerReference w:type="default" r:id="rIdFooter"/>$t'
        '<w:pgSz w:w="$_pageW" w:h="$_pageH"/>'
        '<w:pgMar w:top="$_margin" w:right="$_margin" w:bottom="$_margin" w:left="$_margin" '
        'w:header="450" w:footer="450" w:gutter="0"/>$cols</w:sectPr>';
  }

  void _p(
    List<String> runs, {
    String? align,
    int before = 0,
    int after = 60,
    bool keepNext = false,
    String? bottomBorder,
  }) {
    _body.write(_pXml(
      runs,
      align: align,
      before: before,
      after: after,
      keepNext: keepNext,
      bottomBorder: bottomBorder,
    ));
  }

  static String _pXml(
    List<String> runs, {
    String? align,
    int before = 0,
    int after = 60,
    bool keepNext = false,
    int left = 0,
    int hanging = 0,
    int line = 0,
    String? bottomBorder,
  }) {
    final pPr = StringBuffer('<w:pPr>');
    if (keepNext) pPr.write('<w:keepNext/><w:keepLines/>');
    if (bottomBorder != null) {
      pPr.write('<w:pBdr><w:bottom w:val="single" w:sz="12" w:space="4" w:color="$bottomBorder"/></w:pBdr>');
    }
    pPr.write('<w:spacing w:before="$before" w:after="$after"'
        '${line > 0 ? ' w:line="$line" w:lineRule="auto"' : ''}/>');
    if (left > 0 || hanging > 0) {
      pPr.write('<w:ind w:left="${left + hanging}"${hanging > 0 ? ' w:hanging="$hanging"' : ''}/>');
    }
    if (align != null) pPr.write('<w:jc w:val="$align"/>');
    pPr.write('</w:pPr>');
    return '<w:p>$pPr${runs.join()}</w:p>';
  }

  /// 필기용 밑줄 한 줄(문단 아래 테두리).
  static String _lineXml({bool keepNext = false}) => '<w:p><w:pPr>'
      '${keepNext ? '<w:keepNext/><w:keepLines/>' : ''}'
      '<w:pBdr><w:bottom w:val="single" w:sz="6" w:space="1" w:color="9AA5AA"/></w:pBdr>'
      '<w:spacing w:before="300" w:after="40"/><w:ind w:left="300"/></w:pPr>'
      '${_r(' ', size: 18)}</w:p>';

  static String _r(
    String text, {
    bool bold = false,
    bool underline = false,
    int size = 20,
    String? color,
    String? shade,
  }) {
    final rPr = StringBuffer('<w:rPr>')
      ..write('<w:rFonts w:ascii="$font" w:hAnsi="$font" w:eastAsia="$font" w:cs="$font"/>');
    if (bold) rPr.write('<w:b/><w:bCs/>');
    if (color != null) rPr.write('<w:color w:val="$color"/>');
    rPr.write('<w:sz w:val="$size"/><w:szCs w:val="$size"/>');
    if (underline) rPr.write('<w:u w:val="single"/>');
    if (shade != null) rPr.write('<w:shd w:val="clear" w:color="auto" w:fill="$shade"/>');
    rPr.write('</w:rPr>');
    return '<w:r>$rPr<w:t xml:space="preserve">${escape(text)}</w:t></w:r>';
  }

  static final _markupRe = RegExp(r'([①②③④⑤])\[([^\]]+)\]|<u>(.*?)</u>|\[([^\]/]+)/([^\]]+)\]');

  /// ①[word] → ① + 밑줄 word, <u>x</u> → 밑줄, [A / B] → 굵게.
  static List<String> _markup(String text, {int size = 20, String? color}) {
    final runs = <String>[];
    var last = 0;
    for (final m in _markupRe.allMatches(text)) {
      if (m.start > last) runs.add(_r(text.substring(last, m.start), size: size, color: color));
      if (m.group(1) != null) {
        runs.add(_r('${m.group(1)}', bold: true, size: size, color: color));
        runs.add(_r(m.group(2)!, underline: true, size: size, color: color));
      } else if (m.group(3) != null) {
        runs.add(_r(m.group(3)!, underline: true, size: size, color: color));
      } else {
        runs.add(_r('[${m.group(4)!.trim()} / ${m.group(5)!.trim()}]', bold: true, size: size, color: color));
      }
      last = m.end;
    }
    if (last < text.length) runs.add(_r(text.substring(last), size: size, color: color));
    return runs;
  }

  void _table({
    required List<int> widths,
    List<String>? header,
    required List<List<String>> rows,
    String? headerFill,
    bool boldFirst = false,
    bool center = false,
    int rowHeight = 0,
  }) {
    final cells = <List<String>>[
      for (final row in rows)
        [
          for (var i = 0; i < row.length; i++)
            [
              for (final line in row[i].split('\n'))
                _pXml(
                  [_r(line, size: 18, bold: boldFirst && i == 0, color: ink)],
                  align: center ? 'center' : null,
                  before: 30,
                  after: 30,
                ),
            ].join(),
        ],
    ];
    _body.write(_tableXml(
      widths: widths,
      header: header,
      rows: cells,
      headerFill: headerFill ?? theme,
      rawCells: true,
      cantSplit: true,
      border: hairline,
      rowHeight: rowHeight,
      centerHeader: true,
    ));
    _p(const [], after: 60);
  }

  static String _tableXml({
    required List<int> widths,
    List<String>? header,
    required List<List<String>> rows,
    List<String>? fills,
    String? headerFill,
    String border = hairline,
    int borderSize = 4,
    bool rawCells = false,
    bool cantSplit = false,
    bool keepNextRows = false,
    int rowHeight = 0,
    bool centerHeader = false,
  }) {
    String b(String side) =>
        '<w:$side w:val="single" w:sz="$borderSize" w:space="0" w:color="$border"/>';
    final buf = StringBuffer(
      '<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>${b('top')}${b('left')}${b('bottom')}${b('right')}${b('insideH')}${b('insideV')}</w:tblBorders>'
      '<w:tblCellMar><w:top w:w="40" w:type="dxa"/><w:left w:w="90" w:type="dxa"/>'
      '<w:bottom w:w="40" w:type="dxa"/><w:right w:w="90" w:type="dxa"/></w:tblCellMar>'
      '</w:tblPr><w:tblGrid>${widths.map((w) => '<w:gridCol w:w="$w"/>').join()}</w:tblGrid>',
    );
    String tc(String inner, int i, {String? fill}) {
      final w = i < widths.length ? widths[i] : widths.last;
      final shd = fill == null ? '' : '<w:shd w:val="clear" w:color="auto" w:fill="$fill"/>';
      final body = inner.contains('<w:p>') || inner.contains('<w:p ') ? inner : _pXml([_r(inner, size: 18)]);
      final content = body.endsWith('</w:p>') ? body : '$body${_pXml(const [], after: 0)}';
      return '<w:tc><w:tcPr><w:tcW w:w="$w" w:type="dxa"/>$shd<w:vAlign w:val="center"/></w:tcPr>$content</w:tc>';
    }

    String trPr({bool isHeader = false}) {
      final parts = StringBuffer();
      if (cantSplit) parts.write('<w:cantSplit/>');
      if (isHeader) parts.write('<w:tblHeader/>');
      if (rowHeight > 0 && !isHeader) parts.write('<w:trHeight w:val="$rowHeight"/>');
      return parts.isEmpty ? '' : '<w:trPr>$parts</w:trPr>';
    }

    if (header != null) {
      buf.write('<w:tr>${trPr(isHeader: true)}');
      for (var i = 0; i < header.length; i++) {
        buf.write(tc(
          _pXml([_r(header[i], bold: true, size: 18, color: 'FFFFFF')],
              align: centerHeader ? 'center' : null, before: 30, after: 30, keepNext: true),
          i,
          fill: headerFill ?? ink,
        ));
      }
      buf.write('</w:tr>');
    }
    for (final row in rows) {
      buf.write('<w:tr>${trPr()}');
      for (var i = 0; i < row.length; i++) {
        final inner = rawCells ? row[i] : _pXml([_r(row[i], size: 18)]);
        final cellXml = keepNextRows
            ? inner.replaceAll(RegExp(r'<w:pPr>(?!<w:keepNext/>)'), '<w:pPr><w:keepNext/>')
            : inner;
        buf.write(tc(cellXml, i, fill: fills != null && i < fills.length ? fills[i] : null));
      }
      buf.write('</w:tr>');
    }
    buf.write('</w:tbl>');
    return buf.toString();
  }

  static final _invalidXml = RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F]');

  static String escape(String text) => text
      .replaceAll(_invalidXml, '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  // ───────────── 패키지 ─────────────

  List<int> _zip() {
    const ns = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"';
    final document = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document $ns><w:body>$_body${_sectPr(_cols, _startType)}</w:body></w:document>';
    final kind = result.type == QuickAiOutputType.problemSet ? '문제세트' : '학원형 워크북';
    final headerTitle = result.title.length > 48 ? '${result.title.substring(0, 48)}…' : result.title;
    final header = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:hdr $ns><w:p><w:pPr><w:pBdr><w:bottom w:val="single" w:sz="12" w:space="4" w:color="$theme"/></w:pBdr>'
        '<w:tabs><w:tab w:val="right" w:pos="${_fullW - 10}"/></w:tabs><w:spacing w:before="0" w:after="60"/></w:pPr>'
        '${_r('$headerTitle · $kind', size: 16, color: muted)}<w:r><w:tab/></w:r>'
        '${_r('모페스쿨 빠른 AI 분석소 · ${result.level.badgeKo}', bold: true, size: 16, color: theme)}</w:p></w:hdr>';
    String fld(String inner) =>
        '<w:r><w:rPr><w:rFonts w:ascii="$font" w:hAnsi="$font" w:eastAsia="$font"/><w:color w:val="$muted"/>'
        '<w:sz w:val="16"/></w:rPr>$inner</w:r>';
    final footer = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:ftr $ns><w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="40" w:after="0"/></w:pPr>'
        '${_r('- ', size: 16, color: muted)}${fld('<w:fldChar w:fldCharType="begin"/>')}'
        '${fld('<w:instrText xml:space="preserve"> PAGE </w:instrText>')}${fld('<w:fldChar w:fldCharType="end"/>')}'
        '${_r(' -    ${MorpheClosingNotice.shortFooter}', size: 16, color: muted)}</w:p></w:ftr>';
    const styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:docDefaults><w:rPrDefault><w:rPr>'
        '<w:rFonts w:ascii="$font" w:hAnsi="$font" w:eastAsia="$font" w:cs="$font"/>'
        '<w:sz w:val="20"/><w:szCs w:val="20"/><w:lang w:val="ko-KR" w:eastAsia="ko-KR"/>'
        '</w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="60" w:line="264" w:lineRule="auto"/>'
        '</w:pPr></w:pPrDefault></w:docDefaults>'
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>'
        '<w:style w:type="table" w:default="1" w:styleId="TableNormal"><w:name w:val="Normal Table"/>'
        '<w:tblPr><w:tblInd w:w="0" w:type="dxa"/><w:tblCellMar><w:top w:w="0" w:type="dxa"/>'
        '<w:left w:w="108" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/><w:right w:w="108" w:type="dxa"/>'
        '</w:tblCellMar></w:tblPr></w:style></w:styles>';
    const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
        '<Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>'
        '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>'
        '</Types>';
    const rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';
    const docRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
        '<Relationship Id="rIdHeader" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>'
        '<Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>'
        '</Relationships>';

    final archive = Archive();
    void add(String name, String xml) {
      final bytes = utf8.encode(xml);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    add('[Content_Types].xml', contentTypes);
    add('_rels/.rels', rels);
    add('word/_rels/document.xml.rels', docRels);
    add('word/document.xml', document);
    add('word/styles.xml', styles);
    add('word/header1.xml', header);
    add('word/footer1.xml', footer);
    return ZipEncoder().encode(archive)!;
  }
}
