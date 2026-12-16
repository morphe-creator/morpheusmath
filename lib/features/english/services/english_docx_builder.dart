import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:path_provider/path_provider.dart';

/// Minimal OOXML (.docx) builder shared by English analysis / problem exports.
class EnglishDocxBuilder {
  EnglishDocxBuilder({
    this.title = '영어 자료',
    this.footer = '',
    this.header = '',
    this.headerRight = '',
    this.footerShowPageNumber = false,
    this.examPageFooter = false,
    this.bodyCopyright = '',
    this.omitBodyFooterCredit = false,
  });

  /// 머리말 오른쪽 문구(예: 영어 영역). 비어 있으면 왼쪽만 씁니다.
  final String headerRight;

  /// true이면 꼬리말을 '- 쪽 - © 모페스쿨' 시험지 형식으로 씁니다.
  final bool examPageFooter;

  /// 마지막 구역의 단 수. [endTwoColumnForSingleColumn] 뒤에는 1입니다.
  int _trailingColumns = 1;
  bool _inKeepBlock = false;
  bool _inPassageBox = false;

  bool get _hasFooterPart => footer.trim().isNotEmpty || examPageFooter;

  final String title;
  final String footer;
  /// 머리말 문구. 비어 있으면 머리말 파트를 만들지 않습니다.
  final String header;
  /// true이면 꼬리말 오른쪽에 쪽번호를 둡니다. 기본값은 기존 꼬리말과 같습니다.
  final bool footerShowPageNumber;
  /// 본문 맨 끝에 두는 저작권 안내. 비어 있으면 쓰지 않습니다.
  final String bodyCopyright;
  /// true이면 본문 끝에 footer 문구를 한 줄 더 넣지 않습니다.
  final bool omitBodyFooterCredit;
  final StringBuffer _body = StringBuffer();
  bool _twoColumnBody = false;

  /// 학습자료 스타일 색.
  static const ink = '1B3A4B';
  static const accent = '2A6F7F';
  static const gold = 'C4A35A';
  static const soft = 'F3F6F7';
  static const keyFill = 'EEF5F6';
  static const answerHeader = '1B3A4B';
  static const answerAlt = 'F4F7F8';
  static const hairline = 'D0D7DA';
  static const muted = '5A6A72';

