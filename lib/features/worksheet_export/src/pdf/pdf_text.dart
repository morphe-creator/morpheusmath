import 'package:pdf/pdf.dart';

import '../markup/inline_markup.dart';

/// PDF 그리기 도우미: 위→아래 좌표(pt)를 PDF 좌표로 바꿔 그린다.
class PdfCanvas {
  PdfCanvas(this.g, this.pageH);
  final PdfGraphics g;
  final double pageH;

  void text(PdfFont f, double size, String s, double x, double baseline, int color) {
    if (s.isEmpty) return;
    g.setFillColor(PdfColor.fromInt(color));
    g.drawString(f, size, s, x, pageH - baseline);
  }

  void fillRect(double x, double y, double w, double h, int color) {
    g.setFillColor(PdfColor.fromInt(color));
    g.drawRect(x, pageH - y - h, w, h);
    g.fillPath();
  }

  void strokeRect(double x, double y, double w, double h, int color, {double width = .6}) {
    g.setStrokeColor(PdfColor.fromInt(color));
    g.setLineWidth(width);
    g.drawRect(x, pageH - y - h, w, h);
    g.strokePath();
  }

  void line(double x1, double y1, double x2, double y2, int color, {double width = .6}) {
    g.setStrokeColor(PdfColor.fromInt(color));
    g.setLineWidth(width);
    g.moveTo(x1, pageH - y1);
    g.lineTo(x2, pageH - y2);
    g.strokePath();
  }

  void polyline(List<(double, double)> pts, int color, {double width = .6}) {
    g.setStrokeColor(PdfColor.fromInt(color));
    g.setLineWidth(width);
    g.moveTo(pts.first.$1, pageH - pts.first.$2);
    for (final p in pts.skip(1)) {
      g.lineTo(p.$1, pageH - p.$2);
    }
    g.strokePath();
  }
}

class PdfFontPair {
  PdfFontPair(this.regular, this.bold, {PdfTtfFont Function()? hanjaFactory}) : _hanjaFactory = hanjaFactory;
  final PdfTtfFont regular, bold;
  PdfTtfFont of(bool b) => b ? bold : regular;

  /// 한자(CJK) 보조 글꼴: 본문 글꼴(GothicA1)에 없는 한자만 이 글꼴로 그린다.
  /// 한자가 처음 나올 때에야 만들어, 한자가 없는 학습지 PDF 는 크기가 늘지 않는다.
  final PdfTtfFont Function()? _hanjaFactory;
  PdfTtfFont? _hanja;
  PdfTtfFont? get hanja => _hanja ??= _hanjaFactory?.call();

  /// 한자 · CJK 기호 범위 (보조 글꼴 대상)
  static bool isCjk(int r) => (r >= 0x4E00 && r <= 0x9FFF) || (r >= 0x3400 && r <= 0x4DBF) || (r >= 0xF900 && r <= 0xFAFF) || (r >= 0x3000 && r <= 0x303F);

  /// 이 글자를 보조(한자) 글꼴로 그려야 하는가 (본문 글꼴에 없고 보조 글꼴에 있을 때)
  bool _useHanja(int r, PdfTtfFont main) => !main.isRuneSupported(r) && isCjk(r) && (hanja?.isRuneSupported(r) ?? false);

  /// 글꼴 단위로 나눈 조각 (본문 글꼴 · 한자 글꼴)
  List<(PdfTtfFont, String)> runs(String s, {bool bold = false}) {
    final main = of(bold);
    if (_hanjaFactory == null || !s.runes.any((r) => isCjk(r) && !main.isRuneSupported(r))) return [(main, s)];
    final out = <(PdfTtfFont, String)>[];
    PdfTtfFont? cur;
    final buf = StringBuffer();
    for (final r in s.runes) {
      final f = _useHanja(r, main) ? hanja! : main;
      if (cur != null && !identical(cur, f)) {
        out.add((cur, buf.toString()));
        buf.clear();
      }
      cur = f;
      buf.writeCharCode(r);
    }
    if (cur != null) out.add((cur, buf.toString()));
    return out;
  }

