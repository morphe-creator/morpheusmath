// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'prefix_priority_data.dart';
import 'suffix_priority_data.dart';

/// 테마별 단어 우선순위 목록 출력
void main(List<String> args) {
  final filter = args.isNotEmpty ? args.first : null;
  final only = filter == 'prefix'
      ? null
      : filter == 'suffix'
          ? null
          : filter;
  final prefixOnly = filter == 'prefix';
  final suffixOnly = filter == 'suffix';
  final files = <String>[
    'assets/words/middle_words.json',
    ...Directory('assets/words')
        .listSync()
        .whereType<File>()
        .map((f) => f.path.replaceAll('\\', '/'))
        .where((p) => p.contains('middle_') && p.endsWith('.json')),
  ]..sort();

  for (final path in files) {
    if (!File(path).existsSync()) continue;
    final root = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    final themes = (root['themes'] as List? ?? []).cast<Map<String, dynamic>>();
    for (final theme in themes) {
      final id = theme['id'] as String;
      if (only != null && id != only) continue;
      if (prefixOnly && !id.startsWith('middle_prefix_')) continue;
      if (suffixOnly && !id.startsWith('middle_suffix_')) continue;

      final map = kThemeWordPriorities[id] ?? kSuffixThemeWordPriorities[id];
      final words = (theme['words'] as List? ?? []).cast<Map<String, dynamic>>();
      final counts = <int, int>{1: 0, 2: 0, 3: 0};
      for (final w in words) {
        final p = w['priority'] as int? ?? 3;
        counts[p] = (counts[p] ?? 0) + 1;
      }

      print('=== $id (${words.length}) ★3:${counts[3]} ★2:${counts[2]} ★1:${counts[1]} ===');
      for (final p in [3, 2, 1]) {
        final list = words.where((w) => (w['priority'] as int? ?? 3) == p).toList()
          ..sort((a, b) => (a['en'] as String).compareTo(b['en'] as String));
        if (list.isEmpty) continue;
        print('  ★$p: ${list.map((w) => w['en']).join(', ')}');
      }
      print('');
    }
  }
}