import 'dart:typed_data';

import 'package:pdf/pdf.dart';

import 'package:morpheusmath/core/docx/morphe_closing_notice.dart';
import 'package:morpheusmath/features/worksheet_export/src/pdf/pdf_text.dart';

/// 빠른 분석소(영어·비문학) PDF 공용 조판 도구.
///
/// 이미 있는 학습지 PDF 도구([PdfCanvas] · [PdfFontPair] · [TextBlock])로
/// 한글 글꼴을 PDF에 심고, Word와 같은 구성(표지 · 배너 · 표 · 2단 문제지 ·
/// 마무리 안내 상자)을 그린다. 상자는 폭을 받아 높이를 정하는 [QMake]로 만들고,
/// [QuickAiPdf.place]가 남은 칸에 안 들어가면 다음 단 → 다음 쪽으로 넘긴다.
abstract final class QuickAiPdfColors {
  static const ink = 0xFF1B3A4B;
  static const gold = 0xFFC4A35A;
  static const soft = 0xFFF3F6F7;
  static const hairline = 0xFFD0D7DA;
  static const muted = 0xFF5A6A72;
  static const purple = 0xFF6B3FA0;
  static const purpleTint = 0xFFF0E9F8;
  static const white = 0xFFFFFFFF;
  static const black = 0xFF000000;
  static const gray = 0xFFEDEDED;

  /// 'RRGGBB' → 0xFFRRGGBB
  static int hex(String h) => 0xFF000000 | int.parse(h, radix: 16);
}

typedef QPaint = void Function(PdfCanvas c, double x, double y);

/// 폭이 정해진 뒤의 상자: 높이 + 그리기.
class QBlock {
  const QBlock(this.h, this.paint);
  final double h;
  final QPaint paint;
}

/// 폭 → 상자.
typedef QMake = QBlock Function(double width);

class QTable {
  const QTable(this.header, this.rows);
  final QMake? header;
  final List<QMake> rows;
}

class QuickAiPdf {
  QuickAiPdf({
    required ByteData regularFont,
    required ByteData boldFont,
    required this.theme,
    required this.tint,
    required this.footerLabel,
    String title = '',
  }) : doc = PdfDocument(compress: true) {
    PdfInfo(doc, title: title, author: '모페스쿨', creator: 'quick_ai_analysis');
    fonts = PdfFontPair(PdfTtfFont(doc, regularFont), PdfTtfFont(doc, boldFont));
    _newPage();
  }

  final PdfDocument doc;
  late final PdfFontPair fonts;
  final int theme;
  final int tint;
  final String footerLabel;

  // Word 와 같은 쪽 여백: 좌우 15mm · 위 13mm · 아래 12mm(+쪽 아래 글) · 단 사이 18pt
  static const pageW = 595.28, pageH = 841.89, mx = 42.52, top = 36.85;
  static const bottom = 841.89 - 52.0, gap = 18.0;
  static const textW = pageW - mx * 2;
  static const colW = (textW - gap) / 2;

  final pages = <PdfCanvas>[];
  late PdfCanvas c;
  double y = top;
  int cols = 1, col = 0;
  double colTop = top;
  double _colMaxY = top;
  final seps = <int, List<List<double>>>{};

  int get pageCount => pages.length;

  // ───────────── 마크업 ─────────────

  static final _markupRe = RegExp(
    r'([①②③④⑤])\[([^\]]+)\]|<u>(.*?)</u>|\[([^\]/]+)/([^\]]+)\]',
  );

  static String _esc(String s) =>
      s.replaceAll(r'$', r'\$').replaceAll('**', '＊＊').replaceAll('☐', '[ ]');

