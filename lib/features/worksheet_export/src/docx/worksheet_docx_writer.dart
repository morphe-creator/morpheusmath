import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';

import '../markup/inline_markup.dart';
import '../model/problem_group.dart';
import '../model/worksheet_model.dart';
import '../model/worksheet_request.dart';
import '../render_rules.dart';
import 'omml.dart';

/// 공용 학습지 Word(.docx) 작성기 — T-160(고1 통합사회 통사1-01 요약본) 품질 기준.
///
/// 레이아웃 잠금:
/// - 머리 상자(과목 · 단원 / 이름 · 날짜, 제목, 학습 목표) → 파트 띠(파트 n | 제목)
/// - 개념정리 파트 = 1단 섹션 (`w:cols w:num="1"`): 번호 제목 · 핵심 표(흰 바탕 · #F8FAFC 헤더 · 테마 테두리 · 열별 정렬) · 핵심 상자
/// - 문제 파트 = 새 쪽 · 좌우 2단 섹션 (`w:cols w:num="2" w:sep="1"`) — 객관식은 묶음(A. 개념 확인 / B. 실전 문제)별,
///   문항 하나 = 나뉘지 않는 한 칸 표(`w:cantSplit`) + 아래 연한 테마 구분선
/// - 서술형 = 1단 섹션 · 답안 줄
/// - 정답 및 해설 = 새 쪽 1단(빠른 정답표) → 2단(문항별 핵심 해설)
/// - 쪽 아래 = 테마 선 + "과목 · 단원 학습지  n / N"
class WorksheetDocxWriter {
  WorksheetDocxWriter._();

  static const _pageW = 11906, _pageH = 16838, _mL = 850, _mR = 850, _mT = 737, _mB = 680, _colGap = 420;
  static const textW = _pageW - _mL - _mR;
  static const colW = (textW - _colGap) ~/ 2;

  static List<Uint8List> _media = [];
  static bool _answers = true;
  static int _theme = 0xFFB45309;
  static String get _th => WorksheetColors.hex(_theme);
  static String get _rule => WorksheetColors.hex(WorksheetColors.rule(_theme));
  static final _ink = WorksheetColors.hex(WorksheetColors.ink);
  static final _muted = WorksheetColors.hex(WorksheetColors.muted);
  static final _soft = WorksheetColors.hex(WorksheetColors.softFill);

  static Uint8List build(WorksheetRequest req, {List<WorksheetProblem>? problems, MaterialImage? closingBanner}) {
    _media = [];
    _theme = req.unit.themeColor;
    _answers = req.includeAnswers;
    final probs = req.composition.hasProblems ? (problems ?? ProblemPicker.pick(req.unit, req.counts, seed: req.seed)) : const <WorksheetProblem>[];
    final doc = _documentXml(req, probs, closingBanner);
    final a = Archive();
    void add(String name, String text) {
      final b = utf8.encode(text);
      a.addFile(ArchiveFile(name, b.length, b));
    }

    add('[Content_Types].xml', _contentTypes);
    add('_rels/.rels', _rootRels);
    final rels = StringBuffer(_docRels);
    for (var i = 0; i < _media.length; i++) {
      rels.write('<Relationship Id="rIdImg${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/fig${i + 1}.png"/>');
      a.addFile(ArchiveFile('word/media/fig${i + 1}.png', _media[i].length, _media[i]));
    }
    rels.write('</Relationships>');
    add('word/_rels/document.xml.rels', rels.toString());
    add('word/document.xml', doc);
    add('word/styles.xml', _styles);
    add('word/settings.xml', _settings);
    add('word/footer1.xml', _footer(req));
    return Uint8List.fromList(ZipEncoder().encode(a)!);
  }

  // ───────────────────────── 본문 ─────────────────────────
  static String _documentXml(WorksheetRequest req, List<WorksheetProblem> probs, MaterialImage? closingBanner) {
    final u = req.unit;
    final b = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
          'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
          'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
          'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture" '
          'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"><w:body>');

    b.write(_header(req, probs.length));
    var part = 1;

    if (req.composition.hasConcept) {
      b.write(_spacer(80));
      b.write(_partBar('파트 ${part++}', WorksheetStyle.conceptPart(req.docType == WorksheetDocType.summary)));
      b.write(_spacer(60));
      var no = 0;
      for (final blk in WorksheetStyle.mergeScenes(u.conceptFor(req.docType))) {
        if (blk is ConceptHeading && blk.level <= 1) no++;
        b.write(_concept(blk, textW, no));
      }
    }

