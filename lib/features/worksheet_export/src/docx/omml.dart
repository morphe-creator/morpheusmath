import '../markup/inline_markup.dart';

/// 수식 트리 → Word OMML (진짜 위첨자 · 아래첨자 · 분수 · 근호).
abstract final class Omml {
  static String esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String math(MathRow row, {bool bold = false, int? sz}) => '<m:oMath>${_row(row, bold, sz)}</m:oMath>';

  static String _row(MathRow r, bool b, int? sz) => r.items.isEmpty ? _t('\u200B', b, sz) : r.items.map((n) => _node(n, b, sz)).join();

  static String _node(MathNode n, bool b, int? sz) => switch (n) {
        MathRow() => _row(n, b, sz),
        MathText(:final text) => _t(text, b, sz),
        MathScript(:final base, :final sup, :final sub) => sup != null && sub != null
            ? '<m:sSubSup><m:e>${_node(base, b, sz)}</m:e><m:sub>${_row(sub, b, sz)}</m:sub><m:sup>${_row(sup, b, sz)}</m:sup></m:sSubSup>'
            : sup != null
                ? '<m:sSup><m:e>${_node(base, b, sz)}</m:e><m:sup>${_row(sup, b, sz)}</m:sup></m:sSup>'
                : '<m:sSub><m:e>${_node(base, b, sz)}</m:e><m:sub>${_row(sub!, b, sz)}</m:sub></m:sSub>',
        MathFrac(:final num, :final den) => '<m:f><m:fPr><m:ctrlPr/></m:fPr><m:num>${_row(num, b, sz)}</m:num><m:den>${_row(den, b, sz)}</m:den></m:f>',
        MathSqrt(:final body, :final index) => index == null
            ? '<m:rad><m:radPr><m:degHide m:val="1"/></m:radPr><m:deg/><m:e>${_row(body, b, sz)}</m:e></m:rad>'
            : '<m:rad><m:deg>${_row(index, b, sz)}</m:deg><m:e>${_row(body, b, sz)}</m:e></m:rad>',
      };

  static String _t(String text, bool b, int? sz) {
    if (text.isEmpty) return '';
    final w = StringBuffer('<w:rPr><w:rFonts w:ascii="Cambria Math" w:hAnsi="Cambria Math" w:eastAsia="Malgun Gothic"/>');
    if (b) w.write('<w:b/>');
    if (sz != null) w.write('<w:sz w:val="$sz"/><w:szCs w:val="$sz"/>');
    w.write('</w:rPr>');
    return '<m:r><m:rPr><m:sty m:val="${b ? 'b' : 'p'}"/></m:rPr>$w<m:t xml:space="preserve">${esc(text)}</m:t></m:r>';
  }
}