  /// 앱 글(밑줄 ①[단어] · <u>…</u> · [A / B])을 PDF 마크업(굵게)으로 바꾼다.
  /// 표 칸 등 한 덩어리 글에 쓴다. 문단 글([text] · [spans])은 [richSpans] 로 진짜 밑줄을 긋는다.
  static String markup(String text) {
    final b = StringBuffer();
    var last = 0;
    for (final m in _markupRe.allMatches(text)) {
      if (m.start > last) b.write(_esc(text.substring(last, m.start)));
      if (m.group(1) != null) {
        b.write('**${m.group(1)}**${_esc(m.group(2)!)}');
      } else if (m.group(3) != null) {
        b.write('**${_esc(m.group(3)!)}**');
      } else {
        b.write('**[${_esc(m.group(4)!.trim())} / ${_esc(m.group(5)!.trim())}]**');
      }
      last = m.end;
    }
    if (last < text.length) b.write(_esc(text.substring(last)));
    return b.toString();
  }

  /// [markup] 과 같지만 밑줄(①[단어] · <u>…</u>)은 진짜 밑줄 조각으로 나눈다.
  static List<(String, TextStyleP)> richSpans(String text, TextStyleP base) {
    final ul = TextStyleP(size: base.size, bold: base.bold, color: base.color, lineGap: base.lineGap, underline: true);
    final out = <(String, TextStyleP)>[];
    var last = 0;
    for (final m in _markupRe.allMatches(text)) {
      if (m.start > last) out.add((_esc(text.substring(last, m.start)), base));
      if (m.group(1) != null) {
        out
          ..add(('**${m.group(1)}**', base))
          ..add((_esc(m.group(2)!), ul));
      } else if (m.group(3) != null) {
        out.add((_esc(m.group(3)!), ul));
      } else {
        out.add(('**[${_esc(m.group(4)!.trim())} / ${_esc(m.group(5)!.trim())}]**', base));
      }
      last = m.end;
    }
    if (last < text.length) out.add((_esc(text.substring(last)), base));
    if (out.isEmpty) out.add(('', base));
    return out;
  }

  // ───────────── 쪽 · 단 흐름 ─────────────

  void _newPage() {
    _closeSep();
    final page = PdfPage(doc, pageFormat: PdfPageFormat.a4);
    c = PdfCanvas(page.getGraphics(), pageH);
    pages.add(c);
    y = top;
    colTop = top;
    col = 0;
    if (cols == 2) _openSep(top);
  }

  void _openSep(double from) {
    seps.putIfAbsent(pages.length - 1, () => []).add([from, from]);
    _colMaxY = from;
  }

  void _closeSep() {
    if (pages.isEmpty) return;
    final l = seps[pages.length - 1];
    if (l != null && l.isNotEmpty) l.last[1] = col == 1 ? bottom : _colMaxY;
  }

  double get x => cols == 1 ? mx : mx + col * (colW + gap);
  double get width => cols == 1 ? textW : colW;

  void setColumns(int n) {
    if (n == cols) return;
    if (cols == 2) {
      final l = seps[pages.length - 1];
      final end = col == 1 ? (_colMaxY > y ? _colMaxY : y) : y;
      if (l != null && l.isNotEmpty) l.last[1] = end;
      y = end + 4;
    }
    cols = n;
    col = 0;
    colTop = y;
    if (n == 2) _openSep(y);
  }

  /// 구역 시작. [nextPage]가 true 면 새 쪽에서 시작한다.
  void section(int columns, {bool nextPage = false}) {
    if (nextPage) {
      _closeSep();
      cols = columns;
      _newPage();
    } else {
      setColumns(columns);
    }
  }

  void _advance() {
    if (cols == 2 && col == 0) {
      _colMaxY = y;
      col = 1;
      y = colTop;
    } else {
      _newPage();
    }
  }

  void _track() {
    if (cols == 2 && col == 0 && y > _colMaxY) _colMaxY = y;
  }

  /// 상자 하나를 놓는다. 남은 칸에 안 들어가면 다음 단 → 다음 쪽.
  /// [repeatHeader]가 있으면 칸이 바뀐 뒤 맨 위에 표 머리글을 다시 그린다.
  void place(QMake make, {double after = 0, QMake? repeatHeader}) {
    var b = make(width);
    if (y + b.h > bottom && y > colTop + 1) {
      _advance();
      if (repeatHeader != null) {
        final hb = repeatHeader(width);
        hb.paint(c, x, y);
        y += hb.h;
        b = make(width);
      }
    }
    b.paint(c, x, y);
    y += b.h + after;
    _track();
  }