  /// 한 줄 글자를 글꼴을 바꿔 가며 그린다 (왼쪽 [x], 기준선 [baseline])
  void draw(PdfCanvas c, double size, String s, double x, double baseline, int color, {bool bold = false}) {
    var xx = x;
    for (final (f, t) in runs(s, bold: bold)) {
      c.text(f, size, t, xx, baseline, color);
      xx += f.stringMetrics(t).advanceWidth * size;
    }
  }

  /// 글꼴에 없는 글자를 비슷한 글자로 바꾼다 (깨진 네모 방지)
  String safe(String s, {bool bold = false}) {
    final f = of(bold);
    final b = StringBuffer();
    for (final r in s.runes) {
      if (r == 0x200B) continue;
      // 줄바꿈 · 탭 · 얇은 빈칸 류는 글자가 아니라 빈칸으로 (표 칸 "100\nkm" 이 "100?km" 로 찍히던 문제)
      if (r == 0x0A || r == 0x0D || r == 0x09 || (r >= 0x2000 && r <= 0x200A) || r == 0x202F || r == 0x205F || r == 0x3000) {
        b.write(' ');
        continue;
      }
      if (r == 0xA0) {
        // 줄바꿈 없는 빈칸: 글꼴에 있다고 해도 엉뚱한 모양(¡)으로 찍혀 보통 빈칸으로 그린다(낱말은 이미 나뉜 뒤).
        b.write(' ');
        continue;
      }
      if (f.isRuneSupported(r) || _useHanja(r, f)) {
        b.writeCharCode(r);
        continue;
      }
      // Preserve the value and its role when the print font lacks subscript digits.
      if (r >= 0x2080 && r <= 0x2089) {
        b.write('_');
        b.writeCharCode(0x30 + r - 0x2080);
        continue;
      }
      final alt = _fallback[r];
      if (alt != null && alt.runes.every(f.isRuneSupported)) {
        b.write(alt);
      } else if (r == 0x20 || r == 0xA0) {
        b.write(' ');
      } else {
        b.write(alt ?? '?');
      }
    }
    return b.toString();
  }

  static const _fallback = {
    0x2212: '-', 0x2013: '-', 0x2014: '-', 0x21CC: '⇄', 0x2032: "'", 0x223C: '~', 0x22EF: '…', 0x2113: 'l', 0x210F: 'h',
    0x27E8: '<', 0x27E9: '>', 0x2223: '|', 0x2219: '·', 0x200A: ' ', 0x2009: ' ', 0x202F: ' ', 0x2002: ' ', 0x2003: ' ',
    0x2714: 'V', 0x2713: 'V', 0x25B8: '▶', 0x2192: '→', 0x2190: '←', 0x21D2: '⇒',
  };

  double width(String s, double size, {bool bold = false}) {
    if (s.isEmpty) return 0;
    var w = 0.0;
    for (final (f, t) in runs(s, bold: bold)) {
      w += f.stringMetrics(t).advanceWidth * size;
    }
    return w;
  }
  double ascent(double size) => regular.ascent * size;
  double descent(double size) => -regular.descent * size;
}

/// 한 줄 안의 조각
abstract class _Piece {
  double get w;
  double get asc;
  double get desc;
  void paint(PdfCanvas c, double x, double baseline);
}

class _Word extends _Piece {
  _Word(this.fonts, this.text, this.size, this.bold, this.color, {this.underline = false})
      : w = fonts.width(text, size, bold: bold);
  final PdfFontPair fonts;
  final String text;
  final double size;
  final bool bold;
  final int color;
  final bool underline;
  @override
  final double w;
  @override
  double get asc => fonts.ascent(size) * .92;
  @override
  double get desc => fonts.descent(size);
  @override
  void paint(PdfCanvas c, double x, double baseline) {
    fonts.draw(c, size, text, x, baseline, color, bold: bold);
    if (underline) _underline(c, x, w, baseline, size, color);
  }
}

