import 'package:morpheusmath/features/math_training/domain/geometry_notation_tokens.dart';

/// Word OOXML 인라인 수식(OMML). `3/4` 분수, `SEG{AB}` 선분 기호.
class DocxOmml {
  DocxOmml._();

  static const mathNs =
      'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"';

  static String paragraph(
    String text, {
    bool bold = false,
    int? sz,
    String extraPPr = '',
  }) {
    if (text.isEmpty) return '<w:p/>';
    final pPr = extraPPr.isEmpty ? '' : '<w:pPr>$extraPPr</w:pPr>';
    return '<w:p>$pPr${inlineRuns(text, bold: bold, sz: sz)}</w:p>';
  }

  static String inlineRuns(
    String text, {
    bool bold = false,
    int? sz,
  }) {
    final src = GeometryNotationTokens.normalize(text);
    final buf = StringBuffer();
    var i = 0;
    while (i < src.length) {
      final geo = GeometryNotationTokens.tokenPattern.matchAsPrefix(src, i);
      if (geo != null) {
        buf.write('<m:oMath>${geometryXml(geo.group(1)!, geo.group(2)!)}</m:oMath>');
        i = geo.end;
        continue;
      }
      final hit = findFraction(src, i);
      if (hit != null && hit.start == i) {
        buf.write('<m:oMath>${fractionXml(hit.num, hit.den)}</m:oMath>');
        i = hit.end;
        continue;
      }
      var next = src.length;
      final rest = src.substring(i);
      final nextGeo = GeometryNotationTokens.tokenPattern.firstMatch(rest);
      if (nextGeo != null) {
        next = i + nextGeo.start;
      }
      if (hit != null && hit.start < next) {
        next = hit.start;
      }
      buf.write(_wt(src.substring(i, next), bold: bold, sz: sz));
      i = next;
    }
    return buf.toString();
  }

  static String geometryXml(String kind, String label) {
    final inner = _mt(label);
    if (kind == 'RAY') {
      return '<m:acc><m:accPr><m:chr m:val="→"/></m:accPr><m:e>$inner</m:e></m:acc>';
    }
    if (kind == 'LINE') {
      return '<m:acc><m:accPr><m:chr m:val="↔"/></m:accPr><m:e>$inner</m:e></m:acc>';
    }
    return '<m:bar><m:barPr><m:pos m:val="top"/></m:barPr><m:e>$inner</m:e></m:bar>';
  }

  /// 테스트용: [from]부터 첫 유효 분수.
  static DocxFractionHit? findFraction(String s, [int from = 0]) {
    for (var i = from; i < s.length; i++) {
      if (s[i] != '/') continue;
      if (i > 0 && s[i - 1] == ':') continue;
      final n = _numSpan(s, i);
      final d = _denSpan(s, i);
      if (n.$1 >= n.$2 || d.$1 >= d.$2) continue;
      if (n.$2 != i && s.substring(n.$2, i).trim().isNotEmpty) continue;
      if (d.$1 != i + 1 && s.substring(i + 1, d.$1).trim().isNotEmpty) {
        continue;
      }
      final num = s.substring(n.$1, n.$2);
      final den = s.substring(d.$1, d.$2);
      if (!_looksLikeMathToken(num) || !_looksLikeMathToken(den)) continue;
      return DocxFractionHit(
        start: n.$1,
        end: d.$2,
        num: _stripOuterParens(num),
        den: _stripOuterParens(den),
      );
    }
    return null;
  }

  static String fractionXml(String num, String den) {
    return '<m:f>'
        '<m:fPr><m:ctrlPr/></m:fPr>'
        '<m:num>${_mathInner(num)}</m:num>'
        '<m:den>${_mathInner(den)}</m:den>'
        '</m:f>';
  }

  static String _mathInner(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return _mt(' ');
    final geo = GeometryNotationTokens.tokenPattern.matchAsPrefix(text);
    if (geo != null && geo.end == text.length) {
      return geometryXml(geo.group(1)!, geo.group(2)!);
    }
    final buf = StringBuffer();
    var i = 0;
    var wrote = false;
    while (i < text.length) {
      final hit = findFraction(text, i);
      if (hit == null) {
        buf.write(_mt(text.substring(i)));
        wrote = true;
        break;
      }
      if (hit.start > i) {
        buf.write(_mt(text.substring(i, hit.start)));
        wrote = true;
      }
      buf.write(fractionXml(hit.num, hit.den));
      wrote = true;
      i = hit.end;
    }
    return wrote ? buf.toString() : _mt(text);
  }