  /// 여러 상자를 쪼개지 않고 한 덩어리로 놓는다.
  void placeGroup(List<QMake> items, {double after = 0}) =>
      place(stack(items), after: after);

  void space(double h) {
    y += h;
    _track();
  }

  /// 표 머리글 + 첫 줄은 [lead]와 붙여 놓고, 나머지 줄은 칸이 바뀔 때 머리글을 다시 단다.
  void placeTable(QTable t, {List<QMake> lead = const [], double after = 6}) {
    if (t.rows.isEmpty) {
      if (lead.isNotEmpty) placeGroup(lead);
      return;
    }
    placeGroup([...lead, if (t.header != null) t.header!, t.rows.first]);
    for (var i = 1; i < t.rows.length; i++) {
      place(t.rows[i], repeatHeader: t.header);
    }
    space(after);
  }

  // ───────────── 기본 상자 ─────────────

  QMake gapBox(double h) => (w) => QBlock(h, (_, _, _) {});

  QMake stack(List<QMake> items) => (w) {
        final bs = [for (final m in items) m(w)];
        final h = bs.fold<double>(0, (a, b) => a + b.h);
        return QBlock(h, (cv, px, py) {
          var yy = py;
          for (final b in bs) {
            b.paint(cv, px, yy);
            yy += b.h;
          }
        });
      };

  /// 한 문단(마크업 변환 포함). 빈 글은 [size]만큼의 빈칸.
  QMake text(
    String s, {
    double size = 10,
    bool bold = false,
    int color = QuickAiPdfColors.ink,
    String align = 'left',
    double left = 0,
    double before = 0,
    double after = 0,
    double lineGap = 1.4,
  }) =>
      (w) {
        final st = TextStyleP(size: size, bold: bold, color: color, lineGap: lineGap);
        final tb = TextBlock.layoutSpans(
          richSpans(s, st),
          fonts,
          (w - left).clamp(20.0, 2000.0),
          style: st,
          align: align,
        );
        return QBlock(before + tb.height + after, (cv, px, py) => tb.paint(cv, px + left, py + before));
      };

  /// 색·굵기가 다른 조각을 한 문단으로: (글, 굵게, 색).
  QMake spans(
    List<(String, bool, int)> parts, {
    double size = 9,
    double left = 0,
    double before = 0,
    double after = 0,
    double lineGap = 1.4,
    String align = 'left',
  }) =>
      (w) {
        final tb = TextBlock.layoutSpans(
          [
            for (final (t, b, tc) in parts)
              ...richSpans(t, TextStyleP(size: size, bold: b, color: tc, lineGap: lineGap)),
          ],
          fonts,
          (w - left).clamp(20.0, 2000.0),
          style: TextStyleP(size: size, lineGap: lineGap),
          align: align,
        );
        return QBlock(before + tb.height + after, (cv, px, py) => tb.paint(cv, px + left, py + before));
      };

  /// 여러 줄 글(줄마다 한 문단).
  QMake lines(
    String s, {
    double size = 9.5,
    bool bold = false,
    int color = QuickAiPdfColors.ink,
    String align = 'left',
    double after = 1.5,
  }) =>
      stack([
        for (final line in s.split('\n'))
          text(line, size: size, bold: bold, color: color, align: align, after: after),
      ]);

  QMake box(
    QMake inner, {
    int? fill,
    int border = QuickAiPdfColors.hairline,
    double pad = 6,
    double borderW = .8,
    int? bar,
  }) =>
      (w) {
        final b = inner(w - pad * 2);
        final h = b.h + pad * 2;
        return QBlock(h, (cv, px, py) {
          if (fill != null) cv.fillRect(px, py, w, h, fill);
          b.paint(cv, px + pad, py + pad);
          cv.strokeRect(px, py, w, h, border, width: borderW);
          if (bar != null) cv.fillRect(px, py, 4, h, bar);
        });
      };