void _underline(PdfCanvas c, double x, double w, double baseline, double size, int color) {
  final y = baseline + size * .16;
  c.line(x, y, x + w, y, color, width: size * .06);
}

class _Space extends _Piece {
  _Space(this.w, {this.underline = false, this.size = 0, this.color = 0});
  @override
  final double w;
  final bool underline;
  final double size;
  final int color;
  @override
  double get asc => 0;
  @override
  double get desc => 0;
  @override
  void paint(PdfCanvas c, double x, double baseline) {
    if (underline) _underline(c, x, w, baseline, size, color);
  }
}

/// 수식 상자 (진짜 위첨자 · 분수 · 근호)
class MathBox extends _Piece {
  MathBox(this.w, this.asc, this.desc, this._paint);
  @override
  final double w;
  @override
  final double asc;
  @override
  final double desc;
  final void Function(PdfCanvas c, double x, double baseline) _paint;
  @override
  void paint(PdfCanvas c, double x, double baseline) => _paint(c, x, baseline);

  static MathBox _unary(String t0, PdfFontPair f, double size, bool bold, int color) {
    final t = f.safe(t0, bold: bold);
    final tw = f.width(t, size, bold: bold);
    return MathBox(tw + size * .04, f.ascent(size) * .82, f.descent(size) * .9, (c, x, b) => f.draw(c, size, t, x, b, color, bold: bold));
  }

  static MathBox layout(MathNode n, PdfFontPair f, double size, bool bold, int color) {
    switch (n) {
      case MathRow(:final items):
        // 맨 앞 · 여는 괄호 · 연산 기호 뒤의 − 는 부호(단항) → 띄우지 않는다
        bool unary(int i) {
          final k = items[i];
          if (k is! MathText || !RegExp(r'^[−-]$').hasMatch(k.text.trim())) return false;
          if (i == 0) return true;
          final prev = items[i - 1];
          return prev is MathText && RegExp(r'[(\[{=+×÷<>≤≥,−-]\s*$').hasMatch(prev.text);
        }
        final kids = [
          for (var i = 0; i < items.length; i++)
            if (unary(i)) _unary((items[i] as MathText).text.trim(), f, size, bold, color) else layout(items[i], f, size, bold, color),
        ];
        var w = 0.0, a = f.ascent(size) * .75, d = 0.0;
        for (final k in kids) {
          w += k.w;
          if (k.asc > a) a = k.asc;
          if (k.desc > d) d = k.desc;
        }
        return MathBox(w, a, d, (c, x, b) {
          var xx = x;
          for (final k in kids) {
            k.paint(c, xx, b);
            xx += k.w;
          }
        });
      case MathText(:final text):
        final t = f.safe(text, bold: bold);
        // 연산 기호 앞뒤는 살짝 띄운다
        final op = RegExp(r'^[=+×÷<>≤≥≠≈→⇒±−-]$').hasMatch(text.trim());
        final pad = op ? size * .12 : 0.0;
        final tw = f.width(t, size, bold: bold);
        return MathBox(tw + pad * 2, f.ascent(size) * .82, f.descent(size) * .9, (c, x, b) => f.draw(c, size, t, x + pad, b, color, bold: bold));
      case MathScript(:final base, :final sup, :final sub):
        final bb = layout(base, f, size, bold, color);
        final s2 = size * .68;
        final up = sup == null ? null : layout(sup, f, s2, bold, color);
        final dn = sub == null ? null : layout(sub, f, s2, bold, color);
        final upShift = bb.asc * .55 + (up == null ? 0 : up.desc * .3);
        final dnShift = size * .22;
        final sw = [up?.w ?? 0.0, dn?.w ?? 0.0].reduce((a, b) => a > b ? a : b);
        final asc = up == null ? bb.asc : [bb.asc, upShift + up.asc].reduce((a, b) => a > b ? a : b);
        final desc = dn == null ? bb.desc : [bb.desc, dnShift + dn.desc].reduce((a, b) => a > b ? a : b);
        return MathBox(bb.w + sw + size * .04, asc, desc, (c, x, b) {
          bb.paint(c, x, b);
          up?.paint(c, x + bb.w + size * .02, b - upShift);
          dn?.paint(c, x + bb.w + size * .02, b + dnShift);
        });
      case MathFrac(:final num, :final den):
        final s2 = size * .9;
        final nb = layout(num, f, s2, bold, color), db = layout(den, f, s2, bold, color);
        final w = (nb.w > db.w ? nb.w : db.w) + size * .3;
        final axis = size * .3, gap = size * .12;
        final asc = axis + gap + nb.desc + nb.asc;
        final desc = -axis + gap + db.asc + db.desc;
        return MathBox(w + size * .1, asc, desc > 0 ? desc : 0, (c, x, b) {
          final ax = b - axis;
          nb.paint(c, x + size * .05 + (w - nb.w) / 2, ax - gap - nb.desc);
          c.line(x + size * .05, ax, x + size * .05 + w, ax, color, width: size * .055);
          db.paint(c, x + size * .05 + (w - db.w) / 2, ax + gap + db.asc);
        });
      case MathSqrt(:final body):
        final bb = layout(body, f, size, bold, color);
        final hook = size * .55;
        final top = bb.asc + size * .12;
        return MathBox(bb.w + hook + size * .12, top + size * .06, bb.desc, (c, x, b) {
          c.polyline([
            (x, b - size * .32),
            (x + hook * .25, b - size * .40),
            (x + hook * .55, b + bb.desc * .8),
            (x + hook * .95, b - top),
            (x + hook + bb.w + size * .06, b - top),
          ], color, width: size * .055);
          bb.paint(c, x + hook, b);
        });
    }
  }
}

