// Strip ugly "0x" / "+ 0" polynomial terms from M-QUAD JSON banks.
// Run: dart run tool/fix_m_quad_zero_x.dart
import 'dart:convert';
import 'dart:io';

String cleanPolyText(String s) {
  var t = s;
  // Remove standalone 0x terms: " + 0x", " - 0x"
  t = t.replaceAll(RegExp(r'\s*[+\-]\s*0x\b'), '');
  // "x + 0 =" / "4x + 0 =" → drop constant zero
  t = t.replaceAll(RegExp(r'\s*\+\s*0\s*='), ' =');
  // collapse double spaces around operators
  t = t.replaceAll(RegExp(r'  +'), ' ');
  t = t.replaceAll('+ -', '- ');
  t = t.replaceAll('- -', '+ ');
  return t;
}

void main() {
  final dir = Directory('assets/questions/middle');
  var files = 0;
  var hits = 0;
  for (final f in dir.listSync().whereType<File>()) {
    if (!f.path.contains('M-QUAD-') || !f.path.endsWith('.json')) continue;
    final raw = f.readAsStringSync(encoding: utf8);
    if (!raw.contains('0x') && !RegExp(r'\+\s*0\s*=').hasMatch(raw)) {
      continue;
    }
    final cleaned = cleanPolyText(raw);
    // verify no bare 0x term remains
    final remaining = RegExp(r'(?<![0-9])0x\b').allMatches(cleaned).length;
    f.writeAsStringSync(cleaned, encoding: utf8);
    files++;
    hits += remaining;
    print(
      '${f.uri.pathSegments.last}: cleaned'
      '${remaining == 0 ? '' : ' (WARN remaining 0x=$remaining)'}',
    );
  }
  print('Done. files touched=$files, remaining 0x terms total=$hits');
}
