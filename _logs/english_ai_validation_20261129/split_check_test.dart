import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
void main() {
  test('split', () {
    final all = (jsonDecode(File('_logs/english_ai_validation_20261129/passages.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
    final buf = StringBuffer();
    for (final p in all) {
      final text = (p['text'] as String).replaceAll(' // ', ' ');
      final s = EnglishPassage.splitSentences(text);
      buf.writeln('${p['id']} n=${s.length}');
      for (var i = 0; i < s.length; i++) { buf.writeln('  ${i + 1}: ${s[i]}'); }
    }
    File('_logs/english_ai_validation_20261129/split_report.txt').writeAsStringSync(buf.toString(), encoding: utf8);
  });
}