class TextLine {
  TextLine(this.pieces, this.asc, this.desc, this.width);
  final List<(double, _Piece)> pieces;
  final double asc, desc, width;
}

class TextStyleP {
  const TextStyleP({this.size = 10, this.bold = false, this.color = 0xFF1A2332, this.lineGap = 1.42, this.underline = false});
  final double size;
  final bool bold;
  final int color;
  final double lineGap;

  /// 밑줄(빠른 분석소 어법·어휘 밑줄 ①~⑤). 기본 false 라 다른 PDF 는 그대로다.
  final bool underline;
}

/// 마크업 글자를 [width] 안에서 줄바꿈한다 (공백 단위, 너무 긴 낱말은 글자 단위).
class TextBlock {
  TextBlock._(this.lines, this.style, this.align, this.width);
  final List<TextLine> lines;
  final TextStyleP style;
  final double width;

  /// 'left' · 'center' · 'right'
  final String align;

  double lineHeight(TextLine l) {
    final base = style.size * style.lineGap;
    final need = l.asc + l.desc + style.size * .32;
    return need > base ? need : base;
  }

  double get height => lines.fold(0.0, (a, l) => a + lineHeight(l));

  static TextBlock layout(String markup, PdfFontPair f, double width, {TextStyleP style = const TextStyleP(), String align = 'left', double firstIndent = 0}) =>
      layoutSpans([(markup, style)], f, width, style: style, align: align, firstIndent: firstIndent);

  /// 여러 색 · 굵기 조각을 한 문단으로 (예: 테마색 "함정  " + 본문)
  static TextBlock layoutSpans(List<(String, TextStyleP)> spans, PdfFontPair f, double width, {TextStyleP style = const TextStyleP(), String align = 'left', double firstIndent = 0}) {
    final pieces = <_Piece>[];
    for (final (markup, st) in spans) {
      _pieces(markup, st, f, pieces);
    }
    return _wrap(pieces, f, width, style, align, firstIndent);
  }