  static String escape(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  void blank() => _body.writeln(_p(''));

  void heading1(String text) {
    _body.writeln(
      '<w:p>'
      '<w:pPr><w:pStyle w:val="Heading1"/>'
      '<w:spacing w:before="240" w:after="120"/></w:pPr>'
      '${_r(text, bold: true, size: 28)}'
      '</w:p>',
    );
  }

  void heading2(String text) {
    _body.writeln(
      '<w:p>'
      '<w:pPr><w:spacing w:before="200" w:after="80"/></w:pPr>'
      '${_r(text, bold: true, size: 24)}'
      '</w:p>',
    );
  }

  void heading3(String text) {
    _body.writeln(
      '<w:p>'
      '<w:pPr><w:spacing w:before="120" w:after="40"/></w:pPr>'
      '${_r(text, bold: true, size: 22)}'
      '</w:p>',
    );
  }

  void paragraph(
    String text, {
    bool bold = false,
    int size = 20,
    String? align,
    bool keepNext = false,
  }) {
    if (text.trim().isEmpty) {
      blank();
      return;
    }
    final jc = (align == null || align.isEmpty) ? '' : '<w:jc w:val="$align"/>';
    final keep = keepNext ? '<w:keepNext/><w:keepLines/>' : '';
    for (final line in text.split('\n')) {
      _body.writeln(
        '<w:p>'
        '<w:pPr>$keep$jc<w:spacing w:after="60"/>'
        '<w:spacing w:line="276" w:lineRule="auto"/></w:pPr>'
        '${_r(line, bold: bold, size: size)}'
        '</w:p>',
      );
    }
  }

  /// 여러 런(밑줄·굵게 혼합)으로 한 문단을 쓴다.
  void paragraphRuns(
    List<DocxTextRun> runs, {
    int size = 20,
  }) {
    if (runs.isEmpty) {
      blank();
      return;
    }
    final parts = StringBuffer();
    for (final run in runs) {
      if (run.text.isEmpty) continue;
      parts.write(
        _r(
          run.text,
          bold: run.bold,
          underline: run.underline,
          size: size,
          color: run.color,
        ),
      );
    }
    if (parts.isEmpty) {
      blank();
      return;
    }
    _body.writeln(
      '<w:p>'
      '<w:pPr><w:spacing w:after="60"/>'
      '<w:spacing w:line="276" w:lineRule="auto"/></w:pPr>'
      '$parts'
      '</w:p>',
    );
  }

  /// 앱 UI와 동일한 [passageSpans] (`t` 텍스트, `u` 밑줄, `m` ①~⑤ 표지)를 Word에 렌더.
  ///
  /// `t == '\n'` 이면 문단을 나눈다. 밑줄 구간에는 OOXML `<w:u w:val="single"/>` 적용.
  void writePassageSpans(List<dynamic> spans, {int size = 20}) {
    if (spans.isEmpty) {
      blank();
      return;
    }
    var current = <DocxTextRun>[];

    void flush() {
      if (current.isEmpty) {
        blank();
      } else {
        paragraphRuns(current, size: size);
      }
      current = <DocxTextRun>[];
    }

    for (final raw in spans) {
      if (raw is! Map) continue;
      final s = Map<String, dynamic>.from(raw);
      final t = (s['t'] ?? '').toString();
      final marker = s['m']?.toString();
      final under = s['u'] == true;

      if (t == '\n') {
        flush();
        continue;
      }

      final parts = t.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) flush();
        final piece = parts[i];
        if (i == 0 && marker != null && marker.isNotEmpty) {
          current.add(DocxTextRun(marker, bold: true));
        }
        if (piece.isNotEmpty) {
          current.add(DocxTextRun(piece, underline: under, bold: under));
        }
      }
    }
    if (current.isNotEmpty) flush();
  }

  void bullet(String text) {
    _body.writeln(
      '<w:p>'
      '<w:pPr><w:ind w:left="360"/><w:spacing w:after="40"/></w:pPr>'
      '${_r('• $text', size: 20)}'
      '</w:p>',
    );
  }

  void divider() {
    paragraph('────────────────────────────────');
  }

  void pageBreak() {
    _body.writeln('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
  }

  /// 작문 칸 — 밑줄 여러 줄.
  void writeLines({int count = 2}) {
    for (var i = 0; i < count; i++) {
      paragraph('________________________________________________');
    }
  }

  /// Why? 등 옆노트 상자.
  void boxedAside(String title, String body) {
    final inner = StringBuffer()
      ..write(_pRuns([DocxTextRun(title, bold: true)], size: 20))
      ..write(_pPlain(body, size: 20));
    _body.writeln(_singleCellTable(inner.toString()));
    blank();
  }

  /// DualPane 좌(요점) / 우(설명).
  void twoColumn({
    required String left,
    required String right,
    String leftHead = '요점',
    String rightHead = '설명',
  }) {
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top')}${_tblBorder('left')}${_tblBorder('bottom')}${_tblBorder('right')}${_tblBorder('insideH')}${_tblBorder('insideV')}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="2340"/><w:gridCol w:w="7020"/></w:tblGrid>'
      '<w:tr>'
      '${_tc(_pRuns([DocxTextRun(leftHead, bold: true)], size: 20), width: 2340)}'
      '${_tc(_pRuns([DocxTextRun(rightHead, bold: true)], size: 20), width: 7020)}'
      '</w:tr>'
      '<w:tr>'
      '${_tc(_pPlain(left, size: 20), width: 2340)}'
      '${_tc(_pPlain(right, size: 20), width: 7020)}'
      '</w:tr>'
      '</w:tbl>',
    );
    blank();
  }

  /// 작문 문항용 2열: 번호+지시 / 쓰기칸.
  void promptWriteRow(String prompt, {String writeHint = '답을 쓰세요'}) {
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top')}${_tblBorder('left')}${_tblBorder('bottom')}${_tblBorder('right')}${_tblBorder('insideH')}${_tblBorder('insideV')}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="5850"/><w:gridCol w:w="3510"/></w:tblGrid>'
      '<w:tr>'
      '${_tc(_pPlain(prompt, size: 20), width: 5850)}'
      '${_tc(_pPlain('$writeHint\n\n________________\n________________', size: 20), width: 3510)}'
      '</w:tr>'
      '</w:tbl>',
    );
    blank();
  }

  /// 표지 띠: 단원 번호 배지 + 제목. 학습자료 스타일에서만 씁니다.
  void coverBand({
    required String badge,
    required String title,
    String subtitle = '',
  }) {
    final badgeInner = StringBuffer()
      ..write(
        '<w:p><w:pPr><w:jc w:val="center"/>'
        '<w:spacing w:before="80" w:after="80"/></w:pPr>'
        '${_r(badge, bold: true, size: 28, color: ink)}'
        '</w:p>',
      );
    final titleInner = StringBuffer()
      ..write(
        '<w:p><w:pPr><w:spacing w:before="60" w:after="40"/></w:pPr>'
        '${_r(title, bold: true, size: 36, color: 'FFFFFF')}'
        '</w:p>',
      );
    if (subtitle.trim().isNotEmpty) {
      titleInner.write(
        '<w:p><w:pPr><w:spacing w:before="0" w:after="60"/></w:pPr>'
        '${_r(subtitle, size: 20, color: 'E4EEF0')}'
        '</w:p>',
      );
    }
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>${_tblBorder('top', color: ink, sz: 8)}'
      '${_tblBorder('left', color: ink, sz: 8)}'
      '${_tblBorder('bottom', color: ink, sz: 8)}'
      '${_tblBorder('right', color: ink, sz: 8)}'
      '${_tblBorder('insideV', color: ink, sz: 4)}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="1600"/><w:gridCol w:w="7760"/></w:tblGrid>'
      '<w:tr>'
      '${_tc(badgeInner.toString(), width: 1600, fill: gold, valign: 'center')}'
      '${_tc(titleInner.toString(), width: 7760, fill: ink, valign: 'center')}'
      '</w:tr>'
      '</w:tbl>',
    );
    blank();
  }

  /// 큰 구역 제목(개념정리, 용어정리 등): 왼쪽 색띠.
  void accentHeading1(String text) {
    _barHeading(text, size: 28, fill: soft, bar: accent);
  }

  /// 소제목: 왼쪽 얇은 색띠.
  void accentHeading2(String text) {
    _barHeading(text, size: 24, fill: 'FFFFFF', bar: accent);
  }

  void accentHeading3(String text) {
    _body.writeln(
      '<w:p>'
      '<w:pPr><w:spacing w:before="160" w:after="40"/></w:pPr>'
      '${_r(text, bold: true, size: 22, color: ink)}'
      '</w:p>',
    );
  }

  void _barHeading(
    String text, {
    required int size,
    required String fill,
    required String bar,
  }) {
    final inner = '<w:p><w:pPr><w:spacing w:before="60" w:after="60"/></w:pPr>'
        '${_r(text, bold: true, size: size, color: ink)}'
        '</w:p>';
    final barCell =
        '<w:p><w:pPr><w:spacing w:before="0" w:after="0"/></w:pPr>${_r(' ', size: 4)}</w:p>';
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top', color: hairline, sz: 4)}'
      '${_tblBorder('bottom', color: hairline, sz: 4)}'
      '${_tblBorder('left', color: bar, sz: 4)}'
      '${_tblBorder('right', color: hairline, sz: 4)}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="140"/><w:gridCol w:w="9220"/></w:tblGrid>'
      '<w:tr>'
      '${_tc(barCell, width: 140, fill: bar)}'
      '${_tc(inner, width: 9220, fill: fill)}'
      '</w:tr>'
      '</w:tbl>',
    );
  }

  /// '한 줄 정리' 등 핵심 문장을 왼쪽 강조 상자에 담습니다.
  void keyPointBox(String text, {String label = '한 줄 정리'}) {
    var body = text.trim();
    const prefixes = <String>[
      '한 줄 정리 : ',
      '한 줄 정리: ',
      '한 줄 정리 :',
      '한 줄 정리:',
    ];
    for (final prefix in prefixes) {
      if (body.startsWith(prefix)) {
        body = body.substring(prefix.length).trim();
        break;
      }
    }
    final inner = StringBuffer()
      ..write(
        '<w:p><w:pPr><w:spacing w:before="20" w:after="20"/></w:pPr>'
        '${_r(label, bold: true, size: 18, color: accent)}'
        '</w:p>',
      )
      ..write(
        '<w:p><w:pPr><w:spacing w:before="0" w:after="40"/>'
        '<w:spacing w:line="276" w:lineRule="auto"/></w:pPr>'
        '${_r(body, size: 20, color: ink)}'
        '</w:p>',
      );
    final barCell =
        '<w:p><w:pPr><w:spacing w:before="0" w:after="0"/></w:pPr>${_r(' ', size: 4)}</w:p>';
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top', color: accent, sz: 8)}'
      '${_tblBorder('bottom', color: accent, sz: 8)}'
      '${_tblBorder('left', color: accent, sz: 8)}'
      '${_tblBorder('right', color: accent, sz: 8)}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="140"/><w:gridCol w:w="9220"/></w:tblGrid>'
      '<w:tr>'
      '${_tc(barCell, width: 140, fill: accent)}'
      '${_tc(inner.toString(), width: 9220, fill: keyFill)}'
      '</w:tr>'
      '</w:tbl>',
    );
    blank();
  }

  /// 정답·해설 표를 시작합니다.
  void beginAnswerTable({
    String left = '번호',
    String mid = '정답',
    String right = '해설',
  }) {
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top', color: ink, sz: 8)}'
      '${_tblBorder('left', color: hairline, sz: 4)}'
      '${_tblBorder('bottom', color: ink, sz: 8)}'
      '${_tblBorder('right', color: hairline, sz: 4)}'
      '${_tblBorder('insideH', color: hairline, sz: 4)}'
      '${_tblBorder('insideV', color: hairline, sz: 4)}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="900"/><w:gridCol w:w="3200"/><w:gridCol w:w="5260"/></w:tblGrid>',
    );
    answerTableRow(left, mid, right, header: true);
  }

  void answerTableRow(
    String no,
    String answer,
    String explain, {
    bool header = false,
    bool alt = false,
  }) {
    final fill = header ? answerHeader : (alt ? answerAlt : 'FFFFFF');
    final color = header ? 'FFFFFF' : ink;
    String cell(String t, int w, {bool center = false, bool bold = false}) =>
        _tc(
          '<w:p><w:pPr><w:spacing w:before="40" w:after="40"/>'
          '${center ? '<w:jc w:val="center"/>' : ''}'
          '</w:pPr>${_r(t, bold: bold, size: 18, color: color)}</w:p>',
          width: w,
          fill: fill,
          valign: 'center',
        );
    _body.writeln(
      '<w:tr>'
      '${cell(no, 900, center: true, bold: true)}'
      '${cell(answer, 3200, bold: header)}'
      '${cell(explain, 5260, bold: header)}'
      '</w:tr>',
    );
  }

  void endAnswerTable() {
    _body.writeln('</w:tbl>');
    blank();
  }

  /// 본문 맨 끝 저작권 안내 상자.
  void copyrightBlock(String text) {
    final lines = text.split('\n');
    final inner = StringBuffer();
    for (var i = 0; i < lines.length; i++) {
      inner.write(
        '<w:p><w:pPr><w:jc w:val="center"/>'
        '<w:spacing w:before="${i == 0 ? 80 : 0}" w:after="${i == lines.length - 1 ? 80 : 20}"/>'
        '</w:pPr>'
        '${_r(lines[i], size: i == 0 ? 18 : 16, color: muted, bold: i == 0)}'
        '</w:p>',
      );
    }
    _body.writeln(
      '<w:tbl>'
      '<w:tblPr>'
      '<w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top', color: gold, sz: 12)}'
      '${_tblBorder('bottom', color: gold, sz: 12)}'
      '${_tblBorder('left', color: hairline, sz: 4)}'
      '${_tblBorder('right', color: hairline, sz: 4)}'
      '</w:tblBorders>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="9360"/></w:tblGrid>'
      '<w:tr>${_tc(inner.toString(), width: 9360, fill: soft)}</w:tr>'
      '</w:tbl>',
    );
  }


  /// 제목(1단) 닫고 이후 본문을 양단 흐름으로 쓴다.
  ///
  /// 다음 구역(2단)을 continuous로 닫으므로 제목과 본문이 같은 쪽에서 시작한다.
  void beginTwoColumnBody() {
    _twoColumnBody = true;
    _trailingColumns = 2;
    _body.writeln(_sectionParagraph(columns: 1, type: 'continuous'));
  }

  /// 2단을 닫고 다음 쪽부터 1단(정답·해설)으로 바꾼다.
  void endTwoColumnForSingleColumn() {
    if (_inKeepBlock) endKeepBlock();
    if (_trailingColumns != 2) {
      pageBreak();
      return;
    }
    _body.writeln(_sectionParagraph(columns: 2, type: 'continuous'));
    _trailingColumns = 1;
    _answerSectionNextPage = true;
  }

  bool _answerSectionNextPage = false;

  /// 시험지 표지: 올해 모의평가 제목 + 과목 영역 + 반·번호·이름 칸.
  void writeExamCover({String subjectArea = '영어 영역'}) {
    final year = DateTime.now().year;
    paragraph('$year학년도 모페스쿨 실전 모의평가', size: 18, align: 'center');
    _body.writeln(
      '<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="20" w:after="120"/></w:pPr>'
      '${_r(subjectArea, bold: true, size: 40)}'
      '</w:p>',
    );
    String head(String t) =>
        '<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="40" w:after="40"/></w:pPr>${_r(t, bold: true)}</w:p>';
    String line(String t, {bool center = true}) =>
        '<w:p><w:pPr>${center ? '<w:jc w:val="center"/>' : ''}<w:spacing w:before="40" w:after="40"/></w:pPr>${_r(t)}</w:p>';
    _body.writeln(
      '<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top', color: '000000', sz: 8)}'
      '${_tblBorder('left', color: '000000', sz: 8)}'
      '${_tblBorder('bottom', color: '000000', sz: 8)}'
      '${_tblBorder('right', color: '000000', sz: 8)}'
      '${_tblBorder('insideV', color: '000000', sz: 8)}'
      '</w:tblBorders></w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="900"/><w:gridCol w:w="1600"/>'
      '<w:gridCol w:w="900"/><w:gridCol w:w="1600"/>'
      '<w:gridCol w:w="900"/><w:gridCol w:w="3566"/></w:tblGrid><w:tr>'
      '${_tc(head('반'), width: 900, fill: 'EDEDED', valign: 'center')}'
      '${_tc(line('________'), width: 1600, valign: 'center')}'
      '${_tc(head('번호'), width: 900, fill: 'EDEDED', valign: 'center')}'
      '${_tc(line('________'), width: 1600, valign: 'center')}'
      '${_tc(head('이름'), width: 900, fill: 'EDEDED', valign: 'center')}'
      '${_tc(line('____________________', center: false), width: 3566, valign: 'center')}'
      '</w:tr></w:tbl>',
    );
    _body.writeln(
      '<w:p><w:pPr><w:pBdr><w:bottom w:val="single" w:sz="18" w:space="4" w:color="000000"/></w:pBdr>'
      '<w:spacing w:before="60" w:after="80"/></w:pPr>'
      '${_r('※ 각 문항의 정답을 보기 번호로 쓰세요.', size: 17, color: muted)}'
      '</w:p>',
    );
  }

  static const choiceMarkers = ['①', '②', '③', '④', '⑤'];

  static String choiceMarker(int index) =>
      (index >= 0 && index < choiceMarkers.length)
          ? choiceMarkers[index]
          : '(${index + 1})';

  /// 보기 앞에 붙어 온 A. / 1) / ① 같은 번호를 떼어 낸다.
  static String stripChoicePrefix(String raw) {
    var t = raw.trim();
    for (final m in choiceMarkers) {
      if (t.startsWith(m)) return t.substring(m.length).trim();
    }
    final m = RegExp(r'^\(?([A-Ea-e1-5])[.)]\s*').firstMatch(t);
    if (m != null) return t.substring(m.end).trim();
    return t;
  }

  /// 보기 문자열이 ① / A. / 1. 같은 번호만인지.
  static bool isMarkerOnlyOption(String raw) {
    final t = raw.trim();
    return t.isNotEmpty && stripChoicePrefix(t).isEmpty;
  }

  /// 보기 목록이 전부 번호뿐이면(밑줄 지문 문항처럼) true.
  static bool areMarkerOnlyOptions(List<String> options) {
    return options.isNotEmpty && options.every(isMarkerOnlyOption);
  }

  /// 굵은 문항 번호 + 발문. [score]가 있을 때만 [n점]을 붙인다.
  void writeItemStem(int number, String stem, {int? score}) {
    final runs = <DocxTextRun>[
      DocxTextRun('$number. ', bold: true),
      DocxTextRun(stem),
    ];
    if (score != null && score > 0) {
      runs.add(DocxTextRun('  [$score점]', color: '555555'));
    }
    _body.writeln(
      '<w:p><w:pPr><w:keepNext/><w:keepLines/>'
      '<w:spacing w:before="120" w:after="60"/><w:ind w:left="300" w:hanging="300"/></w:pPr>'
      '${runs.map((r) => _r(r.text, bold: r.bold, size: 21, color: r.color)).join()}'
      '</w:p>',
    );
  }

  /// 보기 ①~⑤.
  ///
  /// 목록이 번호만이면(밑줄 지문 문항) 한 줄에 `①  ②  ③  ④  ⑤`로 쓴다.
  /// 본문이 있는 보기는 `①  본문` 각 줄. 어떤 경우에도 번호 뒤에 빈 줄을 만들지 않는다.
  void writeChoices(List<String> options) {
    if (options.isEmpty) return;
    if (areMarkerOnlyOptions(options)) {
      final line = [
        for (var i = 0; i < options.length; i++) choiceMarker(i),
      ].join('  ');
      _body.writeln(
        '<w:p><w:pPr><w:spacing w:after="40"/><w:ind w:left="280"/></w:pPr>'
        '${_r(line, size: 19)}'
        '</w:p>',
      );
      return;
    }
    for (var i = 0; i < options.length; i++) {
      final body = stripChoicePrefix(options[i]);
      final text = body.isEmpty ? choiceMarker(i) : '${choiceMarker(i)}  $body';
      _body.writeln(
        '<w:p><w:pPr>${i < options.length - 1 ? '<w:keepNext/>' : ''}'
        '<w:spacing w:after="20"/><w:ind w:left="280" w:hanging="280"/></w:pPr>'
        '${_r(text, size: 19)}'
        '</w:p>',
      );
    }
  }

  /// 지문을 얇은 테두리 상자에 담는다.
  void beginPassageBox() {
    if (_inPassageBox) return;
    _inPassageBox = true;
    _body.writeln(
      '<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders>'
      '${_tblBorder('top', color: '888888', sz: 4)}'
      '${_tblBorder('left', color: '888888', sz: 4)}'
      '${_tblBorder('bottom', color: '888888', sz: 4)}'
      '${_tblBorder('right', color: '888888', sz: 4)}'
      '</w:tblBorders></w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="4800"/></w:tblGrid>'
      '<w:tr><w:trPr><w:cantSplit/></w:trPr>'
      '<w:tc><w:tcPr><w:tcW w:w="5000" w:type="pct"/>'
      '<w:tcMar><w:top w:w="60" w:type="dxa"/><w:left w:w="100" w:type="dxa"/>'
      '<w:bottom w:w="60" w:type="dxa"/><w:right w:w="100" w:type="dxa"/></w:tcMar></w:tcPr>',
    );
  }

  void endPassageBox() {
    if (!_inPassageBox) return;
    _inPassageBox = false;
    _body.writeln('<w:p><w:pPr><w:spacing w:after="0"/></w:pPr></w:p></w:tc></w:tr></w:tbl>');
  }

  /// 문항 하나(발문·지문·보기)를 단·쪽 사이에서 갈라지지 않는 한 행으로 묶는다.
  void beginKeepBlock() {
    if (_inKeepBlock) endKeepBlock();
    _inKeepBlock = true;
    _body.writeln(
      '<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/>'
      '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/>'
      '<w:bottom w:val="nil"/><w:right w:val="nil"/>'
      '<w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>'
      '<w:tblCellMar><w:left w:w="0" w:type="dxa"/><w:right w:w="0" w:type="dxa"/></w:tblCellMar>'
      '</w:tblPr>'
      '<w:tblGrid><w:gridCol w:w="5000"/></w:tblGrid>'
      '<w:tr><w:trPr><w:cantSplit/></w:trPr>'
      '<w:tc><w:tcPr><w:tcW w:w="5000" w:type="pct"/></w:tcPr>',
    );
  }

  void endKeepBlock() {
    if (!_inKeepBlock) return;
    if (_inPassageBox) endPassageBox();
    _inKeepBlock = false;
    _body.writeln('<w:p><w:pPr><w:spacing w:after="60"/></w:pPr></w:p></w:tc></w:tr></w:tbl>');
  }

  /// 본문 끝 모페스쿨 안내 상자.
  void writeClosingNotice(MorpheClosingNotice notice) {
    if (_inKeepBlock) endKeepBlock();
    blank();
    copyrightBlock(notice.blockText);
  }

  String _sectionParagraph({required int columns, String? type}) {
    return '<w:p><w:pPr>${_sectPrXml(columns: columns, type: type)}</w:pPr></w:p>';
  }

  String _sectPrXml({required int columns, String? type}) {
    final headerRef = header.trim().isEmpty
        ? ''
        : '<w:headerReference w:type="default" r:id="rIdHeader"/>';
    final footerRef = _hasFooterPart
        ? '<w:footerReference w:type="default" r:id="rIdFooter"/>'
        : '';
    final typeXml = type == null ? '' : '<w:type w:val="$type"/>';
    final margin = _twoColumnBody
        ? '<w:pgMar w:top="720" w:right="720" w:bottom="900" w:left="720" w:header="500" w:footer="500" w:gutter="0"/>'
        : '<w:pgMar w:top="1134" w:right="1134" w:bottom="1440" w:left="1134" w:header="720" w:footer="720" w:gutter="0"/>';
    final cols = columns == 2
        ? '<w:cols w:num="2" w:space="288" w:sep="1"/>'
        : '<w:cols w:num="1"/>';
    return '<w:sectPr>$headerRef$footerRef$typeXml'
        '<w:pgSz w:w="11906" w:h="16838"/>$margin$cols</w:sectPr>';
  }

  List<int> toBytes() {
    final documentXml = _documentXml();
    final archive = Archive();
    final hasFooter = _hasFooterPart;
    final hasHeader = header.trim().isNotEmpty;

    archive.addFile(ArchiveFile(
      '[Content_Types].xml',
      0,
      utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
${hasFooter ? '  <Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>' : ''}
${hasHeader ? '  <Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>' : ''}
</Types>'''),
    ));

    archive.addFile(ArchiveFile(
      '_rels/.rels',
      0,
      utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>'''),
    ));

    archive.addFile(ArchiveFile(
      'word/_rels/document.xml.rels',
      0,
      utf8.encode('''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
${hasFooter ? '  <Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>' : ''}
${hasHeader ? '  <Relationship Id="rIdHeader" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>' : ''}
</Relationships>'''),
    ));

    archive.addFile(ArchiveFile(
      'word/document.xml',
      0,
      utf8.encode(documentXml),
    ));

    if (hasFooter) {
      archive.addFile(ArchiveFile(
        'word/footer1.xml',
        0,
        utf8.encode(_footerXml()),
      ));
    }
    if (hasHeader) {
      archive.addFile(ArchiveFile(
        'word/header1.xml',
        0,
        utf8.encode(_headerXml()),
      ));
    }

    return ZipEncoder().encode(archive)!;
  }

  Future<File> save({String? fileName, Directory? directory}) async {
    final safe = (fileName ?? '${title}_자료.docx')
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final zip = toBytes();
    final dir = directory ?? await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$safe');
    await file.writeAsBytes(zip);
    return file;
  }

  String _documentXml() {
    final credit = (footer.trim().isEmpty || omitBodyFooterCredit)
        ? ''
        : '<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="240" w:after="80"/></w:pPr>'
            '${_r(footer, size: 18)}'
            '</w:p>';
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>
$_body
$credit
    ${_sectPrXml(columns: _trailingColumns, type: _answerSectionNextPage ? 'nextPage' : (_trailingColumns == 2 ? 'continuous' : null))}
  </w:body>
</w:document>''';
  }

  String _footerXml() {
    if (examPageFooter) {
      String fld(String part) => '<w:r>${_rPrXml(size: 16, color: muted)}$part</w:r>';
      return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr><w:jc w:val="center"/><w:spacing w:before="40" w:after="0"/></w:pPr>
    ${_r('- ', size: 16, color: muted)}${fld('<w:fldChar w:fldCharType="begin"/>')}${fld('<w:instrText xml:space="preserve"> PAGE </w:instrText>')}${fld('<w:fldChar w:fldCharType="end"/>')}${_r(' -    ${MorpheClosingNotice.shortFooter}', size: 16, color: muted)}
  </w:p>
</w:ftr>''';
    }
    if (!footerShowPageNumber) {
      return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr><w:jc w:val="center"/><w:spacing w:before="40" w:after="0"/></w:pPr>
    ${_r(footer, size: 16)}
  </w:p>
</w:ftr>''';
    }
    final pageField = '<w:r>${_rPrXml(size: 16, color: muted)}'
        '<w:fldChar w:fldCharType="begin"/></w:r>'
        '<w:r>${_rPrXml(size: 16, color: muted)}'
        '<w:instrText xml:space="preserve"> PAGE </w:instrText></w:r>'
        '<w:r>${_rPrXml(size: 16, color: muted)}'
        '<w:fldChar w:fldCharType="end"/></w:r>';
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:tbl>
    <w:tblPr>
      <w:tblW w:w="5000" w:type="pct"/>
      <w:tblBorders>
        <w:top w:val="single" w:sz="6" w:space="0" w:color="$hairline"/>
      </w:tblBorders>
    </w:tblPr>
    <w:tblGrid><w:gridCol w:w="7800"/><w:gridCol w:w="1560"/></w:tblGrid>
    <w:tr>
      ${_tc('<w:p><w:pPr><w:spacing w:before="40" w:after="0"/></w:pPr>${_r(footer, size: 16, color: muted)}</w:p>', width: 7800, valign: 'center')}
      ${_tc('<w:p><w:pPr><w:jc w:val="right"/><w:spacing w:before="40" w:after="0"/></w:pPr>${_r('쪽 ', size: 16, color: muted)}$pageField</w:p>', width: 1560, valign: 'center')}
    </w:tr>
  </w:tbl>
</w:ftr>''';
  }

  String _headerXml() {
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:hdr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr>
      <w:jc w:val="left"/>
      <w:spacing w:before="0" w:after="60"/>
      <w:pBdr>
        <w:bottom w:val="single" w:sz="12" w:space="4" w:color="$accent"/>
      </w:pBdr>
      ${headerRight.isEmpty ? '' : '<w:tabs><w:tab w:val="right" w:pos="10400"/></w:tabs>'}
    </w:pPr>
    ${_r(header, size: 16, color: muted)}${headerRight.isEmpty ? '' : '<w:r><w:tab/></w:r>${_r(headerRight, bold: true, size: 16)}'}
  </w:p>
</w:hdr>''';
  }

  static String _tblBorder(String edge, {String color = '8A8A8A', int sz = 4}) =>
      '<w:$edge w:val="single" w:sz="$sz" w:space="0" w:color="$color"/>';

  static String _tc(
    String inner, {
    required int width,
    String? fill,
    String valign = 'top',
  }) {
    final shd = fill == null
        ? ''
        : '<w:shd w:val="clear" w:color="auto" w:fill="$fill"/>';
    final v = valign == 'top' ? '' : '<w:vAlign w:val="$valign"/>';
    return '<w:tc>'
        '<w:tcPr><w:tcW w:w="$width" w:type="dxa"/>'
        '$shd$v'
        '<w:tcMar><w:top w:w="80"/><w:left w:w="80"/><w:bottom w:w="80"/><w:right w:w="80"/></w:tcMar>'
        '</w:tcPr>'
        '$inner'
        '</w:tc>';
  }

  String _singleCellTable(String inner) {
    return '<w:tbl>'
        '<w:tblPr>'
        '<w:tblW w:w="5000" w:type="pct"/>'
        '<w:tblBorders>'
        '${_tblBorder('top')}${_tblBorder('left')}${_tblBorder('bottom')}${_tblBorder('right')}'
        '</w:tblBorders>'
        '<w:shd w:val="clear" w:color="auto" w:fill="F4F7FA"/>'
        '</w:tblPr>'
        '<w:tblGrid><w:gridCol w:w="9360"/></w:tblGrid>'
        '<w:tr>${_tc(inner, width: 9360)}</w:tr>'
        '</w:tbl>';
  }

  static String _pRuns(List<DocxTextRun> runs, {int size = 20}) {
    final parts = StringBuffer();
    for (final run in runs) {
      if (run.text.isEmpty) continue;
      parts.write(
        _r(run.text, bold: run.bold, underline: run.underline, size: size, color: run.color),
      );
    }
    return '<w:p>'
        '<w:pPr><w:spacing w:after="40"/></w:pPr>'
        '$parts'
        '</w:p>';
  }

  static String _pPlain(String text, {int size = 20}) {
    final lines = text.split('\n');
    if (lines.isEmpty) return _p('');
    final buf = StringBuffer();
    for (final line in lines) {
      buf.writeln(
        '<w:p>'
        '<w:pPr><w:spacing w:after="40"/>'
        '<w:spacing w:line="276" w:lineRule="auto"/></w:pPr>'
        '${_r(line, size: size)}'
        '</w:p>',
      );
    }
    return buf.toString();
  }

  static String _rPrXml({
    bool bold = false,
    bool underline = false,
    int size = 20,
    String? color,
  }) {
    final rPr = StringBuffer('<w:rPr>');
    if (bold) rPr.write('<w:b/>');
    if (underline) rPr.write('<w:u w:val="single"/>');
    if (color != null && color.isNotEmpty) {
      rPr.write('<w:color w:val="$color"/>');
    }
    rPr.write('<w:sz w:val="$size"/><w:szCs w:val="$size"/>');
    rPr.write(
      '<w:rFonts w:ascii="Malgun Gothic" w:hAnsi="Malgun Gothic" '
      'w:eastAsia="Malgun Gothic" w:cs="Malgun Gothic"/>',
    );
    rPr.write('</w:rPr>');
    return rPr.toString();
  }

  static String _r(
    String text, {
    bool bold = false,
    bool underline = false,
    int size = 20,
    String? color,
  }) {
    final t = escape(text);
    return '<w:r>${_rPrXml(bold: bold, underline: underline, size: size, color: color)}'
        '<w:t xml:space="preserve">$t</w:t></w:r>';
  }

  static String _p(String text) =>
      '<w:p><w:r><w:t xml:space="preserve">${escape(text)}</w:t></w:r></w:p>';
}

/// Word 문단 안의 한 런(텍스트 조각).
class DocxTextRun {
  const DocxTextRun(
    this.text, {
    this.bold = false,
    this.underline = false,
    this.color,
  });

  final String text;
  final bool bold;
  final bool underline;
  final String? color;
}