  /// 답 쓰는 줄.
  QMake answerLine({double h = 15}) => (w) => QBlock(h, (cv, px, py) {
        cv.line(px + 8, py + h - 2, px + w, py + h - 2, 0xFF888888, width: .5);
      });

  // ───────────── 표 ─────────────

  QMake cell(
    String s, {
    double size = 8.5,
    bool bold = false,
    int color = QuickAiPdfColors.ink,
    String align = 'left',
  }) =>
      lines(s, size: size, bold: bold, color: color, align: align, after: 1);

  /// [widths]는 Word 표와 같은 비율 값(합계는 자유).
  QTable table({
    required List<int> widths,
    List<String>? header,
    required List<List<Object>> rows,
    int? headerFill,
    bool boldFirst = false,
    bool center = false,
    double minH = 0,
    double size = 8.5,
    List<int?>? fills,
  }) {
    QMake cellOf(Object o, int i, {bool head = false}) {
      if (o is String) {
        return cell(
          o,
          size: size,
          bold: head || (boldFirst && i == 0),
          color: head ? QuickAiPdfColors.white : QuickAiPdfColors.ink,
          align: head || center ? 'center' : 'left',
        );
      }
      return o as QMake;
    }

    QMake row(List<Object> cells, {bool head = false, int? fill}) {
      final made = [for (var i = 0; i < cells.length; i++) cellOf(cells[i], i, head: head)];
      return (w) {
        final total = widths.fold<int>(0, (a, b) => a + b);
        const px = 4.0, py = 3.0;
        final cw = [for (final wd in widths) w * wd / total];
        final bs = [for (var i = 0; i < made.length; i++) made[i](cw[i] - px * 2)];
        var h = minH;
        for (final b in bs) {
          if (b.h + py * 2 > h) h = b.h + py * 2;
        }
        return QBlock(h, (cv, x0, y0) {
          var xx = x0;
          for (var i = 0; i < bs.length; i++) {
            final f = head ? headerFill : (fills != null && i < fills.length ? fills[i] : fill);
            if (f != null) cv.fillRect(xx, y0, cw[i], h, f);
            bs[i].paint(cv, xx + px, y0 + py);
            cv.strokeRect(xx, y0, cw[i], h, QuickAiPdfColors.hairline, width: .6);
            xx += cw[i];
          }
        });
      };
    }

    return QTable(
      header == null ? null : row(header, head: true),
      [for (final r in rows) row(r)],
    );
  }

  // ───────────── 문서 조각 (Word 와 같은 구성) ─────────────

  /// 표지: 왼쪽 난이도 배지(테마색) + 오른쪽 제목(진한 색).
  QMake cover({
    required String title,
    required String subtitle,
    required String badge,
    required String studio,
  }) {
    final left = cell(badge, size: 12, bold: true, color: QuickAiPdfColors.white, align: 'center');
    final right = stack([
      text(title, size: 17, bold: true, color: QuickAiPdfColors.white, before: 3, after: 2),
      text(subtitle, size: 9.5, color: 0xFFE4EEF0, after: 1),
      text(studio, size: 8, color: 0xFFC9D6DA, after: 3),
    ]);
    return (w) {
      const lw = 1900 / 10106;
      final lW = w * lw, rW = w - lW;
      final lb = left(lW - 12), rb = right(rW - 16);
      final h = (lb.h > rb.h ? lb.h : rb.h) + 16;
      return QBlock(h, (cv, px, py) {
        cv.fillRect(px, py, lW, h, theme);
        cv.fillRect(px + lW, py, rW, h, QuickAiPdfColors.ink);
        lb.paint(cv, px + 6, py + (h - lb.h) / 2);
        rb.paint(cv, px + lW + 8, py + 8);
      });
    };
  }