  static void _pieces(String markup, TextStyleP style, PdfFontPair f, List<_Piece> pieces) {
    for (final run in InlineMarkup.parse(markup)) {
      switch (run) {
        case TextRun(:final text, bold: final rb):
          final b = style.bold || rb;
          // 보통 빈칸으로만 나눈 뒤 낱말마다 글꼴 대체를 한다(줄바꿈 없는 빈칸 U+00A0 은 낱말 안에 남는다).
          for (final m in RegExp(r' +|[^ ]+').allMatches(text)) {
            final raw = m.group(0)!;
            final t = raw.startsWith(' ') ? raw : f.safe(raw, bold: b);
            if (t.isEmpty) continue;
            if (raw.startsWith(' ')) {
              pieces.add(_Space(f.width(' ', style.size) * t.length,
                  underline: style.underline, size: style.size, color: style.color));
            } else {
              pieces.add(_Word(f, t, style.size, b, style.color, underline: style.underline));
            }
          }
        case MathRun(:final node, bold: final rb):
          pieces.add(MathBox.layout(node, f, style.size, style.bold || rb, style.color));
      }
    }
  }

  static TextBlock _wrap(List<_Piece> pieces, PdfFontPair f, double width, TextStyleP style, String align, double firstIndent) {
    final lines = <TextLine>[];
    var cur = <(double, _Piece)>[];
    var x = firstIndent;
    void push() {
      while (cur.isNotEmpty && cur.last.$2 is _Space) {
        cur.removeLast();
      }
      var a = f.ascent(style.size) * .92, d = f.descent(style.size);
      var w = 0.0;
      for (final (px, p) in cur) {
        if (p.asc > a) a = p.asc;
        if (p.desc > d) d = p.desc;
        w = px + p.w;
      }
      lines.add(TextLine(cur, a, d, w));
      cur = [];
      x = 0;
    }

    for (final p in pieces) {
      if (p is _Space) {
        if (cur.isEmpty) continue;
        cur.add((x, p));
        x += p.w;
        continue;
      }
      if (x + p.w <= width + .01) {
        cur.add((x, p));
        x += p.w;
        continue;
      }
      if (p is _Word && p.w > width * .5) {
        // 긴 낱말: 글자 단위로 끊는다
        var buf = '';
        for (final ch in p.text.split('')) {
          final cw = f.width(buf + ch, p.size, bold: p.bold);
          if (x + cw > width && buf.isNotEmpty) {
            cur.add((x, _Word(f, buf, p.size, p.bold, p.color, underline: p.underline)));
            push();
            buf = ch;
          } else if (x + cw > width && cur.isNotEmpty) {
            push();
            buf = ch;
          } else {
            buf += ch;
          }
        }
        if (buf.isNotEmpty) {
          final wd = _Word(f, buf, p.size, p.bold, p.color, underline: p.underline);
          cur.add((x, wd));
          x += wd.w;
        }
        continue;
      }
      if (cur.isNotEmpty) push();
      cur.add((x, p));
      x += p.w;
    }
    if (cur.isNotEmpty || lines.isEmpty) push();
    return TextBlock._(lines, style, align, width);
  }

  void paint(PdfCanvas c, double x, double y) {
    var yy = y;
    for (final l in lines) {
      final lh = lineHeight(l);
      final baseline = yy + (lh - l.asc - l.desc) / 2 + l.asc;
      final dx = switch (align) {
        'center' => (width - l.width) / 2,
        'right' => width - l.width,
        _ => 0.0,
      };
      for (final (px, p) in l.pieces) {
        p.paint(c, x + dx + px, baseline);
      }
      yy += lh;
    }
  }
}