    if (req.composition.hasProblems && probs.isNotEmpty) {
      // 개념이 있으면 문제 파트는 새 쪽에서 시작
      final choice = [for (final p in probs) if (p.isChoice) p];
      final essays = [for (final p in probs) if (!p.isChoice) p];
      final byKind = <int, int>{};
      for (final p in probs) {
        byKind[p.kind.index] = (byKind[p.kind.index] ?? 0) + 1;
      }
      if (req.composition.hasConcept) {
        b.write(_sectionBreak(cols: 1, type: null)); // 머리 · 개념 섹션 끝
      }
      b.write(_spacer(60));
      b.write(_partBar('파트 ${part++}', WorksheetStyle.problemPart));
      b.write(_p(_r(WorksheetStyle.extractionLine(byKind), sz: 16, color: _muted), before: 60, after: 40));
      b.write(_sectionBreak(cols: 1, type: req.composition.hasConcept ? 'nextPage' : null));

      var no = 0, letter = 0;
      if (choice.isNotEmpty) {
        WorksheetProblemKind? cur;
        for (var i = 0; i < choice.length; i++) {
          final p = choice[i];
          no++;
          String? head;
          if (p.kind != cur) {
            cur = p.kind;
            final n = choice.where((q) => q.kind == cur).length;
            head = _groupHead(letter++, p.kind.index, n, false);
          }
          if (ProblemGroup.isLead(choice, i)) {
            final r = ProblemGroup.rangeOf(choice, i)!;
            b.write(_sharedBanner(r.$1, r.$2, r.$3, p));
          }
          final showMats = p.groupId == null || p.groupId!.isEmpty;
          b.write(_problemBlock(no, showMats ? p : p.withMaterials(const []), head));
        }
        b.write(_sectionBreak(cols: 2, type: 'continuous'));
      }
      if (essays.isNotEmpty) {
        b.write(_groupHead(letter++, WorksheetProblemKind.essay.index, essays.length, true));
        for (final p in essays) {
          no++;
          b.write(_essayBlock(no, p));
        }
        b.write(_sectionBreak(cols: 1, type: 'continuous'));
      }

      if (req.includeAnswers) {
        final numbered = [...choice, ...essays];
        b.write(_partBar('파트 $part', WorksheetStyle.answerPart));
        b.write(_p(_r('빠른 정답표', sz: 21, bold: true, color: _ink), before: 120, after: 60, keepNext: true));
        b.write(_quickTable(numbered));
        b.write(_p(_r('문항별 핵심 해설', sz: 21, bold: true, color: _ink), before: 160, after: 40, keepNext: true));
        b.write(_sectionBreak(cols: 1, type: 'nextPage'));
        for (var i = 0; i < numbered.length; i++) {
          b.write(_answerBlock(i + 1, numbered[i]));
        }
        b.write(_sectionBreak(cols: 2, type: 'continuous'));
      }
    }
    if (closingBanner == null) {
      b.write(_closingNotice(req));
    } else {
      final width = (textW * (closingBanner.aspect < 2 ? 0.7 : 1.0)).round();
      b.write(_image(closingBanner, width, closing: true));
    }
    b.write(_finalSect(cols: 1, type: null));
    b.write('</w:body></w:document>');
    return b.toString();
  }

  // ───────────────────────── 머리 상자 · 파트 띠 ─────────────────────────
  // 3안 헤드 배너 팔레트 (딥 네이비 · 슬레이트 블루 카드 + 소프트 골드 + 연회색 기입 줄) — PDF 와 같은 값
  static const _hNavy = '051B45', _hSlate = '1E3A5F', _hGold = 'D8B86A', _hGoldDeep = 'C9A24D', _hStrip = 'F2F5F9', _hSub = 'C9D6E8';

  /// 첫 쪽 머리: 3안(딥 네이비 카드형) 헤드 배너 + 이름 · 날짜 · 학습 단원 기입 줄
  static String _header(WorksheetRequest req, int n) {
    final u = req.unit;
    const rightW = 2500, leftW = textW - rightW;
    final goal = u.subtitle.trim();
    final kind = req.examPaper ? '학생용 시험지' : '${req.docType.label} 학습지';
    final info = [
      if (!req.examPaper) req.composition.label,
      if (req.composition.hasProblems) '$n문항',
    ].join('  ·  ');
    String tc(int w, String body, {required String fill, String borders = '', int span = 1, String mar = '', String vAlign = 'center'}) =>
        '<w:tc><w:tcPr><w:tcW w:w="$w" w:type="dxa"/>${span > 1 ? '<w:gridSpan w:val="$span"/>' : ''}'
        '${borders.isEmpty ? '' : '<w:tcBorders>$borders</w:tcBorders>'}<w:shd w:val="clear" w:color="auto" w:fill="$fill"/>'
        '${mar.isEmpty ? '' : '<w:tcMar>$mar</w:tcMar>'}<w:vAlign w:val="$vAlign"/></w:tcPr>$body</w:tc>';
    String spaced(String t, {int sz = 15, String color = _hGold, int spacing = 24, bool bold = true}) =>
        '<w:r><w:rPr>${bold ? '<w:b/>' : ''}<w:color w:val="$color"/><w:spacing w:val="$spacing"/><w:sz w:val="$sz"/><w:szCs w:val="$sz"/></w:rPr><w:t xml:space="preserve">${Omml.esc(t)}</w:t></w:r>';
    final goldBottom = '<w:bottom w:val="single" w:sz="18" w:space="0" w:color="$_hGold"/>';
    const mar = '<w:top w:w="150" w:type="dxa"/><w:left w:w="260" w:type="dxa"/><w:bottom w:w="150" w:type="dxa"/><w:right w:w="200" w:type="dxa"/>';
    final b = StringBuffer('<w:tbl><w:tblPr><w:tblW w:w="$textW" w:type="dxa"/><w:tblLayout w:type="fixed"/>'
        '<w:tblBorders><w:top w:val="single" w:sz="8" w:color="$_hNavy"/><w:left w:val="single" w:sz="8" w:color="$_hNavy"/>'
        '<w:bottom w:val="single" w:sz="8" w:color="D5DDE8"/><w:right w:val="single" w:sz="8" w:color="$_hNavy"/>'
        '<w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>'
        '<w:tblCellMar><w:top w:w="40" w:type="dxa"/><w:left w:w="110" w:type="dxa"/><w:bottom w:w="40" w:type="dxa"/><w:right w:w="110" w:type="dxa"/></w:tblCellMar></w:tblPr>'
        '<w:tblGrid><w:gridCol w:w="$leftW"/><w:gridCol w:w="$rightW"/></w:tblGrid>');
    // 1행: 네이비 카드 (왼쪽 = 브랜드 태그 · 제목 · 목표, 오른쪽 = 과목 필 배지 · 학습지 종류)
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
    final left = StringBuffer()
      ..write(_p(spaced('MORPHEUS SCHOOL  ·  모페스쿨'), after: 60, line: 240, keepNext: true))
      ..write(_p('${_r(u.title, sz: 34, bold: true, color: 'FFFFFF')}${info.isEmpty ? '' : '${_r('   —\u00A0\u00A0', sz: 22, bold: true, color: _hGold)}${_r(info.replaceAll(' ', '\u00A0'), sz: 20, color: 'FFFFFF')}'}',
          after: 50, line: 276, keepNext: true))
      ..write(_p(goal.isEmpty
          ? _r('모페스쿨 개념·문제 학습지', sz: 17, color: _hSub)
          : '${_r(req.examPaper ? '시험 안내  ' : '학습 목표  ', sz: 17, bold: true, color: _hGold)}${_r(goal, sz: 17, color: _hSub)}', after: 0, line: 252));
    b.write(tc(leftW, left.toString(), fill: _hNavy, borders: goldBottom, mar: mar));
    final right = StringBuffer()
      ..write(_p(spaced('  ${WorksheetStyle.courseTitle(u.course.gradeLabel, u.course.label)}  ', sz: 17, color: _hGold, spacing: 0), align: 'center', after: 60, line: 240, keepNext: true))
      ..write(_p(_r(u.badge, sz: 17, bold: true, color: 'FFFFFF'), align: 'center', after: 20, line: 240, keepNext: true))
      ..write(_p(_r(kind, sz: 16, color: _hSub), align: 'center', after: 0, line: 240));
    b.write(tc(rightW, right.toString(), fill: _hSlate, borders: '<w:left w:val="single" w:sz="6" w:color="$_hGoldDeep"/>$goldBottom', mar: mar));
    b.write('</w:tr>');
    // 2행: 연회색 기입 줄 (이름 / 날짜 / 학습 단원)
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
    final unitLine = '${u.badge} ${u.title}'.trim();
    final strip = '${_r('이름  ', sz: 18, bold: true, color: _hNavy)}${_r('____________', sz: 18, color: '9AA8BC')}'
        '${_r('      날짜  ', sz: 18, bold: true, color: _hNavy)}${_r('____________', sz: 18, color: '9AA8BC')}'
        '${_r('      학습 단원  ', sz: 18, bold: true, color: _hNavy)}${_r(unitLine, sz: unitLine.length > 26 ? 15 : 17, color: _muted)}';
    b.write(tc(textW, _p(strip, after: 0, line: 240), fill: _hStrip, span: 2, mar: '<w:top w:w="90" w:type="dxa"/><w:left w:w="260" w:type="dxa"/><w:bottom w:w="90" w:type="dxa"/><w:right w:w="200" w:type="dxa"/>'));
    b.write('</w:tr></w:tbl>${_spacer(40)}');
    return b.toString();
  }

  static String _partBar(String code, String title) {
    const c0 = 1020;
    const c1 = textW - c0;
    return '<w:tbl><w:tblPr><w:tblW w:w="$textW" w:type="dxa"/><w:tblLayout w:type="fixed"/>'
        '<w:tblBorders><w:top w:val="single" w:sz="10" w:color="$_th"/><w:left w:val="single" w:sz="10" w:color="$_th"/>'
        '<w:bottom w:val="single" w:sz="10" w:color="$_th"/><w:right w:val="single" w:sz="10" w:color="$_th"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>'
        '<w:tblCellMar><w:top w:w="40" w:type="dxa"/><w:left w:w="90" w:type="dxa"/><w:bottom w:w="40" w:type="dxa"/><w:right w:w="90" w:type="dxa"/></w:tblCellMar></w:tblPr>'
        '<w:tblGrid><w:gridCol w:w="$c0"/><w:gridCol w:w="$c1"/></w:tblGrid><w:tr><w:trPr><w:cantSplit/></w:trPr>'
        '<w:tc><w:tcPr><w:tcW w:w="$c0" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="$_th"/><w:vAlign w:val="center"/></w:tcPr>${_p(_r(code, sz: 18, bold: true, color: 'FFFFFF'), align: 'center', after: 0, line: 240, keepNext: true)}</w:tc>'
        '<w:tc><w:tcPr><w:tcW w:w="$c1" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="$_soft"/><w:vAlign w:val="center"/></w:tcPr>${_p(_r(title, sz: 22, bold: true, color: _ink), after: 0, line: 240, keepNext: true, indent: 60)}</w:tc>'
        '</w:tr></w:tbl>${_spacer(20)}';
  }

  // ───────────────────────── 개념 블록 (1단) ─────────────────────────
  static String _concept(ConceptBlock blk, int width, int no) {
    switch (blk) {
      case ConceptHeading(:final text, :final level):
        if (level <= 1) return _p(_r('$no.  ${WorksheetStyle.sectionTitle(text)}', sz: 22, bold: true, color: _ink), keepNext: true, before: 200, after: 60, line: 252);
        return _p(_r(text, sz: 19, bold: true, color: _th), keepNext: true, before: 100, after: 30);
      case ConceptParagraph(:final text):
        return _p(_r(text, sz: 19, color: _ink), after: 60, line: 264);
      case ConceptBullets(:final items, :final numbered):
        final out = StringBuffer();
        for (var i = 0; i < items.length; i++) {
          final it = items[i].trim();
          final hasMark = RegExp(r'^[①-⑳]').hasMatch(it);
          final mark = numbered ? (hasMark ? it.substring(0, 1) : circled(i + 1)) : '▶';
          final body = numbered && hasMark ? it.substring(1).trimLeft() : it;
          out.write('<w:p><w:pPr><w:keepLines/><w:spacing w:after="30" w:line="252" w:lineRule="auto"/><w:ind w:left="380" w:hanging="300"/></w:pPr>'
              '${_r('$mark ', sz: 18, bold: true, color: _th)}${_r(body, sz: 19, color: _ink)}</w:p>');
        }
        return '$out${_spacer(40)}';
      case ConceptTable(:final rows, :final caption, :final colFlex):
        return '${_grid(rows, width, colFlex: colFlex, sz: 17)}'
            '${caption == null ? _spacer(60) : _p(_r('〈표〉 $caption', sz: 15, color: _muted), align: 'right', before: 20, after: 80)}';
      case ConceptTermCards(:final terms, :final tips):
        return '${_termCards(terms, width)}${tips.isEmpty ? '' : _keyBox(tips, width, title: '기억 요령')}';
      case ConceptKeyBox(:final lines, :final title):
        return _keyBox(lines, width, title: title);
      case ConceptDialogue(:final turns):
        return _dialogue(turns, width);
      case ConceptFigure(:final figure):
        return figure is MaterialImage ? _image(figure, (width * .6).round()) : '';
      case ConceptScene():
        return _scene(blk, width);
      case ConceptQuestion():
        return _question(blk, width);
      case ConceptFigureStrip():
        return _strip(blk, width);
    }
  }

  /// 삽화 + 대화 한 장면. 그림이 있으면 앱 화면처럼 왼쪽 그림(약 38%) · 오른쪽 호롱이 대사(약 62%) 두 칸 표(안 나뉨),
  /// 그림이 없으면 1단 전체 폭 대화 표.
  static String _scene(ConceptScene s, int width) {
    final b = StringBuffer();
    final fig = s.figure;
    final capText = (s.caption ?? '').isNotEmpty && !(fig is MaterialImage && fig.caption != null) ? s.caption! : null;
    if (fig is MaterialImage && s.turns.isNotEmpty) {
      final leftW = (width * .38).round(), rightW = width - leftW;
      final imgW = [leftW - 160, (3300 * fig.aspect).round()].reduce((a, c) => a < c ? a : c);
      b.write(_tblOpen(width, grid: [leftW, rightW], borders: _noBorders, mx: 40, my: 20));
      b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
      b.write('<w:tc><w:tcPr><w:tcW w:w="$leftW" w:type="dxa"/><w:vAlign w:val="top"/></w:tcPr>');
      b.write(_image(fig, imgW));
      if (capText != null) b.write(_p(_r(capText, sz: 15, color: _muted), align: 'center', after: 40));
      b.write('</w:tc>');
      b.write('<w:tc><w:tcPr><w:tcW w:w="$rightW" w:type="dxa"/><w:vAlign w:val="top"/></w:tcPr>');
      b.write(_dialogue(s.turns, rightW - 100));
      b.write('</w:tc></w:tr></w:tbl>${_spacer(40)}');
      return b.toString();
    }
    if (fig is MaterialImage) {
      b.write(_image(fig, (width * .62).round()));
      if (capText != null) b.write(_p(_r(capText, sz: 15, color: _muted), align: 'center', after: 40, keepNext: s.turns.isNotEmpty));
    }
    if (s.turns.isNotEmpty) {
      b.write(_dialogue(s.turns, width, keepTogether: true));
    } else {
      b.write(_spacer(60));
    }
    return b.toString();
  }

  /// 확인 물음: 테마 테두리 상자(안 나뉨) — 물음 · 그림 · 보기 · (정답 · 호롱이 반응 | 답 칸)
  static String _question(ConceptQuestion q, int width) {
    final inner = width - 260;
    final b = StringBuffer(_tblOpen(width, borders: _box(_th, sz: 8, inside: 0, left: 24), mx: 130, my: 50));
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="FFFFFF"/></w:tcPr>');
    if ((q.lead ?? '').isNotEmpty) {
      b.write(_p('${_r('호롱이  ', sz: 17, bold: true, color: _th)}${_r(q.lead!, sz: 18, color: _ink)}', after: 40, line: 252, keepNext: true));
    }
    b.write(_p('${_r('확인 물음  ', sz: 18, bold: true, color: _th)}${_r(q.ask, sz: 19, bold: true, color: _ink)}', after: 50, line: 260, keepNext: true));
    final fig = q.figure;
    if (fig is MaterialImage) b.write(_image(fig, (inner * .6).round()));
    if (q.choices.isNotEmpty) {
      if (WorksheetStyle.choicesInline(q.choices)) {
        final runs = StringBuffer();
        for (var i = 0; i < q.choices.length; i++) {
          if (i > 0) runs.write('<w:r><w:t xml:space="preserve">      </w:t></w:r>');
          runs.write('${_r('${circled(i + 1)}\u00A0', sz: 18, bold: true, color: _th)}${_r(q.choices[i].replaceAll(' ', '\u00A0'), sz: 18, color: _ink)}');
        }
        b.write(_p(runs.toString(), after: 40, indent: 200, keepNext: true));
      } else {
        for (var i = 0; i < q.choices.length; i++) {
          b.write('<w:p><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:after="10" w:line="240" w:lineRule="auto"/><w:ind w:left="500" w:hanging="300"/></w:pPr>'
              '${_r('${circled(i + 1)} ', sz: 18, bold: true, color: _th)}${_r(q.choices[i], sz: 18, color: _ink)}</w:p>');
        }
      }
    }
    if (_answers && q.hasAnswer) {
      b.write(_p('${_r('정답  ', sz: 17, bold: true, color: WorksheetColors.hex(WorksheetColors.answer))}${_r(q.answerLabel, sz: 17, bold: true, color: _ink)}', before: 60, after: 20, line: 240, keepNext: q.reaction.isNotEmpty));
      for (var i = 0; i < q.reaction.length; i++) {
        b.write(_p('${i == 0 ? _r('호롱이  ', sz: 17, bold: true, color: _th) : ''}${_r(q.reaction[i], sz: 17, color: _ink)}', after: 10, line: 252, indent: i == 0 ? null : 640));
      }
    } else {
      b.write(_p('${_r('내 답  ', sz: 17, bold: true, color: _muted)}${_r('______________________________', sz: 17, color: '9AA8BC')}', before: 80, after: 20, line: 240));
    }
    b.write('</w:tc></w:tr></w:tbl>${_spacer(80)}');
    return b.toString();
  }

  /// 키프레임 2~3컷: 한 줄 n칸 표(안 나뉨) — 칸마다 그림(없으면 설명 글) + 단계 캡션
  static String _strip(ConceptFigureStrip s, int width) {
    final cuts = s.cuts.where((c) => c.figure is MaterialImage || (c.detail ?? '').isNotEmpty || c.label.isNotEmpty).toList();
    if (cuts.isEmpty) return '';
    final out = StringBuffer();
    if ((s.title ?? '').isNotEmpty) out.write(_p(_r(s.title!, sz: 19, bold: true, color: _th), keepNext: true, before: 80, after: 40));
    for (var k = 0; k < cuts.length; k += 3) {
      final row = cuts.sublist(k, k + 3 > cuts.length ? cuts.length : k + 3);
      final n = row.length;
      final cw = width ~/ n;
      out.write(_tblOpen(cw * n, grid: List.filled(n, cw), borders: _box(_rule, sz: 6, inside: 6), mx: 80, my: 50, jc: 'center'));
      out.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
      for (final c in row) {
        final cell = StringBuffer();
        final fig = c.figure;
        if (fig is MaterialImage) {
          cell.write(_image(fig, cw - 220));
        } else if ((c.detail ?? '').isNotEmpty) {
          cell.write(_p(_r(c.detail!, sz: 17, color: _ink), align: 'center', after: 40, line: 252, keepNext: true));
        }
        cell.write(_p(_r(c.label, sz: 16, bold: true, color: _ink), align: 'center', after: 0, line: 240));
        out.write('<w:tc><w:tcPr><w:tcW w:w="$cw" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="FFFFFF"/><w:vAlign w:val="bottom"/></w:tcPr>$cell</w:tc>');
      }
      out.write('</w:tr></w:tbl>');
    }
    if ((s.note ?? '').isNotEmpty) {
      out.write(_p(_r('▶ ${s.note!}', sz: 15, color: _muted), align: 'right', before: 30, after: 80));
    } else {
      out.write(_spacer(80));
    }
    return out.toString();
  }

  static String _image(MaterialImage img, int maxW, {bool closing = false}) {
    _media.add(img.png);
    final n = _media.length;
    final wTw = maxW;
    final hTw = (wTw / img.aspect).round();
    final cx = wTw * 635, cy = hTw * 635;
    final cap = img.caption == null ? '' : _p(_r('〈그림〉 ${img.caption!}', sz: 15, color: _muted), align: 'right', after: 40);
    final keep = closing ? '' : '<w:keepNext/>';
    final description = closing ? ' descr="모페스쿨 앱 다운로드 안내 QR"' : '';
    return '<w:p><w:pPr>$keep<w:spacing w:before="40" w:after="20"/><w:jc w:val="center"/></w:pPr><w:r><w:drawing>'
        '<wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="$cx" cy="$cy"/><wp:docPr id="${1000 + n}" name="그림 $n"$description/>'
        '<wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr>'
        '<a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic>'
        '<pic:nvPicPr><pic:cNvPr id="${1000 + n}" name="fig$n.png"/><pic:cNvPicPr/></pic:nvPicPr>'
        '<pic:blipFill><a:blip r:embed="rIdImg$n"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
        '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
        '</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>$cap';
  }

  static String _tblOpen(int width, {List<int>? grid, String borders = _noBorders, int mx = 70, int my = 30, String jc = ''}) {
    final g = grid ?? [width];
    return '<w:tbl><w:tblPr><w:tblW w:w="$width" w:type="dxa"/>${jc.isEmpty ? '' : '<w:jc w:val="$jc"/>'}<w:tblLayout w:type="fixed"/>$borders'
        '<w:tblCellMar><w:top w:w="$my" w:type="dxa"/><w:left w:w="$mx" w:type="dxa"/><w:bottom w:w="$my" w:type="dxa"/><w:right w:w="$mx" w:type="dxa"/></w:tblCellMar></w:tblPr>'
        '<w:tblGrid>${g.map((w) => '<w:gridCol w:w="$w"/>').join()}</w:tblGrid>';
  }

  static String _box(String color, {int sz = 10, int inside = 6, String? insideColor, int left = 0}) => '<w:tblBorders>'
      '<w:top w:val="single" w:sz="$sz" w:color="$color"/><w:left w:val="single" w:sz="${left == 0 ? sz : left}" w:color="$color"/>'
      '<w:bottom w:val="single" w:sz="$sz" w:color="$color"/><w:right w:val="single" w:sz="$sz" w:color="$color"/>'
      '${inside > 0 ? '<w:insideH w:val="single" w:sz="$inside" w:color="${insideColor ?? color}"/><w:insideV w:val="single" w:sz="$inside" w:color="${insideColor ?? color}"/>' : '<w:insideH w:val="nil"/><w:insideV w:val="nil"/>'}'
      '</w:tblBorders>';

  static const _noBorders = '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="nil"/><w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>';

  /// 핵심 표: 흰 바탕 · #F8FAFC 헤더 · #1A2332 글자 · 테마 테두리 · 열별 정렬 · 첫 열 굵게
  static String _grid(List<List<String>> rows0, int width, {List<int>? colFlex, int sz = 17}) {
    final rows = TableRules.dropBlankHeader(rows0);
    if (rows.isEmpty) return '';
    final n = rows.fold<int>(0, (a, r) => r.length > a ? r.length : a);
    final weights = TableRules.columnWeights(rows, colFlex: colFlex);
    final sum = weights.fold<double>(0, (a, b) => a + b);
    final widths = [for (final w in weights) (width * w / sum).floor()];
    final aligns = TableRules.columnAligns(rows);
    final b = StringBuffer(_tblOpen(width, grid: widths, borders: _box(_th, sz: 10, inside: 6), mx: 80, my: 22, jc: 'center'));
    for (var r = 0; r < rows.length; r++) {
      final head = r == 0;
      b.write('<w:tr><w:trPr><w:cantSplit/>${head ? '<w:tblHeader/>' : ''}</w:trPr>');
      for (var c = 0; c < n; c++) {
        final text = c < rows[r].length ? rows[r][c] : '';
        final fill = head ? _soft : 'FFFFFF';
        final al = head || aligns[c] == CellAlign.center ? 'center' : 'left';
        b.write('<w:tc><w:tcPr><w:tcW w:w="${widths[c]}" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="$fill"/><w:vAlign w:val="center"/></w:tcPr>'
            '${_p(_r(text, sz: sz, bold: head || (c == 0 && n > 1), color: _ink), align: al, after: 0, line: 240)}</w:tc>');
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>');
    return b.toString();
  }

  static String _termCards(List<(String, String)> terms, int width) {
    if (terms.isEmpty) return '';
    final half = width ~/ 2;
    final b = StringBuffer(_p(_r('핵심 용어', sz: 19, bold: true, color: _th), keepNext: true, before: 80, after: 40));
    b.write(_tblOpen(width, grid: [half, width - half], borders: _box(_th, sz: 8, inside: 6, insideColor: _rule), mx: 110, my: 30));
    for (var i = 0; i < terms.length; i += 2) {
      b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
      for (var k = 0; k < 2; k++) {
        final w = k == 0 ? half : width - half;
        if (i + k < terms.length) {
          final (t, m) = terms[i + k];
          b.write('<w:tc><w:tcPr><w:tcW w:w="$w" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="FFFFFF"/></w:tcPr>'
              '${_p(_r(t, sz: 18, bold: true, color: _th), after: 10, line: 240, keepNext: true)}${_p(_r(m, sz: 17, color: _ink), after: 0, line: 240)}</w:tc>');
        } else {
          b.write('<w:tc><w:tcPr><w:tcW w:w="$w" w:type="dxa"/></w:tcPr><w:p/></w:tc>');
        }
      }
      b.write('</w:tr>');
    }
    b.write('</w:tbl>${_spacer(80)}');
    return b.toString();
  }

  /// 핵심 상자: 흰 바탕 · 테마 테두리 · 왼쪽 굵은 테마 선
  static String _keyBox(List<String> lines, int width, {String? title}) {
    final b = StringBuffer(_tblOpen(width, borders: _box(_th, sz: 10, inside: 0, left: 28), mx: 130, my: 40));
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="FFFFFF"/></w:tcPr>');
    if (title != null) b.write(_p(_r(title, sz: 18, bold: true, color: _th), after: 20, line: 240, keepNext: true));
    for (final l in lines) {
      b.write(_p(_r(l, sz: 18, color: _ink), after: 10, line: 252));
    }
    b.write('</w:tc></w:tr></w:tbl>${_spacer(80)}');
    return b.toString();
  }

  static String _dialogue(List<(DialogueSpeaker, String)> turns, int width, {bool keepTogether = false}) {
    const who = 1000;
    final b = StringBuffer(_tblOpen(width, grid: [who, width - who], borders: _box(_rule, sz: 6, inside: 4), mx: 90, my: 36));
    for (final (i, (s, t)) in turns.indexed) {
      final horong = s == DialogueSpeaker.horong;
      final kn = keepTogether && i < turns.length - 1;
      b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>'
          '<w:tc><w:tcPr><w:tcW w:w="$who" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="${horong ? _soft : 'FFFFFF'}"/><w:vAlign w:val="center"/></w:tcPr>'
          '${_p(_r(horong ? '호롱이' : '나', sz: 17, bold: true, color: horong ? _th : _muted), align: 'center', after: 0, keepNext: kn)}</w:tc>'
          '<w:tc><w:tcPr><w:tcW w:w="${width - who}" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="FFFFFF"/></w:tcPr>${_p(_r(t, sz: 18, color: _ink), after: 0, line: 252, keepNext: kn)}</w:tc></w:tr>');
    }
    b.write('</w:tbl>${_spacer(80)}');
    return b.toString();
  }

  // ───────────────────────── 문제 (2단) ─────────────────────────
  static String _sharedBanner(int from, int to, String lead, WorksheetProblem p) {
    final inner = colW - 80;
    final b = StringBuffer(_tblOpen(colW, borders: '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="nil"/><w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>', mx: 30, my: 30));
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$colW" w:type="dxa"/></w:tcPr>');
    b.write(_p(_r(ProblemGroup.banner(from, to, lead), sz: 18, bold: true, color: _th), after: 20, before: 20, keepNext: true));
    for (final m in p.materials) {
      b.write(_material(m, inner));
    }
    b.write('</w:tc></w:tr></w:tbl>${_spacer(10)}');
    return b.toString();
  }

  static String _groupHead(int letter, int kindIndex, int n, bool essay) {
    final (h, sub) = WorksheetStyle.groupHead(letter, kindIndex, n, essay);
    return _p('${_r(h, sz: 19, bold: true, color: _th)}${_r('   $sub', sz: 16, color: _muted)}', keepNext: true, before: 100, after: 40);
  }

  static String _problemBlock(int no, WorksheetProblem p, String? head) {
    final inner = colW - 80;
    final b = StringBuffer(_tblOpen(colW, borders: '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="single" w:sz="6" w:color="$_rule"/><w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>', mx: 30, my: 50));
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$colW" w:type="dxa"/></w:tcPr>');
    if (head != null) b.write(head);
    b.write('<w:p><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="20" w:after="50" w:line="252" w:lineRule="auto"/><w:ind w:left="380" w:hanging="380"/></w:pPr>'
        '${_r('$no.', sz: 20, bold: true, color: _th)}<w:r><w:tab/></w:r>${_r(p.stem, sz: 19, color: _ink)}</w:p>');
    for (final m in p.materials) {
      b.write(_material(m, inner));
    }
    if (WorksheetStyle.choicesInline(p.choices)) {
      final runs = StringBuffer();
      for (var i = 0; i < p.choices.length; i++) {
        if (i > 0) runs.write('<w:r><w:t xml:space="preserve">      </w:t></w:r>');
        runs.write('${_r('${circled(i + 1)}\u00A0', sz: 18, bold: true, color: _th)}${_r(p.choices[i].replaceAll(' ', '\u00A0'), sz: 18, color: _ink)}');
      }
      b.write(_p(runs.toString(), after: 20, before: 30, indent: 380));
    } else {
      for (var i = 0; i < p.choices.length; i++) {
        b.write('<w:p><w:pPr><w:keepLines/>${i < p.choices.length - 1 ? '<w:keepNext/>' : ''}<w:spacing w:after="10" w:line="240" w:lineRule="auto"/><w:ind w:left="680" w:hanging="300"/></w:pPr>'
            '${_r('${circled(i + 1)} ', sz: 18, bold: true, color: _th)}${_r(p.choices[i], sz: 18, color: _ink)}</w:p>');
      }
    }
    b.write('</w:tc></w:tr></w:tbl>${_spacer(20)}'); // 표끼리 붙으면 LibreOffice · Word 가 한 표로 합쳐 단 나눔이 깨진다
    return b.toString();
  }

  /// 서술형 (1단): 발문 + 자료 + 답안 줄 4개
  static String _essayBlock(int no, WorksheetProblem p) {
    final b = StringBuffer(_tblOpen(textW, mx: 30, my: 40));
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$textW" w:type="dxa"/></w:tcPr>');
    b.write('<w:p><w:pPr><w:keepNext/><w:spacing w:before="40" w:after="40" w:line="252" w:lineRule="auto"/><w:ind w:left="380" w:hanging="380"/></w:pPr>'
        '${_r('$no.', sz: 20, bold: true, color: _th)}<w:r><w:tab/></w:r>${_r(p.stem, sz: 19, color: _ink)}</w:p>');
    for (final m in p.materials) {
      b.write(_material(m, (textW * .7).round()));
    }
    b.write(_tblOpen(textW - 200, borders: '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="single" w:sz="8" w:color="$_th"/><w:right w:val="nil"/><w:insideH w:val="single" w:sz="6" w:color="$_rule"/><w:insideV w:val="nil"/></w:tblBorders>', mx: 20, my: 0, jc: 'center'));
    for (var i = 0; i < 4; i++) {
      b.write('<w:tr><w:trPr><w:cantSplit/><w:trHeight w:val="480" w:hRule="exact"/></w:trPr><w:tc><w:tcPr><w:tcW w:w="${textW - 200}" w:type="dxa"/></w:tcPr><w:p/></w:tc></w:tr>');
    }
    b.write('</w:tbl>${_spacer(160)}</w:tc></w:tr></w:tbl>${_spacer(20)}');
    return b.toString();
  }

  static String _material(ProblemMaterial m, int width) {
    switch (m) {
      case MaterialTable(:final rows, :final caption):
        return '${_grid(rows, width, sz: 16)}${caption == null ? _spacer(40) : _p(_r('〈$caption〉', sz: 15, color: _muted), align: 'right', before: 10, after: 40)}';
      case MaterialPassage(:final entries, :final title):
        final b = StringBuffer();
        if (title != null) b.write(_p(_r('[자료]  $title', sz: 16, bold: true, color: _th), after: 10, line: 240, keepNext: true, indent: 60));
        for (final (label, text) in entries) {
          b.write(_p('${label.isEmpty ? '' : _r('$label  ', sz: 17, bold: true, color: _th)}${_r(text, sz: 17, color: _ink)}', after: 20, line: 240, keepNext: true, indent: 60));
        }
        b.write(_spacer(30));
        return b.toString();
      case MaterialImage():
        return _image(m, (width * .82).round()); // 문항 속 그림은 단 너비의 82% · 가운데
      case MaterialFigure():
        return ''; // 래스터화 전 그림은 쓰지 않는다 (WorksheetExporter 가 먼저 PNG 로 바꾼다)
      case final MaterialBogi bogi:
        final b = StringBuffer(_tblOpen(width, borders: _box(_rule, sz: 6, inside: 0), mx: 100, my: 30, jc: 'center'));
        b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/></w:tcPr>');
        b.write(_p(_r('<${bogi.title}>', sz: 16, bold: true, color: _th), align: 'center', after: 10, line: 240));
        for (var i = 0; i < bogi.items.length; i++) {
          b.write('<w:p><w:pPr><w:spacing w:after="10" w:line="240" w:lineRule="auto"/><w:ind w:left="300" w:hanging="300"/></w:pPr>${_r('${bogi.labelAt(i)}. ', sz: 17, bold: true, color: _ink)}${_r(bogi.items[i], sz: 17, color: _ink)}</w:p>');
        }
        b.write('</w:tc></w:tr></w:tbl>${_spacer(40)}');
        return b.toString();
    }
  }

  // ───────────────────────── 정답 및 해설 ─────────────────────────
  /// 빠른 정답표: 구분(번호) / 정답 / 내용 — 10문항씩
  static String _quickTable(List<WorksheetProblem> probs) {
    const per = 10;
    final out = StringBuffer();
    for (var k = 0; k < probs.length; k += per) {
      final slice = [for (var i = k; i < k + per && i < probs.length; i++) i];
      const labW = 900;
      final cw = (textW - labW) ~/ per;
      final grid = [labW, ...List.filled(slice.length, cw)];
      out.write(_tblOpen(labW + cw * slice.length, grid: grid, borders: _box(_th, sz: 10, inside: 6), mx: 30, my: 18));
      String row(String label, List<String> cells, {bool head = false}) {
        final b = StringBuffer('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
        b.write('<w:tc><w:tcPr><w:tcW w:w="$labW" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="$_soft"/><w:vAlign w:val="center"/></w:tcPr>${_p(_r(label, sz: 16, bold: true, color: _ink), align: 'center', after: 0, line: 240)}</w:tc>');
        for (var j = 0; j < slice.length; j++) {
          final t = j < cells.length ? cells[j] : '';
          b.write('<w:tc><w:tcPr><w:tcW w:w="$cw" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="${head ? _soft : 'FFFFFF'}"/><w:vAlign w:val="center"/></w:tcPr>${_p(_r(t, sz: head ? 16 : 15, bold: head, color: _ink), align: 'center', after: 0, line: 240)}</w:tc>');
        }
        return '$b</w:tr>';
      }

      out.write(row('구분', [for (final i in slice) '${i + 1}'], head: true));
      out.write(row('정답', [for (final i in slice) probs[i].isChoice ? circled(probs[i].answerIndex! + 1) : '서술형']));
      out.write(row('내용', [for (final i in slice) probs[i].isChoice ? WorksheetStyle.shortAnswer(probs[i].choices[probs[i].answerIndex!]) : '채점 기준']));
      out.write('</w:tbl>${_spacer(60)}');
    }
    return out.toString();
  }

  static String _answerBlock(int no, WorksheetProblem p) {
    final b = StringBuffer(_tblOpen(colW, borders: '<w:tblBorders><w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="single" w:sz="4" w:color="$_rule"/><w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/></w:tblBorders>', mx: 30, my: 40));
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr><w:tc><w:tcPr><w:tcW w:w="$colW" w:type="dxa"/></w:tcPr>');
    final head = p.isChoice ? '정답  ${p.answerLabel}' : '서술형';
    b.write(_p('${_r('$no.  ', sz: 19, bold: true, color: _th)}${_r(head, sz: 18, bold: true, color: _th)}', after: 20, line: 240, keepNext: true));
    if (!p.isChoice && (p.answerText ?? '').isNotEmpty) {
      b.write(_p(_r('모범 답안 요지', sz: 17, bold: true, color: _ink), after: 0, line: 240, keepNext: true));
      b.write(_p(_r(p.answerText!, sz: 17, color: _ink), after: 20, line: 240));
    }
    for (final e in p.explanation) {
      b.write(_p(_r(e, sz: 17, color: _ink), after: 10, line: 240));
    }
    final trap = WorksheetStyle.trapBody(p.trap);
    if (trap != null) {
      b.write(_p('${_r('함정  ', sz: 17, bold: true, color: _th)}${_r(trap, sz: 17, color: _ink)}', after: 10, line: 240));
    }
    b.write('</w:tc></w:tr></w:tbl>${_spacer(20)}');
    return b.toString();
  }

  // ───────────────────────── 섹션 · 공용 ─────────────────────────
  static String _closingNotice(WorksheetRequest req) {
    final u = req.unit;
    final title = '${u.badge} ${u.title}'.trim();
    return MorpheClosingNotice.forCourseId(u.course.id, unitTitle: title)
        .endMatterXml(themeColor: _th, mutedColor: _muted);
  }

  static String _sectPrInner({required int cols, String? type}) => '${type == null ? '' : '<w:type w:val="$type"/>'}'
      '<w:pgSz w:w="$_pageW" w:h="$_pageH"/>'
      '<w:pgMar w:top="$_mT" w:right="$_mR" w:bottom="$_mB" w:left="$_mL" w:header="340" w:footer="340" w:gutter="0"/>'
      '${cols == 2 ? '<w:cols w:num="2" w:space="$_colGap" w:sep="1"/>' : '<w:cols w:num="1" w:space="$_colGap"/>'}';

  static String _sectionBreak({required int cols, String? type}) =>
      '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/><w:sectPr><w:footerReference w:type="default" r:id="rIdFooter"/>${_sectPrInner(cols: cols, type: type)}</w:sectPr></w:pPr></w:p>';

  static String _finalSect({required int cols, String? type}) =>
      '<w:sectPr><w:footerReference w:type="default" r:id="rIdFooter"/>${_sectPrInner(cols: cols, type: type)}</w:sectPr>';

  static String _spacer(int twips) => '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="${twips < 20 ? 20 : twips}" w:lineRule="exact"/></w:pPr></w:p>';

  static String _p(String runs, {String? align, int after = 60, int before = 0, bool keepNext = false, int? line, int? indent}) {
    final ppr = StringBuffer('<w:pPr>');
    if (keepNext) ppr.write('<w:keepNext/>');
    ppr.write('<w:spacing w:before="$before" w:after="$after"${line == null ? '' : ' w:line="$line" w:lineRule="auto"'}/>');
    if (indent != null) ppr.write('<w:ind w:left="$indent"/>');
    if (align != null) ppr.write('<w:jc w:val="$align"/>');
    ppr.write('</w:pPr>');
    return '<w:p>$ppr$runs</w:p>';
  }

  /// 마크업 글자 → w:r / m:oMath
  static String _r(String text, {int sz = 19, bool bold = false, String? color}) {
    final b = StringBuffer();
    for (final r in InlineMarkup.parse(text)) {
      switch (r) {
        case TextRun(:final text, bold: final rb):
          if (text.isEmpty) continue;
          final bb = bold || rb;
          b.write('<w:r><w:rPr>${bb ? '<w:b/>' : ''}${color == null ? '' : '<w:color w:val="$color"/>'}<w:sz w:val="$sz"/><w:szCs w:val="$sz"/></w:rPr>'
              '<w:t xml:space="preserve">${Omml.esc(text)}</w:t></w:r>');
        case MathRun(:final node, bold: final rb):
          final flat = _flat(node);
          if (flat != null) {
            // 숫자 · 기호뿐인 수식은 본문 글꼴 그대로 (Word · PDF 글자 크기 · 모양 일치), 변수만 기울임
            for (final t in flat) {
              b.write('<w:r><w:rPr>${bold || rb ? '<w:b/>' : ''}${t.upright ? '' : '<w:i/>'}${color == null ? '' : '<w:color w:val="$color"/>'}<w:sz w:val="$sz"/><w:szCs w:val="$sz"/></w:rPr>'
                  '<w:t xml:space="preserve">${Omml.esc(t.text)}</w:t></w:r>');
            }
          } else {
            b.write(Omml.math(node, bold: bold || rb, sz: sz));
          }
      }
    }
    return b.toString();
  }

  /// 위첨자 · 분수 · 근호가 없는 수식 → 글자 조각들 (아니면 null → OMML)
  static List<MathText>? _flat(MathNode n) {
    if (n is MathText) return [n];
    if (n is MathRow) {
      final out = <MathText>[];
      for (final i in n.items) {
        final f = _flat(i);
        if (f == null) return null;
        out.addAll(f);
      }
      return out;
    }
    return null;
  }

  static String _footer(WorksheetRequest req) {
    final u = req.unit;
    final label = Omml.esc(WorksheetStyle.footerLabel(u.course.gradeLabel, u.course.label, u.badge, u.title));
    final th = _th;
    String run(String inner) => '<w:r><w:rPr><w:color w:val="$_muted"/><w:sz w:val="15"/><w:szCs w:val="15"/></w:rPr>$inner</w:r>';
    String field(String code) => '${run('<w:fldChar w:fldCharType="begin"/>')}${run('<w:instrText xml:space="preserve"> $code </w:instrText>')}'
        '${run('<w:fldChar w:fldCharType="separate"/>')}${run('<w:t>1</w:t>')}${run('<w:fldChar w:fldCharType="end"/>')}';
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:p><w:pPr>'
        '<w:pBdr><w:top w:val="single" w:sz="6" w:space="4" w:color="$th"/></w:pBdr><w:spacing w:before="0" w:after="0"/><w:jc w:val="center"/></w:pPr>'
        '${run('<w:t xml:space="preserve">$label    </w:t>')}${field('PAGE')}${run('<w:t xml:space="preserve"> / </w:t>')}${field('NUMPAGES')}</w:p></w:ftr>';
  }

  static const _contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Default Extension="png" ContentType="image/png"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
      '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>'
      '</Types>';

  static const _rootRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>';

  static const _docRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '<Relationship Id="rIdSettings" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>'
      '<Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>';

  static const _settings = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math">'
      '<w:defaultTabStop w:val="300"/><w:compat><w:compatSetting w:name="compatibilityMode" w:uri="http://schemas.microsoft.com/office/word" w:val="15"/></w:compat>'
      '<m:mathPr><m:mathFont m:val="Cambria Math"/><m:dispDef/></m:mathPr></w:settings>';

  /// 글꼴: 앱 기존 Word 출력과 같은 맑은 고딕 (PC 기본 글꼴 — 열었을 때 대체 글꼴로 바뀌지 않는다)
  static const _styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Malgun Gothic" w:hAnsi="Malgun Gothic" w:eastAsia="Malgun Gothic" w:cs="Malgun Gothic"/>'
      '<w:color w:val="1A2332"/><w:sz w:val="19"/><w:szCs w:val="19"/><w:lang w:val="ko-KR" w:eastAsia="ko-KR"/></w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr><w:spacing w:after="40" w:line="252" w:lineRule="auto"/><w:wordWrap w:val="0"/></w:pPr></w:pPrDefault></w:docDefaults>'
      '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>'
      '<w:style w:type="table" w:default="1" w:styleId="TableNormal"><w:name w:val="Normal Table"/><w:tblPr><w:tblInd w:w="0" w:type="dxa"/>'
      '<w:tblCellMar><w:top w:w="0" w:type="dxa"/><w:left w:w="108" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/><w:right w:w="108" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>'
      '</w:styles>';
}