  static (int, int) _numSpan(String s, int slash) {
    var j = slash - 1;
    while (j >= 0 && s[j] == ' ') {
      j--;
    }
    if (j < 0) return (slash, slash);

    if (s[j] == '}') {
      final token = _geoTokenEndingAt(s, j);
      if (token != null) return token;
    }

    if (s[j] == ')') {
      var depth = 0;
      for (var k = j; k >= 0; k--) {
        if (s[k] == ')') {
          depth++;
        } else if (s[k] == '(') {
          depth--;
          if (depth == 0) {
            var start = k;
            while (start > 0 && _isAtomChar(s[start - 1])) {
              start--;
            }
            start = _includeUnaryMinus(s, start);
            return (start, j + 1);
          }
        }
      }
    }

    var start = j;
    while (start >= 0 && _isAtomChar(s[start])) {
      start--;
    }
    start++;
    start = _includeUnaryMinus(s, start);
    return (start, j + 1);
  }

  static (int, int) _denSpan(String s, int slash) {
    var j = slash + 1;
    while (j < s.length && s[j] == ' ') {
      j++;
    }
    if (j >= s.length) return (slash + 1, slash + 1);
    final geo = GeometryNotationTokens.tokenPattern.matchAsPrefix(s, j);
    if (geo != null) return (j, geo.end);
    final start = j;
    if (s[j] == '-' || s[j] == '−') {
      j++;
      while (j < s.length && s[j] == ' ') {
        j++;
      }
    }
    if (j >= s.length) return (start, s.length);

    if (s[j] == '(') {
      var depth = 0;
      for (var k = j; k < s.length; k++) {
        if (s[k] == '(') {
          depth++;
        } else if (s[k] == ')') {
          depth--;
          if (depth == 0) return (start, k + 1);
        }
      }
      return (start, s.length);
    }

    if (s[j] == '√') {
      j++;
    }
    while (j < s.length && _isAtomChar(s[j])) {
      j++;
    }
    if (j < s.length && s[j] == '(') {
      var depth = 0;
      for (var k = j; k < s.length; k++) {
        if (s[k] == '(') {
          depth++;
        } else if (s[k] == ')') {
          depth--;
          if (depth == 0) return (start, k + 1);
        }
      }
    }
    return (start, j);
  }

  static int _includeUnaryMinus(String s, int start) {
    if (start > 0 && (s[start - 1] == '-' || s[start - 1] == '−')) {
      if (start == 1 || _isBoundary(s[start - 2])) {
        return start - 1;
      }
    }
    return start;
  }

  static (int, int)? _geoTokenEndingAt(String s, int closeBrace) {
    final head = s.substring(0, closeBrace + 1);
    final m = GeometryNotationTokens.tokenPattern.allMatches(head).lastOrNull;
    if (m == null || m.end != closeBrace + 1) return null;
    return (m.start, m.end);
  }

  static bool _isAtomChar(String ch) {
    final code = ch.codeUnitAt(0);
    if (code >= 0xAC00 && code <= 0xD7A3) return false;
    if (code >= 0x3130 && code <= 0x318F) return false;
    return RegExp(r'[0-9A-Za-z.πΠΔδθλωφ²³°√·]').hasMatch(ch);
  }

  static bool _isBoundary(String ch) {
    return ! _isAtomChar(ch) && ch != ')';
  }

  static bool _looksLikeMathToken(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return false;
    if (s.contains('://')) return false;
    return RegExp(r'[0-9A-Za-zπΠΔδθλωφ√²³]').hasMatch(s);
  }

  static String _stripOuterParens(String raw) {
    var s = raw.trim();
    while (s.length >= 2 && s.startsWith('(') && s.endsWith(')')) {
      var depth = 0;
      var wraps = true;
      for (var i = 0; i < s.length; i++) {
        if (s[i] == '(') depth++;
        if (s[i] == ')') {
          depth--;
          if (depth == 0 && i != s.length - 1) {
            wraps = false;
            break;
          }
        }
      }
      if (!wraps || depth != 0) break;
      s = s.substring(1, s.length - 1).trim();
    }
    return s;
  }

  static String _wt(String text, {bool bold = false, int? sz}) {
    if (text.isEmpty) return '';
    final rPr = StringBuffer();
    if (bold || sz != null) {
      rPr.write('<w:rPr>');
      if (bold) rPr.write('<w:b/>');
      if (sz != null) rPr.write('<w:sz w:val="$sz"/>');
      rPr.write('</w:rPr>');
    }
    return '<w:r>$rPr<w:t xml:space="preserve">${esc(text)}</w:t></w:r>';
  }

  static String _mt(String text) {
    if (text.isEmpty) return '';
    return '<m:r><m:rPr><m:sty m:val="p"/></m:rPr>'
        '<m:t xml:space="preserve">${esc(text)}</m:t></m:r>';
  }

  static String esc(String s) {
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }
}

class DocxFractionHit {
  const DocxFractionHit({
    required this.start,
    required this.end,
    required this.num,
    required this.den,
  });

  final int start;
  final int end;
  final String num;
  final String den;
}
