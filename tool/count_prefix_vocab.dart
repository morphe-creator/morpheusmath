// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

void main() {
  final files = Directory('assets/words')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.contains('middle_') && f.path.endsWith('_prefix.json'))
      .map((f) => f.path.replaceAll('\\', '/'))
      .toList()
    ..sort();

  var totalWords = 0;
  var totalSynonyms = 0;
  var totalAntonyms = 0;
  var totalSynAnt = 0;

  print('테마ID | 접두어 | 단어 | 유의어 | 반의어 | 유의+반의');
  print('${'-' * 72}');

  for (final path in files) {
    final json = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final prefix = (json['prefix_intro'] as Map?)?['form'] ?? '?';
    final theme = (json['themes'] as List).first as Map<String, dynamic>;
    final id = theme['id'] as String;
    final groups = theme['groups'] as List;

    var syns = 0;
    var ants = 0;
    for (final g in groups) {
      final group = g as Map<String, dynamic>;
      final s = (group['synonyms'] as List?)?.length ?? 0;
      final a = (group['antonyms'] as List?)?.length ?? 0;
      syns += s;
      ants += a;
    }

    final wc = groups.length;
    totalWords += wc;
    totalSynonyms += syns;
    totalAntonyms += ants;
    totalSynAnt += syns + ants;

    print('$id | $prefix | $wc | $syns | $ants | ${syns + ants}');
  }

  print('${'-' * 72}');
  print('합계: 테마 ${files.length}개');
  print('  핵심 단어(essential): $totalWords');
  print('  유의어 항목: $totalSynonyms');
  print('  반의어 항목: $totalAntonyms');
  print('  유의어+반의어 항목: $totalSynAnt');
  print('  단어+유의어+반의어 총 항목: ${totalWords + totalSynAnt}');
}