  /// 반 · 번호 · 이름(· 날짜) 칸.
  QTable nameBox({bool withDate = false}) {
    final widths = withDate
        ? const [800, 1300, 800, 1300, 800, 2600, 800, 1706]
        : const [900, 1700, 900, 1700, 900, 4006];
    final labels = withDate
        ? ['반', '', '번호', '', '이름', '', '날짜', '']
        : ['반', '', '번호', '', '이름', ''];
    return table(
      widths: widths,
      rows: [
        [
          for (var i = 0; i < labels.length; i++)
            cell(labels[i], size: 9.5, bold: i.isEven, align: 'center'),
        ],
      ],
      fills: [for (var i = 0; i < labels.length; i++) i.isEven ? QuickAiPdfColors.gray : QuickAiPdfColors.white],
      minH: 20,
    );
  }

  /// 큰 구역 제목: 왼쪽 굵은 색띠 + 연한 음영.
  QMake banner(String s, {int? color, int? fill}) {
    final c0 = color ?? theme;
    final inner = text(s, size: 13, bold: true, color: c0 == QuickAiPdfColors.purple ? c0 : QuickAiPdfColors.ink);
    return (w) {
      final b = inner(w - 18);
      final h = b.h + 10;
      return QBlock(h + 8, (cv, px, py) {
        final yy = py + 6;
        cv.fillRect(px, yy, w, h, fill ?? tint);
        cv.fillRect(px, yy, 4, h, c0);
        cv.line(px, yy + h, px + w, yy + h, QuickAiPdfColors.hairline, width: .6);
        b.paint(cv, px + 12, yy + 5);
      });
    };
  }

  QMake subTitle(String s, {int? color}) =>
      text('▶ $s', size: 10.5, bold: true, color: color ?? theme, before: 8, after: 3);

  /// 핵심 요약 상자(라벨 + 여러 줄).
  QMake keyBox(String label, String body) => box(
        stack([
          text(label, size: 9, bold: true, color: theme, after: 1),
          lines(body, size: 9.5, after: 2),
        ]),
        fill: tint,
        border: theme,
      );

  /// Word 의 문항 한 덩어리처럼 쪼개지 않고 놓는 문항 상자.
  QMake keepBlock(List<QMake> items) => stack([...items, gapBox(5)]);

  // ───────────── 마무리 ─────────────

  void _closing(MorpheClosingNotice n) {
    setColumns(1);
    space(8);
    final ls = n.lines;
    place(
      box(
        stack([
          text(ls[0], size: 10, bold: true, color: QuickAiPdfColors.ink, align: 'center', before: 3, after: 2),
          text(ls[1], size: 8, color: QuickAiPdfColors.muted, align: 'center', after: 2),
          text(ls[2], size: 7.5, color: QuickAiPdfColors.muted, align: 'center', after: 3),
        ]),
        fill: QuickAiPdfColors.soft,
        border: QuickAiPdfColors.gold,
        borderW: 1.2,
        pad: 8,
      ),
    );
  }

  /// 마무리 안내 상자를 마지막에 붙이고 쪽 아래 글을 달아 PDF 바이트를 돌려준다.
  Future<Uint8List> finish({MorpheClosingNotice? closing}) {
    if (closing != null) _closing(closing);
    _closeSep();
    final n = pages.length;
    for (var i = 0; i < n; i++) {
      final p = pages[i];
      final foot = fonts.safe('$footerLabel    ${i + 1} / $n');
      const fy = pageH - 36.0;
      p.line(mx, fy, pageW - mx, fy, theme, width: .6);
      p.text(fonts.regular, 7.5, foot, (pageW - fonts.width(foot, 7.5)) / 2, fy + 11, QuickAiPdfColors.muted);
      for (final s in seps[i] ?? const <List<double>>[]) {
        if (s[1] - s[0] > 4) p.line(pageW / 2, s[0], pageW / 2, s[1], QuickAiPdfColors.hairline, width: .6);
      }
    }
    return doc.save();
  }
}
